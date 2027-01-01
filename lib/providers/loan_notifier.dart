import 'package:pecunia/data/sql/sql_undo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/loan_payment.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/util/loan_calculator.dart';

class LoanState {
  const LoanState({
    this.loans = const [],
    this.regularPayments = const {},
    this.paymentsByLoanId = const {},
    this.loadedPaymentLoanIds = const {},
    this.hasLoaded = false,
    this.isLoading = false,
    this.error,
  });

  final Map<int, RegularPayment> regularPayments;
  final List<Loan> loans;
  final Map<int, List<LoanPayment>> paymentsByLoanId;
  final Set<int> loadedPaymentLoanIds;
  final bool hasLoaded;
  final bool isLoading;
  final String? error;

  List<Loan> get activeLoans => loans.where((l) => !l.isClosed).toList();
  List<Loan> get closedLoans => loans.where((l) => l.isClosed).toList();

  Loan? loanById(int id) {
    for (final l in loans) {
      if (l.id == id) return l;
    }
    return null;
  }

  LoanState copyWith({
    List<Loan>? loans,
    Map<int, RegularPayment>? regularPayments,
    Map<int, List<LoanPayment>>? paymentsByLoanId,
    Set<int>? loadedPaymentLoanIds,
    bool? hasLoaded,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => LoanState(
    loans: loans ?? this.loans,
    regularPayments: regularPayments ?? this.regularPayments,
    paymentsByLoanId: paymentsByLoanId ?? this.paymentsByLoanId,
    loadedPaymentLoanIds: loadedPaymentLoanIds ?? this.loadedPaymentLoanIds,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
  );
}

class LoanNotifier extends Notifier<LoanState> {
  int _requestId = 0;
  final Map<int, int> _paymentsRequestIdByLoanId = {};

  @override
  LoanState build() {
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((
      event,
    ) async {
      if (!ref.mounted) return;
      switch (event) {
        case WalletDeletedEvent(:final affectedLoanIds):
          await refreshLoans();
          for (final loanId in affectedLoanIds) {
            if (ref.mounted) await loadPayments(loanId);
          }
        case TransactionsDeletedEvent(:final affectedLoanIds):
          for (final loanId in affectedLoanIds) {
            if (ref.mounted) await loadPayments(loanId);
          }
        case LoanPaymentMutatedEvent():
        case CategoryUpdatedEvent():
        case RecurringTransactionsCreatedEvent():
          break;
      }
    });
    ref.onDispose(unsubscribe);
    return const LoanState();
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  Future<void> refreshLoans() async {
    if (!ref.mounted) return;
    final reqId = ++_requestId;
    state = state.copyWith(isLoading: !state.hasLoaded, clearError: true);
    try {
      final table = ref.read(sqlProviderProvider).loans;
      final loans = await table.selectAll();
      final paid = await table.regularPaymentsIn(DateTime.now());
      if (!ref.mounted || reqId != _requestId) return;
      state = state.copyWith(
        loans: loans,
        regularPayments: paid,
        hasLoaded: true,
        isLoading: false,
      );
    } catch (e) {
      if (!ref.mounted || reqId != _requestId) return;
      state = state.copyWith(
        hasLoaded: true,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadPayments(int loanId) async {
    final reqId = (_paymentsRequestIdByLoanId[loanId] ?? 0) + 1;
    _paymentsRequestIdByLoanId[loanId] = reqId;
    try {
      final payments = await ref
          .read(sqlProviderProvider)
          .loans
          .selectPayments(loanId);
      if (!ref.mounted || _paymentsRequestIdByLoanId[loanId] != reqId) return;
      state = state.copyWith(
        paymentsByLoanId: {...state.paymentsByLoanId, loanId: payments},
        loadedPaymentLoanIds: {...state.loadedPaymentLoanIds, loanId},
      );
    } catch (e) {
      if (!ref.mounted || _paymentsRequestIdByLoanId[loanId] != reqId) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<int?> saveLoan(Loan loan) async {
    try {
      final sqlLoans = ref.read(sqlProviderProvider).loans;
      final now = DateTime.now();
      int savedId;
      if (loan.id > 0) {
        final updated = loan.copyWith(updatedAt: now);
        await sqlLoans.updateLoan(updated);
        savedId = loan.id;
      } else {
        final inserted = loan.copyWith(createdAt: now, updatedAt: now);
        savedId = await sqlLoans.insertLoan(inserted);
      }
      await refreshLoans();
      return savedId;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
      return null;
    }
  }

  Future<bool> deleteLoan(int loanId, {RegisterUndo? registerUndo}) async {
    try {
      final snapshot = DeletedRows(ref.read(sqlProviderProvider).database);
      await snapshot.deleteLoan(loanId);
      registerUndo?.call(() async {
        await snapshot.restore();
        if (!ref.mounted) return;
        await refreshLoans();
        await loadPayments(loanId);
      });
      if (!ref.mounted) return true;
      final nextPayments = Map<int, List<LoanPayment>>.from(
        state.paymentsByLoanId,
      )..remove(loanId);
      final nextLoaded = Set<int>.from(state.loadedPaymentLoanIds)
        ..remove(loanId);
      state = state.copyWith(
        loans: state.loans.where((l) => l.id != loanId).toList(),
        paymentsByLoanId: nextPayments,
        loadedPaymentLoanIds: nextLoaded,
      );
      return true;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
      return false;
    }
  }

  Future<void> setArchiveStatus(int id, bool archived) async {
    final current = state.loanById(id);
    if (current != null && current.isArchived != archived) {
      await toggleArchive(current);
    }
  }

  Future<bool> toggleArchive(Loan loan) async {
    final updated = loan.copyWith(
      isArchived: !loan.isArchived,
      updatedAt: DateTime.now(),
    );
    return (await saveLoan(updated)) != null;
  }

  Future<bool> recordPayment({
    required Loan loan,
    required double totalAmount,
    required double principalPart,
    required double interestPart,
    required DateTime paymentDate,
    int? walletId,
    bool createTransaction = true,
    double? confirmedRate,
    bool isEarlyRepayment = false,
    EarlyRepaymentStrategy? strategy,
    String note = '',
  }) async {
    if (totalAmount <= 0) return false;
    try {
      final sql = ref.read(sqlProviderProvider);
      final effectivePrincipal = principalPart.clamp(0.0, double.infinity);

      Transaction? linkedTx;
      if (createTransaction && walletId != null && walletId > 0) {
        Wallet? targetWallet;
        final allWallets = await sql.wallets.selectAll();
        for (final w in allWallets) {
          if (w.id == walletId) {
            targetWallet = w;
            break;
          }
        }

        if (targetWallet == null) return false;
        var txAmount = totalAmount;
        final walletCurrency = targetWallet.currency;
        if (walletCurrency != null &&
            walletCurrency.code != loan.currency.code) {
          final rates = ref.read(currencyRateNotifierProvider.notifier);
          if (confirmedRate == null &&
              !rates.hasKnownRate(loan.currency.code, walletCurrency.code)) {
            return false;
          }
          final rate =
              confirmedRate ??
              rates.rateToBase(loan.currency.code, walletCurrency.code);
          if (!rate.isFinite || rate <= 0 || !(totalAmount * rate).isFinite) {
            return false;
          }
          txAmount = totalAmount * rate;
        }

        final category = loan.isOwedToMe
            ? FinanceCategories.otherIncome
            : FinanceCategories.loansAndDebts;
        final subcategory = loan.isOwedToMe
            ? null
            : FinanceCategories.getCategoryById(
                effectivePrincipal > 0 ? 201 : 202,
              );

        linkedTx = Transaction(
          id: 0,
          walletId: walletId,
          amount: loan.isOwedToMe ? txAmount : -txAmount,
          category: category,
          subcategory: subcategory,
          description: note.trim().isNotEmpty
              ? '${loan.name} — ${note.trim()}'
              : loan.name,
          createdAt: paymentDate,
        );
      }

      final payment = LoanPayment(
        loanId: loan.id,
        totalAmount: totalAmount,
        principalPart: effectivePrincipal,
        interestPart: interestPart.clamp(0.0, double.infinity),
        isEarlyRepayment: isEarlyRepayment,
        strategy: strategy,
        walletId: walletId,
        paymentDate: paymentDate,
        note: note.trim(),
      );

      final newRemaining = (loan.remainingPrincipal - effectivePrincipal).clamp(
        0.0,
        double.infinity,
      );
      final shouldArchive =
          loan.type != LoanType.creditCard && newRemaining <= 0.005;
      final updatedLoan = loan.copyWith(
        remainingPrincipal: newRemaining,
        isArchived: shouldArchive ? true : loan.isArchived,
        updatedAt: DateTime.now(),
      );

      final result = await sql.loans.recordPaymentAtomic(
        updatedLoan: updatedLoan,
        payment: payment,
        linkedTransaction: linkedTx,
      );

      if (!ref.mounted) return true;
      if (result.transactionId != null && walletId != null) {
        await ref
            .read(dataChangeBusProvider)
            .emit(
              LoanPaymentMutatedEvent(
                loanId: loan.id,
                walletId: walletId,
                transactionChanged: true,
                isRestore: false,
              ),
            );
      }

      await refreshLoans();
      await loadPayments(loan.id);
      return true;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
      return false;
    }
  }

  Future<bool> deletePayment(
    Loan loan,
    LoanPayment payment, {
    bool deleteLinkedTransaction = true,
    RegisterUndo? registerUndo,
  }) async {
    try {
      final sql = ref.read(sqlProviderProvider);
      var newRemaining = loan.remainingPrincipal + payment.principalPart;
      if (loan.type != LoanType.creditCard && loan.principalAmount > 0) {
        newRemaining = newRemaining.clamp(0.0, loan.principalAmount);
      }
      final updatedLoan = loan.copyWith(
        remainingPrincipal: newRemaining,
        isArchived: newRemaining > 0.005 ? false : loan.isArchived,
        updatedAt: DateTime.now(),
      );

      final linkedTxId = deleteLinkedTransaction ? payment.transactionId : null;
      final snapshot = DeletedRows(sql.database);
      await sql.loans.deletePaymentAtomic(
        deleted: snapshot,
        updatedLoan: updatedLoan,
        paymentId: payment.id,
        linkedTransactionId: linkedTxId,
      );
      final delta = newRemaining - loan.remainingPrincipal;
      registerUndo?.call(() async {
        await snapshot.restore(
          after: (tx) async {
            final count = await tx.rawUpdate(
              """UPDATE loans SET remaining_principal=MAX(0,remaining_principal-?),
            is_archived=CASE WHEN remaining_principal=? THEN ? ELSE is_archived END WHERE _id=?""",
              [delta, newRemaining, loan.isArchived ? 1 : 0, loan.id],
            );
            if (count != 1) throw StateError('Loan unavailable');
            await sql.loans.rebuildTerm(tx, loan.id);
          },
        );
        if (!ref.mounted) return;
        await refreshLoans();
        await loadPayments(loan.id);
        if (linkedTxId != null && ref.mounted) {
          await ref
              .read(dataChangeBusProvider)
              .emit(
                LoanPaymentMutatedEvent(
                  loanId: loan.id,
                  walletId: payment.walletId,
                  transactionChanged: true,
                  isRestore: true,
                ),
              );
        }
      });

      if (!ref.mounted) return true;
      if (linkedTxId != null && linkedTxId > 0) {
        await ref
            .read(dataChangeBusProvider)
            .emit(
              LoanPaymentMutatedEvent(
                loanId: loan.id,
                walletId: payment.walletId,
                transactionChanged: true,
                isRestore: false,
              ),
            );
      }

      await refreshLoans();
      await loadPayments(loan.id);
      return true;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
      return false;
    }
  }
}

final loanNotifierProvider = NotifierProvider<LoanNotifier, LoanState>(
  LoanNotifier.new,
);

class LoansSummary {
  const LoansSummary({
    required this.totalDebt,
    required this.totalOwedToMe,
    required this.totalMonthly,
    required this.nextPaymentByLoanId,
  });

  final double totalDebt;
  final double totalOwedToMe;
  final double totalMonthly;
  final Map<int, double> nextPaymentByLoanId;
}

final loansSummaryProvider = Provider<LoansSummary>((ref) {
  final loanState = ref.watch(loanNotifierProvider);
  final settings = ref.watch(settingsNotifierProvider);
  final rates = ref.read(currencyRateNotifierProvider.notifier);
  ref.watch(currencyRateNotifierProvider);

  final mainCurrency = settings.currency ?? Loan.defaultCurrency;
  final activeLoans = loanState.activeLoans;

  final debtByCurrency = <String, double>{};
  final owedToMeByCurrency = <String, double>{};
  final monthlyByCurrency = <String, double>{};
  final nextPaymentByLoanId = <int, double>{};

  for (final loan in activeLoans) {
    final code = loan.currency.code;
    final next = LoanCalculator.nextPaymentSplit(
      loan,
      applied: loanState.regularPayments[loan.id],
    ).total;
    if (next > 0) {
      nextPaymentByLoanId[loan.id] = next;
    }
    if (loan.type == LoanType.personalDebt && loan.isOwedToMe) {
      owedToMeByCurrency[code] =
          (owedToMeByCurrency[code] ?? 0) + loan.remainingPrincipal;
    } else {
      debtByCurrency[code] =
          (debtByCurrency[code] ?? 0) + loan.remainingPrincipal;
      if (next > 0) {
        monthlyByCurrency[code] = (monthlyByCurrency[code] ?? 0) + next;
      }
    }
  }

  return LoansSummary(
    totalDebt: rates.convertTotal(debtByCurrency, mainCurrency.code),
    totalOwedToMe: rates.convertTotal(owedToMeByCurrency, mainCurrency.code),
    totalMonthly: rates.convertTotal(monthlyByCurrency, mainCurrency.code),
    nextPaymentByLoanId: nextPaymentByLoanId,
  );
});
