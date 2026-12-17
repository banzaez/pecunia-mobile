import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/util/app_haptics.dart';

/// Shows a floating SnackBar with an Undo action after deleting [deleted]
/// (one row, or both legs of a transfer). Undo restores all of them.
void showTransactionUndoSnackBar(
  BuildContext context,
  WidgetRef ref,
  List<Transaction> deleted, {
  double bottomMargin = 16,
  Future<void> Function(int restoredId)? onRestored,
}) {
  if (deleted.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final txNotifier = ref.read(transactionNotifierProvider.notifier);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.transactionDeleted),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: l10n.undoAction,
        onPressed: () async {
          AppHaptics.selection();
          final restoredIds = await txNotifier.restoreTransactions(deleted);
          if (restoredIds.isNotEmpty && onRestored != null) {
            await onRestored(restoredIds.first);
          }
        },
      ),
    ),
  );
}
