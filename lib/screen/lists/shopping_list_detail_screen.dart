import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/lists/widgets/shopping_archived_banner.dart';
import 'package:pecunia/screen/lists/widgets/shopping_item_edit_sheet.dart';
import 'package:pecunia/screen/lists/widgets/shopping_item_row.dart';
import 'package:pecunia/screen/lists/widgets/shopping_link_expense_sheet.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_form_sheet.dart';
import 'package:pecunia/screen/lists/widgets/shopping_quick_add_bar.dart';
import 'package:pecunia/screen/lists/widgets/shopping_sticky_summary_strip.dart';
import 'package:pecunia/screen/lists/widgets/shopping_summary_limit_card.dart';
import 'package:pecunia/screen/lists/widgets/shopping_transaction_link_section.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/fields/app_search_field.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class ShoppingListDetailScreen extends ConsumerStatefulWidget {
  const ShoppingListDetailScreen({super.key, required this.listId});

  final int listId;

  @override
  ConsumerState<ShoppingListDetailScreen> createState() =>
      _ShoppingListDetailScreenState();
}

class _ShoppingListDetailScreenState
    extends ConsumerState<ShoppingListDetailScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final NumberEditingController _priceCtrl = NumberEditingController();
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  final TextEditingController _itemSearchCtrl = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();
  final FocusNode _qtyFocus = FocusNode();
  final _uncheckedEnd = GlobalKey();
  final ScrollController _scrollCtrl = ScrollController();

  Transaction? _linkedTx;
  bool _isLoadingLinkedTx = false;
  int _linkedTxRequestId = 0;
  bool _showStickySummary = false;
  bool _isSearchingItems = false;
  ShoppingItemUnit? _quickUnit;
  bool _addingItem = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(shoppingListNotifierProvider.notifier);
      notifier.refreshLists();
      notifier.loadItems(widget.listId);
      final currentList = ref
          .read(shoppingListNotifierProvider)
          .listById(widget.listId);
      _loadLinkedTransaction(currentList?.linkedTransactionId);
    });
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _itemSearchCtrl.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    _qtyFocus.dispose();
    super.dispose();
  }

  void _toggleItemSearch() {
    AppHaptics.selection();
    setState(() {
      _isSearchingItems = !_isSearchingItems;
      if (!_isSearchingItems) _itemSearchCtrl.clear();
    });
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final next = _scrollCtrl.offset > 130;
    if (next != _showStickySummary) {
      setState(() => _showStickySummary = next);
    }
  }

  Future<void> _loadLinkedTransaction(int? linkedTxId) async {
    final reqId = ++_linkedTxRequestId;
    if (linkedTxId == null) {
      if (mounted && (_linkedTx != null || _isLoadingLinkedTx)) {
        setState(() {
          _linkedTx = null;
          _isLoadingLinkedTx = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _isLoadingLinkedTx = true);
    }

    try {
      final tx = await ref
          .read(sqlProviderProvider)
          .transactions
          .selectById(linkedTxId);
      if (!mounted || reqId != _linkedTxRequestId) return;
      if (tx == null) {
        setState(() {
          _linkedTx = null;
          _isLoadingLinkedTx = false;
        });
        await ref
            .read(shoppingListNotifierProvider.notifier)
            .linkTransaction(widget.listId, null);
        return;
      }
      setState(() {
        _linkedTx = tx;
        _isLoadingLinkedTx = false;
      });
    } catch (_) {
      if (mounted && reqId == _linkedTxRequestId) {
        setState(() => _isLoadingLinkedTx = false);
      }
    }
  }

  /// Strictly the bound wallet: unbound lists show amounts without a currency
  /// symbol instead of silently borrowing the active wallet's currency.
  Wallet? _displayWallet(ShoppingList list, List<Wallet> wallets) {
    if (list.walletId == null) return null;
    return _findWalletById(list.walletId!, wallets);
  }

  Wallet? _findWalletById(int walletId, List<Wallet> wallets) {
    for (final w in wallets) {
      if (w.id == walletId) return w;
    }
    return null;
  }

  Future<void> _addQuickItem(ShoppingList list) async {
    if (_addingItem) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _nameFocus.requestFocus();
      return;
    }

    final l10n = AppLocalizations.of(context);
    final priceRaw = _priceCtrl.text.trim();
    final evaluated = priceRaw.isEmpty ? null : _priceCtrl.completeAmount;
    if (priceRaw.isNotEmpty && (evaluated == null || evaluated <= 0)) {
      _priceFocus.requestFocus();
      showAppSnackBar(context, l10n.shoppingItemInvalidNumber);
      return;
    }

    final qtyRaw = _qtyCtrl.text.trim();
    final qty = qtyRaw.isEmpty ? 1.0 : ShoppingQuantity.parse(qtyRaw);
    if (qty == null) {
      _qtyFocus.requestFocus();
      showAppSnackBar(context, l10n.shoppingItemInvalidNumber);
      return;
    }

    final price = evaluated;
    final willExceed =
        list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount <= list.budgetLimit! &&
        (list.totalAmount + ((price ?? 0) * qty)) > list.budgetLimit!;

    AppHaptics.light();
    final unit = _quickUnit;
    _addingItem = true;
    try {
      final ok = await ref
          .read(shoppingListNotifierProvider.notifier)
          .addItem(
            listId: list.id,
            name: name,
            price: price,
            quantity: qty,
            unit: unit,
          );

      if (!ok || !mounted) return;
      // A new draft may already be in progress while the database was busy.
      if (_nameCtrl.text.trim() != name ||
          _priceCtrl.text.trim() != priceRaw ||
          _qtyCtrl.text.trim() != qtyRaw ||
          unit != _quickUnit) {
        return;
      }
      _nameCtrl.clear();
      _priceCtrl.clear();
      _qtyCtrl.text = '1';
      if (unit != null) setState(() => _quickUnit = null);
      if (willExceed) {
        AppHaptics.medium();
      }
      _nameFocus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final end = _uncheckedEnd.currentContext;
        if (end == null) return;
        Scrollable.ensureVisible(
          end,
          alignment: 1,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      });
    } finally {
      _addingItem = false;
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
    AppHaptics.light();
    final newId = await ref
        .read(shoppingListNotifierProvider.notifier)
        .duplicateList(
          list.id,
          newTitle: l10n.shoppingListCopyTitle(list.title),
        );
    if (newId == null || !mounted) return;
    showAppSnackBar(context, l10n.shoppingListDuplicatedToast);
    context.pushReplacement('/lists/$newId');
  }

  Future<void> _toggleArchive(ShoppingList list) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    final nextArchived = !list.isArchived;

    AppHaptics.light();
    await notifier.setArchived(list.id, nextArchived);
    if (!mounted) return;

    showAppUndoSnackBar(
      context,
      message: nextArchived
          ? l10n.shoppingListArchivedToast
          : l10n.shoppingListRestoredToast,
      onUndo: () {
        notifier.setArchived(list.id, !nextArchived);
      },
    );
  }

  Future<void> _editItem(
    ShoppingList list,
    ShoppingListItem item,
    String? currencySymbol, {
    required bool roundUp,
    bool focusPrice = false,
  }) async {
    if (list.isArchived) return;
    final updated = await showShoppingItemEditSheet(
      context,
      item: item,
      currencySymbol: currencySymbol,
      roundUp: roundUp,
      focusPrice: focusPrice,
    );
    if (updated == null || !mounted) return;

    final delta = updated.lineTotal - item.lineTotal;
    final willExceed =
        list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount <= list.budgetLimit! &&
        (list.totalAmount + delta) > list.budgetLimit!;

    final ok = await ref
        .read(shoppingListNotifierProvider.notifier)
        .updateItem(updated);
    if (ok && willExceed) {
      AppHaptics.medium();
    }
  }

  Future<void> _deleteItem(ShoppingListItem item) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);

    AppHaptics.medium();
    final ok = await notifier.deleteItem(item);
    if (!ok || !mounted) return;

    showAppUndoSnackBar(
      context,
      message: l10n.shoppingItemDeletedToast,
      onUndo: () {
        AppHaptics.selection();
        notifier.restoreItem(item);
      },
    );
  }

  Future<void> _clearChecked(ShoppingList list) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    AppHaptics.medium();
    final deleted = await notifier.deleteCheckedItems(list.id);
    if (deleted.isEmpty || !mounted) return;
    showAppUndoSnackBar(
      context,
      message: l10n.shoppingListCheckedClearedToast,
      onUndo: () {
        notifier.restoreItems(deleted);
      },
    );
  }

  Future<void> _transferToTransaction(ShoppingList list, Wallet? wallet) async {
    final l10n = AppLocalizations.of(context);
    final amount = list.effectiveTotal;
    final targetWalletId =
        wallet?.id ?? ref.read(transactionNotifierProvider).walletId;

    final draft = Transaction(
      walletId: targetWalletId,
      amount: amount > 0 ? -amount : 0,
      createdAt: DateTime.now(),
      description: list.title,
    );

    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    var linkedNewId = false;

    final saved = await context.push<bool>(
      AppRoute.transactionForm.path,
      extra: TransactionFormArguments(
        type: TransactionType.expense,
        transaction: draft,
        sourceShoppingListId: list.id,
        onCreated: (txId, savedTx) async {
          if (savedTx.amount < 0) {
            await notifier.linkTransaction(list.id, txId);
            linkedNewId = true;
          }
        },
      ),
    );

    if (saved == true && linkedNewId && mounted && !list.isArchived) {
      showAppSnackBar(
        context,
        l10n.shoppingListTransferredPrompt,
        action: SnackBarAction(
          label: l10n.shoppingListArchiveAction,
          onPressed: () {
            notifier.setArchived(list.id, true);
          },
        ),
      );
    }
  }

  Future<void> _openLinkedTransaction(ShoppingList list, Transaction tx) async {
    await context.push<bool>(
      AppRoute.transactionForm.path,
      extra: TransactionFormArguments(
        type: tx.type,
        transaction: tx,
        sourceShoppingListId: list.id,
      ),
    );
  }

  Future<void> _syncLinkedAmount(ShoppingList list, Transaction tx) async {
    final l10n = AppLocalizations.of(context);
    final targetAmount = list.effectiveTotal;
    if (targetAmount <= 0 || tx.amount >= 0) return;

    final updatedTx = tx.copyWith(amount: -targetAmount.abs());
    await ref.read(transactionNotifierProvider.notifier).updateSQL(updatedTx);
    if (!mounted) return;
    setState(() => _linkedTx = updatedTx);
    AppHaptics.light();
    showAppSnackBar(context, l10n.shoppingListLinkedAmountUpdated);
  }

  Future<void> _pickExistingExpenseToLink(
    ShoppingList list,
    Wallet? wallet,
  ) async {
    final targetWalletId =
        wallet?.id ?? ref.read(transactionNotifierProvider).walletId;
    if (targetWalletId <= 0) return;

    final selected = await appBottomSheet<Transaction>(
      context,
      ShoppingLinkExpenseSheet(
        sql: ref.read(sqlProviderProvider),
        walletId: targetWalletId,
        excludeListId: list.id,
        currencySymbol: wallet?.currency?.symbol,
        roundUp: wallet?.isRoundUp ?? false,
      ),
    );

    if (selected != null && mounted) {
      await ref
          .read(shoppingListNotifierProvider.notifier)
          .linkTransaction(list.id, selected.id);
    }
  }

  Future<void> _deleteList(ShoppingList list) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    final deleted = await notifier.deleteList(list.id);
    if (!mounted) return;
    if (deleted != null) {
      showAppUndoSnackBar(
        context,
        message: l10n.shoppingListDeletedToast,
        onUndo: () {
          notifier.restoreList(deleted.$1, deleted.$2);
        },
      );
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(shoppingListNotifierProvider);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final list = state.listById(widget.listId);

    listenProviderError(
      ref,
      context,
      provider: shoppingListNotifierProvider,
      selectError: (s) => (s as ShoppingListState?)?.error,
      clearError: () =>
          ref.read(shoppingListNotifierProvider.notifier).clearError(),
    );

    ref.listen<int?>(
      shoppingListNotifierProvider.select(
        (s) => s.listById(widget.listId)?.linkedTransactionId,
      ),
      (prev, next) {
        if (prev != next) {
          _loadLinkedTransaction(next);
        }
      },
    );

    ref.listen<int>(transactionNotifierProvider.select((s) => s.revision), (
      prev,
      next,
    ) {
      if (prev != next) {
        final linkedId = ref
            .read(shoppingListNotifierProvider)
            .listById(widget.listId)
            ?.linkedTransactionId;
        if (linkedId != null) {
          _loadLinkedTransaction(linkedId);
        }
      }
    });

    if (list == null) {
      return Scaffold(
        appBar: CustomAppBar(title: l10n.shoppingListsTitle),
        body: Center(
          child: !state.hasLoadedLists || state.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.shoppingListNotFound),
        ),
      );
    }

    final wallet = _displayWallet(list, wallets);
    final symbol = wallet?.currency?.symbol;
    final roundUp = wallet?.isRoundUp ?? false;
    final itemsLoaded = state.loadedItemListIds.contains(list.id);
    final items = state.itemsByListId[list.id] ?? const [];
    final itemQuery = _itemSearchCtrl.text.trim().toLowerCase();
    bool matchesQuery(ShoppingListItem i) =>
        itemQuery.isEmpty || i.name.toLowerCase().contains(itemQuery);
    final unchecked = items
        .where((i) => !i.isChecked && matchesQuery(i))
        .toList();
    final checked = items.where((i) => i.isChecked && matchesQuery(i)).toList();
    final canReorder = !list.isArchived && itemQuery.isEmpty;
    final txWallet = _linkedTx != null
        ? _findWalletById(_linkedTx!.walletId, wallets)
        : null;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showCompactSticky =
        !_isSearchingItems &&
        (_showStickySummary || keyboardOpen) &&
        (list.totalCount > 0 || list.budgetLimit != null);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        title: list.title,
        subtitle: wallet?.name,
        actions: [
          if (!list.isArchived)
            IconButton(
              tooltip: _isSearchingItems
                  ? MaterialLocalizations.of(context).closeButtonTooltip
                  : l10n.searchItemsHint,
              onPressed: _toggleItemSearch,
              icon: Icon(
                _isSearchingItems ? Icons.close_rounded : Icons.search_rounded,
                color: AppColors.onSurface(context),
              ),
            ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_horiz_rounded,
              color: AppColors.onSurface(context),
            ),
            onSelected: (action) async {
              switch (action) {
                case 'edit':
                  await _editList(list);
                case 'duplicate':
                  await _duplicateList(list);
                case 'link':
                  await _pickExistingExpenseToLink(list, wallet);
                case 'uncheck_all':
                  await ref
                      .read(shoppingListNotifierProvider.notifier)
                      .setAllItemsChecked(list.id, false);
                case 'clear_checked':
                  await _clearChecked(list);
                case 'archive':
                  await _toggleArchive(list);
                case 'delete':
                  await _deleteList(list);
              }
            },
            itemBuilder: (context) => [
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
                      Flexible(
                        child: Text(l10n.shoppingListLinkExistingAction),
                      ),
                    ],
                  ),
                ),
              if (!list.isArchived && checked.isNotEmpty) ...[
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
                      Flexible(
                        child: Text(l10n.shoppingListClearCheckedAction),
                      ),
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
                        style: TextStyle(
                          color: AppColors.errorOnSurface(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: showCompactSticky
                ? ShoppingStickySummaryStrip(
                    list: list,
                    currencySymbol: symbol,
                    roundUp: roundUp,
                  )
                : const SizedBox.shrink(),
          ),
          if (_isSearchingItems)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppSearchField(
                controller: _itemSearchCtrl,
                hint: l10n.searchItemsHint,
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
            ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: CustomScrollView(
                controller: _scrollCtrl,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (list.isArchived) ...[
                            ShoppingArchivedBanner(
                              onRestoreTap: () => _toggleArchive(list),
                            ),
                            AppSpaces.v12,
                          ],
                          if (!keyboardOpen && !_isSearchingItems) ...[
                            ShoppingSummaryLimitCard(
                              list: list,
                              currencySymbol: symbol,
                              roundUp: roundUp,
                              canEditLimit: !list.isArchived,
                              onSetLimitTap: () => _editList(list),
                            ),
                            if (!list.isArchived ||
                                list.linkedTransactionId != null) ...[
                              AppSpaces.v12,
                              ShoppingTransactionLinkSection(
                                list: list,
                                linkedTx: _linkedTx,
                                isLoadingLinkedTx: _isLoadingLinkedTx,
                                listWallet: wallet,
                                txWallet: txWallet ?? wallet,
                                onTransferTap: () =>
                                    _transferToTransaction(list, wallet),
                                onOpenLinkedTap: _linkedTx == null
                                    ? null
                                    : () => _openLinkedTransaction(
                                        list,
                                        _linkedTx!,
                                      ),
                                onSyncAmountTap: _linkedTx == null
                                    ? null
                                    : () => _syncLinkedAmount(list, _linkedTx!),
                                onUnlinkTap: () async {
                                  await ref
                                      .read(
                                        shoppingListNotifierProvider.notifier,
                                      )
                                      .linkTransaction(list.id, null);
                                },
                              ),
                            ],
                            AppSpaces.v16,
                          ],
                          if (!itemsLoaded && list.totalCount > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: EmptyStateView(
                                icon: Icons.add_shopping_cart_rounded,
                                title: l10n.shoppingListEmptyItemsTitle,
                                subtitle: l10n.shoppingListEmptyItemsSubtitle,
                              ),
                            )
                          else if (unchecked.isEmpty && checked.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(
                                  l10n.searchNothingFound,
                                  style: AppTextStyle.bodyMd(
                                    color: AppColors.onSurfaceVariant(context),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (itemsLoaded && unchecked.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: canReorder
                          ? SliverReorderableList(
                              itemCount: unchecked.length,
                              onReorderItem: (oldIndex, newIndex) {
                                final ids = unchecked.map((i) => i.id).toList();
                                final moved = ids.removeAt(oldIndex);
                                ids.insert(newIndex, moved);
                                ref
                                    .read(shoppingListNotifierProvider.notifier)
                                    .reorderItems(list.id, ids);
                              },
                              itemBuilder: (context, index) => _buildItemRow(
                                list,
                                unchecked[index],
                                symbol,
                                roundUp,
                                reorderIndex: index,
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _buildItemRow(
                                  list,
                                  unchecked[index],
                                  symbol,
                                  roundUp,
                                ),
                                childCount: unchecked.length,
                              ),
                            ),
                    ),
                  if (unchecked.isNotEmpty)
                    SliverToBoxAdapter(
                      child: SizedBox(key: _uncheckedEnd, height: 4),
                    ),
                  if (itemsLoaded && checked.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.shoppingListCheckedSection(checked.length),
                                style: AppTextStyle.labelMd(
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                            ),
                            if (!list.isArchived)
                              TextButton(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                ),
                                onPressed: () => ref
                                    .read(shoppingListNotifierProvider.notifier)
                                    .setAllItemsChecked(list.id, false),
                                child: Text(l10n.shoppingListUncheckAllAction),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildItemRow(
                            list,
                            checked[index],
                            symbol,
                            roundUp,
                          ),
                          childCount: checked.length,
                        ),
                      ),
                    ),
                  ],
                  const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
                ],
              ),
            ),
          ),
          if (!list.isArchived && !_isSearchingItems)
            ShoppingQuickAddBar(
              nameController: _nameCtrl,
              priceController: _priceCtrl,
              qtyController: _qtyCtrl,
              nameFocus: _nameFocus,
              priceFocus: _priceFocus,
              qtyFocus: _qtyFocus,
              currencySymbol: symbol,
              unit: _quickUnit,
              onUnitChanged: (unit) => setState(() => _quickUnit = unit),
              onSubmit: () => _addQuickItem(list),
            ),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    ShoppingList list,
    ShoppingListItem item,
    String? symbol,
    bool roundUp, {
    int? reorderIndex,
  }) {
    return ShoppingItemRow(
      key: ValueKey('shopping_item_${item.id}'),
      item: item,
      currencySymbol: symbol,
      roundUp: roundUp,
      isReadOnly: list.isArchived,
      reorderIndex: reorderIndex,
      onToggle: () {
        AppHaptics.selection();
        ref.read(shoppingListNotifierProvider.notifier).toggleItem(item);
      },
      onEdit: () => _editItem(list, item, symbol, roundUp: roundUp),
      onEditPrice: () =>
          _editItem(list, item, symbol, roundUp: roundUp, focusPrice: true),
      onDelete: () => _deleteItem(item),
    );
  }
}
