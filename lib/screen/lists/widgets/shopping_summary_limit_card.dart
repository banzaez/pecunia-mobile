import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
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
    this.items = const [],
  });

  final ShoppingList list;
  final String? currencySymbol;
  final bool roundUp;
  final bool canEditLimit;
  final VoidCallback onSetLimitTap;
  final List<ShoppingListItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChecked = list.hasCheckedAmount;
    final heroAmount = list.heroAmount;
    final progress = list.limitProgress;
    final checkedProgress = list.checkedLimitProgress ?? 0;
    final isExceeded = list.isCheckedLimitExceeded;
    final isPlannedExceeded = !isExceeded && list.isLimitExceeded;
    final isReached = list.isHeroReached;
    final isWarning = list.isHeroWarning;
    final isHeroOver = isExceeded;

    final statusColor = isExceeded
        ? AppColors.errorOnSurface(context)
        : (isPlannedExceeded || isWarning || isReached)
        ? AppColors.warningColor(context)
        : AppColors.primary(context);

    final plan = items.fold<double>(
      0,
      (sum, i) => sum + (i.price ?? 0) * i.quantity,
    );
    final missing = items.where((i) => i.effectivePrice == null).length;
    final estimated =
        missing > 0 ||
        items.any(
          (i) => i.estimated && (!i.isChecked || i.actualPrice == null),
        );
    final delta = list.totalAmount - plan;
    final hasDelta = items.isNotEmpty && delta.abs() >= 0.005;
    final showFooter = missing > 0 || (hasDelta && list.budgetLimit == null);
    final projected = list.limitRemaining - list.limitOverage;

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
                '${estimated ? '≈' : ''}${list.totalAmount.formatCurrency(currencySymbol, roundUp: roundUp)}',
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
            if (isPlannedExceeded)
              ShoppingLimitAlertBanner(
                icon: Icons.warning_amber_rounded,
                text: l10n.shoppingProjectedOverage(
                  list.limitOverage.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                color: AppColors.warningColor(context),
                backgroundColor: AppColors.warningColor(context)
                    .withValues(alpha: 0.14),
              )
            else if (!isExceeded &&
                missing == 0 &&
                hasChecked &&
                list.totalAmount > list.checkedAmount + 0.01)
              Text(
                '${l10n.shoppingAfterAll} · ${estimated ? "≈" : ""}${projected.formatCurrency(currencySymbol, roundUp: roundUp)}',
                style: AppTextStyle.labelMd(
                  color: projected < 0
                      ? AppColors.errorOnSurface(context)
                      : AppColors.onSurface(context),
                ),
              )
            else if (isExceeded)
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
            else if (isWarning && missing == 0)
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
            else if (missing == 0)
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
          if (showFooter) ...[
            const SizedBox(height: 12),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.outlineVariant(context).withValues(alpha: 0.5),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasDelta && missing == 0) ...[
                  _ForecastStat(
                    label: l10n.shopPlan,
                    value: plan.formatCurrency(
                      currencySymbol,
                      roundUp: roundUp,
                    ),
                  ),
                  _ForecastStat(
                    label: l10n.shopForecast,
                    value:
                        '${delta > 0 ? '+' : ''}${delta.formatCurrency(currencySymbol, roundUp: roundUp)}',
                  ),
                ],
                if (missing > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer(context),
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Text(
                      '${l10n.shopMissing} · $missing',
                      style: AppTextStyle.labelSm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ForecastStat extends StatelessWidget {
  const _ForecastStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: AppTextStyle.bodySm(
            color: AppColors.onSurfaceVariant(context),
          ),
        ),
        Text(
          value,
          style: AppTextStyle.labelSm(color: AppColors.onSurface(context))
              .copyWith(fontFeatures: AppTextStyle.tabularFigures),
        ),
      ],
    );
  }
}
