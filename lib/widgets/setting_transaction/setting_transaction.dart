import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';

abstract final class SettingTransaction {
  static Future<void> setting(
    BuildContext context,
    TransactionType type, [
    Transaction? transaction,
  ]) async {
    await context.push<bool>(
      AppRoute.transactionForm.path,
      extra: TransactionFormArguments(
        type: type,
        transaction: transaction,
      ),
    );
  }
}
