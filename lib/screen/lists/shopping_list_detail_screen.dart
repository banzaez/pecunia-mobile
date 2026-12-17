import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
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
import 'package:pecunia/screen/lists/widgets/shopping_item_edit_sheet.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_form_sheet.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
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
  final FocusNode _nameFocus = FocusNode();
  final ScrollController _scrollCtrl = ScrollController();

  Transaction? _linkedTx;
  bool _isLoadingLinkedTx = false;
  int _linkedTxRequestId = 0;
  bool _showStickySummary = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(shoppingListNotifierProvider.notifier);
      notifier.refreshLists();
      notifier.loadItems(widget.listId);
      final currentList =
          ref.read(shoppingListNotifierProvider).listById(widget.listId);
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
    _nameFocus.dispose();
    super.dispose();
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

  Wallet? _resolveWallet(
    ShoppingList list,
    List<Wallet> wallets,
    int activeWalletId,
  ) {
    if (list.walletId != null) {
      for (final w in wallets) {
        if (w.id == list.walletId) return w;
      }
    }
    for (final w in wallets) {
      if (w.id == activeWalletId) return w;
    }
    return wallets.firstOrNull;
  }

  Wallet? _findWalletById(int walletId, List<Wallet> wallets) {
    for (final w in wallets) {
      if (w.id == walletId) return w;
    }
    return null;
  }

  double? _parseQuickQty() {
    final normalized = _qtyCtrl.text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 1.0;
    final val = double.tryParse(normalized);
    if (val == null || !val.isFinite || val <= 0) return null;
    return val;
  }

  void _changeQuickQty(double delta) {
    AppHaptics.selection();
    final current = _parseQuickQty() ?? 1.0;
    final next = (current + delta).clamp(1.0, 9999.0);
    setState(() {
      _qtyCtrl.text = AmountExpressionParser.formatResult(next);
    });
  }

  Future<void> _addQuickItem(ShoppingList list) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _nameFocus.requestFocus();
      return;
    }

    final l10n = AppLocalizations.of(context);
    final priceRaw = _priceCtrl.text.trim();
    final evaluated =
        priceRaw.isEmpty ? null : AmountExpressionParser.evaluate(priceRaw);
    if (priceRaw.isNotEmpty && (evaluated == null || evaluated <= 0)) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.shoppingItemInvalidNumber),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final qty = _parseQuickQty();
    if (qty == null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.shoppingItemInvalidNumber),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final price = evaluated;
    final willExceed = list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount <= list.budgetLimit! &&
        (list.totalAmount + ((price ?? 0) * qty)) > list.budgetLimit!;

    AppHaptics.light();
    final ok = await ref.read(shoppingListNotifierProvider.notifier).addItem(
          listId: list.id,
          name: name,
          price: price,
          quantity: qty,
        );

    if (!ok || !mounted) return;
    _nameCtrl.clear();
    _priceCtrl.clear();
    _qtyCtrl.text = '1';
    if (willExceed) {
      AppHaptics.medium();
    }
    _nameFocus.requestFocus();
  }

  Future<void> _editList(ShoppingList list) async {
    final result = await showShoppingListFormSheet(context, existing: list);
    if (result == null || !mounted) return;
    await ref.read(shoppingListNotifierProvider.notifier).updateList(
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
        .duplicateList(list.id, newTitle: list.title);
    if (newId == null || !mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shoppingListDuplicatedToast),
        behavior: SnackBarBehavior.floating,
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

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          nextArchived
              ? l10n.shoppingListArchivedToast
              : l10n.shoppingListRestoredToast,
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l10n.shoppingListUndoAction,
          onPressed: () {
            notifier.setArchived(list.id, !nextArchived);
          },
        ),
      ),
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
    final willExceed = list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount <= list.budgetLimit! &&
        (list.totalAmount + delta) > list.budgetLimit!;

    final ok =
        await ref.read(shoppingListNotifierProvider.notifier).updateItem(updated);
    if (ok && willExceed) {
      AppHaptics.medium();
    }
  }

  Future<void> _deleteItem(ShoppingListItem item) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);

    AppHaptics.medium();
    final ok = await notifier.deleteItem(item);
    if (!ok || !mounted) return;

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shoppingItemDeletedToast),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.shoppingListUndoAction,
          onPressed: () {
            AppHaptics.selection();
            notifier.restoreItem(item);
          },
        ),
      ),
    );
  }

  Future<void> _clearChecked(ShoppingList list) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    AppHaptics.medium();
    await ref
        .read(shoppingListNotifierProvider.notifier)
        .deleteCheckedItems(list.id);
  }

  Future<void> _transferToTransaction(
    ShoppingList list,
    Wallet? wallet,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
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
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.shoppingListTransferredPrompt),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: l10n.shoppingListArchiveAction,
            onPressed: () {
              notifier.setArchived(list.id, true);
            },
          ),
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
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.shoppingListLinkedAmountUpdated),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _pickExistingExpenseToLink(
    ShoppingList list,
    Wallet? wallet,
  ) async {
    final l10n = AppLocalizations.of(context);
    final targetWalletId =
        wallet?.id ?? ref.read(transactionNotifierProvider).walletId;
    if (targetWalletId <= 0) return;

    final sql = ref.read(sqlProviderProvider);
    final results = await Future.wait<Object>([
      sql.transactions.selectExpensesByWalletId(targetWalletId, limit: 30),
      sql.shoppingLists.selectAllLinkedTransactionIds(excludeListId: list.id),
    ]);
    final recentExpenses = results[0] as List<Transaction>;
    final alreadyLinked = results[1] as Set<int>;
    final expenses =
        recentExpenses.where((t) => !alreadyLinked.contains(t.id)).toList();
    if (!mounted) return;

    final selected = await appBottomSheet<Transaction>(
      context,
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.shoppingListLinkExistingAction,
              style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
            ),
            AppSpaces.v12,
            if (expenses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l10n.shoppingListNoExpensesToLink,
                  style: AppTextStyle.bodyMd(
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: expenses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final tx = expenses[index];
                    final catName =
                        tx.category?.localizedName(l10n) ?? l10n.tranItemExpense;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      leading: Icon(
                        CategoryIconHelper.getCategoryIcon(tx.category),
                        color: AppColors.expenseAccent(context),
                      ),
                      title: Text(
                        tx.description.isNotEmpty ? tx.description : catName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '$catName · ${tx.createdAt.formatDDMMYYYY}',
                      ),
                      trailing: Text(
                        tx.amount.abs().formatCurrency(
                              wallet?.currency?.symbol,
                              roundUp: wallet?.isRoundUp ?? false,
                              sign: '−',
                            ),
                        style: AppTextStyle.monoMd(
                          color: AppColors.expenseAccent(context),
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(tx),
                    );
                  },
                ),
              ),
          ],
        ),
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
    await ref.read(shoppingListNotifierProvider.notifier).deleteList(list.id);
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(shoppingListNotifierProvider);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final activeWalletId =
        ref.watch(transactionNotifierProvider.select((s) => s.walletId));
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

    ref.listen<int>(
      transactionNotifierProvider.select((s) => s.revision),
      (prev, next) {
        if (prev != next) {
          final linkedId = ref
              .read(shoppingListNotifierProvider)
              .listById(widget.listId)
              ?.linkedTransactionId;
          if (linkedId != null) {
            _loadLinkedTransaction(linkedId);
          }
        }
      },
    );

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

    final wallet = _resolveWallet(list, wallets, activeWalletId);
    final symbol = wallet?.currency?.symbol;
    final roundUp = wallet?.isRoundUp ?? false;
    final itemsLoaded = state.loadedItemListIds.contains(list.id);
    final items = state.itemsByListId[list.id] ?? const [];
    final unchecked = items.where((i) => !i.isChecked).toList();
    final checked = items.where((i) => i.isChecked).toList();
    final txWallet =
        _linkedTx != null ? _findWalletById(_linkedTx!.walletId, wallets) : null;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showCompactSticky = _showStickySummary &&
        !keyboardOpen &&
        (list.totalCount > 0 || list.budgetLimit != null);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        title: list.title,
        subtitle: wallet?.name,
        actions: [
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
                      Text(l10n.shoppingListEditAction),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    const Icon(Icons.copy_outlined, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.shoppingListDuplicateAction),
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
                      Text(l10n.shoppingListLinkExistingAction),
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
                      Text(l10n.shoppingListUncheckAllAction),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'clear_checked',
                  child: Row(
                    children: [
                      const Icon(Icons.cleaning_services_outlined, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.shoppingListClearCheckedAction),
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
                    Text(
                      list.isArchived
                          ? l10n.shoppingListRestoreAction
                          : l10n.shoppingListArchiveAction,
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
                    Text(
                      l10n.dialogDeleteDelete,
                      style: TextStyle(
                        color: AppColors.errorOnSurface(context),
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
                ? _StickySummaryStrip(
                    list: list,
                    currencySymbol: symbol,
                    roundUp: roundUp,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView(
                controller: _scrollCtrl,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  if (list.isArchived) ...[
                    _ArchivedBanner(
                      onRestoreTap: () => _toggleArchive(list),
                    ),
                    AppSpaces.v12,
                  ],
                  _SummaryLimitCard(
                    list: list,
                    currencySymbol: symbol,
                    roundUp: roundUp,
                    canEditLimit: !list.isArchived,
                    onSetLimitTap: () => _editList(list),
                  ),
                  if (!list.isArchived || list.linkedTransactionId != null) ...[
                    AppSpaces.v12,
                    _TransactionLinkSection(
                      list: list,
                      linkedTx: _linkedTx,
                      isLoadingLinkedTx: _isLoadingLinkedTx,
                      listWallet: wallet,
                      txWallet: txWallet ?? wallet,
                      onTransferTap: () =>
                          _transferToTransaction(list, wallet),
                      onOpenLinkedTap: _linkedTx == null
                          ? null
                          : () => _openLinkedTransaction(list, _linkedTx!),
                      onSyncAmountTap: _linkedTx == null
                          ? null
                          : () => _syncLinkedAmount(list, _linkedTx!),
                      onUnlinkTap: () async {
                        await ref
                            .read(shoppingListNotifierProvider.notifier)
                            .linkTransaction(list.id, null);
                      },
                    ),
                  ],
                  AppSpaces.v16,
                  if (!itemsLoaded && list.totalCount > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: Column(
                        children: [
                          Icon(
                            Icons.add_shopping_cart_rounded,
                            size: 40,
                            color: AppColors.onSurfaceVariant(context)
                                .withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.shoppingListEmptyItemsTitle,
                            style: AppTextStyle.titleMd(
                              color: AppColors.onSurfaceVariant(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.shoppingListEmptyItemsSubtitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.bodySm(
                              color: AppColors.onSurfaceVariant(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    for (final item in unchecked)
                      _ShoppingItemRow(
                        item: item,
                        currencySymbol: symbol,
                        roundUp: roundUp,
                        isReadOnly: list.isArchived,
                        onToggle: () {
                          AppHaptics.selection();
                          ref
                              .read(shoppingListNotifierProvider.notifier)
                              .toggleItem(item);
                        },
                        onEdit: () => _editItem(
                          list,
                          item,
                          symbol,
                          roundUp: roundUp,
                        ),
                        onEditPrice: () => _editItem(
                          list,
                          item,
                          symbol,
                          roundUp: roundUp,
                          focusPrice: true,
                        ),
                        onDelete: () => _deleteItem(item),
                      ),
                    if (checked.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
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
                      for (final item in checked)
                        _ShoppingItemRow(
                          item: item,
                          currencySymbol: symbol,
                          roundUp: roundUp,
                          isReadOnly: list.isArchived,
                          onToggle: () {
                            AppHaptics.selection();
                            ref
                                .read(shoppingListNotifierProvider.notifier)
                                .toggleItem(item);
                          },
                          onEdit: () => _editItem(
                            list,
                            item,
                            symbol,
                            roundUp: roundUp,
                          ),
                          onEditPrice: () => _editItem(
                            list,
                            item,
                            symbol,
                            roundUp: roundUp,
                            focusPrice: true,
                          ),
                          onDelete: () => _deleteItem(item),
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          if (!list.isArchived)
            _QuickAddItemBar(
              nameController: _nameCtrl,
              priceController: _priceCtrl,
              qtyController: _qtyCtrl,
              nameFocus: _nameFocus,
              currencySymbol: symbol,
              onDecrementQty: () => _changeQuickQty(-1),
              onIncrementQty: () => _changeQuickQty(1),
              onSubmit: () => _addQuickItem(list),
            ),
        ],
      ),
    );
  }
}

class _ArchivedBanner extends StatelessWidget {
  const _ArchivedBanner({required this.onRestoreTap});

  final VoidCallback onRestoreTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: AppColors.onSurfaceVariant(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.shoppingListArchivedBanner,
              style: AppTextStyle.labelMd(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onRestoreTap,
            child: Text(l10n.shoppingListRestoreAction),
          ),
        ],
      ),
    );
  }
}

class _StickySummaryStrip extends StatelessWidget {
  const _StickySummaryStrip({
    required this.list,
    required this.currencySymbol,
    required this.roundUp,
  });

  final ShoppingList list;
  final String? currencySymbol;
  final bool roundUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChecked = list.checkedAmount > 0;
    final heroAmount = hasChecked ? list.checkedAmount : list.totalAmount;
    final isExceeded = list.isLimitExceeded;
    final isWarning = list.isLimitWarning || list.isLimitReached;
    final isHeroOver =
        hasChecked ? list.isCheckedLimitExceeded : isExceeded;
    final statusColor = isExceeded
        ? AppColors.errorOnSurface(context)
        : isWarning
            ? AppColors.warningColor(context)
            : AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                hasChecked
                    ? l10n.shoppingListCheckedTotalLabel
                    : l10n.shoppingListPlannedTotalLabel,
                style: AppTextStyle.labelSm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                heroAmount.formatCurrency(currencySymbol, roundUp: roundUp),
                style: AppTextStyle.monoMd(
                  color: isHeroOver
                      ? AppColors.errorOnSurface(context)
                      : AppColors.onSurface(context),
                ),
              ),
              if (list.budgetLimit != null) ...[
                Text(
                  ' / ${list.budgetLimit!.formatCurrency(currencySymbol, roundUp: roundUp)}',
                  style: AppTextStyle.labelSm(color: statusColor),
                ),
              ],
              const Spacer(),
              Text(
                '${list.checkedCount}/${list.totalCount}',
                style: AppTextStyle.labelMd(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
            ],
          ),
          if (list.limitProgress != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: AppColors.surfaceContainer(context)),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: list.limitProgress!.clamp(0.0, 1.0),
                      child: ColoredBox(
                        color: statusColor.withValues(alpha: 0.30),
                      ),
                    ),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor:
                          (list.checkedLimitProgress ?? 0).clamp(0.0, 1.0),
                      child: ColoredBox(color: statusColor),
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

class _SummaryLimitCard extends StatelessWidget {
  const _SummaryLimitCard({
    required this.list,
    required this.currencySymbol,
    required this.roundUp,
    required this.canEditLimit,
    required this.onSetLimitTap,
  });

  final ShoppingList list;
  final String? currencySymbol;
  final bool roundUp;
  final bool canEditLimit;
  final VoidCallback onSetLimitTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChecked = list.checkedAmount > 0;
    final heroAmount = hasChecked ? list.checkedAmount : list.totalAmount;
    final progress = list.limitProgress;
    final checkedProgress = list.checkedLimitProgress ?? 0;
    final isExceeded = list.isLimitExceeded;
    final isReached = list.isLimitReached;
    final isWarning = list.isLimitWarning;
    final isHeroOver =
        hasChecked ? list.isCheckedLimitExceeded : isExceeded;

    final statusColor = isExceeded
        ? AppColors.errorOnSurface(context)
        : (isWarning || isReached)
            ? AppColors.warningColor(context)
            : AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExceeded
              ? AppColors.errorOnSurface(context).withValues(alpha: 0.45)
              : AppColors.outlineVariant(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasChecked
                          ? l10n.shoppingListCheckedTotalLabel
                          : l10n.shoppingListPlannedTotalLabel,
                      style: AppTextStyle.labelMd(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      heroAmount.formatCurrency(
                        currencySymbol,
                        roundUp: roundUp,
                      ),
                      style: AppTextStyle.displayLgMobile(
                        color: isHeroOver
                            ? AppColors.errorOnSurface(context)
                            : AppColors.onSurface(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (list.budgetLimit == null && canEditLimit)
                ActionChip(
                  avatar: Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: AppColors.primary(context),
                  ),
                  label: Text(l10n.shoppingListAddLimitButton),
                  onPressed: onSetLimitTap,
                )
              else if (list.budgetLimit != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.shoppingListLimitLabel,
                      style: AppTextStyle.labelSm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      list.budgetLimit!.formatCurrency(
                        currencySymbol,
                        roundUp: roundUp,
                      ),
                      style: AppTextStyle.monoMd(color: statusColor),
                    ),
                  ],
                ),
            ],
          ),
          if (hasChecked && (list.totalAmount - list.checkedAmount).abs() > 0.01) ...[
            const SizedBox(height: 6),
            Text(
              l10n.shoppingListTotalPlannedValue(
                list.totalAmount.formatCurrency(
                  currencySymbol,
                  roundUp: roundUp,
                ),
              ),
              style: AppTextStyle.bodySm(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: AppColors.surfaceContainer(context)),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: ColoredBox(
                        color: statusColor.withValues(alpha: 0.30),
                      ),
                    ),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: checkedProgress.clamp(0.0, 1.0),
                      child: ColoredBox(color: statusColor),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (isExceeded)
              _LimitAlertBanner(
                icon: Icons.warning_amber_rounded,
                text: l10n.shoppingListLimitExceededBanner(
                  list.limitOverage.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                color: AppColors.errorOnSurface(context),
                backgroundColor: AppColors.errorContainer(context),
              )
            else if (isReached)
              _LimitAlertBanner(
                icon: Icons.info_outline_rounded,
                text: l10n.shoppingListLimitReachedText,
                color: AppColors.warningColor(context),
                backgroundColor:
                    AppColors.warningColor(context).withValues(alpha: 0.14),
              )
            else if (isWarning)
              _LimitAlertBanner(
                icon: Icons.info_outline_rounded,
                text: l10n.shoppingListLimitWarningBanner(
                  (progress * 100).round(),
                  list.limitRemaining.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                color: AppColors.warningColor(context),
                backgroundColor:
                    AppColors.warningColor(context).withValues(alpha: 0.14),
              )
            else
              Text(
                l10n.shoppingListLimitRemainingText(
                  list.limitRemaining.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                ),
                style: AppTextStyle.bodySm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LimitAlertBanner extends StatelessWidget {
  const _LimitAlertBanner({
    required this.icon,
    required this.text,
    required this.color,
    required this.backgroundColor,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.labelMd(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionLinkSection extends StatelessWidget {
  const _TransactionLinkSection({
    required this.list,
    required this.linkedTx,
    required this.isLoadingLinkedTx,
    required this.listWallet,
    required this.txWallet,
    required this.onTransferTap,
    required this.onOpenLinkedTap,
    required this.onSyncAmountTap,
    required this.onUnlinkTap,
  });

  final ShoppingList list;
  final Transaction? linkedTx;
  final bool isLoadingLinkedTx;
  final Wallet? listWallet;
  final Wallet? txWallet;
  final VoidCallback onTransferTap;
  final VoidCallback? onOpenLinkedTap;
  final VoidCallback? onSyncAmountTap;
  final VoidCallback onUnlinkTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listSymbol = listWallet?.currency?.symbol;
    final listRoundUp = listWallet?.isRoundUp ?? false;

    if (list.linkedTransactionId != null &&
        linkedTx == null &&
        isLoadingLinkedTx) {
      return Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant(context)),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (list.linkedTransactionId == null || linkedTx == null) {
      if (list.isArchived) return const SizedBox.shrink();
      final transferAmount = list.effectiveTotal;
      final label = transferAmount > 0
          ? l10n.shoppingListTransferWithAmount(
              transferAmount.formatCurrency(listSymbol, roundUp: listRoundUp),
            )
          : l10n.shoppingListTransferToExpense;

      if (list.totalCount == 0) {
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: AppColors.primary(context),
            side: BorderSide(color: AppColors.outlineVariant(context)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onTransferTap,
          icon: const Icon(Icons.receipt_long_rounded, size: 20),
          label: Text(
            label,
            style: AppTextStyle.titleMd(color: AppColors.primary(context)),
          ),
        );
      }

      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: AppColors.primary(context),
          foregroundColor: AppColors.onPrimary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onTransferTap,
        icon: const Icon(Icons.receipt_long_rounded, size: 20),
        label: Text(
          label,
          style: AppTextStyle.titleMd(color: AppColors.onPrimary(context)),
        ),
      );
    }

    final tx = linkedTx!;
    final txSymbol = txWallet?.currency?.symbol;
    final txRoundUp = txWallet?.isRoundUp ?? false;
    final catName = tx.category?.localizedName(l10n) ?? l10n.tranItemExpense;
    final sameWallet = listWallet == null || tx.walletId == listWallet!.id;
    final txDiffers = list.effectiveTotal > 0 &&
        tx.amount < 0 &&
        sameWallet &&
        (tx.amount.abs() - list.effectiveTotal).abs() > 0.01;
    final txSign = tx.amount < 0 ? '−' : '+';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.incomeContainerColor(context).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.incomeOnSurface(context).withValues(alpha: 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpenLinkedTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                Icon(
                  Icons.link_rounded,
                  size: 20,
                  color: AppColors.incomeOnSurface(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.shoppingListLinkedExpenseTitle,
                        style: AppTextStyle.labelMd(
                          color: AppColors.incomeOnSurface(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tx.amount.abs().formatCurrency(txSymbol, roundUp: txRoundUp, sign: txSign)} · $catName · ${tx.createdAt.formatDDMMYYYY}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.bodySm(
                          color: AppColors.onSurface(context),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant(context),
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case 'sync':
                        onSyncAmountTap?.call();
                      case 'unlink':
                        onUnlinkTap();
                    }
                  },
                  itemBuilder: (context) => [
                    if (!list.isArchived && txDiffers)
                      PopupMenuItem(
                        value: 'sync',
                        child: Text(l10n.shoppingListSyncAmountAction),
                      ),
                    PopupMenuItem(
                      value: 'unlink',
                      child: Text(l10n.shoppingListUnlinkAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShoppingItemRow extends StatelessWidget {
  const _ShoppingItemRow({
    required this.item,
    required this.currencySymbol,
    required this.roundUp,
    required this.isReadOnly,
    required this.onToggle,
    required this.onEdit,
    required this.onEditPrice,
    required this.onDelete,
  });

  final ShoppingListItem item;
  final String? currencySymbol;
  final bool roundUp;
  final bool isReadOnly;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onEditPrice;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPrice = item.price != null && item.price! > 0;
    final textColor = item.isChecked
        ? AppColors.onSurfaceVariant(context)
        : AppColors.onSurface(context);

    final rowCard = AnimatedOpacity(
      opacity: item.isChecked ? 0.72 : 1.0,
      duration: const Duration(milliseconds: 160),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outlineVariant(context)),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isReadOnly ? null : onToggle,
            onLongPress: isReadOnly ? null : onEdit,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: item.isChecked,
                      onChanged: isReadOnly ? null : (_) => onToggle(),
                      activeColor: AppColors.primary(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.titleMd(color: textColor).copyWith(
                        decoration: item.isChecked
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  if (item.quantity != 1) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: isReadOnly ? null : onEdit,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '×${AmountExpressionParser.formatResult(item.quantity)}',
                          style: AppTextStyle.labelSm(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: isReadOnly ? null : onEditPrice,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: hasPrice
                            ? AppColors.surfaceContainerLow(context)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: hasPrice
                            ? null
                            : Border.all(
                                color: AppColors.outlineVariant(context),
                              ),
                      ),
                      child: Text(
                        hasPrice
                            ? item.lineTotal.formatCurrency(
                                currencySymbol,
                                roundUp: roundUp,
                              )
                            : l10n.shoppingItemPriceHint,
                        style: hasPrice
                            ? AppTextStyle.monoMd(color: textColor)
                            : AppTextStyle.labelSm(
                                color: AppColors.onSurfaceVariant(context),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (isReadOnly) {
      return rowCard;
    }

    return Dismissible(
      key: ValueKey('shopping_item_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: const SizedBox.shrink(),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 18),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: rowCard,
    );
  }
}

class _QuickAddItemBar extends StatelessWidget {
  const _QuickAddItemBar({
    required this.nameController,
    required this.priceController,
    required this.qtyController,
    required this.nameFocus,
    required this.currencySymbol,
    required this.onDecrementQty,
    required this.onIncrementQty,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final NumberEditingController priceController;
  final TextEditingController qtyController;
  final FocusNode nameFocus;
  final String? currencySymbol;
  final VoidCallback onDecrementQty;
  final VoidCallback onIncrementQty;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        math.max(bottomPadding, 10.0),
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: nameController,
                  focusNode: nameFocus,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    hintText: l10n.shoppingItemAddHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLow(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: nameController,
                builder: (context, value, _) {
                  final hasName = value.text.trim().isNotEmpty;
                  return Material(
                    key: const ValueKey('quick_add_submit_btn'),
                    color: hasName
                        ? AppColors.primary(context)
                        : AppColors.surfaceContainer(context),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onSubmit,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.add_rounded,
                          color: hasName
                              ? AppColors.onPrimary(context)
                              : AppColors.onSurfaceVariant(context),
                          size: 24,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: qtyController,
                builder: (context, value, _) {
                  final parsed = double.tryParse(
                    value.text.trim().replaceAll(',', '.'),
                  );
                  final canDecrement = parsed != null && parsed > 1;
                  return Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: canDecrement ? onDecrementQty : null,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 40,
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: TextField(
                            controller: qtyController,
                            textAlign: TextAlign.center,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => onSubmit(),
                            style: AppTextStyle.monoMd(
                              color: AppColors.onSurface(context),
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.shoppingItemQuantityLabel,
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onIncrementQty,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 40,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[0-9.,+\-*/×÷− ]'),
                    ),
                  ],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    hintText: l10n.shoppingItemPriceHint,
                    suffixText: currencySymbol,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLow(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
