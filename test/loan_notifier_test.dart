import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;
  late ProviderContainer container;

  const eur = Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺');

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_loan_notifier_');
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

  test('recordPayment with reduceTerm shrinks termMonths', () async {
    final now = DateTime(2026, 1, 1);
    final notifier = container.read(loanNotifierProvider.notifier);
    final loanId = await notifier.saveLoan(
      Loan(
        name: 'Mortgage',
        type: LoanType.annuity,
        currency: Loan.defaultCurrency,
        principalAmount: 120000,
        remainingPrincipal: 120000,
        interestRate: 12,
        termMonths: 24,
        startDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(loanId, isNotNull);

    final loan = container.read(loanNotifierProvider).loanById(loanId!)!;
    final ok = await notifier.recordPayment(
      loan: loan,
      totalAmount: 30000,
      principalPart: 30000,
      interestPart: 0,
      paymentDate: now,
      createTransaction: false,
      isEarlyRepayment: true,
      strategy: EarlyRepaymentStrategy.reduceTerm,
    );
    expect(ok, isTrue);

    final updated = container.read(loanNotifierProvider).loanById(loanId)!;
    expect(updated.remainingPrincipal, closeTo(90000, 0.01));
    expect(updated.termMonths, lessThan(24));
    final first = (await sqlProvider.loans.selectPayments(loanId)).single;
    expect(
      await notifier.recordPayment(
        loan: updated,
        totalAmount: 15000,
        principalPart: 15000,
        interestPart: 0,
        paymentDate: DateTime(2026, 2, 1),
        createTransaction: false,
        isEarlyRepayment: true,
        strategy: EarlyRepaymentStrategy.reduceTerm,
      ),
      isTrue,
    );
    Future<Loan> current() async =>
        (await sqlProvider.loans.selectById(loanId))!;
    final both = await current();
    late Future<void> Function() undo;
    expect(
      await notifier.deletePayment(
        both,
        first,
        registerUndo: (restore) => undo = restore,
      ),
      isTrue,
    );
    final secondOnly = await current();
    expect(secondOnly.remainingPrincipal, 105000);
    expect(secondOnly.termMonths, greaterThan(both.termMonths));
    await undo();
    expect((await current()).termMonths, both.termMonths);
    final second = (await sqlProvider.loans.selectPayments(loanId)).first;
    expect(await notifier.deletePayment(await current(), second), isTrue);
    expect((await current()).termMonths, updated.termMonths);
    expect(await notifier.deletePayment(await current(), first), isTrue);
    expect((await current()).termMonths, 24);
    expect((await current()).remainingPrincipal, 120000);
  });

  test(
    'recordPayment converts currency when wallet currency differs',
    () async {
      final now = DateTime(2026, 5, 1);
      await sqlProvider.userData.upsertCurrencyRate('EUR_USD', 1.2);
      await container.read(currencyRateNotifierProvider.notifier).refresh();

      final walletId = await sqlProvider.wallets.add(
        value: Wallet(
          id: 0,
          name: 'USD Wallet',
          currency: Loan.defaultCurrency,
          description: '',
          showBalance: true,
          isRoundUp: false,
        ),
      );
      await container.read(walletNotifierProvider.notifier).refreshWallets();

      final notifier = container.read(loanNotifierProvider.notifier);
      final loanId = await notifier.saveLoan(
        Loan(
          name: 'Euro Loan',
          type: LoanType.annuity,
          currency: eur,
          principalAmount: 1000,
          remainingPrincipal: 1000,
          interestRate: 0,
          termMonths: 10,
          startDate: now,
          walletId: walletId,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final loan = container.read(loanNotifierProvider).loanById(loanId!)!;
      final ok = await notifier.recordPayment(
        loan: loan,
        totalAmount: 100,
        principalPart: 100,
        interestPart: 0,
        paymentDate: now,
        walletId: walletId,
        createTransaction: true,
      );
      expect(ok, isTrue);

      final payments = container
          .read(loanNotifierProvider)
          .paymentsByLoanId[loanId]!;
      expect(payments.length, 1);
      final tx = await sqlProvider.transactions.selectById(
        payments.first.transactionId!,
      );
      expect(tx, isNotNull);
      expect(tx!.amount, closeTo(-120.0, 0.01));
      expect((await sqlProvider.loans.linkedLoan(tx.id))?.id, loanId);
      await expectLater(
        sqlProvider.transactions.update(value: tx.copyWith(amount: -10)),
        throwsA(isA<DatabaseException>()),
      );
      expect(
        (await sqlProvider.transactions.selectById(tx.id))!.amount,
        tx.amount,
      );
    },
  );

  test('recordPayment on isOwedToMe uses income category', () async {
    final now = DateTime(2026, 5, 1);
    final walletId = await sqlProvider.wallets.add(
      value: Wallet(
        id: 0,
        name: 'Main',
        currency: Loan.defaultCurrency,
        description: '',
        showBalance: true,
        isRoundUp: false,
      ),
    );
    await container.read(walletNotifierProvider.notifier).refreshWallets();

    final notifier = container.read(loanNotifierProvider.notifier);
    final loanId = await notifier.saveLoan(
      Loan(
        name: 'Lent to Alex',
        type: LoanType.personalDebt,
        currency: Loan.defaultCurrency,
        principalAmount: 500,
        remainingPrincipal: 500,
        termMonths: 5,
        startDate: now,
        walletId: walletId,
        isOwedToMe: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final loan = container.read(loanNotifierProvider).loanById(loanId!)!;
    final ok = await notifier.recordPayment(
      loan: loan,
      totalAmount: 200,
      principalPart: 200,
      interestPart: 0,
      paymentDate: now,
      walletId: walletId,
      createTransaction: true,
    );
    expect(ok, isTrue);

    final payments = container
        .read(loanNotifierProvider)
        .paymentsByLoanId[loanId]!;
    final tx = await sqlProvider.transactions.selectById(
      payments.first.transactionId!,
    );
    expect(tx, isNotNull);
    expect(tx!.amount, 200);
    expect(tx.category?.id, FinanceCategories.otherIncome.id);
  });

  test('paying off credit card does not archive or close it', () async {
    final now = DateTime(2026, 5, 1);
    final notifier = container.read(loanNotifierProvider.notifier);
    final cardId = await notifier.saveLoan(
      Loan(
        name: 'Visa',
        type: LoanType.creditCard,
        currency: Loan.defaultCurrency,
        principalAmount: 5000,
        remainingPrincipal: 300,
        creditLimit: 5000,
        termMonths: 0,
        startDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final card = container.read(loanNotifierProvider).loanById(cardId!)!;
    final ok = await notifier.recordPayment(
      loan: card,
      totalAmount: 300,
      principalPart: 300,
      interestPart: 0,
      paymentDate: now,
      createTransaction: false,
    );
    expect(ok, isTrue);

    final updated = container.read(loanNotifierProvider).loanById(cardId)!;
    expect(updated.remainingPrincipal, 0);
    expect(updated.isArchived, isFalse);
    expect(updated.isClosed, isFalse);
  });

  test(
    'deletePayment restores remainingPrincipal and removes transaction',
    () async {
      final now = DateTime(2026, 5, 1);
      final walletId = await sqlProvider.wallets.add(
        value: Wallet(
          id: 0,
          name: 'Main',
          currency: Loan.defaultCurrency,
          description: '',
          showBalance: true,
          isRoundUp: false,
        ),
      );
      await container.read(walletNotifierProvider.notifier).refreshWallets();

      final notifier = container.read(loanNotifierProvider.notifier);
      final loanId = await notifier.saveLoan(
        Loan(
          name: 'Phone',
          type: LoanType.annuity,
          currency: Loan.defaultCurrency,
          principalAmount: 500,
          remainingPrincipal: 500,
          termMonths: 5,
          startDate: now,
          walletId: walletId,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final loan = container.read(loanNotifierProvider).loanById(loanId!)!;
      await notifier.recordPayment(
        loan: loan,
        totalAmount: 500,
        principalPart: 500,
        interestPart: 0,
        paymentDate: now,
        walletId: walletId,
        createTransaction: true,
      );

      final paidLoan = container.read(loanNotifierProvider).loanById(loanId)!;
      expect(paidLoan.remainingPrincipal, 0);
      expect(paidLoan.isArchived, isTrue);

      final payment = container
          .read(loanNotifierProvider)
          .paymentsByLoanId[loanId]!
          .first;
      final deleted = await notifier.deletePayment(paidLoan, payment);
      expect(deleted, isTrue);

      final restored = container.read(loanNotifierProvider).loanById(loanId)!;
      expect(restored.remainingPrincipal, 500);
      expect(restored.isArchived, isFalse);
      expect(
        container.read(loanNotifierProvider).paymentsByLoanId[loanId],
        isEmpty,
      );
      expect(
        await sqlProvider.transactions.selectById(payment.transactionId!),
        isNull,
      );
    },
  );
}
