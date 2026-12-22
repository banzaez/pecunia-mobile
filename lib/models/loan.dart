import 'package:pecunia/data/sql/sql_table_loans.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/util/sql_fun.dart';

enum LoanType {
  annuity,
  differentiated,
  creditCard,
  personalDebt;

  static LoanType fromName(String? value) => LoanType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => LoanType.annuity,
  );
}

enum EarlyRepaymentStrategy {
  reduceTerm,
  reducePayment;

  static EarlyRepaymentStrategy? fromName(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final e in EarlyRepaymentStrategy.values) {
      if (e.name == value) return e;
    }
    return null;
  }
}

class Loan {
  static const Currency defaultCurrency = Currency(
    code: 'USD',
    name: 'United States Dollar',
    symbol: '\$',
    flag: '🇺🇸',
  );

  const Loan({
    this.id = 0,
    required this.name,
    this.lender = '',
    required this.type,
    required this.currency,
    required this.principalAmount,
    required this.remainingPrincipal,
    this.interestRate = 0.0,
    this.termMonths = 12,
    required this.startDate,
    this.paymentDay = 1,
    this.walletId,
    this.creditLimit,
    this.gracePeriodDays,
    this.graceEndDate,
    this.isOwedToMe = false,
    this.isArchived = false,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String lender;
  final LoanType type;
  final Currency currency;
  final double principalAmount;
  final double remainingPrincipal;
  final double interestRate;
  final int termMonths;
  final DateTime startDate;
  final int paymentDay;
  final int? walletId;
  final double? creditLimit;
  final int? gracePeriodDays;
  final DateTime? graceEndDate;
  final bool isOwedToMe;
  final bool isArchived;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isClosed => type == LoanType.creditCard
      ? isArchived
      : (isArchived || remainingPrincipal <= 0.005);

  double get paidPrincipal =>
      (principalAmount - remainingPrincipal).clamp(0.0, principalAmount);

  double get progress {
    if (principalAmount <= 0) {
      return remainingPrincipal <= 0.005 ? 1.0 : 0.0;
    }
    return (paidPrincipal / principalAmount).clamp(0.0, 1.0);
  }

  /// Cards track utilization. Other loans track principal repaid.
  double get displayProgress {
    if (type != LoanType.creditCard) return progress;
    final limit = creditLimit ?? principalAmount;
    return limit > 0 ? (remainingPrincipal / limit).clamp(0.0, 1.0) : 0;
  }

  double get availableCredit {
    if (type != LoanType.creditCard) return 0.0;
    final limit = creditLimit ?? principalAmount;
    return (limit - remainingPrincipal).clamp(0.0, double.infinity);
  }

  /// Next scheduled payment date on or after [from] (defaults to today).
  DateTime? nextPaymentDate([DateTime? from]) {
    if (isClosed) return null;
    final ref = from ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);

    if (type == LoanType.creditCard && graceEndDate != null) {
      return DateTime(
        graceEndDate!.year,
        graceEndDate!.month,
        graceEndDate!.day,
      );
    }

    final clampedDay = paymentDay.clamp(1, 31);
    DateTime candidateForMonth(int year, int month) {
      final maxDay = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, clampedDay > maxDay ? maxDay : clampedDay);
    }

    final thisMonth = candidateForMonth(today.year, today.month);
    if (!thisMonth.isBefore(today)) return thisMonth;

    final nextMonth = today.month == 12 ? 1 : today.month + 1;
    final nextYear = today.month == 12 ? today.year + 1 : today.year;
    return candidateForMonth(nextYear, nextMonth);
  }

  int daysUntilNextPayment([DateTime? from]) {
    final next = nextPaymentDate(from);
    if (next == null) return 9999;
    final ref = from ?? DateTime.now();
    // Compare calendar days even across daylight saving changes.
    final today = DateTime.utc(ref.year, ref.month, ref.day);
    return DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(today).inDays;
  }

