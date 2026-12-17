import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_card.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_form_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class ListsScreen extends ConsumerStatefulWidget {
  const ListsScreen({super.key});

  @override
  ConsumerState<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends ConsumerState<ListsScreen> {
  bool _showArchived = false;
  bool _isSearching = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(shoppingListNotifierProvider.notifier).refreshLists();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Wallet? _findWallet(int? walletId, List<Wallet> wallets) {
    if (walletId == null) return null;
    for (final w in wallets) {
      if (w.id == walletId) return w;
    }
    return null;
  }

  void _toggleSearch() {
    AppHaptics.selection();
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchCtrl.clear();
    });
  }

  Future<void> _createList() async {
    final result = await showShoppingListFormSheet(context);
    if (result == null || !mounted) return;

    final id = await ref
        .read(shoppingListNotifierProvider.notifier)
        .createList(
          title: result.title,
          walletId: result.walletId,
          budgetLimit: result.budgetLimit,
        );
    if (id != null && mounted) {
      setState(() => _showArchived = false);
      await context.push('/lists/$id');
    }
  }

  Future<void> _editList(ShoppingList list) async {
    final result = await showShoppingListFormSheet(context, existing: list);
    if (result == null || !mounted) return;
    await ref
        .read(shoppingListNotifierProvider.notifier)
        .updateList(
          list.copyWith(
            title: result.title,
            walletId: result.walletId,
            clearWalletId: result.walletId == null,
            budgetLimit: result.budgetLimit,
            clearBudgetLimit: result.budgetLimit == null,
          ),
        );
  }

  Future<void> _duplicateList(ShoppingList list) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    AppHaptics.light();
    final newId = await ref
        .read(shoppingListNotifierProvider.notifier)
        .duplicateList(
          list.id,
          newTitle: l10n.shoppingListCopyTitle(list.title),
        );
    if (newId == null || !mounted) return;
    setState(() => _showArchived = false);
    final bottomMargin = MediaQuery.paddingOf(context).bottom + 96;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shoppingListDuplicatedToast),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      ),
    );
    await context.push('/lists/$newId');
  }

  Future<void> _toggleArchive(ShoppingList list) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    final nextArchived = !list.isArchived;

    AppHaptics.light();
    await notifier.setArchived(list.id, nextArchived);
    if (!mounted) return;

    final bottomMargin = MediaQuery.paddingOf(context).bottom + 96;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          nextArchived
              ? l10n.shoppingListArchivedToast
              : l10n.shoppingListRestoredToast,
        ),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
        action: SnackBarAction(
          label: l10n.shoppingListUndoAction,
          onPressed: () {
            notifier.setArchived(list.id, !nextArchived);
          },
        ),
      ),
    );
  }

  Future<void> _deleteList(ShoppingList list) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    AppHaptics.medium();
    final deleted = await notifier.deleteList(list.id);
    if (deleted == null || !mounted) return;
    final bottomMargin = MediaQuery.paddingOf(context).bottom + 96;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shoppingListDeletedToast),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
        action: SnackBarAction(
          label: l10n.shoppingListUndoAction,
          onPressed: () {
            notifier.restoreList(deleted.$1, deleted.$2);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final state = ref.watch(shoppingListNotifierProvider);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));

    listenProviderError(
      ref,
      context,
      provider: shoppingListNotifierProvider,
      selectError: (s) => (s as ShoppingListState?)?.error,
      clearError: () =>
          ref.read(shoppingListNotifierProvider.notifier).clearError(),
    );

    final activeLists = state.activeLists;
    final archivedLists = state.archivedLists;
    final query = _searchCtrl.text.trim().toLowerCase();
    final visibleLists = (_showArchived ? archivedLists : activeLists)
        .where((l) => query.isEmpty || l.title.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.shoppingListsTitle,
        showBackButton: false,
        actions: [
          IconButton(
            tooltip: _isSearching
                ? MaterialLocalizations.of(context).closeButtonTooltip
                : l10n.searchListsHint,
            onPressed: _toggleSearch,
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.onSurface(context),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Column(
              children: [
                if (_isSearching)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      style: AppTextStyle.bodyMd(
                        color: AppColors.onSurface(context),
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.searchListsHint,
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _ListsSegmentToggle(
                    showArchived: _showArchived,
                    activeCount: activeLists.length,
                    archivedCount: archivedLists.length,
                    onChanged: (archived) {
                      AppHaptics.selection();
                      setState(() => _showArchived = archived);
                    },
                  ),
                ),
                Expanded(
                  child: !state.hasLoadedLists && state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : visibleLists.isEmpty && query.isNotEmpty
                      ? Center(
                          child: Text(
                            l10n.searchNothingFound,
                            style: AppTextStyle.bodyMd(
                              color: AppColors.onSurfaceVariant(context),
                            ),
                          ),
                        )
                      : visibleLists.isEmpty
                      ? Padding(
                          padding: EdgeInsets.only(bottom: systemBottom + 96),
                          child: EmptyStateView(
                            icon: _showArchived
                                ? Icons.inventory_2_outlined
                                : Icons.checklist_rounded,
                            title: _showArchived
                                ? l10n.shoppingListsArchiveEmptyTitle
                                : l10n.shoppingListsEmptyTitle,
                            subtitle: _showArchived
                                ? l10n.shoppingListsArchiveEmptySubtitle
                                : l10n.shoppingListsEmptySubtitle,
                            accentColor: AppColors.primary(context),
                            actionLabel: _showArchived
                                ? null
                                : l10n.shoppingListCreateTitle,
                            actionIcon: _showArchived
                                ? null
                                : Icons.add_rounded,
                            onAction: _showArchived ? null : _createList,
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            0,
                            4,
                            0,
                            systemBottom + 108,
                          ),
                          itemCount: visibleLists.length,
                          itemBuilder: (context, index) {
                            final list = visibleLists[index];
                            final wallet = _findWallet(list.walletId, wallets);
                            return ShoppingListCard(
                              list: list,
                              wallet: wallet,
                              onTap: () => context.push('/lists/${list.id}'),
                              onEdit: () => _editList(list),
                              onDuplicate: () => _duplicateList(list),
                              onToggleArchive: () => _toggleArchive(list),
                              onDelete: () => _deleteList(list),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(
              activeTab: FloatingNavTab.lists,
              onPrimaryAction: _createList,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListsSegmentToggle extends StatelessWidget {
  const _ListsSegmentToggle({
    required this.showArchived,
    required this.activeCount,
    required this.archivedCount,
    required this.onChanged,
  });

  final bool showArchived;
  final int activeCount;
  final int archivedCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: '${l10n.shoppingListsActiveTab} ($activeCount)',
              isSelected: !showArchived,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: '${l10n.shoppingListsArchiveTab} ($archivedCount)',
              isSelected: showArchived,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? AppColors.surfaceContainerLowest(context)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: AppTextStyle.labelMd(
                  color: isSelected
                      ? AppColors.onSurface(context)
                      : AppColors.onSurfaceVariant(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
