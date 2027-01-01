import 'package:pecunia/util/loan_calculator.dart';
import 'package:pecunia/data/sql/sql_undo.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/loan_payment.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLTableLoans {
  SQLTableLoans(this._database);

  final sql.Database _database;

  static const loansTableName = 'loans';
  static const paymentsTableName = 'loan_payments';

  // loans columns
  static const String columnId = '_id';
  static const String columnName = 'name';
  static const String columnLender = 'lender';
  static const String columnType = 'type';
  static const String columnCurrency = 'currency';
  static const String columnPrincipalAmount = 'principal_amount';
  static const String columnRemainingPrincipal = 'remaining_principal';
  static const String columnInterestRate = 'interest_rate';
  static const String columnTermMonths = 'term_months';
  static const String columnStartDate = 'start_date';
  static const String columnPaymentDay = 'payment_day';
  static const String columnWalletId = 'wallet_id';
  static const String columnCreditLimit = 'credit_limit';
  static const String columnGracePeriodDays = 'grace_period_days';
  static const String columnGraceEndDate = 'grace_end_date';
  static const String columnIsOwedToMe = 'is_owed_to_me';
  static const String columnIsArchived = 'is_archived';
  static const String columnNotes = 'notes';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // loan_payments columns
  static const String columnPaymentId = '_id';
  static const String columnLoanId = 'loan_id';
  static const String columnTotalAmount = 'total_amount';
  static const String columnPrincipalPart = 'principal_part';
  static const String columnInterestPart = 'interest_part';
  static const String columnIsEarlyRepayment = 'is_early_repayment';
  static const String columnStrategy = 'strategy';
  static const String columnPaymentWalletId = 'wallet_id';
  static const String columnTransactionId = 'transaction_id';
  static const String columnPaymentDate = 'payment_date';
  static const String columnNote = 'note';

  Future<List<Loan>> selectAll() async {
    final rows = await _database.query(
      loansTableName,
      orderBy: '$columnIsArchived ASC, $columnUpdatedAt DESC, $columnId DESC',
    );
    return rows.map(Loan.fromSql).toList();
  }

  Future<bool> needsTermReview(int id) async => (await _database.query(
    paymentsTableName,
    columns: ['base_term'],
    where: '_id=? AND base_term IS NULL',
    whereArgs: [id],
  )).isNotEmpty;

  Future<Loan?> linkedLoan(int transactionId) async {
    final rows = await _database.rawQuery(
      'SELECT l.* FROM loans l JOIN loan_payments p ON p.loan_id=l._id WHERE p.transaction_id=? LIMIT 1',
      [transactionId],
    );
    return rows.isEmpty ? null : Loan.fromSql(rows.first);
  }

  Future<Loan?> selectById(int id) async {
    final rows = await _database.query(
      loansTableName,
      where: '$columnId = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Loan.fromSql(rows.first);
  }

  Future<int> insertLoan(Loan loan) async {
    final map = loan.toSql()..remove(columnId);
    return _database.insert(loansTableName, map);
  }

  Future<int> updateLoan(Loan loan) async {
    final map = loan.toSql()..remove(columnId);
    return _database.transaction((tx) async {
      final old = (await tx.query(
        loansTableName,
        where: '_id=?',
        whereArgs: [loan.id],
      )).single;
      // A manual change of terms starts a new schedule. Earlier payments
      // remain in history but must not override the manual correction.
      if ([
        columnTermMonths,
        columnType,
        columnInterestRate,
        columnStartDate,
        columnRemainingPrincipal,
        columnPaymentDay,
        columnPrincipalAmount,
      ].any((key) => old[key] != map[key])) {
        await tx.update(
          paymentsTableName,
          {'base_term': null},
          where: 'loan_id=?',
          whereArgs: [loan.id],
        );
      }
      return tx.update(
        loansTableName,
        map,
        where: '_id=?',
        whereArgs: [loan.id],
      );
    });
  }

  Future<int> deleteLoan(int id) async {
    return _database.delete(
      loansTableName,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<Map<int, RegularPayment>> regularPaymentsIn(DateTime now) async {
    final paid = await _database.rawQuery(
      '''SELECT loan_id,SUM(principal_part) principal,SUM(total_amount) total FROM loan_payments
    WHERE is_early_repayment=0 AND payment_date>=? AND payment_date<? GROUP BY loan_id''',
      [
        DateTime(now.year, now.month).toIso8601String(),
        DateTime(now.year, now.month + 1).toIso8601String(),
      ],
    );
    return {
      for (final r in paid)
        r['loan_id'] as int: (
          principal: (r['principal'] as num).toDouble(),
          total: (r['total'] as num).toDouble(),
        ),
    };
  }

  Future<List<LoanPayment>> selectPayments(int loanId) async {
    final rows = await _database.query(
      paymentsTableName,
      where: '$columnLoanId = ?',
      whereArgs: [loanId],
      orderBy: '$columnPaymentDate DESC, $columnPaymentId DESC',
    );
    return rows.map(LoanPayment.fromSql).toList();
  }

  Future<int> insertPayment(LoanPayment payment) async {
    final map = payment.toSql()..remove(columnPaymentId);
    return _database.insert(paymentsTableName, map);
  }

  Future<int> deletePayment(int paymentId) async {
    return _database.delete(
      paymentsTableName,
      where: '$columnPaymentId = ?',
      whereArgs: [paymentId],
    );
  }

  // All payments since the last manual change share one starting term.
  // Reconstruct balances from recorded principal parts, including backdated
  // entries. Never infer the original term of a pre-migration payment.
  Future<void> rebuildTerm(
    sql.Transaction tx,
    int loanId, {
    int? fallback,
  }) async {
    final rows = await tx.query(
      paymentsTableName,
      where: 'loan_id=? AND base_term IS NOT NULL',
      whereArgs: [loanId],
      orderBy: 'payment_date, _id',
    );
    var term = rows.firstOrNull?['base_term'] as int? ?? fallback;
    if (term == null) return;
    final loan = Loan.fromSql(
      (await tx.query(
        loansTableName,
        where: '_id=?',
        whereArgs: [loanId],
      )).single,
    );
    final payments = rows.map(LoanPayment.fromSql).toList();
    var balance = payments.fold<double>(
      loan.remainingPrincipal,
      (sum, p) => sum + p.principalPart,
    );
    for (final payment in payments) {
      final date = payment.paymentDate;
      if (payment.isEarlyRepayment &&
          payment.strategy == EarlyRepaymentStrategy.reduceTerm &&
          balance - payment.principalPart > 0.005) {
        final before = loan.copyWith(
          termMonths: term,
          remainingPrincipal: balance,
        );
        final preview = LoanCalculator.previewEarlyRepayment(
          loan: before,
          extraAmount: payment.principalPart,
          strategy: EarlyRepaymentStrategy.reduceTerm,
          fromDate: date,
        );
        final elapsed =
            (before.termMonths -
                    LoanCalculator.remainingMonthsFor(before, date))
                .clamp(0, before.termMonths);
        term = (elapsed + preview.newRemainingMonths).clamp(1, 600);
      }
      balance -= payment.principalPart;
    }
    if (term != loan.termMonths) {
      await tx.update(
        loansTableName,
        {columnTermMonths: term},
        where: '_id=?',
        whereArgs: [loanId],
      );
    }
  }

  /// Atomically inserts an optional wallet [linkedTransaction], records the
  /// [payment], and updates [updatedLoan].
  Future<({int paymentId, int? transactionId})> recordPaymentAtomic({
    required Loan updatedLoan,
    required LoanPayment payment,
    Transaction? linkedTransaction,
  }) {
    return _database.transaction((txn) async {
      int? txId = payment.transactionId;
      if (linkedTransaction != null) {
        final txMap = linkedTransaction.toJson()
          ..remove(SQLTableTransactions.columnId);
        txId = await txn.insert(SQLTableTransactions.tableName, txMap);
      }

      final paymentMap = payment.toSql()..remove(columnPaymentId);
      paymentMap[columnTransactionId] = txId;
      if (updatedLoan.type != LoanType.creditCard) {
        final base = await txn.rawQuery(
          'SELECT base_term FROM loan_payments WHERE loan_id=? AND base_term IS NOT NULL LIMIT 1',
          [payment.loanId],
        );
        paymentMap['base_term'] =
            base.firstOrNull?['base_term'] ?? updatedLoan.termMonths;
      }
      final paymentId = await txn.insert(paymentsTableName, paymentMap);

      final loanMap = updatedLoan.toSql()..remove(columnId);
      await txn.update(
        loansTableName,
        loanMap,
        where: '$columnId = ?',
        whereArgs: [updatedLoan.id],
      );

      if (paymentMap['base_term'] != null) {
        await rebuildTerm(txn, payment.loanId);
      }
      return (paymentId: paymentId, transactionId: txId);
    });
  }

  /// Atomically deletes [paymentId], optionally removes [linkedTransactionId],
  /// and restores [updatedLoan].
  Future<void> deletePaymentAtomic({
    required Loan updatedLoan,
    required int paymentId,
    int? linkedTransactionId,
    DeletedRows? deleted,
  }) {
    return _database.transaction((txn) async {
      if (linkedTransactionId != null && linkedTransactionId > 0) {
        await deleted?.captureTransactions(txn, '_id=?', [linkedTransactionId]);
      }
      final removed = (await txn.query(
        paymentsTableName,
        where: '_id=? AND loan_id=?',
        whereArgs: [paymentId, updatedLoan.id],
      )).single;
      await deleted?.capture(txn, paymentsTableName, '_id=?', [paymentId]);
      final count = await txn.delete(
        paymentsTableName,
        where: '$columnPaymentId = ?',
        whereArgs: [paymentId],
      );

      if (count != 1) throw StateError('Payment unavailable');
      if (linkedTransactionId != null && linkedTransactionId > 0) {
        await txn.delete(
          SQLTableTransactions.tableName,
          where: '${SQLTableTransactions.columnId} = ?',
          whereArgs: [linkedTransactionId],
        );
      }

      final loanMap = updatedLoan.toSql()..remove(columnId);
      await txn.update(
        loansTableName,
        loanMap,
        where: '$columnId = ?',
        whereArgs: [updatedLoan.id],
      );
      final base = removed['base_term'] as int?;
      if (base != null) await rebuildTerm(txn, updatedLoan.id, fallback: base);
    });
  }
}
