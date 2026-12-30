import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/startup/startup_error_screen.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/balance_sparkline.dart';
import 'package:pecunia/util/csv_import_parser.dart';
import 'package:pecunia/util/sqlite_file.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

class _FakeFetcher implements CurrencyRateFetcher {
  _FakeFetcher(this.usdRates);
  final Map<String, double> usdRates;

  @override
  Future<CurrencyRatesFetchResult> fetch(CurrencyRateSource source) async {
    return CurrencyRatesFetchResult(
      source: source,
      usdRates: usdRates,
      ratesDate: '2026-12-15',
    );
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('StartupErrorScreen renders without an ancestor MaterialApp', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      StartupErrorScreen(
        message: 'DB open failed',
        onRetry: () => retried = true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DB open failed'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(retried, isTrue);
    expect(tester.takeException(), isNull);
  });

  group('CsvImportParser regressions', () {
    test('parses thousands separators, rejects NaN/Infinity, and handles mid-field quotes', () {
      const csv =
          'Date,Type,Amount,Description\n'
          '2026-03-01,expense,"1,000",Thousands int\n'
          '2026-03-02,expense,"1,234.56",US decimal\n'
          '2026-03-03,income,"1.234,56",EU decimal\n'
          '2026-03-04,expense,Infinity,Bad infinity\n'
          '2026-03-05,expense,NaN,Bad nan\n'
          '2026-03-06,expense,15.00,12" pizza\n'
          '2026-03-07,income,20.00,Normal row\n';

      final preview = CsvImportParser.parse(csv, existingWalletNames: const {});

      expect(preview.skippedCount, 2);
      expect(preview.rows, hasLength(5));
      expect(preview.rows[0].amount, -1000.0);
      expect(preview.rows[1].amount, -1234.56);
      expect(preview.rows[2].amount, 1234.56);
      expect(preview.rows[3].description, '12" pizza');
      expect(preview.rows[4].amount, 20.0);
    });
  });

  group('AmountExpressionParser regressions', () {
    test('handles overflow to Infinity and large integers safely', () {
      expect(AmountExpressionParser.evaluate('1e307*10'), isNull);
      expect(AmountExpressionParser.formatResult(double.infinity), '');
      expect(AmountExpressionParser.formatResult(double.nan), '');
      expect(
        AmountExpressionParser.formatResult(1e20),
        isNot('9223372036854775807'),
      );
    });
  });

  group('CurrencyRateNotifier & Analytics regressions', () {
    test('converts ISO-keyed multi-currency net worth, supports inverse custom rates, and ignores API cache in manual mode', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_curr_reg_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();

      final container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          currencyRateFetcherProvider.overrideWithValue(
            _FakeFetcher({'USD': 1.0, 'EUR': 0.80, 'KZT': 500.0, 'CNY': 7.25}),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final sync = container.read(currencyRateSyncProvider.notifier);
      await sync.syncIfNeeded(force: true);

      final rates = container.read(currencyRateNotifierProvider.notifier);
      // 100 USD + 50000 KZT (100 USD) + 7.25 CNY (1 USD) = 201 USD
      final netWorth = rates.convertTotal({
        'USD': 100.0,
        'KZT': 50000.0,
        'CNY': 7.25,
      }, 'USD');
      expect(netWorth, closeTo(201.0, 0.01));

      // Inverse custom rate lookup
      await rates.setDirectRate('EUR', 'USD', 1.25);
      expect(rates.rateToBase('USD', 'EUR'), closeTo(0.80, 0.0001));

      // Switching to manual clears cached API rates
      await sync.selectSource(CurrencyRateSource.manual);
      expect(container.read(currencyRateSyncProvider).hasCachedRates, isFalse);
      expect(container.read(currencyRateSyncProvider).apiRates, isEmpty);
      expect(await sql.userData.selectAllApiRates(), isEmpty);
    });

    test(
      'AnalyticsState.deltaPercent preserves sign for AnalyticsFilter.total',
      () {
        final state = AnalyticsState(
          filter: AnalyticsFilter.total,
          previousTotal: 100.0,
          category: [
            Analytics(
              FinanceCategories.foodAndDrinks,
              -300.0,
              DateTime(2026, 3, 1),
              1,
            ),
          ],
        );
        expect(state.deltaPercent, closeTo(-400.0, 0.001));
      },
    );

    test('buildBalanceSparklinePoints and AnalyticsNotifier.shiftPeriod use calendar days safely', () async {
      final points = buildBalanceSparklinePoints(
        startBalance: 100,
        periodTransactions: [
          Transaction(
            id: 1,
            walletId: 1,
            amount: -20,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2026, 3, 29, 12),
            description: 'Day 1',
          ),
          Transaction(
            id: 2,
            walletId: 1,
            amount: -30,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2026, 3, 30, 12),
            description: 'Day 2',
          ),
        ],
        startDate: DateTime(2026, 3, 29),
        endDate: DateTime(2026, 3, 31),
        now: DateTime(2026, 3, 31),
      );
      expect(points, [100.0, 80.0, 50.0, 50.0]);

      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_shift_day_',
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

      final analytics = container.read(analyticsNotifierProvider.notifier);
      analytics.setDate(DateTime(2026, 10, 25), DateType.day);
      analytics.shiftPeriod(1);
      expect(
        container.read(analyticsNotifierProvider).date,
        DateTime(2026, 10, 26),
      );
    });
  });

  group(
    'Recurring, Wallet deletion, TransactionNotifier, and Undo regressions',
    () {
      test('HomeNotifier executes due recurring rules after async wallet load and skips deleted wallets', () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final tempDir = await Directory.systemTemp.createTemp(
          'pecunia_rec_home_',
        );
        final sql = SQLProvider(
          encrypt: false,
          databasePath: '${tempDir.path}/pecunia.db',
        );
        await sql.init();

        final walletId = (await sql.wallets.selectAll()).first.id;
        await sql.userData.upsertRecurringRule(
          RecurringRule(
            id: 'due-rule',
            walletId: walletId,
            amount: -45.0,
            categoryId: FinanceCategories.foodAndDrinks.id,
            description: 'Coffee sub',
            frequency: RecurringFrequency.monthly,
            nextRunDate: DateTime(2020, 1, 1),
          ),
        );

        final container = ProviderContainer(
          overrides: [
            sqlProviderProvider.overrideWithValue(sql),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await sql.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        // Reading homeNotifierProvider triggers WalletNotifier async load -> _onWalletsChanged -> _processRecurringOnce
        container.read(homeNotifierProvider);
        await Future<void>.delayed(const Duration(milliseconds: 100));

        final txs = await sql.transactions.selectByWalletId(walletId);
        expect(txs, isNotEmpty);
        expect(txs.first.description, 'Coffee sub');
      });

      test(
        'deleting a wallet cleans up recurringNotifierProvider state',
        () async {
          final tempDir = await Directory.systemTemp.createTemp(
            'pecunia_del_wallet_',
          );
          final sql = SQLProvider(
            encrypt: false,
            databasePath: '${tempDir.path}/pecunia.db',
          );
          await sql.init();
          final w2Id = await sql.wallets.add(
            value: Wallet(
              name: 'Second',
              currency: const CurrencyService().findByCode('USD'),
              description: '',
              showBalance: true,
              isRoundUp: false,
            ),
          );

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
              .read(walletNotifierProvider.notifier)
              .refreshWallets();
          await container
              .read(recurringNotifierProvider.notifier)
              .addRule(
                RecurringRule(
                  id: 'r-w2',
                  walletId: w2Id,
                  amount: -10,
                  categoryId: FinanceCategories.foodAndDrinks.id,
                  frequency: RecurringFrequency.weekly,
                  nextRunDate: DateTime(2026, 1, 1),
                ),
              );
          expect(container.read(recurringNotifierProvider), hasLength(1));

          await container.read(walletNotifierProvider.notifier).deleteSQL(w2Id);
          expect(container.read(recurringNotifierProvider), isEmpty);
        },
      );

      test('TransactionNotifier loadMore does not deadlock on changeWallet and Unicode search works', () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'pecunia_tx_reg_',
        );
        final sql = SQLProvider(
          encrypt: false,
          databasePath: '${tempDir.path}/pecunia.db',
        );
        await sql.init();

        final w1Id = (await sql.wallets.selectAll()).first.id;
        final w2Id = await sql.wallets.add(
          value: Wallet(
            name: 'W2',
            currency: const CurrencyService().findByCode('USD'),
            description: '',
            showBalance: true,
            isRoundUp: false,
          ),
        );

        // Add 55 transactions to w1 so hasMore is true
        for (var i = 0; i < 55; i++) {
          await sql.transactions.add(
            value: Transaction(
              walletId: w1Id,
              amount: -10,
              category: FinanceCategories.foodAndDrinks,
              description: i == 0 ? 'Продукты у дома' : 'Item $i',
              createdAt: DateTime(2026, 1, 1).add(Duration(minutes: i)),
            ),
          );
        }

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

        final notifier = container.read(transactionNotifierProvider.notifier);
        await notifier.changeWallet(w1Id);
        expect(container.read(transactionNotifierProvider).hasMore, isTrue);

        // Start loadMore and immediately switch wallet
        final loadFuture = notifier.loadMore();
        await notifier.changeWallet(w2Id);
        await loadFuture;
        expect(
          container.read(transactionNotifierProvider).isLoadingMore,
          isFalse,
        );

        // Switch back to w1 and confirm loadMore still works
        await notifier.changeWallet(w1Id);
        await notifier.loadMore();
        expect(
          container.read(transactionNotifierProvider).transactions,
          hasLength(55),
        );

        // Non-active wallet mutation increments revision
        final revBefore = container.read(transactionNotifierProvider).revision;
        await notifier.addSQL(
          Transaction(
            walletId: w2Id,
            amount: -25,
            category: FinanceCategories.transport,
            description: 'Other wallet',
            createdAt: DateTime(2026, 2, 1),
          ),
        );
        expect(
          container.read(transactionNotifierProvider).revision,
          revBefore + 1,
        );

        // Unicode case-insensitive search
        final ruResults = await sql.transactions.searchByWalletId(
          w1Id,
          'продукты',
        );
        expect(ruResults, hasLength(1));
        expect(ruResults.first.description, 'Продукты у дома');
      });

      testWidgets(
        'showTransactionUndoSnackBar restores transaction after source widget is disposed',
        (tester) async {
          late Directory tempDir;
          late SQLProvider sql;
          late int walletId;

          await tester.runAsync(() async {
            tempDir = await Directory.systemTemp.createTemp(
              'pecunia_undo_reg_',
            );
            sql = SQLProvider(
              encrypt: false,
              databasePath: '${tempDir.path}/pecunia.db',
            );
            await sql.init();
            walletId = (await sql.wallets.selectAll()).first.id;
          });

          final tx = Transaction(
            id: 1,
            walletId: walletId,
            amount: -50,
            category: FinanceCategories.foodAndDrinks,
            description: 'Restore me',
            createdAt: DateTime(2026, 3, 1),
          );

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

          await tester.runAsync(() async {
            await container
                .read(transactionNotifierProvider.notifier)
                .changeWallet(walletId);
          });

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                locale: const Locale('en'),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: Scaffold(
                  body: Consumer(
                    builder: (context, ref, _) => ElevatedButton(
                      onPressed: () {
                        showTransactionUndoSnackBar(context, ref, [tx]);
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const Scaffold(body: Text('Next')),
                          ),
                        );
                      },
                      child: const Text('Delete'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();

          // Tap Undo after the originating Consumer has been disposed
          await tester.tap(find.text('Undo'));
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );

          final restored = await tester.runAsync(
            () => sql.transactions.selectByWalletId(walletId),
          );
          expect(restored, hasLength(1));
          expect(restored!.first.description, 'Restore me');
          expect(tester.takeException(), isNull);
        },
      );
    },
  );

  group('SQLite validation & file header regressions', () {
    test(
      'isSqliteFile requires exact 16-byte SQLite header with NUL terminator',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'pecunia_hdr_reg_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final badFile = File('${tempDir.path}/bad.db');
        await badFile.writeAsString('SQLite format 3X');
        expect(await isSqliteFile(badFile), isFalse);

        final goodFile = File('${tempDir.path}/good.db');
        await goodFile.writeAsBytes([...'SQLite format 3'.codeUnits, 0x00]);
        expect(await isSqliteFile(goodFile), isTrue);
      },
    );

    test('validateBackupDatabase rejects foreign key violations', () async {
      final tempDir = await Directory.systemTemp.createTemp('pecunia_fk_reg_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbPath = '${tempDir.path}/fk_bad.db';
      final sql = SQLProvider(encrypt: false, databasePath: dbPath);
      await sql.init();
      await sql.database.execute('PRAGMA foreign_keys = OFF');
      await sql.database.execute(
        "INSERT INTO transactions (wallet_id, amount, category_id, created_at, description) "
        "VALUES (9999, -10.0, 12, '2026-01-01T00:00:00', 'orphan')",
      );
      await sql.close();

      expect(await SQLProvider.validateBackupDatabase(dbPath), isFalse);
    });
  });
}
