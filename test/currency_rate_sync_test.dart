import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_open.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/currency_rates/currency_rates_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeFetcher implements CurrencyRateFetcher {
  _FakeFetcher(this.handler);

  final Future<CurrencyRatesFetchResult> Function(CurrencyRateSource source)
  handler;
  final List<CurrencyRateSource> calls = [];

  @override
  Future<CurrencyRatesFetchResult> fetch(CurrencyRateSource source) {
    calls.add(source);
    return handler(source);
  }
}

Map<String, double> _sampleRates({double eur = 0.90}) => {
  'USD': 1.0,
  'EUR': eur,
  'GBP': 0.78,
  'UAH': 41.0,
  'RUB': 92.0,
  'PLN': 4.0,
  'CHF': 0.88,
  'JPY': 150.0,
  'CNY': 7.2,
  'CAD': 1.38,
};

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'SqlMigrations upgrades v4 database to v5 with exchange rate cache tables',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('pecunia_mig_v5_');
      final dbPath = '${tempDir.path}/v4.db';
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final db = await openPecuniaDatabase(
        dbPath,
        password: null,
        version: 4,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE wallets (_id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT DEFAULT \'New\' NOT NULL, category_id INTEGER, currency TEXT DEFAULT \'USD\' NOT NULL, description TEXT DEFAULT \'\' NOT NULL, showBalance BOOLEAN DEFAULT 1 NOT NULL, isRoundUp BOOLEAN DEFAULT 1 NOT NULL, sort INTEGER DEFAULT 0 NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE transactions (_id INTEGER PRIMARY KEY AUTOINCREMENT, wallet_id INTEGER NOT NULL, amount DOUBLE NOT NULL, category_id INTEGER NOT NULL, subcategory_id INTEGER, created_at TEXT, description TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE categories (_id INTEGER PRIMARY KEY AUTOINCREMENT, parent_id INTEGER, type TEXT NOT NULL, name TEXT NOT NULL, icon_key TEXT NOT NULL DEFAULT \'category\', is_archived INTEGER NOT NULL DEFAULT 0, sort INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE hidden_categories (category_id INTEGER PRIMARY KEY)',
          );
          await db.execute(
            'CREATE TABLE category_budgets (category_id INTEGER PRIMARY KEY, monthly_limit DOUBLE NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE recurring_rules (id TEXT PRIMARY KEY, wallet_id INTEGER NOT NULL, amount DOUBLE NOT NULL, category_id INTEGER NOT NULL, subcategory_id INTEGER, description TEXT NOT NULL DEFAULT \'\', frequency TEXT NOT NULL, next_run_date TEXT NOT NULL, is_paused INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE currency_rates (rate_key TEXT PRIMARY KEY, rate DOUBLE NOT NULL)',
          );
          await db.execute('INSERT INTO wallets DEFAULT VALUES');
        },
      );
      await db.close();

      final sql = SQLProvider(encrypt: false, databasePath: dbPath);
      await sql.init();
      addTearDown(sql.close);

      final version = await sql.database.rawQuery('PRAGMA user_version');
      expect(version.first.values.first, SqlMigrations.currentVersion);
      expect(await SQLProvider.validateBackupDatabase(dbPath), isTrue);
    },
  );

  test('caches rates for 24h, refreshes when stale or forced, and persists in SQLite', () async {
    final tempDir = await Directory.systemTemp.createTemp('pecunia_sync_ttl_');
    final sql = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sql.init();

    var eurRate = 0.90;
    final fetcher = _FakeFetcher(
      (source) async => CurrencyRatesFetchResult(
        source: source,
        usdRates: _sampleRates(eur: eurRate),
        ratesDate: '2026-12-15',
      ),
    );

    final container = ProviderContainer(
      overrides: [
        sqlProviderProvider.overrideWithValue(sql),
        currencyRateFetcherProvider.overrideWithValue(fetcher),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final syncNotifier = container.read(currencyRateSyncProvider.notifier);
    final t0 = DateTime.utc(2026, 12, 15, 10, 0);

    // Initial sync fetches from network
    expect(await syncNotifier.syncIfNeeded(now: t0), isTrue);
    expect(fetcher.calls, [CurrencyRateSource.fawazAhmed]);
    expect(container.read(currencyRateSyncProvider).cachedCount, 10);

    // Within 24h -> served from cache, no network call
    final t12h = t0.add(const Duration(hours: 12));
    expect(await syncNotifier.syncIfNeeded(now: t12h), isFalse);
    expect(fetcher.calls, [CurrencyRateSource.fawazAhmed]);

    // After 24h -> fetches fresh rates
    eurRate = 0.85;
    final t25h = t0.add(const Duration(hours: 25));
    expect(await syncNotifier.syncIfNeeded(now: t25h), isTrue);
    expect(fetcher.calls, [
      CurrencyRateSource.fawazAhmed,
      CurrencyRateSource.fawazAhmed,
    ]);

    // Reloading SQLite restores cached API rates & metadata
    final persistedRates = await sql.userData.selectAllApiRates();
    final persistedMeta = await sql.userData.selectRateSyncMeta();
    expect(persistedRates['EUR'], 0.85);
    expect(persistedMeta.lastFetchedAt, t25h);
  });

  test(
    'falls back to secondary API and preserves cache if both fail',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('pecunia_sync_fb_');
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();

      var failAll = false;
      final fetcher = _FakeFetcher((source) async {
        if (failAll || source == CurrencyRateSource.fawazAhmed) {
          throw const CurrencyRateFetchException('Down');
        }
        return CurrencyRatesFetchResult(
          source: source,
          usdRates: _sampleRates(eur: 0.88),
          ratesDate: '2026-12-15',
        );
      });

      final container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          currencyRateFetcherProvider.overrideWithValue(fetcher),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final syncNotifier = container.read(currencyRateSyncProvider.notifier);
      expect(await syncNotifier.syncIfNeeded(force: true), isTrue);
      expect(fetcher.calls, [
        CurrencyRateSource.fawazAhmed,
        CurrencyRateSource.exchangeRateApi,
      ]);
      final stateAfterFallback = container.read(currencyRateSyncProvider);
      expect(stateAfterFallback.usedFallback, isTrue);
      expect(
        stateAfterFallback.meta.lastFetchedSource,
        CurrencyRateSource.exchangeRateApi,
      );

      // If both fail on a later forced refresh, existing cache stays intact
      failAll = true;
      expect(await syncNotifier.syncIfNeeded(force: true), isFalse);
      final stateAfterError = container.read(currencyRateSyncProvider);
      expect(stateAfterError.errorMessage, isNotNull);
      expect(stateAfterError.apiRates['EUR'], 0.88);
      expect((await sql.userData.selectAllApiRates())['EUR'], 0.88);
    },
  );

  test(
    'manual mode makes zero network calls and custom rates override API rates',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_sync_prio_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();

      final fetcher = _FakeFetcher(
        (source) async => CurrencyRatesFetchResult(
          source: source,
          usdRates: _sampleRates(eur: 0.80),
          ratesDate: '2026-12-15',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          currencyRateFetcherProvider.overrideWithValue(fetcher),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final syncNotifier = container.read(currencyRateSyncProvider.notifier);
      await syncNotifier.syncIfNeeded(force: true);

      final rateNotifier = container.read(
        currencyRateNotifierProvider.notifier,
      );
      // API rate: 1 USD = 0.80 EUR -> 1 EUR = 1.25 USD
      expect(rateNotifier.hasApiRate('EUR', 'USD'), isTrue);
      expect(rateNotifier.rateToBase('EUR', 'USD'), closeTo(1.25, 0.0001));

      // Custom rate overrides API rate
      await rateNotifier.setDirectRate('EUR', 'USD', 1.40);
      expect(rateNotifier.hasCustomRate('EUR', 'USD'), isTrue);
      expect(rateNotifier.hasApiRate('EUR', 'USD'), isFalse);
      expect(rateNotifier.rateToBase('EUR', 'USD'), 1.40);

      // Switching to manual makes no network calls
      fetcher.calls.clear();
      await syncNotifier.selectSource(CurrencyRateSource.manual);
      expect(await syncNotifier.syncIfNeeded(force: true), isFalse);
      expect(fetcher.calls, isEmpty);
    },
  );

  testWidgets(
    'CurrencyRatesScreen allows switching API source and refreshing',
    (tester) async {
      late Directory tempDir;
      late SQLProvider sql;
      late SharedPreferences prefs;

      await tester.runAsync(() async {
        tempDir = await Directory.systemTemp.createTemp('pecunia_rates_ui_');
        sql = SQLProvider(
          encrypt: false,
          databasePath: '${tempDir.path}/pecunia.db',
        );
        await sql.init();
        SharedPreferences.setMockInitialValues({'currency': 'USD'});
        prefs = await SharedPreferences.getInstance();
      });

      final fetcher = _FakeFetcher(
        (source) async => CurrencyRatesFetchResult(
          source: source,
          usdRates: _sampleRates(
            eur: source == CurrencyRateSource.exchangeRateApi ? 0.91 : 0.89,
          ),
          ratesDate: '2026-12-15',
        ),
      );

      addTearDown(() async {
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sqlProviderProvider.overrideWithValue(sql),
              sharedPreferencesProvider.overrideWithValue(prefs),
              currencyRateFetcherProvider.overrideWithValue(fetcher),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: CurrencyRatesScreen(),
            ),
          ),
        );
      });
      await _pumpUntilSynced(tester, find.text('Rates by Fawaz Ahmed API'));

      expect(find.text('Fawaz Ahmed API'), findsOneWidget);
      expect(find.text('ExchangeRate-API'), findsOneWidget);
      expect(find.text('Manual (offline)'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.tap(find.text('ExchangeRate-API'));
      });
      await _pumpUntilSynced(tester, find.text('Rates by ExchangeRate-API'));

      expect(fetcher.calls, [
        CurrencyRateSource.fawazAhmed,
        CurrencyRateSource.exchangeRateApi,
      ]);
      expect(find.text('Rates by ExchangeRate-API'), findsOneWidget);
      expect(find.textContaining('2026-12-15'), findsOneWidget);
    },
  );

  test(
    'inverse custom rates stay consistent when base currency changes',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_inv_rate_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();

      final fetcher = _FakeFetcher(
        (source) async => CurrencyRatesFetchResult(
          source: source,
          usdRates: _sampleRates(eur: 0.90),
          ratesDate: '2026-12-15',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          currencyRateFetcherProvider.overrideWithValue(fetcher),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      await container
          .read(currencyRateSyncProvider.notifier)
          .syncIfNeeded(force: true);
      final rateNotifier = container.read(
        currencyRateNotifierProvider.notifier,
      );

      await rateNotifier.setDirectRate('EUR', 'USD', 1.50);
      expect(rateNotifier.hasCustomRate('USD', 'EUR'), isTrue);
      expect(rateNotifier.hasApiRate('USD', 'EUR'), isFalse);
      expect(rateNotifier.rateToBase('USD', 'EUR'), closeTo(1 / 1.50, 0.0001));

      // Overwriting from the inverse side removes the old conflicting key
      await rateNotifier.setDirectRate('USD', 'EUR', 0.80);
      expect(
        (await sql.userData.selectAllCurrencyRates()).containsKey('EUR_USD'),
        isFalse,
      );
      expect(rateNotifier.rateToBase('USD', 'EUR'), 0.80);

      // Removing inverse rate also cleans up any remaining direct/inverse key
      await rateNotifier.removeDirectRate('EUR', 'USD');
      expect(rateNotifier.hasCustomRate('USD', 'EUR'), isFalse);
      expect(rateNotifier.hasApiRate('USD', 'EUR'), isTrue);
    },
  );

  test('hasKnownRate and hasMissingRates detect unknown currencies and empty codes', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'pecunia_known_rate_',
    );
    final sql = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sql.init();

    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sql)],
    );
    addTearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    await container
        .read(currencyRateSyncProvider.notifier)
        .selectSource(CurrencyRateSource.manual);
    final rateNotifier = container.read(currencyRateNotifierProvider.notifier);

    expect(rateNotifier.hasKnownRate('EUR', 'USD'), isTrue);
    expect(rateNotifier.hasKnownRate('KPW', 'USD'), isFalse);
    expect(
      rateNotifier.hasMissingRates({'USD': 100, 'KPW': 5000}, 'USD'),
      isTrue,
    );
    expect(rateNotifier.hasMissingRates({'': 100, 'USD': 50}, 'USD'), isTrue);
    expect(
      rateNotifier.hasMissingRates({'USD': 100, 'EUR': 50}, 'USD'),
      isFalse,
    );

    await rateNotifier.setDirectRate('KPW', 'USD', 0.0011);
    expect(rateNotifier.hasKnownRate('KPW', 'USD'), isTrue);
    expect(
      rateNotifier.hasMissingRates({'USD': 100, 'KPW': 5000}, 'USD'),
      isFalse,
    );
  });

  testWidgets(
    'CurrencyRatesScreen shows no-cache error and No rate badge for unknown currency',
    (tester) async {
      late Directory tempDir;
      late SQLProvider sql;
      late SharedPreferences prefs;

      await tester.runAsync(() async {
        tempDir = await Directory.systemTemp.createTemp('pecunia_rates_err_');
        sql = SQLProvider(
          encrypt: false,
          databasePath: '${tempDir.path}/pecunia.db',
        );
        await sql.init();
        SharedPreferences.setMockInitialValues({'currency': 'USD'});
        prefs = await SharedPreferences.getInstance();
        await sql.wallets.add(
          value: Wallet(
            name: 'KPW Wallet',
            currency: const Currency(
              code: 'KPW',
              name: 'North Korean Won',
              symbol: '₩',
              flag: '🇰🇵',
            ),
            description: '',
            showBalance: true,
            isRoundUp: false,
          ),
        );
      });

      final failingFetcher = _FakeFetcher(
        (_) async => throw const CurrencyRateFetchException('Offline'),
      );

      addTearDown(() async {
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sqlProviderProvider.overrideWithValue(sql),
              sharedPreferencesProvider.overrideWithValue(prefs),
              currencyRateFetcherProvider.overrideWithValue(failingFetcher),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: CurrencyRatesScreen(),
            ),
          ),
        );
      });
      await _pumpUntilSynced(tester, find.text('No rate'));

      expect(
        find.text('Could not update rates. Using built-in rates.'),
        findsOneWidget,
      );
      expect(find.text('No rate'), findsOneWidget);
    },
  );
}

Future<void> _pumpUntilSynced(
  WidgetTester tester,
  Finder untilFound, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  await tester.runAsync(() async {
    while (DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 20));
      if (untilFound.evaluate().isNotEmpty &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  });
  await tester.pumpAndSettle();
}
