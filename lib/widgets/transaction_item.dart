import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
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
    this.showDeleteButton = false,
  });

  final Transaction transaction;
  final bool isRoundUp;
  final Future<bool> Function() onDelete;
  final String? currencySymbol;
  final bool confirmBeforeDelete;
  final bool groupedInCard;
  final bool showCategoryIcon;
  final bool showDeleteButton;

  String _formatAmount(bool isIncome) {
    final absFormatted = transaction.amount.abs().formatSumCustom(
      roundUp: isRoundUp,
    );
    final sign = isIncome ? '+' : '−';
    final sym = currencySymbol;
    if (sym == null || sym.isEmpty) return '$sign$absFormatted';
    if (sym == '\$' || sym == '€' || sym == '£') {
      return '$sign$sym$absFormatted';
    }
    return '$sign$absFormatted $sym';
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.amount > 0;
    final amountColor = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);

    final iconBgColor = isIncome
        ? AppColors.incomeContainerColor(context)
        : AppColors.expenseContainerColor(context);
    final iconColor = isIncome
        ? AppColors.onIncomeContainerColor(context)
        : AppColors.onExpenseContainerColor(context);

    final rowBody = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => SettingTransaction.setting(
          context,
          transaction.type,
          transaction,
        ),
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
                    borderRadius: BorderRadius.circular(12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _label(context),
                    if (transaction.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      _description(context),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatAmount(isIncome),
                    style: AppTextStyle.monoMd(color: amountColor),
                  ),
                  const SizedBox(height: 2),
                  _date(context),
                ],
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

    if (groupedInCard) {
      return Dismissible(
        key: Key(transaction.id.toString()),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => _confirmDismiss(context),
        onDismissed: (_) {},
        background: const SizedBox.shrink(),
        secondaryBackground: _deleteBackground(0, verticalMargin: 2),
        child: rowBody,
      );
    }

    const horizontalPadding = 16.0;
    final cardContent = Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: rowBody,
      ),
    );

    return Dismissible(
      key: Key(transaction.id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDismiss(context),
      onDismissed: (_) {},
      background: const SizedBox.shrink(),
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
  }) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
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
      '$categoryName${subcategoryName != null ? ' · $subcategoryName' : ''}',
      style: AppTextStyle.titleMd(color: titleColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _description(BuildContext context) {
    if (transaction.description.isEmpty) return const SizedBox.shrink();
    return Text(
      transaction.description,
      style: AppTextStyle.bodySm(
        color: AppColors.onSurfaceVariant(context),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _date(BuildContext context) {
    final style = AppTextStyle.bodySm(
      color: AppColors.onSurfaceVariant(context),
    ).copyWith(fontFeatures: AppTextStyle.tabularFigures);
    if (transaction.createdAt.isToday || transaction.createdAt.isYesterday) {
      return Text(transaction.createdAt.formatHourMin, style: style);
    }
    return Text(transaction.createdAt.formatDDMMYYYY, style: style);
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
