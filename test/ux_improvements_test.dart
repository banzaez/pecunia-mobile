import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('RecurringRule advances weekly and monthly dates handling month-end', () {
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
  });

  test('CurrencyRateNotifier converts multi-currency totals to base currency', () async {
    final tempDir = await Directory.systemTemp.createTemp('pecunia_rates_test_');
    final sql = SQLProvider(encrypt: false, databasePath: '${tempDir.path}/pecunia.db');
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
  });

  test('SQLTableTransactions.searchByWalletId finds matching description and category', () async {
    final tempDir = await Directory.systemTemp.createTemp('pecunia_search_test_');
    final sql = SQLProvider(encrypt: false, databasePath: '${tempDir.path}/pecunia.db');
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

    final byDesc = await sql.transactions.searchByWalletId(walletId, 'espresso');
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
}
