import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_screen.dart';

abstract final class SettingTransaction {
  static Future<void> setting(
    BuildContext context,
    TransactionType type, [
    Transaction? transaction,
  ]) async {
    await showTransactionFormSheet(
      context,
      type: type,
      transaction: transaction,
    );
  }
}
