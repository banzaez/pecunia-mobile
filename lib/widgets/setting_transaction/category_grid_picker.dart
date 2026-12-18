import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/screen/categories/widgets/category_form_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/category_icon_helper.dart';

/// Responsive category grid for the transaction sheet.
class CategoryGridPicker extends ConsumerWidget {
  const CategoryGridPicker({
    super.key,
    required this.type,
    required this.selectedCategory,
    required this.selectedSubcategory,
    required this.onCategoryChanged,
    required this.onSubcategoryChanged,
    this.onTransferTap,
    this.errorText,
  });

  final TransactionType type;
  final FinanceCategory? selectedCategory;
  final FinanceCategory? selectedSubcategory;
  final ValueChanged<FinanceCategory?> onCategoryChanged;
  final ValueChanged<FinanceCategory?> onSubcategoryChanged;
  final VoidCallback? onTransferTap;
  final String? errorText;

  Color _accentColor(BuildContext context) => type == TransactionType.income
      ? AppColors.incomeOnSurface(context)
      : AppColors.expenseAccent(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoryState = ref.watch(categoryNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeCategories = categoryState.activeCategories(type);
    final resolvedSelected = categoryState.resolveCategory(selectedCategory);

    final categories = [
      ...activeCategories,
      if (resolvedSelected != null &&
          !activeCategories.any((c) => c.id == resolvedSelected.id))
        resolvedSelected,
    ];

    final rawSubcategories = resolvedSelected?.subcategories ?? const [];
    final subcategories = [
      ...rawSubcategories,
      if (selectedSubcategory != null &&
          !rawSubcategories.any((s) => s.id == selectedSubcategory!.id))
        selectedSubcategory!,
    ];
    final canAddSubcategory =
        resolvedSelected != null &&
        resolvedSelected.id != FinanceCategories.transfer.id &&
        !resolvedSelected.isArchived;

    final accent = _accentColor(context);
    final errorColor = AppColors.errorOnSurface(context);

    final tiles = <Widget>[
      for (final item in categories)
        _CategoryTile(
          label: item.localizedName(l10n),
          icon: CategoryIconHelper.getCategoryIcon(item),
          isSelected: resolvedSelected == item,
          accentColor: accent,
          isDark: isDark,
          hasError: errorText != null && resolvedSelected == null,
          onTap: () => onCategoryChanged(item),
        ),
      if (onTransferTap != null)
        _CategoryTile(
          label: l10n.homeButtonTransfer,
          icon: Icons.swap_horiz_rounded,
          isSelected: false,
          accentColor: accent,
          isDark: isDark,
          onTap: onTransferTap!,
        ),
      _CategoryTile(
        label: l10n.categoryAddShort,
        icon: Icons.add_rounded,
        isSelected: false,
        accentColor: accent,
        isDark: isDark,
        isMuted: true,
        onTap: () async {
          final created = await CategoryFormSheet.show(context, type: type);
          if (created != null && context.mounted) {
            onCategoryChanged(created);
          }
        },
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                errorText!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: errorColor),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
            final columns = (constraints.maxWidth / (106 * scale))
                .floor()
                .clamp(1, 4);
            const spacing = 8.0;
            final tileWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final tile in tiles)
                  SizedBox(
                    width: tileWidth,
                    height: 46 + 32 * scale,
                    child: tile,
                  ),
              ],
            );
          },
        ),
        if (subcategories.isNotEmpty || canAddSubcategory) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.08 : 0.06),
              borderRadius: AppRadius.mdAll,
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.25 : 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.subdirectory_arrow_right_rounded,
                      size: 14,
                      color: AppColors.neutralSecondary(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.labelSubcategory,
                      style: AppTextStyle.bodySm(
                        color: AppColors.neutralSecondary(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sub in subcategories)
                      _SubcategoryChip(
                        label: sub.localizedName(l10n),
                        isSelected: selectedSubcategory == sub,
                        accent: accent,
                        isDark: isDark,
                        onTap: () => onSubcategoryChanged(
                          selectedSubcategory == sub ? null : sub,
                        ),
                      ),
                    if (canAddSubcategory)
                      _SubcategoryChip(
                        label: '+ ${l10n.categoriesAddSubcategory}',
                        isSelected: false,
                        accent: accent,
                        isDark: isDark,
                        isAction: true,
                        onTap: () async {
                          final created = await CategoryFormSheet.show(
                            context,
                            type: type,
                            parentId: resolvedSelected.id,
                            parentName: resolvedSelected.localizedName(l10n),
                          );
                          if (created != null && context.mounted) {
                            onSubcategoryChanged(created);
                          }
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
    this.hasError = false,
    this.isMuted = false,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;
  final bool hasError;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final isExpense = accentColor == AppColors.expenseAccent(context);
    final borderColor = hasError
        ? AppColors.errorOnSurface(context)
        : isSelected
        ? AppColors.primary(context)
        : AppColors.outlineVariant(context);

    final bgColor = isSelected
        ? (isExpense
              ? AppColors.expenseContainerColor(context)
              : AppColors.incomeContainerColor(context))
        : AppColors.surfaceContainerLowest(context);

    final iconColor = isSelected
        ? (isExpense
              ? AppColors.onExpenseContainerColor(context)
              : AppColors.onIncomeContainerColor(context))
        : isMuted
        ? AppColors.onSurfaceVariant(context)
        : AppColors.onSurface(context);

    final textColor = isSelected ? iconColor : AppColors.onSurface(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1.0),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: iconColor),
                  const SizedBox(height: 5),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.labelSm(color: textColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubcategoryChip extends StatelessWidget {
  const _SubcategoryChip({
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.isDark,
    required this.onTap,
    this.isAction = false,
  });

  final String label;
  final bool isSelected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;
  final bool isAction;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? accent.withValues(alpha: 0.2)
        : AppColors.surfaceElevated(context);
    final border = isSelected
        ? accent
        : isAction
        ? accent.withValues(alpha: 0.4)
        : AppColors.cardBorder(context);
    final fg = isSelected || isAction
        ? accent
        : AppColors.onSurfaceVariant(context);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.baseAll,
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(label, style: AppTextStyle.labelMd(color: fg)),
        ),
      ),
    );
  }
}
