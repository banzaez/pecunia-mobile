import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

String transactionRepeatLabel(AppLocalizations l10n, RecurringFrequency? freq) {
  switch (freq) {
    case null:
      return l10n.tranRepeatNone;
    case RecurringFrequency.weekly:
      return l10n.tranRepeatWeekly;
    case RecurringFrequency.monthly:
      return l10n.tranRepeatMonthly;
  }
}

class TransactionDescriptionCard extends StatelessWidget {
  const TransactionDescriptionCard({
    super.key,
    required this.focusNode,
    required this.controller,
    required this.label,
    required this.textColor,
    required this.onSubmitted,
    this.repeatAction,
  });

  final Widget? repeatAction;
  final FocusNode focusNode;
  final TextEditingController controller;
  final String label;
  final Color textColor;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final note = TextField(
      focusNode: focusNode,
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmitted(),
      style: AppTextStyle.bodyMd(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyle.bodySm(
          color: AppColors.onSurfaceVariant(context),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: LayoutBuilder(
        builder: (context, box) {
          if (repeatAction == null) return note;
          if (box.maxWidth < MediaQuery.textScalerOf(context).scale(310)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [note, repeatAction!],
            );
          }
          return Row(
            children: [
              Expanded(child: note),
              const SizedBox(width: 6),
              Flexible(fit: FlexFit.loose, child: repeatAction!),
            ],
          );
        },
      ),
    );
  }
}

class TransactionCheckoutDeltaNotice extends StatelessWidget {
  const TransactionCheckoutDeltaNotice({
    super.key,
    required this.amountController,
    required this.initialAmount,
    required this.currencySymbol,
  });

  final NumberEditingController amountController;
  final double initialAmount;
  final String? currencySymbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: amountController,
      builder: (context, _) {
        final initial = initialAmount.abs();
        final value = amountController.completeAmount;
        if (initial == 0 || value == null || (initial - value).abs() < 0.005) {
          return const SizedBox.shrink();
        }
        final difference = value - initial;
        return Text(
          '${l10n.shoppingListTotalPlannedValue(initial.formatCurrency(currencySymbol))} · ${difference > 0 ? "+" : ""}${difference.formatCurrency(currencySymbol)}',
          textAlign: TextAlign.center,
        );
      },
    );
  }
}

void showTransactionSavedSnackBar({
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required Transaction transaction,
  required bool showEditAction,
  required GoRouter? router,
}) {
  if (!messenger.mounted) return;
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      content: Text(l10n.uxSaved),
      action: !showEditAction || router == null
          ? null
          : SnackBarAction(
              label: l10n.shoppingListEditAction,
              onPressed: () {
                final ctx = router.routerDelegate.navigatorKey.currentContext;
                if (ctx != null && ctx.mounted) {
                  SettingTransaction.setting(
                    ctx,
                    transaction.type,
                    transaction,
                  );
                }
              },
            ),
    ),
  );
}

RecurringRule recurringRuleFromTransaction({
  required Transaction transaction,
  required int walletId,
  required RecurringFrequency frequency,
}) {
  final category = transaction.category!;
  final rule = RecurringRule(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    walletId: walletId,
    amount: transaction.amount,
    categoryId: category.id,
    subcategoryId: transaction.subcategory?.id,
    description: transaction.description,
    frequency: frequency,
    nextRunDate: DateTime(
      transaction.createdAt.year,
      transaction.createdAt.month,
      transaction.createdAt.day,
    ),
  );
  return rule.copyWith(nextRunDate: rule.advanceDate(rule.nextRunDate));
}
