import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'RecurringRule advances weekly and monthly dates handling month-end',
    () {
      final weekly = RecurringRule(
        id: '1',
        walletId: 1,
        amount: -50,
        categoryId: FinanceCategories.foodAndDrinks.id,
        frequency: RecurringFrequency.weekly,
        nextRunDate: DateTime(2026, 1, 28),
      );
      expect(weekly.advanceDate(weekly.nextRunDate), DateTime(2026, 2, 4));

      final monthly = RecurringRule(
        id: '2',
        walletId: 1,
        amount: -100,
        categoryId: FinanceCategories.housing.id,
        frequency: RecurringFrequency.monthly,
        nextRunDate: DateTime(2026, 1, 31),
      );
      expect(monthly.advanceDate(monthly.nextRunDate), DateTime(2026, 2, 28));
    },
  );

  test(
    'CurrencyRateNotifier converts multi-currency totals to base currency',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_rates_test_',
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

      final notifier = container.read(currencyRateNotifierProvider.notifier);
      await notifier.setDirectRate('USD', 'EUR', 0.9);
      final total = notifier.convertTotal({r'$': 100.0, '€': 50.0}, 'EUR');
      expect(total, closeTo(140.0, 0.001));
    },
  );

  test('SQLTableTransactions.searchByWalletId finds matching description and category', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'pecunia_search_test_',
    );
    final sql = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sql.init();
    addTearDown(() async {
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final walletId = (await sql.wallets.selectAll()).first.id;
    await sql.transactions.add(
      value: Transaction(
        id: 0,
        walletId: walletId,
        amount: -25.5,
        category: FinanceCategories.foodAndDrinks,
        description: 'Morning espresso',
        createdAt: DateTime(2025, 3, 10),
      ),
    );
    await sql.transactions.add(
      value: Transaction(
        id: 0,
        walletId: walletId,
        amount: -80.0,
        category: FinanceCategories.transport,
        description: 'Metro pass',
        createdAt: DateTime(2025, 3, 11),
      ),
    );

    final byDesc = await sql.transactions.searchByWalletId(
      walletId,
      'espresso',
    );
    expect(byDesc.length, 1);
    expect(byDesc.first.description, 'Morning espresso');

    final byCat = await sql.transactions.searchByWalletId(
      walletId,
      'transport',
      matchingCategoryIds: [FinanceCategories.transport.id],
    );
    expect(byCat.length, 1);
    expect(byCat.first.description, 'Metro pass');
  });

  test(
    'searchByWalletId scans beyond the first chunk and keeps Unicode semantics',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_search_chunks_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      addTearDown(() async {
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final walletId = (await sql.wallets.selectAll()).first.id;
      final base = DateTime(2026, 1, 1);
      // 1200 filler rows; the only match is the oldest row (last chunk).
      final batch = List.generate(
        1200,
        (i) => Transaction(
          walletId: walletId,
          amount: -1,
          category: FinanceCategories.foodAndDrinks,
          createdAt: base.add(Duration(minutes: i + 1)),
          description: 'filler $i',
        ),
      );
      batch.add(
        Transaction(
          walletId: walletId,
          amount: -2,
          category: FinanceCategories.foodAndDrinks,
          createdAt: base,
          description: 'Продукты у дома',
        ),
      );
      await sql.transactions.addBatch(values: batch);

      final results = await sql.transactions.searchByWalletId(
        walletId,
        'продукты',
      );
      expect(results, hasLength(1));
      expect(results.first.description, 'Продукты у дома');
    },
  );

  test('hasCustomRate treats a custom USD anchor of the base currency as custom', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'pecunia_rate_anchor_',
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

    final notifier = container.read(currencyRateNotifierProvider.notifier);
    expect(notifier.hasCustomRate('USD', 'EUR'), isFalse);
    // Custom USD anchor for the BASE currency affects the USD->EUR conversion.
    await sql.userData.upsertCurrencyRate('EUR', 0.8);
    await sql.reloadUserData();
    container.invalidate(currencyRateNotifierProvider);
    final refreshed = container.read(currencyRateNotifierProvider.notifier);
    expect(refreshed.hasCustomRate('USD', 'EUR'), isTrue);
    expect(refreshed.rateToBase('USD', 'EUR'), closeTo(0.8, 0.0001));
  });

  testWidgets('HomeNotifier debounces search queries', (tester) async {
    late Directory tempDir;
    late SQLProvider sql;
    late ProviderContainer container;

    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_debounce_');
      sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      final walletId = (await sql.wallets.selectAll()).first.id;
      await sql.transactions.add(
        value: Transaction(
          walletId: walletId,
          amount: -3,
          category: FinanceCategories.foodAndDrinks,
          createdAt: DateTime(2026, 3, 1),
          description: 'Espresso bar',
        ),
      );
      await container.read(walletNotifierProvider.notifier).refreshWallets();
      await container
          .read(transactionNotifierProvider.notifier)
          .changeWallet(walletId);
    });
    addTearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });
    await tester.pump();

    final home = container.read(homeNotifierProvider.notifier);
    home.toggleSearch();
    await home.setSearchQuery('espresso');

    // Before the debounce window elapses no search has run yet.
    expect(container.read(homeNotifierProvider).isSearchLoading, isTrue);
    expect(container.read(homeNotifierProvider).searchResults, isNull);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    final results = container.read(homeNotifierProvider).searchResults;
    expect(results, isNotNull);
    expect(results!.single.description, 'Espresso bar');
  });
}
