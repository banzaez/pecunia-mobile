part of '../shopping_list_detail_screen.dart';

class _ShoppingCheckedSectionHeader extends StatelessWidget {
  const _ShoppingCheckedSectionHeader({
    required this.count,
    required this.collapsed,
    required this.isArchived,
    required this.l10n,
    required this.onToggleCollapsed,
    required this.onUncheckAll,
  });

  final int count;
  final bool collapsed;
  final bool isArchived;
  final AppLocalizations l10n;
  final VoidCallback onToggleCollapsed;
  final VoidCallback onUncheckAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: AppRadius.smAll,
              onTap: onToggleCollapsed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      collapsed ? Icons.expand_more : Icons.expand_less,
                      size: 20,
                      color: AppColors.onSurfaceVariant(context),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.shoppingListCheckedSection(count),
                        style: AppTextStyle.labelMd(
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!isArchived)
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              onPressed: onUncheckAll,
              child: Text(l10n.shoppingListUncheckAllAction),
            ),
        ],
      ),
    );
  }
}

class _ShoppingUncheckedSliver extends StatelessWidget {
  const _ShoppingUncheckedSliver({
    required this.items,
    required this.canReorder,
    required this.groupByDepartment,
    required this.l10n,
    required this.onReorder,
    required this.itemBuilder,
  });

  final List<ShoppingListItem> items;
  final bool canReorder;
  final bool groupByDepartment;
  final AppLocalizations l10n;
  final void Function(int oldIndex, int newIndex) onReorder;
  final Widget Function(ShoppingListItem item, {int? reorderIndex}) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: canReorder
          ? SliverReorderableList(
              itemCount: items.length,
              onReorderItem: onReorder,
              itemBuilder: (context, index) =>
                  itemBuilder(items[index], reorderIndex: index),
            )
          : SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = items[index];
                final row = itemBuilder(item);
                if (!groupByDepartment ||
                    (index > 0 &&
                        departmentOf(items[index - 1]) == departmentOf(item))) {
                  return row;
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
                      child: Text(
                        departmentName(departmentOf(item), l10n),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    row,
                  ],
                );
              }, childCount: items.length),
            ),
    );
  }
}