  Loan copyWith({
    int? id,
    String? name,
    String? lender,
    LoanType? type,
    Currency? currency,
    double? principalAmount,
    double? remainingPrincipal,
    double? interestRate,
    int? termMonths,
    DateTime? startDate,
    int? paymentDay,
    int? walletId,
    bool clearWalletId = false,
    double? creditLimit,
    bool clearCreditLimit = false,
    int? gracePeriodDays,
    bool clearGracePeriodDays = false,
    DateTime? graceEndDate,
    bool clearGraceEndDate = false,
    bool? isOwedToMe,
    bool? isArchived,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Loan(
    id: id ?? this.id,
    name: name ?? this.name,
    lender: lender ?? this.lender,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    principalAmount: principalAmount ?? this.principalAmount,
    remainingPrincipal: remainingPrincipal ?? this.remainingPrincipal,
    interestRate: interestRate ?? this.interestRate,
    termMonths: termMonths ?? this.termMonths,
    startDate: startDate ?? this.startDate,
    paymentDay: paymentDay ?? this.paymentDay,
    walletId: clearWalletId ? null : (walletId ?? this.walletId),
    creditLimit: clearCreditLimit ? null : (creditLimit ?? this.creditLimit),
    gracePeriodDays: clearGracePeriodDays
        ? null
        : (gracePeriodDays ?? this.gracePeriodDays),
    graceEndDate: clearGraceEndDate
        ? null
        : (graceEndDate ?? this.graceEndDate),
    isOwedToMe: isOwedToMe ?? this.isOwedToMe,
    isArchived: isArchived ?? this.isArchived,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toSql() => {
    if (id > 0) SQLTableLoans.columnId: id,
    SQLTableLoans.columnName: name,
    SQLTableLoans.columnLender: lender,
    SQLTableLoans.columnType: type.name,
    SQLTableLoans.columnCurrency: fromCurrency(currency),
    SQLTableLoans.columnPrincipalAmount: principalAmount,
    SQLTableLoans.columnRemainingPrincipal: remainingPrincipal,
    SQLTableLoans.columnInterestRate: interestRate,
    SQLTableLoans.columnTermMonths: termMonths,
    SQLTableLoans.columnStartDate: startDate.toIso8601String(),
    SQLTableLoans.columnPaymentDay: paymentDay,
    SQLTableLoans.columnWalletId: walletId,
    SQLTableLoans.columnCreditLimit: creditLimit,
    SQLTableLoans.columnGracePeriodDays: gracePeriodDays,
    SQLTableLoans.columnGraceEndDate: graceEndDate?.toIso8601String(),
    SQLTableLoans.columnIsOwedToMe: isOwedToMe ? 1 : 0,
    SQLTableLoans.columnIsArchived: isArchived ? 1 : 0,
    SQLTableLoans.columnNotes: notes,
    SQLTableLoans.columnCreatedAt: createdAt.toIso8601String(),
    SQLTableLoans.columnUpdatedAt: updatedAt.toIso8601String(),
  };

  factory Loan.fromSql(Map<String, dynamic> row) => Loan(
    id: (row[SQLTableLoans.columnId] as num?)?.toInt() ?? 0,
    name: (row[SQLTableLoans.columnName] as String?) ?? '',
    lender: (row[SQLTableLoans.columnLender] as String?) ?? '',
    type: LoanType.fromName(row[SQLTableLoans.columnType] as String?),
    currency:
        toCurrency((row[SQLTableLoans.columnCurrency] as String?) ?? 'USD') ??
        defaultCurrency,
    principalAmount:
        (row[SQLTableLoans.columnPrincipalAmount] as num?)?.toDouble() ?? 0.0,
    remainingPrincipal:
        (row[SQLTableLoans.columnRemainingPrincipal] as num?)?.toDouble() ??
        0.0,
    interestRate:
        (row[SQLTableLoans.columnInterestRate] as num?)?.toDouble() ?? 0.0,
    termMonths: (row[SQLTableLoans.columnTermMonths] as num?)?.toInt() ?? 12,
    startDate:
        DateTime.tryParse(
          (row[SQLTableLoans.columnStartDate] as String?) ?? '',
        ) ??
        DateTime.now(),
    paymentDay: (row[SQLTableLoans.columnPaymentDay] as num?)?.toInt() ?? 1,
    walletId: (row[SQLTableLoans.columnWalletId] as num?)?.toInt(),
    creditLimit: (row[SQLTableLoans.columnCreditLimit] as num?)?.toDouble(),
    gracePeriodDays: (row[SQLTableLoans.columnGracePeriodDays] as num?)
        ?.toInt(),
    graceEndDate: DateTime.tryParse(
      (row[SQLTableLoans.columnGraceEndDate] as String?) ?? '',
    ),
    isOwedToMe:
        ((row[SQLTableLoans.columnIsOwedToMe] as num?)?.toInt() ?? 0) == 1,
    isArchived:
        ((row[SQLTableLoans.columnIsArchived] as num?)?.toInt() ?? 0) == 1,
    notes: (row[SQLTableLoans.columnNotes] as String?) ?? '',
    createdAt:
        DateTime.tryParse(
          (row[SQLTableLoans.columnCreatedAt] as String?) ?? '',
        ) ??
        DateTime.now(),
    updatedAt:
        DateTime.tryParse(
          (row[SQLTableLoans.columnUpdatedAt] as String?) ?? '',
        ) ??
        DateTime.now(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Loan &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          lender == other.lender &&
          type == other.type &&
          currency.code == other.currency.code &&
          principalAmount == other.principalAmount &&
          remainingPrincipal == other.remainingPrincipal &&
          interestRate == other.interestRate &&
          termMonths == other.termMonths &&
          startDate == other.startDate &&
          paymentDay == other.paymentDay &&
          walletId == other.walletId &&
          creditLimit == other.creditLimit &&
          gracePeriodDays == other.gracePeriodDays &&
          graceEndDate == other.graceEndDate &&
          isOwedToMe == other.isOwedToMe &&
          isArchived == other.isArchived &&
          notes == other.notes &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    lender,
    type,
    currency.code,
    principalAmount,
    remainingPrincipal,
    interestRate,
    termMonths,
    startDate,
    paymentDay,
    walletId,
    creditLimit,
    gracePeriodDays,
    graceEndDate,
    isOwedToMe,
    isArchived,
    notes,
    createdAt,
    updatedAt,
  );
}
