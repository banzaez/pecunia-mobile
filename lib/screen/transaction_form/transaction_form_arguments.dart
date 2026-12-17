import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';

class TransactionFormArguments {
  const TransactionFormArguments({
    required this.type,
    this.transaction,
    this.onCreated,
    this.sourceShoppingListId,
  });

  final TransactionType type;
  final Transaction? transaction;
  final Future<void> Function(int transactionId, Transaction saved)? onCreated;
  final int? sourceShoppingListId;
}
