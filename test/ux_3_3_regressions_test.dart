import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/analytics/analytics_state.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  final today = DateTime(2027, 1, 16);
  const currencies = CurrencyService();
  final rule = RecurringRule(
    id: 'r',
    walletId: 1,
    amount: -100,
    categoryId: FinanceCategories.housing.id,
    frequency: RecurringFrequency.weekly,
    nextRunDate: DateTime(2027),
  );
  final loan = Loan(
    name: 'Rent',
    type: LoanType.annuity,
    currency: Loan.defaultCurrency,
    principalAmount: 10000,
    remainingPrincipal: 10000,
    termMonths: 1,
    startDate: DateTime(2027),
    paymentDay: 25,
    walletId: 1,
    createdAt: today,
    updatedAt: today,
  );

  test('year to date uses equal calendar day counts across leap years', () {
    final now = DateTime(2024, 2, 29);
    final ends = AnalyticsState(
      date: now,
      period: DateType.year,
    ).comparisonEnds(now);
    expect(ends.previous.month, 3);
    expect(ends.previous.day, 1);
    expect(ends.current.day, 29);
  });
  test('short months do not reset the preferred billing day', () {
    for (final year in [2024, 2025]) {
      for (final day in [29, 30, 31]) {
        final jan = DateTime(year, 1, day);
        final feb = RecurringRule.nextDate(
          RecurringFrequency.monthly,
          jan,
          day,
        );
        expect(feb.day, year == 2024 ? 29 : 28);
        expect(
          RecurringRule.nextDate(RecurringFrequency.monthly, feb, day),
          DateTime(year, 3, day),
        );
      }
    }
  });

  group('SQLite', () {
    late SQLProvider sql;
    late Directory dir;
    late ProviderContainer container;
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('pecunia_ux_');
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
    test('currency can change only while wallet is empty', () async {
      final w = (await sql.wallets.selectAll()).first;
      final eur = w.copyWith(currency: currencies.findByCode('EUR'));
      await sql.wallets.update(value: eur);
      await sql.database.insert('opening_balances', {
        'wallet_id': w.id,
        'amount': 100,
        'created_at': today.toIso8601String(),
      });
      expect(await sql.wallets.hasData(w.id), isTrue);
      await expectLater(
        sql.wallets.update(
          value: eur.copyWith(currency: currencies.findByCode('USD')),
        ),
        throwsStateError,
      );
      await sql.wallets.update(value: eur.copyWith(name: 'Renamed'));
      expect((await sql.wallets.selectAll()).first.currency?.code, 'EUR');
    });
    test('checkout rolls back on missing or previously linked list', () async {
      final tx = Transaction(
        walletId: 1,
        amount: -17,
        description: 'Food',
        category: FinanceCategories.foodAndDrinks,
        createdAt: today,
      );
      await expectLater(
        sql.transactions.addForShoppingList(tx, 42),
        throwsStateError,
      );
      expect(await sql.transactions.selectByWalletId(1), isEmpty);
      final id = await sql.shoppingLists.insertList(
        ShoppingList(
          title: 'Food',
          walletId: 1,
          createdAt: today,
          updatedAt: today,
        ),
      );
      final saved = await sql.transactions.addForShoppingList(tx, id);
      await expectLater(
        sql.transactions.addForShoppingList(tx, id),
        throwsStateError,
      );
      expect(
        (await sql.shoppingLists.selectById(id))?.linkedTransactionId,
        saved,
      );
      expect(await sql.transactions.selectByWalletId(1), hasLength(1));
    });
    test(
      'resume skips past runs, simultaneous resumes post today once',
      () async {
        final n = container.read(recurringNotifierProvider.notifier);
        await n.addRule(rule.copyWith(isPaused: true));
        expect(rule.missedBefore(today).count, 3);
        await n.togglePause('r', now: today);
        expect(await n.processDueRules(today), 0);
        final due = DateTime(2027, 1, 22);
        expect(
          await Future.wait([n.processDueRules(due), n.processDueRules(due)]),
          [1, 0],
        );
        expect(await sql.transactions.selectByWalletId(1), hasLength(1));
      },
    );
    test('a stale posting cannot resurrect a deleted rule', () async {
      await sql.userData.upsertRecurringRule(rule);
      await sql.userData.deleteRecurringRule(rule.id);
      await expectLater(
        sql.userData.commitRecurringRun(
          [rule.toTransaction(today)],
          {rule: DateTime(2027, 1, 22)},
        ),
        throwsStateError,
      );
      expect(await sql.userData.selectAllRecurringRules(), isEmpty);
      expect(await sql.transactions.selectByWalletId(1), isEmpty);
    });

    test('explicit catch-up includes the missed weeks exactly once', () async {
      final n = container.read(recurringNotifierProvider.notifier);
      await n.addRule(rule.copyWith(isPaused: true));
      await n.togglePause('r', now: today, includeMissed: true);
      expect(await n.processDueRules(today), 3);
      expect(await n.processDueRules(today), 0);
    });
    test(
      'v13 migration retains schedules and persists January anchor',
      () async {
        final n = container.read(recurringNotifierProvider.notifier);
        await n.addRule(
          rule.copyWith(
            frequency: RecurringFrequency.monthly,
            nextRunDate: DateTime(2027, 1, 31),
          ),
        );
        await sql.database.execute(
          'ALTER TABLE recurring_rules DROP COLUMN anchor_day',
        );
        await SqlMigrations.onUpgrade(sql.database, 13, 14);
        await n.refresh();
        expect(await n.processDueRules(DateTime(2027, 1, 31)), 1);
        await n.refresh();
        expect(await n.processDueRules(DateTime(2027, 2, 28)), 1);
        expect(
          (await sql.userData.selectAllRecurringRules()).single.nextRunDate,
          DateTime(2027, 3, 31),
        );
      },
    );
    test(
      'unknown conversion blocks payment and confirmed rate is used',
      () async {
        final w = (await sql.wallets.selectAll()).first;
        await sql.wallets.update(
          value: w.copyWith(currency: currencies.findByCode('ISK')),
        );
        final n = container.read(loanNotifierProvider.notifier);
        final id = (await n.saveLoan(loan))!;
        Future<bool> pay(double? rate) => n.recordPayment(
          loan: loan.copyWith(id: id),
          walletId: 1,
          principalPart: 100,
          interestPart: 0,
          totalAmount: 100,
          paymentDate: today,
          confirmedRate: rate,
        );
        expect(await pay(null), isFalse);
        expect(await sql.loans.selectPayments(id), isEmpty);
        expect(await sql.transactions.selectByWalletId(1), isEmpty);
        expect(await pay(120), isTrue);
        expect(
          (await sql.transactions.selectByWalletId(1)).single.amount,
          -12000,
        );
      },
    );
    test(
      'partial payment, settlement and undo keep the remaining reserve',
      () async {
        final n = container.read(loanNotifierProvider.notifier);
        final id = (await n.saveLoan(loan))!;
        Loan current() => container.read(loanNotifierProvider).loanById(id)!;
        Future<int> reserved() async {
          final plan = await loadPlan(
            sql,
            (id: 1, currency: loan.currency.code),
            [],
            today,
          );
          return plan.payments.fold<int>(0, (sum, p) => sum + p.cents);
        }

        Future<bool> pay(double amount) => n.recordPayment(
          loan: current(),
          totalAmount: amount,
          principalPart: amount,
          interestPart: 0,
          paymentDate: today,
          createTransaction: false,
        );
        expect(await pay(1000), isTrue);
        expect(await reserved(), 900000);
        expect(await pay(9000), isTrue);
        expect(await reserved(), 0);
        final payment = (await sql.loans.selectPayments(id)).first;
        expect(await n.deletePayment(current(), payment), isTrue);
        expect(await reserved(), 900000);
      },
    );
  });
}
