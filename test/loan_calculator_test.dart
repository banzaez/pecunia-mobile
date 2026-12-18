import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/util/loan_calculator.dart';

void main() {
  const usd = Currency(
    code: 'USD',
    name: 'United States Dollar',
    symbol: '\$',
    flag: '🇺🇸',
  );

  Loan makeLoan({
    LoanType type = LoanType.annuity,
    double principal = 12000,
    double remaining = 12000,
    double rate = 12.0,
    int termMonths = 12,
    DateTime? startDate,
    double? creditLimit,
  }) {
    final now = startDate ?? DateTime(2026, 1, 1);
    return Loan(
      id: 1,
      name: 'Test Loan',
      type: type,
      currency: usd,
      principalAmount: principal,
      remainingPrincipal: remaining,
      interestRate: rate,
      termMonths: termMonths,
      startDate: now,
      paymentDay: 15,
      creditLimit: creditLimit,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('LoanCalculator', () {
    test('calculates annuity payment accurately', () {
      final payment = LoanCalculator.calculateAnnuityPayment(
        principal: 12000,
        annualRatePercent: 12,
        months: 12,
      );
      expect(payment, closeTo(1066.19, 0.05));
    });

    test('handles zero interest rate for annuity', () {
      final payment = LoanCalculator.calculateAnnuityPayment(
        principal: 12000,
        annualRatePercent: 0,
        months: 12,
      );
      expect(payment, closeTo(1000.0, 0.001));
    });

    test('builds annuity schedule that pays off remaining principal', () {
      final loan = makeLoan();
      final summary = LoanCalculator.buildRemainingSchedule(
        loan,
        fromDate: DateTime(2026, 1, 1),
      );
      expect(summary.entries.length, 12);
      expect(summary.entries.last.remainingPrincipal, closeTo(0.0, 0.01));
      expect(summary.totalInterest, greaterThan(0));
    });

    test('builds differentiated schedule with decreasing payments', () {
      final loan = makeLoan(type: LoanType.differentiated);
      final summary = LoanCalculator.buildRemainingSchedule(
        loan,
        fromDate: DateTime(2026, 1, 1),
      );
      expect(summary.entries.length, 12);
      expect(
        summary.entries.first.payment,
        greaterThan(summary.entries.last.payment),
      );
      expect(summary.entries.last.remainingPrincipal, closeTo(0.0, 0.01));
    });

    test('previewEarlyRepayment reduceTerm saves months and interest', () {
      final loan = makeLoan(
        principal: 120000,
        remaining: 120000,
        rate: 12,
        termMonths: 24,
      );
      final preview = LoanCalculator.previewEarlyRepayment(
        loan: loan,
        extraAmount: 30000,
        strategy: EarlyRepaymentStrategy.reduceTerm,
      );
      expect(preview.monthsSaved, greaterThan(0));
      expect(preview.savedInterest, greaterThan(0));
      expect(preview.newRemainingPrincipal, closeTo(90000, 0.01));
    });

    test('previewEarlyRepayment reducePayment lowers monthly payment', () {
      final loan = makeLoan(
        principal: 120000,
        remaining: 120000,
        rate: 12,
        termMonths: 24,
      );
      final base = LoanCalculator.buildRemainingSchedule(
        loan,
        fromDate: DateTime(2026, 1, 1),
      );
      final preview = LoanCalculator.previewEarlyRepayment(
        loan: loan,
        extraAmount: 30000,
        strategy: EarlyRepaymentStrategy.reducePayment,
        fromDate: DateTime(2026, 1, 1),
      );
      expect(preview.newMonthlyPayment, lessThan(base.monthlyPayment));
      expect(preview.savedInterest, greaterThan(0));
    });

    test('credit card available credit computes limit minus remaining', () {
      final card = makeLoan(
        type: LoanType.creditCard,
        principal: 5000,
        remaining: 1200,
        creditLimit: 5000,
        termMonths: 0,
      );
      expect(card.availableCredit, closeTo(3800, 0.01));
      expect(card.displayProgress, closeTo(0.24, 0.001));
      expect(card.copyWith(remainingPrincipal: 0).displayProgress, 0);
      expect(card.copyWith(remainingPrincipal: 5500).displayProgress, 1);
      expect(
        card.copyWith(type: LoanType.annuity).displayProgress,
        closeTo(0.76, 0.001),
      );
    });

    test('credit card with zero remaining is not closed unless archived', () {
      final card = makeLoan(
        type: LoanType.creditCard,
        principal: 5000,
        remaining: 0,
        creditLimit: 5000,
        termMonths: 0,
      );
      expect(card.isClosed, isFalse);
      expect(card.copyWith(isArchived: true).isClosed, isTrue);
    });

    test('remainingMonthsFor accounts for day of month', () {
      final loan = makeLoan(startDate: DateTime(2026, 3, 25), termMonths: 12);
      expect(LoanCalculator.remainingMonthsFor(loan, DateTime(2026, 4, 1)), 12);
      expect(
        LoanCalculator.remainingMonthsFor(loan, DateTime(2026, 4, 25)),
        11,
      );
    });

    test('personalDebt with positive rate includes interest in schedule', () {
      final debt = makeLoan(
        type: LoanType.personalDebt,
        principal: 12000,
        remaining: 12000,
        rate: 10,
        termMonths: 12,
      );
      final summary = LoanCalculator.buildRemainingSchedule(
        debt,
        fromDate: DateTime(2026, 1, 1),
      );
      expect(summary.totalInterest, greaterThan(0));
      expect(summary.entries.length, 12);
    });

    test('previewEarlyRepayment reduceTerm on differentiated saves months', () {
      final loan = makeLoan(
        type: LoanType.differentiated,
        principal: 120000,
        remaining: 120000,
        rate: 12,
        termMonths: 24,
      );
      final preview = LoanCalculator.previewEarlyRepayment(
        loan: loan,
        extraAmount: 30000,
        strategy: EarlyRepaymentStrategy.reduceTerm,
        fromDate: DateTime(2026, 1, 1),
      );
      expect(preview.monthsSaved, greaterThan(0));
      expect(preview.newRemainingMonths, lessThan(24));
      expect(preview.savedInterest, greaterThan(0));
    });

    test('formatInterestRate strips trailing zeros', () {
      expect(LoanCalculator.formatInterestRate(12.0), '12');
      expect(LoanCalculator.formatInterestRate(9.5), '9.5');
      expect(LoanCalculator.formatInterestRate(9.75), '9.75');
    });
  });
}
