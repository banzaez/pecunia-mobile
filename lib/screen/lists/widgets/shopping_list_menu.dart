part of '../shopping_list_detail_screen.dart';

class _ShoppingListOverflowMenu extends StatelessWidget {
  const _ShoppingListOverflowMenu({
    required this.list,
    required this.hasItems,
    required this.hasChecked,
    required this.sortLabel,
    required this.l10n,
    required this.onSelected,
  });

  final ShoppingList list;
  final bool hasItems;
  final bool hasChecked;
  final String sortLabel;
  final AppLocalizations l10n;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_horiz_rounded,
        color: AppColors.onSurface(context),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'sort',
          child: Row(
            children: [
              const Icon(Icons.sort_rounded, size: 18),
              const SizedBox(width: 10),
              Flexible(
                child: Text(sortLabel, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        if (hasItems)
          PopupMenuItem(
            value: 'template',
            child: Text('${l10n.shopTemplate} · ${l10n.settingTranSave}'),
          ),
        if (!list.isArchived)
          PopupMenuItem(value: 'clear', child: Text(l10n.shopClear)),
        if (!list.isArchived)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, size: 18),
                const SizedBox(width: 10),
                Flexible(child: Text(l10n.shoppingListEditAction)),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'duplicate',
          child: Row(
            children: [
              const Icon(Icons.copy_outlined, size: 18),
              const SizedBox(width: 10),
              Flexible(child: Text(l10n.shoppingListDuplicateAction)),
            ],
          ),
        ),
        if (!list.isArchived && list.linkedTransactionId == null)
          PopupMenuItem(
            value: 'link',
            child: Row(
              children: [
                const Icon(Icons.link_rounded, size: 18),
                const SizedBox(width: 10),
                Flexible(child: Text(l10n.shoppingListLinkExistingAction)),
              ],
            ),
          ),
        if (!list.isArchived && hasChecked) ...[
          PopupMenuItem(
            value: 'uncheck_all',
            child: Row(
              children: [
                const Icon(Icons.remove_done_rounded, size: 18),
                const SizedBox(width: 10),
                Flexible(child: Text(l10n.shoppingListUncheckAllAction)),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'clear_checked',
            child: Row(
              children: [
                const Icon(Icons.cleaning_services_outlined, size: 18),
                const SizedBox(width: 10),
                Flexible(child: Text(l10n.shoppingListClearCheckedAction)),
              ],
            ),
          ),
        ],
        PopupMenuItem(
          value: 'archive',
          child: Row(
            children: [
              Icon(
                list.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
                size: 18,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  list.isArchived
                      ? l10n.shoppingListRestoreAction
                      : l10n.shoppingListArchiveAction,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: AppColors.errorOnSurface(context),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l10n.dialogDeleteDelete,
                  style: TextStyle(color: AppColors.errorOnSurface(context)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
