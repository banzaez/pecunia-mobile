import 'dart:math' as math;

import 'package:pecunia/models/loan.dart';

typedef RegularPayment = ({double principal, double total});

class LoanScheduleEntry {
  const LoanScheduleEntry({
    required this.monthIndex,
    required this.date,
    required this.payment,
    required this.principalPart,
    required this.interestPart,
    required this.remainingPrincipal,
  });

  final int monthIndex;
  final DateTime date;
  final double payment;
  final double principalPart;
  final double interestPart;
  final double remainingPrincipal;
}

class LoanScheduleSummary {
  const LoanScheduleSummary({
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalPayment,
    required this.entries,
  });

  final double monthlyPayment;
  final double totalInterest;
  final double totalPayment;
  final List<LoanScheduleEntry> entries;
}

class EarlyRepaymentPreview {
  const EarlyRepaymentPreview({
    required this.savedInterest,
    required this.monthsSaved,
    required this.newMonthlyPayment,
    required this.newRemainingMonths,
    required this.newRemainingPrincipal,
  });

  final double savedInterest;
  final int monthsSaved;
  final double newMonthlyPayment;
  final int newRemainingMonths;
  final double newRemainingPrincipal;
}

abstract final class LoanCalculator {
  /// Standard monthly annuity payment for [principal], [annualRatePercent],
  /// and [months].
  static double calculateAnnuityPayment({
    required double principal,
    required double annualRatePercent,
    required int months,
  }) {
    if (principal <= 0 || months <= 0) return 0.0;
    final monthlyRate = annualRatePercent / 100.0 / 12.0;
    if (monthlyRate <= 0) return principal / months;
    final factor = math.pow(1 + monthlyRate, months).toDouble();
    return principal * (monthlyRate * factor) / (factor - 1);
  }

