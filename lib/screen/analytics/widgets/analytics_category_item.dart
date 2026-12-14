import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_double.dart';

class AnalyticsCategoryItem extends ConsumerWidget {
  const AnalyticsCategoryItem({
    super.key,
    this.onTap,
    required this.analytics,
    required this.index,
    this.totalSum,
    this.categoryColor,
    this.matchingSubcategories = const [],
  });

  final VoidCallback? onTap;
  final Analytics analytics;
  final int index;
  final double? totalSum;
  final Color? categoryColor;
  final List<Analytics> matchingSubcategories;

  String _formatAmount(
    double amount,
    bool isIncome,
    bool isRoundUp,
    String? currencySymbol,
  ) {
    final absFormatted = amount.abs().formatSumCustom(roundUp: isRoundUp);
    final sign = isIncome ? '+ ' : '- ';
    final sym = currencySymbol;
    if (sym == null || sym.isEmpty) return '$sign$absFormatted';
    if (sym == '\$' || sym == '€' || sym == '£') {
      return '$sign$sym$absFormatted';
    }
    return '$sign$absFormatted $sym';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isIncome = analytics.total > 0;
    final accentColor = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final currencySymbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );
    final hasSubcategories = matchingSubcategories.isNotEmpty;

    final selectedIndex = ref.watch(selectedCategoryIndexProvider);
    final isSelected = selectedIndex == index;

    final displayColor = categoryColor ?? accentColor;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    double percentage = 0.0;
    if (totalSum != null && totalSum! > 0) {
      percentage = (analytics.total.abs() / totalSum!) * 100;
    }

    final cardBgColor = isSelected
        ? displayColor.withValues(alpha: isDark ? 0.12 : 0.06)
        : AppColors.surface(context);

    final borderColor = isSelected
        ? displayColor.withValues(alpha: 0.6)
        : AppColors.cardBorder(context);

    final borderWidth = isSelected ? 1.4 : 1.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: borderWidth),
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
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: Semantics(
            expanded: hasSubcategories ? isSelected : null,
            child: InkWell(
              onTap: () {
                if (!hasSubcategories && onTap != null) {
                  onTap!();
                  return;
                }
                final current = ref.read(selectedCategoryIndexProvider);
                ref
                    .read(selectedCategoryIndexProvider.notifier)
                    .setIndex(current == index ? null : index);
              },
              splashColor: displayColor.withValues(alpha: 0.08),
              highlightColor: displayColor.withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Rounded square category icon
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: displayColor.withValues(
                              alpha: isDark ? 0.18 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: displayColor.withValues(
                                alpha: isDark ? 0.3 : 0.18,
                              ),
                            ),
                          ),
                          child: Icon(
                            CategoryIconHelper.getCategoryIcon(
                              analytics.category,
                            ),
                            color: displayColor,
                            size: 20,
                          ),
                        ),
                        AppSpaces.h12,
                        // Category title & transaction count
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                analytics.category?.localizedName(l10n) ?? "",
                                style: AppTextStyle.text15w600(
                                  color: titleColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.transactionsCount(analytics.count),
                                style: AppTextStyle.text12w400(
                                  color: AppColors.neutralSecondary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppSpaces.h12,
                        // Amount & Percentage
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatAmount(
                                analytics.total,
                                isIncome,
                                isRoundUp,
                                currencySymbol,
                              ),
                              style: AppTextStyle.text15w600(
                                color: accentColor,
                              ),
                            ),
                            if (percentage > 0) ...[
                              const SizedBox(height: 2),
                              Text(
                                "${percentage.toStringAsFixed(1)}%",
                                style: AppTextStyle.text12w400(
                                  color: AppColors.neutralSecondary(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (hasSubcategories) ...[
                          const SizedBox(width: 4),
                          Icon(
                            isSelected
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 20,
                            color: AppColors.neutralMuted(context),
                          ),
                        ],
                        if (onTap != null) ...[
                          const SizedBox(width: 2),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 36,
                            ),
                            tooltip: l10n.transactionsTitle,
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                            ),
                            color: AppColors.neutralMuted(context),
                            onPressed: onTap,
                          ),
                        ],
                      ],
                    ),
                    if (percentage > 0) ...[
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          Container(
                            height: 4,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: (percentage / 100).clamp(0.02, 1.0),
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: displayColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (isSelected && matchingSubcategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        thickness: 0.6,
                        color: AppColors.cardBorder(context),
                      ),
                      const SizedBox(height: 8),
                      ...matchingSubcategories.map((subcat) {
                        final subcatPercentage = analytics.total.abs() > 0
                            ? (subcat.total.abs() / analytics.total.abs()) * 100
                            : 0.0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const SizedBox(width: 4),
                                  Icon(
                                    CategoryIconHelper.getCategoryIcon(
                                      subcat.category,
                                    ),
                                    color: displayColor.withValues(alpha: 0.8),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      subcat.category?.localizedName(l10n) ??
                                          "",
                                      style: AppTextStyle.text12w400(
                                        color: isDark
                                            ? Colors.white70
                                            : const Color(0xFF334155),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    subcat.total.formatSumCustom(
                                      roundUp: isRoundUp,
                                    ),
                                    style: AppTextStyle.text12w600(
                                      color: displayColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${subcatPercentage.toStringAsFixed(0)}%",
                                    style: AppTextStyle.text12w600(
                                      color: AppColors.neutralSecondary(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 2.5,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.06,
                                              )
                                            : Colors.black.withValues(
                                                alpha: 0.05,
                                              ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor:
                                          (subcatPercentage / 100).clamp(
                                            0.02,
                                            1.0,
                                          ),
                                      child: Container(
                                        height: 2.5,
                                        decoration: BoxDecoration(
                                          color: displayColor.withValues(
                                            alpha: 0.75,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
