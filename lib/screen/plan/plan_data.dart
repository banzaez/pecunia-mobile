import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/util/loan_calculator.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

typedef Entry = ({DateTime date, int cents});
typedef Payment = ({DateTime date, int cents, String name});
typedef Account = ({int id, String? currency});

class Goal {
  Goal(
    this.id,
    this.name,
    this.target,
    this.due,
    this.entries, [
    this.style = 0,
  ]);
  final int style;
  final int id;
  final String name;
  final int target;
  final DateTime? due;
  final List<Entry> entries;
  int get saved => entries.fold(0, (sum, e) => sum + e.cents);
  int installment(DateTime now) {
    final end = due!;
    final months = (end.year - now.year) * 12 + end.month - now.month + 1;
    return ((target - saved) / months.clamp(1, 120000)).ceil();
  }
}

class GoalStore {
  GoalStore(this.db);
  final Database db;
  Future<List<Goal>> list(int wallet) async {
    final rows = await db.rawQuery(
      '''SELECT g.*, e.created, e.cents
      FROM goals g LEFT JOIN goal_entries e ON e.goal_id=g.id
      WHERE g.wallet_id=? ORDER BY g.id DESC,e.id DESC''',
      [wallet],
    );
    final goals = <int, Goal>{};
    for (final r in rows) {
      final id = r['id'] as int;
      final goal = goals.putIfAbsent(
        id,
        () => Goal(
          id,
          r['name'] as String,
          r['target'] as int,
          DateTime.tryParse(r['due'] as String? ?? ''),
          [],
          r["style"] as int,
        ),
      );
      if (r['created'] != null) {
        goal.entries.add((
          date: DateTime.parse(r['created'] as String),
          cents: r['cents'] as int,
        ));
      }
    }
    return goals.values.toList();
  }

  Future<int> create(
    int wallet,
    String name,
    int target,
    DateTime? due, [
    int style = 0,
  ]) => db.insert('goals', {
    'wallet_id': wallet,
    'name': name,
    'target': target,
    'style': style,
    'due': due?.toIso8601String(),
  });
  Future<void> edit(
    int id,
    String name,
    int target,
    DateTime? due,
    int style,
  ) async {
    final count = await db.update(
      'goals',
      {
        'name': name,
        'target': target,
        'due': due?.toIso8601String(),
        'style': style,
      },
      where: 'id=? AND ? >= (SELECT COALESCE(SUM(cents),0) FROM goal_entries WHERE goal_id=?)',
      whereArgs: [id, target, id],
    );
    if (count != 1) throw StateError('Invalid goal target');
  }

  Future<int> delete(int id) =>
      db.delete('goals', where: 'id=?', whereArgs: [id]);
  Future<void> contribute(int id, int cents) => db.transaction((txn) async {
    final r = (await txn.rawQuery(
      '''SELECT target, COALESCE(SUM(cents),0) saved
      FROM goals LEFT JOIN goal_entries ON goal_id=goals.id WHERE goals.id=? GROUP BY goals.id''',
      [id],
    )).single;
    final next = (r['saved'] as int) + cents;
    if (cents == 0 || next < 0 || next > (r['target'] as int)) {
      throw RangeError('Invalid contribution');
    }
    await txn.insert('goal_entries', {
      'goal_id': id,
      'cents': cents,
      'created': DateTime.now().toIso8601String(),
    });
  });
}

class MonthPlan {
  MonthPlan(this.balance, this.goals, this.payments, this.today);
  final int balance;
  final List<Goal> goals;
  final List<Payment> payments;
  final DateTime today;
  int get available =>
      balance -
      goals.fold<int>(0, (n, g) => n + g.saved) -
      payments.fold<int>(0, (n, p) => n + p.cents);
  int get daily =>
      available.clamp(0, 0x7fffffffffffffff) ~/
      (DateTime(today.year, today.month + 1, 0).day - today.day + 1);
}

