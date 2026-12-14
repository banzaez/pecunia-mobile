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
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  TransactionType _type = TransactionType.expense;
  bool _showArchived = false;

  Color _accentColor(BuildContext context) => _type == TransactionType.income
      ? AppColors.incomeOnSurface(context)
      : AppColors.expenseAccent(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryState = ref.watch(categoryNotifierProvider);

    listenProviderError(
      ref,
      context,
      provider: categoryNotifierProvider,
      selectError: (state) => (state as CategoryState?)?.error,
      clearError: () =>
          ref.read(categoryNotifierProvider.notifier).clearError(),
    );

    final customRoots = categoryState.customRootCategories(
      _type,
      includeArchived: _showArchived,
    );
    final hasAnyArchived = categoryState.customCategories.any(
      (c) => c.type == _type && c.isArchived,
    );
    final builtIns = categoryState.builtInCategories(
      _type,
      includeArchivedSubcategories: _showArchived,
    );
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final accent = _accentColor(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.categoriesTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
        children: [
          Center(
            child: AppSwitch<TransactionType>(
              onChange: (value) => setState(() => _type = value),
              values: [
                AppSwitchValue(
                  label: l10n.settingTranExpenses,
                  value: TransactionType.expense,
                  color: AppColors.expense,
                ),
                AppSwitchValue(
                  label: l10n.settingTranIncome,
                  value: TransactionType.income,
                  color: AppColors.income,
                ),
              ],
              value: _type,
            ),
          ),
          AppSpaces.v20,
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.categoriesCustomSection,
                    style: AppTextStyle.text14w600(
                      color: AppColors.neutralSecondary(context),
                    ),
                  ),
                ),
              ),
              if (hasAnyArchived)
                TextButton(
                  onPressed: () =>
                      setState(() => _showArchived = !_showArchived),
                  child: Text(
                    l10n.categoriesShowArchived,
                    style: AppTextStyle.text12w600(
                      color: _showArchived
                          ? accent
                          : AppColors.neutralSecondary(context),
                    ),
                  ),
                ),
              TextButton.icon(
                onPressed: () =>
                    CategoryFormSheet.show(context, type: _type),
                icon: Icon(Icons.add_rounded, size: 18, color: accent),
                label: Text(
                  l10n.categoriesAdd,
                  style: AppTextStyle.text12w600(color: accent),
                ),
              ),
            ],
          ),
          AppSpaces.v8,
          if (customRoots.isEmpty)
            _EmptyCustomCard(
              message: l10n.categoriesEmptyCustom,
              onAdd: () => CategoryFormSheet.show(context, type: _type),
              accentColor: accent,
            )
          else
            for (final cat in customRoots) ...[
              _CategoryCard(
                category: cat,
                type: _type,
                accentColor: accent,
                isHidden: false,
                canToggleVisibility: false,
                canAddSubcategory: !cat.isArchived,
                onEdit: () => CategoryFormSheet.show(
                  context,
                  type: _type,
                  existing: cat,
                ),
                onAddSubcategory: () => CategoryFormSheet.show(
                  context,
                  type: _type,
                  parentId: cat.id,
                  parentName: cat.localizedName(l10n),
                ),
                onEditSubcategory: (sub) => CategoryFormSheet.show(
                  context,
                  type: _type,
                  parentId: cat.id,
                  parentName: cat.localizedName(l10n),
                  existing: sub,
                ),
              ),
              AppSpaces.v8,
            ],
          AppSpaces.v20,
          Semantics(
            header: true,
            child: Text(
              l10n.categoriesBuiltInSection,
              style: AppTextStyle.text14w600(
                color: AppColors.neutralSecondary(context),
              ),
            ),
          ),
          AppSpaces.v8,
          for (final cat in builtIns) ...[
            _CategoryCard(
              category: cat,
              type: _type,
              accentColor: accent,
              isHidden: categoryState.isHidden(cat.id),
              canToggleVisibility: cat.id != FinanceCategories.transfer.id,
              canAddSubcategory: cat.id != FinanceCategories.transfer.id,
              onToggleVisibility: () => ref
                  .read(categoryNotifierProvider.notifier)
                  .toggleBuiltInVisibility(cat.id),
              onAddSubcategory: () => CategoryFormSheet.show(
                context,
                type: _type,
                parentId: cat.id,
                parentName: cat.localizedName(l10n),
              ),
              onEditSubcategory: (sub) => CategoryFormSheet.show(
                context,
                type: _type,
                parentId: cat.id,
                parentName: cat.localizedName(l10n),
                existing: sub,
              ),
            ),
            AppSpaces.v8,
          ],
        ],
      ),
    );
  }
}

