import 'package:pecunia/util/app_snackbars.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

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
  ) => amount.abs().formatCurrency(
    currencySymbol,
    roundUp: isRoundUp,
    sign: isIncome ? '+ ' : '- ',
  );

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
    final period = ref.watch(analyticsNotifierProvider.select((s) => s.period));
    final customRange = ref.watch(
      analyticsNotifierProvider.select((s) => s.customRange),
    );
    final isMonthlyPeriod = period == DateType.month && customRange == null;
    final categoryId = analytics.category?.id;
    final budgetLimit =
        (!isIncome && isMonthlyPeriod && categoryId != null && categoryId > 0)
        ? ref.watch(budgetNotifierProvider.select((b) => b[categoryId]))
        : null;
    final canSetBudget =
        !isIncome && isMonthlyPeriod && categoryId != null && categoryId > 0;

    final displayColor = categoryColor ?? accentColor;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = AppColors.onSurface(context);

    double percentage = 0.0;
    if (totalSum != null && totalSum! > 0) {
      percentage = (analytics.total.abs() / totalSum!) * 100;
    }

    final cardBgColor = AppColors.surfaceContainerLowest(context);
    final borderColor = isSelected
        ? AppColors.primary(context)
        : AppColors.outlineVariant(context);
    final borderWidth = isSelected ? 1.5 : 1.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Material(
          color: Colors.transparent,
          child: Semantics(
            expanded: hasSubcategories ? isSelected : null,
            child: InkWell(
              onLongPress: canSetBudget
                  ? () {
                      AppHaptics.medium();
                      _showBudgetDialog(
                        context,
                        ref,
                        categoryId,
                        analytics.category?.localizedName(l10n) ?? '',
                        budgetLimit,
                        currencySymbol,
                      );
                    }
                  : null,
              onTap: () {
                if (!hasSubcategories && onTap != null) {
                  onTap!();
                  return;
                }
                AppHaptics.selection();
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
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isIncome
                                ? AppColors.incomeContainerColor(context)
                                : AppColors.expenseContainerColor(context),
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: Icon(
                            CategoryIconHelper.getCategoryIcon(
                              analytics.category,
                            ),
                            color: isIncome
                                ? AppColors.onIncomeContainerColor(context)
                                : AppColors.onExpenseContainerColor(context),
                            size: 20,
                          ),
                        ),
                        AppSpaces.h12,
                        // Category title & percentage pill + transaction count
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      analytics.category?.localizedName(l10n) ??
                                          '',
                                      style: AppTextStyle.titleMd(
                                        color: titleColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (percentage > 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceContainer(
                                          context,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          9999,
                                        ),
                                      ),
                                      child: Text(
                                        '${percentage.round()}%',
                                        style:
                                            AppTextStyle.labelSm(
                                              color: AppColors.onSurfaceVariant(
                                                context,
                                              ),
                                            ).copyWith(
                                              fontFeatures:
                                                  AppTextStyle.tabularFigures,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.transactionsCount(analytics.count),
                                style: AppTextStyle.bodySm(
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppSpaces.h12,
                        // Amount in IBM Plex Mono
                        Text(
                          _formatAmount(
                            analytics.total,
                            isIncome,
                            isRoundUp,
                            currencySymbol,
                          ),
                          style: AppTextStyle.monoMd(color: accentColor),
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
                    if (budgetLimit != null && budgetLimit > 0) ...[
                      const SizedBox(height: 10),
                      _BudgetProgressRow(
                        spent: analytics.total.abs(),
                        limit: budgetLimit,
                        isRoundUp: isRoundUp,
                        currencySymbol: currencySymbol,
                        isDark: isDark,
                      ),
                    ] else if (percentage > 0) ...[
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          Container(
                            height: 6,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer(context),
                              borderRadius: AppRadius.fullAll,
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: (percentage / 100).clamp(0.02, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: displayColor,
                                borderRadius: AppRadius.fullAll,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: (isSelected && matchingSubcategories.isNotEmpty)
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 12),
                                Divider(
                                  height: 1,
                                  thickness: 0.6,
                                  color: AppColors.cardBorder(context),
                                ),
                                const SizedBox(height: 8),
                                ...matchingSubcategories.map((subcat) {
                                  final subcatPercentage =
                                      analytics.total.abs() > 0
                                      ? (subcat.total.abs() /
                                                analytics.total.abs()) *
                                            100
                                      : 0.0;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const SizedBox(width: 4),
                                            Icon(
                                              CategoryIconHelper.getCategoryIcon(
                                                subcat.category,
                                              ),
                                              color: displayColor.withValues(
                                                alpha: 0.8,
                                              ),
                                              size: 14,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                subcat.category?.localizedName(
                                                      l10n,
                                                    ) ??
                                                    "",
                                                style: AppTextStyle.bodySm(
                                                  color:
                                                      AppColors.onSurfaceVariant(
                                                        context,
                                                      ),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              _formatAmount(
                                                subcat.total,
                                                subcat.total > 0,
                                                isRoundUp,
                                                currencySymbol,
                                              ),
                                              style: AppTextStyle.labelMd(
                                                color: displayColor,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              "${subcatPercentage.toStringAsFixed(0)}%",
                                              style: AppTextStyle.labelMd(
                                                color:
                                                    AppColors.neutralSecondary(
                                                      context,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 4,
                                          ),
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
                                                  borderRadius: AppRadius.xsAll,
                                                ),
                                              ),
                                              FractionallySizedBox(
                                                widthFactor:
                                                    (subcatPercentage / 100)
                                                        .clamp(0.02, 1.0),
                                                child: Container(
                                                  height: 2.5,
                                                  decoration: BoxDecoration(
                                                    color: displayColor
                                                        .withValues(
                                                          alpha: 0.75,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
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
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showBudgetDialog(
    BuildContext context,
    WidgetRef ref,
    int categoryId,
    String categoryName,
    double? currentLimit,
    String? currencySymbol,
  ) async {
    final l10n = AppLocalizations.of(context);
    final budgetNotifier = ref.read(budgetNotifierProvider.notifier);
    final controller = NumberEditingController()..number = currentLimit;
    final result = await showDialog<double?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.budgetDialogTitle(categoryName)),
        content: NumberField(
          controller: controller,
          autofocus: true,
          hintText: '0.00',
          suffixText: currencySymbol,
          labelText: l10n.budgetMonthlyLimit,
        ),
        actions: [
          if (currentLimit != null)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(0.0),
              child: Text(
                l10n.budgetClear,
                style: TextStyle(
                  color: AppColors.errorOnSurface(dialogContext),
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(null),
            child: Text(l10n.dialogDeleteCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.number.toDouble()),
            child: Text(l10n.settingWalletButtonSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    if (!context.mounted) return;
    final notice = prepareUndoNotice(
      context,
      '${l10n.undoDeleted} · ${l10n.budgetMonthlyLimit} · $categoryName',
      bottomMargin: 100,
    );
    await budgetNotifier.setBudget(categoryId, result <= 0 ? null : result);
    if (result <= 0 && currentLimit != null && currentLimit > 0) {
      notice(() => budgetNotifier.restoreBudget(categoryId, currentLimit));
    }
  }
}

class _BudgetProgressRow extends StatelessWidget {
  const _BudgetProgressRow({
    required this.spent,
    required this.limit,
    required this.isRoundUp,
    required this.currencySymbol,
    required this.isDark,
  });

  final double spent;
  final double limit;
  final bool isRoundUp;
  final String? currencySymbol;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ratio = (spent / limit).clamp(0.0, 1.5);
    final barColor = ratio > 1.0
        ? AppColors.error
        : ratio >= 0.8
        ? AppColors.warningDark
        : AppColors.income;

    final spentStr = spent.formatSumCustom(roundUp: isRoundUp);
    final limitStr = limit.formatSumCustom(roundUp: isRoundUp);
    final sym = currencySymbol ?? '';
    final label = sym.isEmpty
        ? '$spentStr / $limitStr'
        : '$spentStr / $limitStr $sym';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Container(
              height: 5,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.06),
                borderRadius: AppRadius.xsAll,
              ),
            ),
            FractionallySizedBox(
              widthFactor: ratio.clamp(0.02, 1.0),
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: AppRadius.xsAll,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.right,
          style: AppTextStyle.bodySm(
            color: ratio > 1.0
                ? AppColors.errorOnSurface(context)
                : AppColors.neutralSecondary(context),
          ),
        ),
      ],
    );
  }
}
