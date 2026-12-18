import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:go_router/go_router.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/util/app_haptics.dart';

Future<List<Transaction>> deleteTransactionWithUndo(
  BuildContext context,
  WidgetRef ref,
  int id, {
  double bottomMargin = 16,
}) async {
  final loan = await ref.read(sqlProviderProvider).loans.linkedLoan(id);
  if (!context.mounted) return [];
  if (loan != null) {
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${l.rfcLoanPayments} · ${loan.name}'),
        action: SnackBarAction(
          label: l.loanHistoryTab,
          onPressed: () {
            if (context.mounted) context.push('/loans/${loan.id}?tab=history');
          },
        ),
      ),
    );
    return [];
  }
  final present = _prepareTransactionUndo(context, ref, bottomMargin);
  final deleted = await ref
      .read(transactionNotifierProvider.notifier)
      .deleteSQL(id);
  if (deleted.isNotEmpty) present(deleted);
  return deleted;
}

void showTransactionUndoSnackBar(
  BuildContext context,
  WidgetRef ref,
  List<Transaction> deleted, {
  double bottomMargin = 16,
  Future<void> Function(int restoredId)? onRestored,
}) {
  if (deleted.isNotEmpty) {
    _prepareTransactionUndo(context, ref, bottomMargin, onRestored)(deleted);
  }
}

void Function(List<Transaction>) _prepareTransactionUndo(
  BuildContext context,
  WidgetRef ref,
  double bottomMargin, [
  Future<void> Function(int restoredId)? onRestored,
]) {
  final notifier = ref.read(transactionNotifierProvider.notifier);
  final notice = prepareUndoNotice(
    context,
    AppLocalizations.of(context).transactionDeleted,
    bottomMargin: bottomMargin,
  );
  return (deleted) => notice(() async {
    AppHaptics.selection();
    final ids = await notifier.restoreTransactions(deleted);
    if (ids.isEmpty) throw StateError('Restore failed');
    if (onRestored != null) await onRestored(ids.first);
  });
}