List<Payment> upcoming(
  Account account,
  DateTime now,
  List<RecurringRule> rules,
  List<Loan> loans,
  Set<int> paid,
) {
  final today = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month + 1);
  final items = <Payment>[];
  for (final rule in rules) {
    if (rule.walletId != account.id || rule.isPaused || rule.amount >= 0) {
      continue;
    }
    for (var d = rule.nextRunDate; d.isBefore(end); d = rule.advanceDate(d)) {
      if (!d.isBefore(today)) {
        items.add((
          date: DateTime(d.year, d.month, d.day),
          cents: (-rule.amount * 100).round(),
          name: rule.description,
        ));
      }
    }
  }
  final unmatchedRules = items.toList();
  for (final loan in loans) {
    if (loan.walletId != account.id ||
        loan.currency.code != account.currency ||
        loan.isClosed ||
        loan.isOwedToMe ||
        paid.contains(loan.id)) {
      continue;
    }
    final date = loan.nextPaymentDate(today);
    if (date == null ||
        date.isBefore(today) ||
        !date.isBefore(end) ||
        date.isBefore(
          DateTime(
            loan.startDate.year,
            loan.startDate.month,
            loan.startDate.day,
          ),
        )) {
      continue;
    }
    final amount = LoanCalculator.buildRemainingSchedule(
      loan,
      fromDate: today,
    ).monthlyPayment;
    if (amount <= 0) continue;
    final cents = (amount * 100).round();
    // A matching named recurring rule already reserves this instalment.
    final match = unmatchedRules.indexWhere(
      (p) =>
          p.date.year == date.year &&
          p.date.month == date.month &&
          p.date.day == date.day &&
          p.cents == cents &&
          p.name.trim().toLowerCase() == loan.name.trim().toLowerCase(),
    );
    if (match >= 0) {
      unmatchedRules.removeAt(match);
      continue;
    }
    items.add((date: date, cents: cents, name: loan.name));
  }
  return items..sort((a, b) => a.date.compareTo(b.date));
}

final planProvider = FutureProvider.autoDispose.family<MonthPlan, Account>((
  ref,
  account,
) async {
  ref.watch(loanNotifierProvider.select((s) => s.loans));
  ref.watch(transactionNotifierProvider.select((s) => s.revision));
  final rules = ref.watch(recurringNotifierProvider);
  final sql = ref.watch(sqlProviderProvider);
  return loadPlan(sql, account, rules, DateTime.now());
});

Future<MonthPlan> loadPlan(
  SQLProvider sql,
  Account account,
  List<RecurringRule> rules,
  DateTime now,
) async {
  final db = sql.database;
  final goals = await GoalStore(db).list(account.id);
  final loans = await sql.loans.selectAll();
  final paid = await db.rawQuery(
    '''SELECT DISTINCT loan_id FROM loan_payments
    WHERE is_early_repayment=0 AND payment_date>=? AND payment_date<?''',
    [
      DateTime(now.year, now.month).toIso8601String(),
      DateTime(now.year, now.month + 1).toIso8601String(),
    ],
  );
  final balance = await sql.transactions.selectBalanceBefore(
    account.id,
    DateTime(now.year, now.month, now.day + 1),
  );
  final scheduled = upcoming(
    account,
    now,
    rules,
    loans,
    paid.map((r) => r['loan_id'] as int).toSet(),
  );
  final future = await db.rawQuery(
    """
    SELECT created_at,amount,description FROM transactions
    WHERE wallet_id=? AND created_at>=? AND created_at<? AND amount<0""",
    [
      account.id,
      DateTime(
        now.year,
        now.month,
        now.day + 1,
      ).toIso8601String().substring(0, 10),
      DateTime(now.year, now.month + 1).toIso8601String().substring(0, 10),
    ],
  );
  final unmatched = scheduled.toList();
  for (final row in future) {
    final d = DateTime.parse(row['created_at'] as String);
    final payment = (
      date: DateTime(d.year, d.month, d.day),
      cents: (-(row['amount'] as num) * 100).round(),
      name: row['description'] as String,
    );
    if (!unmatched.remove(payment)) scheduled.add(payment);
  }
  scheduled.sort((a, b) => a.date.compareTo(b.date));
  return MonthPlan((balance * 100).round(), goals, scheduled, now);
}
