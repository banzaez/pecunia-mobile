import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/screen/categories/widgets/category_form_sheet.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/category_icon_helper.dart';

/// 1-tap chip selector for transaction categories and subcategories.
class CategoryChipPicker extends ConsumerWidget {
  const CategoryChipPicker({
    super.key,
    required this.type,
    required this.selectedCategory,
    required this.selectedSubcategory,
    required this.onCategoryChanged,
    required this.onSubcategoryChanged,
    this.errorText,
    this.horizontalPadding = EdgeInsets.zero,
  });

  final TransactionType type;
  final FinanceCategory? selectedCategory;
  final FinanceCategory? selectedSubcategory;
  final ValueChanged<FinanceCategory?> onCategoryChanged;
  final ValueChanged<FinanceCategory?> onSubcategoryChanged;
  final String? errorText;
  final EdgeInsetsGeometry horizontalPadding;

  Color _accentColor(BuildContext context) => type == TransactionType.income
      ? AppColors.incomeOnSurface(context)
      : AppColors.expenseAccent(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoryState = ref.watch(categoryNotifierProvider);

    final activeCategories = categoryState.activeCategories(type);
    final resolvedSelected = categoryState.resolveCategory(selectedCategory);

    // Если редактируется старая транзакция с архивной/скрытой категорией — показываем её,
    // чтобы не потерять контекст выбора.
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

    Widget buildChip(FinanceCategory item) => _CategoryChip(
      label: item.localizedName(l10n),
      icon: CategoryIconHelper.getCategoryIcon(item),
      isSelected: resolvedSelected == item,
      accentColor: accent,
      hasError: errorText != null && resolvedSelected == null,
      onTap: () => onCategoryChanged(item),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: horizontalPadding,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in categories) buildChip(item),
              _AddChip(
                label: l10n.categoriesAdd,
                accentColor: accent,
                onTap: () async {
                  final created = await CategoryFormSheet.show(
                    context,
                    type: type,
                  );
                  if (created != null && context.mounted) {
                    onCategoryChanged(created);
                  }
                },
              ),
            ],
          ),
        ),
        if (subcategories.isNotEmpty || canAddSubcategory) ...[
          const SizedBox(height: 12),
          Padding(
            padding: horizontalPadding,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.06),
                borderRadius: AppBorderStyle.borderRadius,
                border: Border.all(
                  color: accent.withValues(alpha: 0.22),
                  width: 1,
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
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sub in subcategories)
                        _CategoryChip(
                          label: sub.localizedName(l10n),
                          icon: CategoryIconHelper.getCategoryIcon(sub),
                          isSelected: selectedSubcategory == sub,
                          accentColor: accent,
                          compact: true,
                          onTap: () => onSubcategoryChanged(
                            selectedSubcategory == sub ? null : sub,
                          ),
                        ),
                      if (canAddSubcategory)
                        _AddChip(
                          label: l10n.categoriesAddSubcategory,
                          accentColor: accent,
                          compact: true,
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
          ),
        ],
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: horizontalPadding.add(
                const EdgeInsets.only(left: 12, top: 6),
              ),
              child: Text(
                errorText!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: errorColor),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({
    required this.label,
    required this.accentColor,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final Color accentColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorderStyle.borderRadius,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.06),
              borderRadius: AppBorderStyle.borderRadius,
              border: Border.all(
                color: accentColor.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: compact ? 16 : 18,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppTextStyle.bodyMd(color: accentColor).copyWith(
                    fontSize: compact ? 13 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
    this.hasError = false,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;
  final bool hasError;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final borderColor = hasError
        ? AppColors.error
        : isSelected
        ? accentColor
        : AppBorderStyle.borderColor(brightness);
    final backgroundColor = isSelected
        ? accentColor.withValues(alpha: 0.16)
        : AppBorderStyle.fillColor(brightness);
    final foregroundColor = isSelected
        ? accentColor
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorderStyle.borderRadius,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: AppBorderStyle.borderRadius,
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: compact ? 16 : 18, color: foregroundColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyle.bodyMd(color: foregroundColor).copyWith(
                    fontSize: compact ? 13 : 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
