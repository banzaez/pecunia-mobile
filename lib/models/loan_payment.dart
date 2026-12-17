import 'package:pecunia/data/sql/sql_table_loans.dart';
import 'package:pecunia/models/loan.dart';

class LoanPayment {
  const LoanPayment({
    this.id = 0,
    required this.loanId,
    required this.totalAmount,
    required this.principalPart,
    required this.interestPart,
    this.isEarlyRepayment = false,
    this.strategy,
    this.walletId,
    this.transactionId,
    required this.paymentDate,
    this.note = '',
  });

  final int id;
  final int loanId;
  final double totalAmount;
  final double principalPart;
  final double interestPart;
  final bool isEarlyRepayment;
  final EarlyRepaymentStrategy? strategy;
  final int? walletId;
  final int? transactionId;
  final DateTime paymentDate;
  final String note;

  Map<String, dynamic> toSql() => {
    if (id > 0) SQLTableLoans.columnPaymentId: id,
    SQLTableLoans.columnLoanId: loanId,
    SQLTableLoans.columnTotalAmount: totalAmount,
    SQLTableLoans.columnPrincipalPart: principalPart,
    SQLTableLoans.columnInterestPart: interestPart,
    SQLTableLoans.columnIsEarlyRepayment: isEarlyRepayment ? 1 : 0,
    SQLTableLoans.columnStrategy: strategy?.name,
    SQLTableLoans.columnPaymentWalletId: walletId,
    SQLTableLoans.columnTransactionId: transactionId,
    SQLTableLoans.columnPaymentDate: paymentDate.toIso8601String(),
    SQLTableLoans.columnNote: note,
  };

  factory LoanPayment.fromSql(Map<String, dynamic> row) => LoanPayment(
    id: (row[SQLTableLoans.columnPaymentId] as num?)?.toInt() ?? 0,
    loanId: (row[SQLTableLoans.columnLoanId] as num?)?.toInt() ?? 0,
    totalAmount:
        (row[SQLTableLoans.columnTotalAmount] as num?)?.toDouble() ?? 0.0,
    principalPart:
        (row[SQLTableLoans.columnPrincipalPart] as num?)?.toDouble() ?? 0.0,
    interestPart:
        (row[SQLTableLoans.columnInterestPart] as num?)?.toDouble() ?? 0.0,
    isEarlyRepayment:
        ((row[SQLTableLoans.columnIsEarlyRepayment] as num?)?.toInt() ?? 0) ==
        1,
    strategy: EarlyRepaymentStrategy.fromName(
      row[SQLTableLoans.columnStrategy] as String?,
    ),
    walletId: (row[SQLTableLoans.columnPaymentWalletId] as num?)?.toInt(),
    transactionId: (row[SQLTableLoans.columnTransactionId] as num?)?.toInt(),
    paymentDate:
        DateTime.tryParse(
          (row[SQLTableLoans.columnPaymentDate] as String?) ?? '',
        ) ??
        DateTime.now(),
    note: (row[SQLTableLoans.columnNote] as String?) ?? '',
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanPayment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          loanId == other.loanId &&
          totalAmount == other.totalAmount &&
          principalPart == other.principalPart &&
          interestPart == other.interestPart &&
          isEarlyRepayment == other.isEarlyRepayment &&
          strategy == other.strategy &&
          walletId == other.walletId &&
          transactionId == other.transactionId &&
          paymentDate == other.paymentDate &&
          note == other.note;

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    totalAmount,
    principalPart,
    interestPart,
    isEarlyRepayment,
    strategy,
    walletId,
    transactionId,
    paymentDate,
    note,
  );
}
