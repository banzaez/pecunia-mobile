import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';

class TransactionFormArguments {
  const TransactionFormArguments({
    required this.type,
    this.transaction,
  });

  final TransactionType type;
  final Transaction? transaction;
}