  /// Formats an interest rate up to 2 decimal places without trailing zeros.
  static String formatInterestRate(double rate) {
    if (rate == rate.truncateToDouble()) {
      return rate.toInt().toString();
    }
    return rate
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// Estimates how many months remain for a loan based on [startDate] and
  /// [termMonths], clamped to [1, termMonths] if the loan is still active.
  static int remainingMonthsFor(Loan loan, [DateTime? asOf]) {
    if (loan.isClosed || loan.termMonths <= 0) return 0;
    final now = asOf ?? DateTime.now();
    final elapsed =
        (now.year - loan.startDate.year) * 12 +
        (now.month - loan.startDate.month) -
        (now.day < loan.startDate.day ? 1 : 0);
    final remaining = loan.termMonths - elapsed.clamp(0, loan.termMonths - 1);
    return remaining.clamp(1, loan.termMonths);
  }

  /// Generates the remaining payment schedule from [loan.remainingPrincipal].
  static LoanScheduleSummary buildRemainingSchedule(
    Loan loan, {
    DateTime? fromDate,
    double? overridePrincipal,
    int? overrideMonths,
    double? fixedMonthlyPayment,
  }) {
    final principal = overridePrincipal ?? loan.remainingPrincipal;
    if (principal <= 0.005 || loan.isArchived) {
      return const LoanScheduleSummary(
        monthlyPayment: 0,
        totalInterest: 0,
        totalPayment: 0,
        entries: [],
      );
    }

    if (loan.type == LoanType.creditCard) {
      final monthlyRate = loan.interestRate / 100.0 / 12.0;
      final minPayment = math.max(principal * 0.05, principal * monthlyRate);
      final interest = principal * monthlyRate;
      return LoanScheduleSummary(
        monthlyPayment: minPayment,
        totalInterest: interest,
        totalPayment: principal + interest,
        entries: const [],
      );
    }

    if (loan.type == LoanType.personalDebt && loan.interestRate <= 0) {
      final months = overrideMonths ?? remainingMonthsFor(loan, fromDate);
      final count = months <= 0 ? 1 : months;
      final monthly = principal / count;
      final firstDate = loan.nextPaymentDate(fromDate) ?? DateTime.now();
      final entries = <LoanScheduleEntry>[];
      var rem = principal;
      for (var i = 0; i < count; i++) {
        final part = i == count - 1 ? rem : monthly;
        rem = (rem - part).clamp(0.0, double.infinity);
        entries.add(
          LoanScheduleEntry(
            monthIndex: i + 1,
            date: _addMonths(firstDate, i, loan.paymentDay),
            payment: part,
            principalPart: part,
            interestPart: 0,
            remainingPrincipal: rem,
          ),
        );
      }
      return LoanScheduleSummary(
        monthlyPayment: monthly,
        totalInterest: 0,
        totalPayment: principal,
        entries: entries,
      );
    }

    final months = overrideMonths ?? remainingMonthsFor(loan, fromDate);
    if (months <= 0) {
      return const LoanScheduleSummary(
        monthlyPayment: 0,
        totalInterest: 0,
        totalPayment: 0,
        entries: [],
      );
    }

    final monthlyRate = loan.interestRate / 100.0 / 12.0;
    final firstDate = loan.nextPaymentDate(fromDate) ?? DateTime.now();
    final entries = <LoanScheduleEntry>[];
    var rem = principal;
    var totalInterest = 0.0;
    var totalPayment = 0.0;

    if (loan.type == LoanType.differentiated) {
      final principalPart = principal / months;
      for (var i = 0; i < months && rem > 0.005; i++) {
        final interest = rem * monthlyRate;
        final pPart = i == months - 1 ? rem : math.min(rem, principalPart);
        final payment = pPart + interest;
        rem = (rem - pPart).clamp(0.0, double.infinity);
        totalInterest += interest;
        totalPayment += payment;
        entries.add(
          LoanScheduleEntry(
            monthIndex: i + 1,
            date: _addMonths(firstDate, i, loan.paymentDay),
            payment: payment,
            principalPart: pPart,
            interestPart: interest,
            remainingPrincipal: rem,
          ),
        );
      }
      return LoanScheduleSummary(
        monthlyPayment: entries.isNotEmpty ? entries.first.payment : 0.0,
        totalInterest: totalInterest,
        totalPayment: totalPayment,
        entries: entries,
      );
    }

    // Annuity (with optional fixed payment for reduce-term simulation)
    final paymentTarget =
        fixedMonthlyPayment ??
        calculateAnnuityPayment(
          principal: principal,
          annualRatePercent: loan.interestRate,
          months: months,
        );

    final maxIterations = fixedMonthlyPayment != null ? 600 : months;
    for (var i = 0; i < maxIterations && rem > 0.005; i++) {
      final interest = rem * monthlyRate;
      double pPart;
      double payment;
      if (fixedMonthlyPayment == null && i == months - 1) {
        pPart = rem;
        payment = pPart + interest;
      } else {
        payment = paymentTarget;
        pPart = payment - interest;
        if (pPart <= 0) {
          // Payment doesn't cover interest; avoid infinite loop
          pPart = rem;
          payment = pPart + interest;
        } else if (pPart > rem) {
          pPart = rem;
          payment = pPart + interest;
        }
      }
      rem = (rem - pPart).clamp(0.0, double.infinity);
      totalInterest += interest;
      totalPayment += payment;
      entries.add(
        LoanScheduleEntry(
          monthIndex: i + 1,
          date: _addMonths(firstDate, i, loan.paymentDay),
          payment: payment,
          principalPart: pPart,
          interestPart: interest,
          remainingPrincipal: rem,
        ),
      );
    }

    return LoanScheduleSummary(
      monthlyPayment: entries.isNotEmpty ? entries.first.payment : 0.0,
      totalInterest: totalInterest,
      totalPayment: totalPayment,
      entries: entries,
    );
  }

  /// Splits the next regular payment into (principalPart, interestPart, total).
  static ({double total, double principal, double interest}) nextPaymentSplit(
    Loan loan, {
    DateTime? fromDate,
    RegularPayment? applied,
  }) {
    final now = fromDate ?? DateTime.now();
    final due = loan.nextPaymentDate(now);
    if (applied != null && due?.year == now.year && due?.month == now.month) {
      // Reconstruct the original instalment before subtracting what was paid.
      final principal = loan.remainingPrincipal + applied.principal;
      final original = nextPaymentSplit(
        loan.copyWith(remainingPrincipal: principal),
        fromDate: now,
      );
      final cents =
          (original.total * 100).round() - (applied.total * 100).round();
      if (cents <= 0) return (total: 0, principal: 0, interest: 0);
      final total = cents / 100;
      final interest = (original.interest - (applied.total - applied.principal))
          .clamp(0.0, total);
      return (total: total, principal: total - interest, interest: interest);
    }
    final schedule = buildRemainingSchedule(loan, fromDate: now);
    if (schedule.entries.isNotEmpty) {
      final first = schedule.entries.first;
      return (
        total: first.payment,
        principal: first.principalPart,
        interest: first.interestPart,
      );
    }
    if (loan.type == LoanType.creditCard) {
      final monthlyRate = loan.interestRate / 100.0 / 12.0;
      final interest = loan.remainingPrincipal * monthlyRate;
      final total = schedule.monthlyPayment;
      final principal = (total - interest).clamp(0.0, loan.remainingPrincipal);
      return (total: total, principal: principal, interest: interest);
    }
    return (total: 0, principal: 0, interest: 0);
  }

  /// Simulates an early principal repayment of [extraAmount] with [strategy].
  static EarlyRepaymentPreview previewEarlyRepayment({
    required Loan loan,
    required double extraAmount,
    required EarlyRepaymentStrategy strategy,
    DateTime? fromDate,
  }) {
    final clampedExtra = extraAmount.clamp(0.0, loan.remainingPrincipal);
    final newRem = (loan.remainingPrincipal - clampedExtra).clamp(
      0.0,
      double.infinity,
    );
    final currentSchedule = buildRemainingSchedule(loan, fromDate: fromDate);
    if (newRem <= 0.005) {
      return EarlyRepaymentPreview(
        savedInterest: currentSchedule.totalInterest,
        monthsSaved: currentSchedule.entries.length,
        newMonthlyPayment: 0,
        newRemainingMonths: 0,
        newRemainingPrincipal: 0,
      );
    }

    final currentMonths = currentSchedule.entries.length;
    final currentMonthly = currentSchedule.monthlyPayment;

    final newSchedule = switch (strategy) {
      EarlyRepaymentStrategy.reducePayment => buildRemainingSchedule(
        loan,
        fromDate: fromDate,
        overridePrincipal: newRem,
        overrideMonths: currentMonths > 0 ? currentMonths : 1,
      ),
      EarlyRepaymentStrategy.reduceTerm => () {
        if (loan.type == LoanType.annuity ||
            (loan.type == LoanType.personalDebt && loan.interestRate > 0)) {
          return buildRemainingSchedule(
            loan,
            fromDate: fromDate,
            overridePrincipal: newRem,
            fixedMonthlyPayment: currentMonthly > 0 ? currentMonthly : null,
          );
        }
        final oldPrincipalPart = currentMonths > 0
            ? loan.remainingPrincipal / currentMonths
            : newRem;
        final newMonths = oldPrincipalPart > 0
            ? (newRem / oldPrincipalPart).ceil().clamp(
                1,
                currentMonths > 0 ? currentMonths : 1,
              )
            : 1;
        return buildRemainingSchedule(
          loan,
          fromDate: fromDate,
          overridePrincipal: newRem,
          overrideMonths: newMonths,
        );
      }(),
    };

    final savedInterest =
        (currentSchedule.totalInterest - newSchedule.totalInterest).clamp(
          0.0,
          double.infinity,
        );
    final monthsSaved = (currentMonths - newSchedule.entries.length).clamp(
      0,
      currentMonths,
    );

    return EarlyRepaymentPreview(
      savedInterest: savedInterest,
      monthsSaved: monthsSaved,
      newMonthlyPayment: newSchedule.monthlyPayment,
      newRemainingMonths: newSchedule.entries.length,
      newRemainingPrincipal: newRem,
    );
  }

  static DateTime _addMonths(DateTime base, int offset, int preferredDay) {
    final totalMonths = base.year * 12 + (base.month - 1) + offset;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    final maxDay = DateTime(year, month + 1, 0).day;
    final day = preferredDay.clamp(1, maxDay);
    return DateTime(year, month, day);
  }
}
