import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transfer/transfer_arguments.dart';

abstract final class SettingTransaction {
  static Future<void> setting(
    BuildContext context,
    TransactionType type, [
    Transaction? transaction,
  ]) async {
    return openForm(
      context,
      TransactionFormArguments(type: type, transaction: transaction),
    );
  }

  static Future<void> openForm(
    BuildContext context,
    TransactionFormArguments args,
  ) async {
    final transaction = args.transaction;
    if (transaction != null && transaction.id > 0) {
      final loan = await ProviderScope.containerOf(
        context,
        listen: false,
      ).read(sqlProviderProvider).loans.linkedLoan(transaction.id);
      if (!context.mounted) return;
      if (loan != null) {
        await context.push('/loans/${loan.id}?tab=history');
        return;
      }
    }
    final groupId = transaction?.transferGroupId;
    if (transaction != null && groupId != null) {
      final pair = await ProviderScope.containerOf(context)
          .read(sqlProviderProvider)
          .transactions
          .selectByTransferGroupId(groupId);
      final from = pair.where((t) => t.amount < 0).firstOrNull;
      final to = pair.where((t) => t.amount > 0).firstOrNull;
      if (from != null && to != null) {
        if (!context.mounted) return;
        await context.push<bool>(
          AppRoute.transfer.path,
          extra: TransferArguments(from: from, to: to),
        );
        return;
      }
    }
    if (!context.mounted) return;
    await context.push<bool>(AppRoute.transactionForm.path, extra: args);
  }
}