class _EmptyCustomCard extends StatelessWidget {
  const _EmptyCustomCard({
    required this.message,
    required this.onAdd,
    required this.accentColor,
  });

  final String message;
  final VoidCallback onAdd;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onAdd,
        borderRadius: AppBorderStyle.borderRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: AppBorderStyle.fillColor(brightness),
            borderRadius: AppBorderStyle.borderRadius,
            border: Border.all(color: AppBorderStyle.borderColor(brightness)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline_rounded, size: 18, color: accentColor),
              AppSpaces.h8,
              Flexible(
                child: Text(
                  message,
                  style: AppTextStyle.text14w400(
                    color: AppColors.neutralSecondary(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.type,
    required this.accentColor,
    required this.isHidden,
    required this.canToggleVisibility,
    required this.canAddSubcategory,
    this.onEdit,
    this.onToggleVisibility,
    required this.onAddSubcategory,
    required this.onEditSubcategory,
  });

  final FinanceCategory category;
  final TransactionType type;
  final Color accentColor;
  final bool isHidden;
  final bool canToggleVisibility;
  final bool canAddSubcategory;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleVisibility;
  final VoidCallback onAddSubcategory;
  final ValueChanged<FinanceCategory> onEditSubcategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final dimmed = isHidden || category.isArchived;
    final customSubs = category.subcategories.where((s) => s.isCustom).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppBorderStyle.fillColor(brightness),
        borderRadius: AppBorderStyle.borderRadius,
        border: Border.all(color: AppBorderStyle.borderColor(brightness)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onEdit,
            borderRadius: AppBorderStyle.borderRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Opacity(
                    opacity: dimmed ? 0.45 : 1,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CategoryIconHelper.getCategoryIcon(category),
                        size: 18,
                        color: accentColor,
                      ),
                    ),
                  ),
                  AppSpaces.h12,
                  Expanded(
                    child: Opacity(
                      opacity: dimmed ? 0.5 : 1,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              category.localizedName(l10n),
                              style: AppTextStyle.text14w600(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (category.isArchived) ...[
                            AppSpaces.h8,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.disable.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                l10n.categoriesArchivedBadge,
                                style: AppTextStyle.text10w600(
                                  color: AppColors.neutralSecondary(context),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (canAddSubcategory)
                    IconButton(
                      icon: const Icon(Icons.playlist_add_rounded, size: 20),
                      color: AppColors.neutralSecondary(context),
                      tooltip: l10n.categoriesAddSubcategory,
                      onPressed: onAddSubcategory,
                    ),
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      color: AppColors.neutralSecondary(context),
                      tooltip: l10n.categoriesEdit,
                      onPressed: onEdit,
                    ),
                  if (canToggleVisibility && onToggleVisibility != null)
                    IconButton(
                      tooltip: isHidden
                          ? l10n.categoryShow
                          : l10n.categoryHide,
                      icon: Icon(
                        isHidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      color: isHidden
                          ? AppColors.disable
                          : AppColors.neutralSecondary(context),
                      onPressed: onToggleVisibility,
                    ),
                ],
              ),
            ),
          ),
          if (customSubs.isNotEmpty) ...[
            Divider(
              height: 1,
              thickness: 0.5,
              color: AppBorderStyle.borderColor(brightness),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sub in customSubs)
                      Tooltip(
                        message: l10n.categoriesEditSubcategory,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => onEditSubcategory(sub),
                            borderRadius: BorderRadius.circular(10),
                            child: Opacity(
                              opacity: sub.isArchived ? 0.5 : 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      CategoryIconHelper.getCategoryIcon(sub),
                                      size: 14,
                                      color: accentColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      sub.localizedName(l10n),
                                      style: AppTextStyle.text12w600(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 13,
                                      color: AppColors.neutralSecondary(
                                        context,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (canAddSubcategory)
                      Tooltip(
                        message: l10n.categoriesAddSubcategory,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onAddSubcategory,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppBorderStyle.borderColor(brightness),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    size: 14,
                                    color: accentColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.categoriesAddSubcategory,
                                    style: AppTextStyle.text12w600(
                                      color: AppColors.neutralSecondary(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
