import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/screen/categories/widgets/category_form_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  TransactionType _type = TransactionType.expense;
  bool _showArchived = false;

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
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final isExpense = _type == TransactionType.expense;

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.categoriesTitle,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: primary,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => CategoryFormSheet.show(context, type: _type),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: onPrimary),
                      const SizedBox(width: 4),
                      Text(
                        l10n.categoryAddShort,
                        style: AppTextStyle.labelMd(color: onPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 116),
              children: [
                AppSwitch<TransactionType>(
                  onChange: (value) => setState(() => _type = value),
                  values: [
                    AppSwitchValue(
                      label: l10n.settingTranExpenses,
                      value: TransactionType.expense,
                    ),
                    AppSwitchValue(
                      label: l10n.settingTranIncome,
                      value: TransactionType.income,
                    ),
                  ],
                  value: _type,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.categoriesCustomSection,
                          style: AppTextStyle.titleLg(
                            color: AppColors.onSurface(context),
                          ),
                        ),
                      ),
                    ),
                    if (hasAnyArchived)
                      Material(
                        color: _showArchived
                            ? AppColors.inverseSurface(context)
                            : AppColors.surfaceContainerLow(context),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () =>
                              setState(() => _showArchived = !_showArchived),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 14,
                                  color: _showArchived
                                      ? AppColors.inverseOnSurface(context)
                                      : AppColors.onSurfaceVariant(context),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  l10n.categoriesShowArchived,
                                  style: AppTextStyle.labelSm(
                                    color: _showArchived
                                        ? AppColors.inverseOnSurface(context)
                                        : AppColors.onSurfaceVariant(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (customRoots.isEmpty)
                  _EmptyCustomCard(
                    message: l10n.categoriesEmptyCustom,
                    onAdd: () => CategoryFormSheet.show(context, type: _type),
                  )
                else
                  for (final cat in customRoots) ...[
                    _CustomCategoryCard(
                      category: cat,
                      isExpense: isExpense,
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
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.categoriesBuiltInSection,
                    style: AppTextStyle.titleLg(
                      color: AppColors.onSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.outlineVariant(context),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < builtIns.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.outlineVariant(context),
                          ),
                        _BuiltInCategoryRow(
                          category: builtIns[i],
                          isExpense: isExpense,
                          isHidden: categoryState.isHidden(builtIns[i].id),
                          canToggleVisibility:
                              builtIns[i].id != FinanceCategories.transfer.id,
                          canAddSubcategory:
                              builtIns[i].id != FinanceCategories.transfer.id,
                          onToggleVisibility: () => ref
                              .read(categoryNotifierProvider.notifier)
                              .toggleBuiltInVisibility(builtIns[i].id),
                          onAddSubcategory: () => CategoryFormSheet.show(
                            context,
                            type: _type,
                            parentId: builtIns[i].id,
                            parentName: builtIns[i].localizedName(l10n),
                          ),
                          onEditSubcategory: (sub) => CategoryFormSheet.show(
                            context,
                            type: _type,
                            parentId: builtIns[i].id,
                            parentName: builtIns[i].localizedName(l10n),
                            existing: sub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 110,
            child: ListEdgeFade(height: 110, forBottomNav: true),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(activeTab: FloatingNavTab.categories),
          ),
        ],
      ),
    );
  }
}

class _EmptyCustomCard extends StatelessWidget {
  const _EmptyCustomCard({
    required this.message,
    required this.onAdd,
  });

  final String message;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                size: 18,
                color: AppColors.primary(context),
              ),
              AppSpaces.h8,
              Flexible(
                child: Text(
                  message,
                  style: AppTextStyle.bodyMd(
                    color: AppColors.onSurfaceVariant(context),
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

class _CustomCategoryCard extends StatelessWidget {
  const _CustomCategoryCard({
    required this.category,
    required this.isExpense,
    required this.onEdit,
    required this.onAddSubcategory,
    required this.onEditSubcategory,
  });

  final FinanceCategory category;
  final bool isExpense;
  final VoidCallback onEdit;
  final VoidCallback onAddSubcategory;
  final ValueChanged<FinanceCategory> onEditSubcategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customSubs = category.subcategories.where((s) => s.isCustom).toList();
    final isArchived = category.isArchived;

    final iconBg = isArchived
        ? AppColors.surfaceContainer(context)
        : (isExpense
            ? AppColors.expenseContainerColor(context)
            : AppColors.incomeContainerColor(context));
    final iconFg = isArchived
        ? AppColors.onSurfaceVariant(context)
        : (isExpense
            ? AppColors.onExpenseContainerColor(context)
            : AppColors.onIncomeContainerColor(context));

    return Opacity(
      opacity: isArchived ? 0.75 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isArchived
              ? AppColors.surfaceContainerLow(context)
              : AppColors.surfaceContainerLowest(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    CategoryIconHelper.getCategoryIcon(category),
                    size: 20,
                    color: iconFg,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.localizedName(l10n),
                        style: AppTextStyle.titleMd(
                          color: AppColors.onSurface(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isArchived)
                        Text(
                          l10n.categoriesArchivedBadge,
                          style: AppTextStyle.bodySm(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  color: AppColors.onSurfaceVariant(context),
                  tooltip: l10n.categoriesEdit,
                  onPressed: onEdit,
                ),
              ],
            ),
            if (!isArchived) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final sub in customSubs)
                    InkWell(
                      onTap: () => onEditSubcategory(sub),
                      borderRadius: BorderRadius.circular(9999),
                      child: Opacity(
                        opacity: sub.isArchived ? 0.5 : 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow(context),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CategoryIconHelper.getCategoryIcon(sub),
                                size: 14,
                                color: AppColors.onSurfaceVariant(context),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                sub.localizedName(l10n),
                                style: AppTextStyle.labelSm(
                                  color: AppColors.onSurface(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  InkWell(
                    onTap: onAddSubcategory,
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(
                          color: AppColors.outline(context),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 14,
                            color: AppColors.primary(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.categoriesAddSubcategory,
                            style: AppTextStyle.labelSm(
                              color: AppColors.primary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BuiltInCategoryRow extends StatelessWidget {
  const _BuiltInCategoryRow({
    required this.category,
    required this.isExpense,
    required this.isHidden,
    required this.canToggleVisibility,
    required this.canAddSubcategory,
    required this.onToggleVisibility,
    required this.onAddSubcategory,
    required this.onEditSubcategory,
  });

  final FinanceCategory category;
  final bool isExpense;
  final bool isHidden;
  final bool canToggleVisibility;
  final bool canAddSubcategory;
  final VoidCallback onToggleVisibility;
  final VoidCallback onAddSubcategory;
  final ValueChanged<FinanceCategory> onEditSubcategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customSubs = category.subcategories.where((s) => s.isCustom).toList();
    final isTransfer = category.id == FinanceCategories.transfer.id;
    final iconBg = isTransfer || !isExpense
        ? AppColors.incomeContainerColor(context)
        : AppColors.expenseContainerColor(context);
    final iconFg = isTransfer || !isExpense
        ? AppColors.onIncomeContainerColor(context)
        : AppColors.onExpenseContainerColor(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Opacity(
                opacity: isHidden ? 0.45 : 1,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    CategoryIconHelper.getCategoryIcon(category),
                    size: 20,
                    color: iconFg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Opacity(
                  opacity: isHidden ? 0.5 : 1,
                  child: Text(
                    category.localizedName(l10n),
                    style: AppTextStyle.titleMd(
                      color: AppColors.onSurface(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (canAddSubcategory)
                IconButton(
                  icon: const Icon(Icons.add_rounded, size: 20),
                  color: AppColors.primary(context),
                  tooltip: l10n.categoriesAddSubcategory,
                  onPressed: onAddSubcategory,
                ),
              if (canToggleVisibility)
                IconButton(
                  tooltip: isHidden ? l10n.categoryShow : l10n.categoryHide,
                  icon: Icon(
                    isHidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                  color: isHidden
                      ? AppColors.outline(context)
                      : AppColors.onSurfaceVariant(context),
                  onPressed: onToggleVisibility,
                ),
            ],
          ),
          if (customSubs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final sub in customSubs)
                  InkWell(
                    onTap: () => onEditSubcategory(sub),
                    borderRadius: BorderRadius.circular(9999),
                    child: Opacity(
                      opacity: sub.isArchived ? 0.5 : 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow(context),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          sub.localizedName(l10n),
                          style: AppTextStyle.labelSm(
                            color: AppColors.onSurface(context),
                          ),
                        ),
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
