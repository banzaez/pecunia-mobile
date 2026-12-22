import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';

class ShoppingStickySummaryStrip extends StatelessWidget {
  const ShoppingStickySummaryStrip({
    super.key,
    required this.list,
    required this.currencySymbol,
    required this.roundUp,
  });

  final ShoppingList list;
  final String? currencySymbol;
  final bool roundUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChecked = list.hasCheckedAmount;
    final heroAmount = list.heroAmount;
    final isExceeded = list.isCheckedLimitExceeded;
    final isWarning =
        list.isLimitExceeded || list.isHeroWarning || list.isHeroReached;
    final isHeroOver = isExceeded;
    final statusColor = isExceeded
        ? AppColors.errorOnSurface(context)
        : isWarning
        ? AppColors.warningColor(context)
        : AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      hasChecked
                          ? l10n.shoppingListCheckedTotalLabel
                          : l10n.shoppingListPlannedTotalLabel,
                      style: AppTextStyle.labelSm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    Text(
                      heroAmount.formatCurrency(
                        currencySymbol,
                        roundUp: roundUp,
                      ),
                      style: AppTextStyle.monoMd(
                        color: isHeroOver
                            ? AppColors.errorOnSurface(context)
                            : AppColors.onSurface(context),
                      ),
                    ),
                    if (list.budgetLimit != null) ...[
                      Text(
                        ' / ${list.budgetLimit!.formatCurrency(currencySymbol, roundUp: roundUp)}',
                        style: AppTextStyle.labelSm(color: statusColor),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${list.checkedCount}/${list.totalCount}',
                style: AppTextStyle.labelMd(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
            ],
          ),
          if (list.limitProgress != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: AppRadius.fullAll,
              child: SizedBox(
                height: 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: AppColors.surfaceContainer(context)),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: list.limitProgress!.clamp(0.0, 1.0),
                      child: ColoredBox(
                        color: statusColor.withValues(alpha: 0.30),
                      ),
                    ),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (list.checkedLimitProgress ?? 0).clamp(
                        0.0,
                        1.0,
                      ),
                      child: ColoredBox(color: statusColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
