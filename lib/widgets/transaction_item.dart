import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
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
  });

  final Transaction transaction;
  final bool isRoundUp;
  final Future<bool> Function() onDelete;
  final String? currencySymbol;
  final bool confirmBeforeDelete;

  String _formatAmount(bool isIncome) {
    final absFormatted = transaction.amount.abs().formatSumCustom(
      roundUp: isRoundUp,
    );
    final sign = isIncome ? '+' : '-';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final amountColor = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseOnSurface(context);

    final iconTint = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);
    final iconBgColor = iconTint.withValues(alpha: isDark ? 0.16 : 0.11);
    final iconBorderColor = iconTint.withValues(alpha: isDark ? 0.28 : 0.18);

    final cardBgColor = AppColors.surface(context);
    final borderColor = AppColors.cardBorder(context);
    final chevronColor = AppColors.neutralMuted(context);

    final cardContent = Container(
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => SettingTransaction.setting(
              context,
              transaction.type,
              transaction,
            ),
            splashColor: (isDark ? Colors.white : Colors.black).withValues(
              alpha: 0.04,
            ),
            highlightColor: (isDark ? Colors.white : Colors.black).withValues(
              alpha: 0.02,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: iconBorderColor, width: 1),
                    ),
                    child: Icon(
                      CategoryIconHelper.getCategoryIcon(transaction.category),
                      color: iconTint,
                      size: 20,
                    ),
                  ),
                  AppSpaces.h12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _label(context),
                        if (transaction.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          _description(context),
                        ],
                      ],
                    ),
                  ),
                  AppSpaces.h12,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatAmount(isIncome),
                        style: AppTextStyle.text15w600(color: amountColor),
                      ),
                      const SizedBox(height: 3),
                      _date(context),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: chevronColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    const horizontalPadding = 16.0;

    return Dismissible(
      key: Key(transaction.id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDismiss(context),
      onDismissed: (_) {},
      background: const SizedBox.shrink(),
      secondaryBackground: _deleteBackground(horizontalPadding),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 5,
        ),
        child: cardContent,
      ),
    );
  }

  Widget _deleteBackground(double horizontalPadding) => Container(
    decoration: BoxDecoration(
      color: AppColors.error,
      borderRadius: BorderRadius.circular(16),
    ),
    margin: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 5),
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete_outline, color: Colors.white),
  );

  Widget _label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryName = transaction.category?.localizedName(l10n) ?? "";
    final subcategoryName = transaction.subcategory?.localizedName(l10n);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    if (categoryName.isEmpty) {
      return Text(
        transaction.amount > 0 ? l10n.tranItemIncome : l10n.tranItemExpense,
        style: AppTextStyle.text15w600(color: titleColor),
      );
    }

    return Text(
      "$categoryName${subcategoryName != null ? " · $subcategoryName" : ""}",
      style: AppTextStyle.text15w600(color: titleColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _description(BuildContext context) {
    if (transaction.description.isEmpty) return const SizedBox.shrink();
    return Text(
      transaction.description,
      style: AppTextStyle.text12w400(
        color: AppColors.neutralSecondary(context),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _date(BuildContext context) {
    final style = AppTextStyle.text12w400(
      color: AppColors.neutralMuted(context),
    );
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
