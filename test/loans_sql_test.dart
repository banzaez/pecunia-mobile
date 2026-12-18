import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/loan_payment.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late SQLProvider sqlProvider;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_loans_sql_test_');
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sqlProvider.init();
  });

  tearDown(() async {
    await sqlProvider.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'version 10 migration preserves past payments without inventing a term',
    () async {
      final db = sqlProvider.database;
      await db.execute('DROP TRIGGER protect_loan_payment');
      await db.execute('DROP INDEX idx_payment_transaction');
      await db.execute('ALTER TABLE loan_payments DROP COLUMN base_term');
      final now = DateTime(2026);
      final id = await sqlProvider.loans.insertLoan(
        Loan(
          name: 'Legacy',
          type: LoanType.annuity,
          currency: Loan.defaultCurrency,
          principalAmount: 1000,
          remainingPrincipal: 900,
          interestRate: 5,
          termMonths: 11,
          startDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final payment = await sqlProvider.loans.insertPayment(
        LoanPayment(
          loanId: id,
          totalAmount: 100,
          principalPart: 100,
          interestPart: 0,
          paymentDate: now,
          isEarlyRepayment: true,
          strategy: EarlyRepaymentStrategy.reduceTerm,
        ),
      );
      await SqlMigrations.onUpgrade(db, 10, 11);
      await SqlMigrations.onUpgrade(db, 10, 11);
      expect(await sqlProvider.loans.needsTermReview(payment), isTrue);
      expect(
        (await sqlProvider.loans.selectPayments(id)).single.principalPart,
        100,
      );
      expect((await sqlProvider.loans.selectById(id))!.termMonths, 11);
    },
  );

  test('inserts, updates, records payment, and deletes a loan', () async {
    final now = DateTime(2026, 5, 1);
    const usd = Currency(
      code: 'USD',
      name: 'United States Dollar',
      symbol: '\$',
      flag: '🇺🇸',
    );

    final id = await sqlProvider.loans.insertLoan(
      Loan(
        name: 'Car Loan',
        lender: 'Bank',
        type: LoanType.annuity,
        currency: usd,
        principalAmount: 10000,
        remainingPrincipal: 10000,
        interestRate: 9.5,
        termMonths: 24,
        startDate: now,
        paymentDay: 10,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(id, greaterThan(0));

    final fetched = await sqlProvider.loans.selectById(id);
    expect(fetched, isNotNull);
    expect(fetched!.name, 'Car Loan');
    expect(fetched.remainingPrincipal, 10000);

    await sqlProvider.loans.insertPayment(
      LoanPayment(
        loanId: id,
        totalAmount: 500,
        principalPart: 420,
        interestPart: 80,
        paymentDate: now,
      ),
    );

    final payments = await sqlProvider.loans.selectPayments(id);
    expect(payments.length, 1);
    expect(payments.first.principalPart, 420);

    await sqlProvider.loans.deleteLoan(id);
    final afterDelete = await sqlProvider.loans.selectById(id);
    expect(afterDelete, isNull);
    final paymentsAfterDelete = await sqlProvider.loans.selectPayments(id);
    expect(paymentsAfterDelete, isEmpty);
  });

  test('recordPaymentAtomic and deletePaymentAtomic stay consistent', () async {
    final now = DateTime(2026, 5, 1);
    const usd = Loan.defaultCurrency;

    final walletId = await sqlProvider.wallets.add(
      value: Wallet(
        id: 0,
        name: 'Cash',
        currency: usd,
        description: '',
        showBalance: true,
        isRoundUp: false,
      ),
    );

    final loan = Loan(
      name: 'Personal',
      type: LoanType.annuity,
      currency: usd,
      principalAmount: 2000,
      remainingPrincipal: 2000,
      interestRate: 10,
      termMonths: 12,
      startDate: now,
      walletId: walletId,
      createdAt: now,
      updatedAt: now,
    );
    final loanId = await sqlProvider.loans.insertLoan(loan);
    final savedLoan = (await sqlProvider.loans.selectById(loanId))!;

    final result = await sqlProvider.loans.recordPaymentAtomic(
      updatedLoan: savedLoan.copyWith(remainingPrincipal: 1500),
      payment: LoanPayment(
        loanId: loanId,
        totalAmount: 520,
        principalPart: 500,
        interestPart: 20,
        walletId: walletId,
        paymentDate: now,
      ),
      linkedTransaction: Transaction(
        id: 0,
        walletId: walletId,
        amount: -520,
        category: FinanceCategories.loansAndDebts,
        description: 'Personal',
        createdAt: now,
      ),
    );

    expect(result.paymentId, greaterThan(0));
    expect(result.transactionId, isNotNull);

    final updated = (await sqlProvider.loans.selectById(loanId))!;
    expect(updated.remainingPrincipal, 1500);
    final tx = await sqlProvider.transactions.selectById(result.transactionId!);
    expect(tx, isNotNull);
    expect(tx!.amount, -520);

    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(loanNotifierProvider.notifier);
    await notifier.refreshLoans();
    late Future<void> Function() undo;
    final payment = (await sqlProvider.loans.selectPayments(loanId)).single;
    expect(
      await notifier.deletePayment(
        updated,
        payment,
        registerUndo: (restore) => undo = restore,
      ),
      isTrue,
    );
    expect(
      await sqlProvider.transactions.selectById(result.transactionId!),
      isNull,
    );
    await undo();
    expect(
      (await sqlProvider.loans.selectById(loanId))!.remainingPrincipal,
      1500,
    );
    expect(
      (await sqlProvider.loans.selectPayments(loanId)).single.transactionId,
      result.transactionId,
    );
    expect(
      (await sqlProvider.transactions.selectById(result.transactionId!))!
          .amount,
      -520,
    );
    expect(
      await notifier.deleteLoan(
        loanId,
        registerUndo: (restore) => undo = restore,
      ),
      isTrue,
    );
    expect(await sqlProvider.loans.selectPayments(loanId), isEmpty);
    await undo();
    expect(
      (await sqlProvider.loans.selectPayments(loanId)).single.id,
      result.paymentId,
    );

    await sqlProvider.loans.deletePaymentAtomic(
      updatedLoan: updated.copyWith(remainingPrincipal: 2000),
      paymentId: result.paymentId,
      linkedTransactionId: result.transactionId,
    );

    final restored = (await sqlProvider.loans.selectById(loanId))!;
    expect(restored.remainingPrincipal, 2000);
    expect(await sqlProvider.loans.selectPayments(loanId), isEmpty);
    expect(
      await sqlProvider.transactions.selectById(result.transactionId!),
      isNull,
    );
  });
}
