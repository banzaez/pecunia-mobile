import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/data/sql/sql_undo.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/screen/transaction_form/pinned_presets.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  final today = DateTime(2026, 12, 21);
  const account = (id: 1, currency: 'USD');
  final rule = RecurringRule(
    id: 'weekly',
    walletId: 1,
    amount: -10,
    categoryId: 12,
    description: 'Bus',
    frequency: RecurringFrequency.weekly,
    nextRunDate: today,
  );
  test('available excludes other accounts, paused rules and future income', () {
    final payments = upcoming(
      account,
      today,
      [
        rule,
        rule.copyWith(walletId: 2),
        rule.copyWith(amount: 40),
        rule.copyWith(isPaused: true),
      ],
      [],
      {},
    );
    expect(payments.map((p) => p.date.day), [21, 28]);
    final goal = Goal(1, 'Trip', 10000, DateTime(2027, 1), [
      (date: today, cents: 3000),
    ]);
    expect(goal.installment(today), 3500);
    final plan = MonthPlan(15001, [goal], payments, today);
    expect(plan.available, 10001);
    expect(plan.daily, 909);
    expect(MonthPlan(1, [goal], [], today).daily, 0);
  });
  test('paid loans excluded and each recurring rule matches only one loan', () {
    final loan = Loan(
      id: 1,
      name: 'Rent',
      type: LoanType.annuity,
      currency: Loan.defaultCurrency,
      principalAmount: 100,
      remainingPrincipal: 100,
      termMonths: 1,
      startDate: DateTime(2026, 12),
      paymentDay: 25,
      walletId: 1,
      createdAt: today,
      updatedAt: today,
    );
    final loans = [
      loan,
      loan.copyWith(id: 2),
      loan.copyWith(id: 3, isOwedToMe: true),
    ];
    final rent = rule.copyWith(
      description: 'Rent',
      amount: -100,
      nextRunDate: DateTime(2026, 12, 25),
    );
    expect(upcoming(account, today, [rent], loans, {}), hasLength(2));
    expect(
      upcoming(account, today, [], loans, {
        for (final id in [1, 2]) id: (principal: 0, total: 100),
      }),
      isEmpty,
    );
    expect(
      upcoming(
        account,
        today,
        [],
        [loan.copyWith(remainingPrincipal: 90)],
        {1: (principal: 10, total: 10)},
      ).single.cents,
      9000,
    );
    expect(upcoming((id: 1, currency: 'EUR'), today, [], loans, {}), isEmpty);
  });
  test(
    'changes distinguish refunds and categories missing from one period',
    () {
      Analytics row(double amount) =>
          Analytics(FinanceCategories.transport, amount, today, 1);
      final changes = CategoryChange.compare([row(30), row(-20)], [row(-70)]);
      expect(changes.map((c) => c.diff), [-50, 30]);
      expect(CategoryChange.compare([], [row(-10)]).single.diff, -10);
    },
  );
  test('incomplete March uses matching days of February', () {
    final date = DateTime(2025, 3, 30);
    final state = AnalyticsState(date: date, period: DateType.month);
    final ends = state.comparisonEnds(date);
    expect(ends.current.day, 28);
    expect(ends.previous.day, 28);
    expect(ends.previous.month, 2);
    expect(state.comparisonEnds(DateTime(2025, 4)).current.day, 31);
  });
  group('planning storage', () {
    late SQLProvider sql;
    late Directory dir;
    late ProviderContainer container;
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('plan_');
      sql = SQLProvider(encrypt: false, databasePath: '${dir.path}/test.db');
      await sql.init();
      container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );
    });
    tearDown(() async {
      container.dispose();
      await sql.close();
      await dir.delete(recursive: true);
    });
    test(
      'wallet undo retains opening balance, edited goal, ledger and templates',
      () async {
        await sql.database.insert('opening_balances', {
          'wallet_id': 1,
          'amount': 480.25,
          'created_at': '2026-12-01T12:00:00',
        });
        final totals = await sql.transactions.selectTotalByWallet(1);
        expect(totals.total, 480.25);
        expect(totals.income, 0);
        expect((await sql.transactions.selectTotalsAllWallets())[1], 480.25);
        expect(
          (await sql.transactions.selectAllBalancesBefore(today))[1],
          480.25,
        );
        expect(
          await sql.transactions.selectBalanceBefore(1, DateTime(2026, 11)),
          0,
        );
        final store = GoalStore(sql.database);
        final id = await store.create(1, 'Trip', 10000, today);
        await store.contribute(id, 2500);
        await expectLater(
          store.edit(id, 'Bad', 2000, null, 1),
          throwsStateError,
        );
        await store.edit(id, 'New', 2500, null, 33);
        await sql.database.insert('pinned_presets', {
          'wallet_id': 1,
          'payload': presetPayload(rule.toTransaction(today)),
        });
        await sql.database.execute('INSERT INTO wallets DEFAULT VALUES');
        final deleted = DeletedRows(sql.database);
        await deleted.deleteWallet(1);
        expect(await store.list(1), isEmpty);
        await deleted.restore();
        final goal = (await store.list(1)).single;
        expect(goal.style, 33);
        expect(goal.name, 'New');
        expect(goal.saved, 2500);
        expect(goal.due, isNull);
        expect(
          (await container.read(pinnedProvider(1).future)).single.amount,
          -10,
        );
        expect((await loadPlan(sql, account, [], today)).available, 45525);
      },
    );
    test('future expense counted once, future income excluded', () async {
      await sql.transactions.add(
        value: rule.copyWith(amount: 100).toTransaction(today),
      );
      final next = DateTime(2026, 12, 28);
      await sql.transactions.add(value: rule.toTransaction(next));
      await sql.transactions.add(
        value: rule.copyWith(amount: 200).toTransaction(next),
      );
      await sql.transactions.add(
        value: rule.copyWith(amount: -5).toTransaction(next),
      );
      final plan = await loadPlan(sql, account, [
        rule.copyWith(nextRunDate: next),
      ], today);
      expect(plan.payments, hasLength(2));
      expect(plan.available, 8500);
    });
    test(
      'goal ledger enforces bounds and does not create transactions',
      () async {
        final store = GoalStore(sql.database);
        final id = await store.create(1, 'Trip', 1000, null);
        await store.contribute(id, 850);
        await store.contribute(id, -100);
        await expectLater(store.contribute(id, 251), throwsRangeError);
        await expectLater(store.contribute(id, -751), throwsRangeError);
        final goal = (await store.list(1)).single;
        expect(goal.saved, 750);
        expect(goal.entries, hasLength(2));
        expect(await store.list(2), isEmpty);
        expect(await sql.transactions.selectByWalletId(1), isEmpty);
        final plan = await container.read(planProvider(account).future);
        expect(plan.available, -750);
        await store.delete(id);
        expect(await sql.database.query('goal_entries'), isEmpty);
      },
    );
    test(
      'pinned preset survives removal of original and excludes its id',
      () async {
        final tx = rule.toTransaction(today).copyWith(id: 99);
        await sql.database.insert('pinned_presets', {
          'wallet_id': 1,
          'payload': presetPayload(tx),
        });
        final saved = (await container.read(pinnedProvider(1).future)).single;
        expect(saved.id, 0);
        expect(saved.description, 'Bus');
        expect(saved.category?.id, 12);
        expect(saved.amount, -10);
        expect(await container.read(pinnedProvider(2).future), isEmpty);
      },
    );
  });
}
