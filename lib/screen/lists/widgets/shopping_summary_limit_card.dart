import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/screen/lists/widgets/shopping_limit_alert_banner.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_card.dart';

class ShoppingSummaryLimitCard extends StatelessWidget {
  const ShoppingSummaryLimitCard({
    super.key,
    required this.list,
    required this.currencySymbol,
    required this.roundUp,
    required this.canEditLimit,
    required this.onSetLimitTap,
  });

  final ShoppingList list;
  final String? currencySymbol;
  final bool roundUp;
  final bool canEditLimit;
  final VoidCallback onSetLimitTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChecked = list.hasCheckedAmount;
    final heroAmount = list.heroAmount;
    final progress = list.limitProgress;
    final checkedProgress = list.checkedLimitProgress ?? 0;
    final isExceeded = list.isHeroExceeded;
    final isReached = list.isHeroReached;
    final isWarning = list.isHeroWarning;
    final isHeroOver = isExceeded;

    final statusColor = isExceeded
        ? AppColors.errorOnSurface(context)
        : (isWarning || isReached)
        ? AppColors.warningColor(context)
        : AppColors.primary(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      radius: AppRadius.xlAll,
      borderColor: isExceeded
          ? AppColors.errorOnSurface(context).withValues(alpha: 0.45)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasChecked
                          ? l10n.shoppingListCheckedTotalLabel
                          : l10n.shoppingListPlannedTotalLabel,
                      style: AppTextStyle.labelMd(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      heroAmount.formatCurrency(
                        currencySymbol,
                        roundUp: roundUp,
                      ),
                      style: AppTextStyle.displayLgMobile(
                        color: isHeroOver
                            ? AppColors.errorOnSurface(context)
                            : AppColors.onSurface(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (list.budgetLimit == null && canEditLimit)
                ActionChip(
                  avatar: Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: AppColors.primary(context),
                  ),
                  label: Text(l10n.shoppingListAddLimitButton),
                  onPressed: onSetLimitTap,
                )
              else if (list.budgetLimit != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.shoppingListLimitLabel,
                      style: AppTextStyle.labelSm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      list.budgetLimit!.formatCurrency(
                        currencySymbol,
                        roundUp: roundUp,
                      ),
                      style: AppTextStyle.monoMd(color: statusColor),
                    ),
                  ],
                ),
            ],
          ),
          if (hasChecked &&
              (list.totalAmount - list.checkedAmount).abs() > 0.01) ...[
            const SizedBox(height: 6),
            Text(
              l10n.shoppingListTotalPlannedValue(
                list.totalAmount.formatCurrency(
                  currencySymbol,
                  roundUp: roundUp,
                ),
              ),
              style: AppTextStyle.bodySm(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: AppRadius.fullAll,
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: AppColors.surfaceContainer(context)),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: ColoredBox(
                        color: statusColor.withValues(alpha: 0.30),
                      ),
                    ),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: checkedProgress.clamp(0.0, 1.0),
                      child: ColoredBox(color: statusColor),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (isExceeded)
              ShoppingLimitAlertBanner(
                icon: Icons.warning_amber_rounded,
                text: l10n.shoppingListLimitExceededBanner(
                  list.heroLimitOverage.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                color: AppColors.errorOnSurface(context),
                backgroundColor: AppColors.errorContainer(context),
              )
            else if (isReached)
              ShoppingLimitAlertBanner(
                icon: Icons.info_outline_rounded,
                text: l10n.shoppingListLimitReachedText,
                color: AppColors.warningColor(context),
                backgroundColor: AppColors.warningColor(context)
                    .withValues(alpha: 0.14),
              )
            else if (isWarning)
              ShoppingLimitAlertBanner(
                icon: Icons.info_outline_rounded,
                text: l10n.shoppingListLimitWarningBanner(
                  (list.heroProgress! * 100).round(),
                  list.heroLimitRemaining.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                color: AppColors.warningColor(context),
                backgroundColor: AppColors.warningColor(context)
                    .withValues(alpha: 0.14),
              )
            else
              Text(
                l10n.shoppingListLimitRemainingText(
                  list.heroLimitRemaining.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                style: AppTextStyle.bodySm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
