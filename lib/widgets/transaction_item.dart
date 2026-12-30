import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/styles/category_colors.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

class TransactionItem extends StatelessWidget {
  const TransactionItem({
    super.key,
    required this.transaction,
    required this.isRoundUp,
    required this.onDelete,
    this.currencySymbol,
    this.confirmBeforeDelete = false,
    this.groupedInCard = false,
    this.showCategoryIcon = true,
    this.showAmount = true,
    this.onRepeat,
    this.showDeleteButton = false,
  });

  final Transaction transaction;
  final bool isRoundUp;
  final Future<bool> Function() onDelete;
  final String? currencySymbol;
  final bool confirmBeforeDelete;
  final bool groupedInCard;
  final bool showCategoryIcon;
  final bool showAmount;
  final VoidCallback? onRepeat;
  final bool showDeleteButton;

  String _formatAmount(bool isIncome) =>
      transaction.amount.abs().formatCurrency(
        currencySymbol,
        roundUp: isRoundUp,
        sign: isIncome ? '+' : '−',
      );

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.amount > 0;
    final amountColor = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);

    final iconColor = CategoryColors.of(context, transaction.category);
    final iconBgColor = CategoryColors.tint(context, iconColor);

    final rowBody = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onLongPress: onRepeat,
        onTap: () =>
            SettingTransaction.setting(context, transaction.type, transaction),
        child: Padding(
          padding: groupedInCard
              ? const EdgeInsets.symmetric(vertical: 12, horizontal: 2)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (showCategoryIcon) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(
                    CategoryIconHelper.getCategoryIcon(transaction.category),
                    color: iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final amount = showAmount
                        ? _formatAmount(isIncome)
                        : '••••';
                    final amountStyle = AppTextStyle.monoMd(color: amountColor);
                    final compact =
                        constraints.maxWidth < 225 ||
                        MediaQuery.textScalerOf(context).scale(14) > 17 ||
                        amount.length > 14;
                    final details = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [_label(context), _subtitle(context)],
                    );
                    final value = FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(amount, style: amountStyle),
                    );
                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details,
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Flexible(child: value),
                              if (!groupedInCard) ...[
                                const SizedBox(width: 8),
                                _date(context),
                              ],
                            ],
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: details),
                        const SizedBox(width: 12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * 0.52,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              value,
                              if (!groupedInCard) ...[
                                const SizedBox(height: 2),
                                _date(context),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (showDeleteButton) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: AppLocalizations.of(context).dialogDeleteDelete,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    final ok = await _confirmDismiss(context);
                    if (!ok) return;
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    Future<bool> swipe(DismissDirection direction) async {
      if (direction == DismissDirection.startToEnd) {
        onRepeat?.call();
        return false;
      }
      return _confirmDismiss(context);
    }

    final repeatBackground = Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(Icons.repeat_rounded, color: AppColors.primary(context)),
      ),
    );
    if (groupedInCard) {
      return Dismissible(
        key: Key(transaction.id.toString()),
        direction: onRepeat == null
            ? DismissDirection.endToStart
            : DismissDirection.horizontal,
        confirmDismiss: swipe,
        onDismissed: (_) {},
        background: repeatBackground,
        secondaryBackground: _deleteBackground(0, verticalMargin: 2),
        child: rowBody,
      );
    }

    const horizontalPadding = 16.0;
    final cardContent = Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: ClipRRect(borderRadius: AppRadius.lgAll, child: rowBody),
    );

    return Dismissible(
      key: Key(transaction.id.toString()),
      direction: onRepeat == null
          ? DismissDirection.endToStart
          : DismissDirection.horizontal,
      confirmDismiss: swipe,
      onDismissed: (_) {},
      background: repeatBackground,
      secondaryBackground: _deleteBackground(horizontalPadding),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 5,
        ),
        child: cardContent,
      ),
    );
  }

  Widget _deleteBackground(
    double horizontalPadding, {
    double verticalMargin = 5,
  }) => Container(
    decoration: BoxDecoration(
      color: AppColors.error,
      borderRadius: AppRadius.mdAll,
    ),
    margin: EdgeInsets.symmetric(
      horizontal: horizontalPadding,
      vertical: verticalMargin,
    ),
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
  );

  Widget _label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryName = transaction.category?.localizedName(l10n) ?? '';
    final subcategoryName = transaction.subcategory?.localizedName(l10n);
    final titleColor = AppColors.onSurface(context);

    if (categoryName.isEmpty) {
      return Text(
        transaction.amount > 0 ? l10n.tranItemIncome : l10n.tranItemExpense,
        style: AppTextStyle.titleMd(color: titleColor),
      );
    }

    return Text(
      subcategoryName ?? categoryName,
      style: AppTextStyle.titleMd(color: titleColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _subtitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryName = transaction.category?.localizedName(l10n) ?? '';
    final hasSubcategory =
        transaction.subcategory != null && categoryName.isNotEmpty;
    final parts = <String>[
      if (hasSubcategory) categoryName,
      if (transaction.description.isNotEmpty) transaction.description,
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        parts.join(' · '),
        style: AppTextStyle.bodySm(color: AppColors.onSurfaceVariant(context)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _date(BuildContext context) {
    final style = AppTextStyle.bodySm(
      color: AppColors.onSurfaceVariant(context),
    ).copyWith(fontFeatures: AppTextStyle.tabularFigures);
    if (transaction.createdAt.isToday || transaction.createdAt.isYesterday) {
      return Text(
        TimeOfDay.fromDateTime(transaction.createdAt).format(context),
        style: style,
      );
    }
    return Text(
      MaterialLocalizations.of(context)
          .formatCompactDate(transaction.createdAt),
      style: style,
    );
  }

  Future<bool> _confirmDismiss(BuildContext context) async {
    if (confirmBeforeDelete) {
      final confirmed = await showConfirmDeleteDialog(context);
      if (!confirmed) return false;
    }
    AppHaptics.medium();
    return onDelete();
  }
}
