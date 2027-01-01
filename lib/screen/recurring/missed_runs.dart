import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/util/ext_double.dart';

/// Cancel leaves the schedule untouched. Today is due, not missed.
Future<RecurringRule?> confirmMissedRuns(
  BuildContext context,
  RecurringRule rule,
  String? symbol,
) async {
  if (rule.isPaused) return rule;
  final missed = rule.missedBefore(DateTime.now());
  if (missed.count == 0) return rule;
  final l = AppLocalizations.of(context);
  final date = MaterialLocalizations.of(context).formatMediumDate;
  final amount = (rule.amount.abs() * missed.count).formatCurrency(
    symbol,
    sign: rule.amount < 0 ? '−' : '+',
  );
  return showDialog<RecurringRule>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.missedTransactions),
      content: Text(
        '${date(rule.nextRunDate)} · ${l.transactionsCount(missed.count)}\n$amount\n\n${l.recurringNextRun(date(missed.next))}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, rule),
          child: Text('${l.categoryAddShort} · $amount'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(ctx, rule.copyWith(nextRunDate: missed.next)),
          child: Text(l.uxSkip),
        ),
      ],
    ),
  );
}
