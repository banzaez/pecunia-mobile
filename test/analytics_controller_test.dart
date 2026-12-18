import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_analytics_ctrl_');
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sqlProvider.init();
    container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
  });

  tearDown(() async {
    container.dispose();
    await sqlProvider.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'subcategory shares retain uncategorized amounts and separate signs',
    () {
      final date = DateTime(2025, 2);
      const housing = FinanceCategories.housing;
      final parent = Analytics(housing, -100, date, 3);
      final state = AnalyticsState(
        category: [parent],
        subcategory: [
          Analytics(housing.subcategories.first, -65, date, 1),
          Analytics(housing.subcategories.first, 20, date, 1),
          Analytics(housing.subcategories.last, -25, date, 1),
        ],
      );
      final rows = state.childrenOf(parent);
      expect(rows.map((e) => e.total), [-65, -25, -10]);
      expect(rows.last.category, isNull);
      expect(rows.last.count, 1);
    },
  );

  test('turnover shares use gross amounts even with a negative net result', () {
    const totals = AnalyticsTotal(-3030, 2000, -5030);
    expect(totals.turnover, 7030);
    expect(totals.incomeShare, closeTo(0.2845, 0.0001));
    expect(const AnalyticsTotal(0, 0, 0).incomeShare, 0);
    expect(const AnalyticsTotal(0, 100, -100).incomeShare, 0.5);
    expect(const AnalyticsTotal(100, 100, 0).incomeShare, 1);
    expect(const AnalyticsTotal(-100, 0, -100).incomeShare, 0);
  });

  test(
    'summary keeps both signs in one category and excludes prior months',
    () async {
      final wallet = (await sqlProvider.wallets.selectAll()).first;
      for (final (month, amount) in [(1, 900.0), (2, 200.0), (2, -70.0)]) {
        await sqlProvider.transactions.add(
          value: Transaction(
            walletId: wallet.id,
            amount: amount,
            category: FinanceCategories.transfer,
            createdAt: DateTime(2025, month, 5),
            description: 'Transfer',
          ),
        );
      }
      await container
          .read(transactionNotifierProvider.notifier)
          .changeWallet(wallet.id);
      final ready = Completer<AnalyticsState>();
      container.listen(analyticsNotifierProvider, (_, next) {
        if (!next.isLoading &&
            next.period == DateType.month &&
            !ready.isCompleted) {
          ready.complete(next);
        }
      });
      container
          .read(analyticsNotifierProvider.notifier)
          .setDate(DateTime(2025, 2), DateType.month);
      final result = await ready.future.timeout(const Duration(seconds: 5));
      expect(result.error, isNull);
      expect(result.total, 130);
      expect(result.periodTotals.income, 200);
      expect(result.periodTotals.expense, -70);
      expect(result.category.map((e) => e.total), [200, -70]);
      final notifier = container.read(analyticsNotifierProvider.notifier);
      for (final section in [
        AnalyticsFilter.income,
        AnalyticsFilter.expenses,
      ]) {
        final args = notifier.buildDetailsArgs(
          FinanceCategories.transfer.id,
          section: section,
        )!;
        expect(args.filter, section);
        expect(args.startDate.month, 2);
      }
    },
  );

  test('shiftPeriod clamps month-end dates without overflowing', () {
    final notifier = container.read(analyticsNotifierProvider.notifier);

    // Jan 31 + 1 month -> Feb 28 (2025 is non-leap)
    notifier.setDate(DateTime(2025, 1, 31), DateType.month);
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2025, 2, 28),
    );

    // Mar 31 - 1 month -> Feb 29 (2024 is leap)
    notifier.setDate(DateTime(2024, 3, 31), DateType.month);
    notifier.shiftPeriod(-1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2024, 2, 29),
    );

    // Feb 29 2024 + 1 year -> Feb 28 2025
    notifier.setDate(DateTime(2024, 2, 29), DateType.year);
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2025, 2, 28),
    );
  });

  test('shiftPeriod shifts customRange by its duration', () {
    final notifier = container.read(analyticsNotifierProvider.notifier);

    notifier.setCustomRange(
      DateTimeRange(start: DateTime(2025, 3, 10), end: DateTime(2025, 3, 14)),
    );
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).customRange,
      DateTimeRange(start: DateTime(2025, 3, 15), end: DateTime(2025, 3, 19)),
    );

    notifier.shiftPeriod(-1);
    expect(
      container.read(analyticsNotifierProvider).customRange,
      DateTimeRange(start: DateTime(2025, 3, 10), end: DateTime(2025, 3, 14)),
    );
  });
}
