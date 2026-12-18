import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pecunia/util/shopping_input.dart';
import 'package:pecunia/util/ext_double.dart';

import 'widgets/shopping_options.dart';
import 'widgets/shopping_import.dart';

import 'package:pecunia/widgets/fields/quantity_stepper.dart';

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
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/fields/app_search_field.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

part 'shopping_actions.dart';

class ShoppingListDetailScreen extends ConsumerStatefulWidget {
  const ShoppingListDetailScreen({
    super.key,
    required this.listId,
    this.focusInput = false,
  });
  final bool focusInput;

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
  ShoppingItemUnit? _quickUnit;
  bool _addingItem = false;
  ShoppingListItem? _selected;
  bool _literal = false,
      _scanning = false,
      _collapsed = false,
      _finishing = false;
  int _order = 0, _historyRequest = 0;
  ShoppingHistory _history = ShoppingHistory([], null);
  String? _currency;
  String? _parserLocale;
  ShoppingInput? _cachedParser;
  List<ShoppingListItem>? _lastItems;
  void _change(VoidCallback action) {
    if (mounted) setState(action);
  }

  Timer? _historyTimer;
  final _dirtyHistory = <int>{};
  bool _hasHistory = false;

  void _scheduleHistory(List<ShoppingListItem> items, String? currency) {
    final previous = _lastItems;
    _lastItems = items;
    if (previous == null || _currency != currency) {
      _currency = currency;
      _hasHistory = false;
      _reloadHistory();
      return;
    }
    final old = {for (final item in previous) item.id: item};
    for (final item in items) {
      final prior = old[item.id];
      if (prior == null ||
          (!identical(prior, item) &&
              !mapEquals(prior.toMap(), item.toMap()))) {
        _dirtyHistory.add(item.id);
      }
    }
    if (_dirtyHistory.isEmpty) return;
    _historyTimer?.cancel();
    _historyTimer = Timer(const Duration(milliseconds: 180), _flushHistory);
  }

  Future<void> _flushHistory() async {
    if (!_hasHistory || !mounted || _dirtyHistory.isEmpty) return;
    final revision = _historyRequest;
    final ids = Set.of(_dirtyHistory);
    _dirtyHistory.clear();
    try {
      final changes = await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .historyFor(ids);
      if (mounted && revision == _historyRequest) {
        setState(() => _history.updateRows(changes));
      }
    } catch (_) {
      if (mounted && revision == _historyRequest) await _reloadHistory();
    }
  }

  Future<void> _reloadHistory() async {
    _historyTimer?.cancel();
    _dirtyHistory.clear();
    _hasHistory = false;
    final request = ++_historyRequest;
    try {
      final rows = await ref.read(sqlProviderProvider).shoppingLists.history();
      if (mounted && request == _historyRequest) {
        setState(() => _history = ShoppingHistory(rows, _currency));
        _hasHistory = true;
        await _flushHistory();
      }
    } catch (_) {
      if (mounted) showAppSnackBar(context, AppLocalizations.of(context).error);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.focusInput) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
    _nameCtrl.addListener(() {
      if (_nameCtrl.text.isEmpty) {
        _selected = null;
        _literal = false;
      }
    });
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
    _historyTimer?.cancel();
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
    final multiLines = name.contains('\n') || name.contains('\r')
        ? _parser.lines(name, list.id, literal: _literal)
        : const <ShoppingListItem>[];
    final priceRaw = _priceCtrl.text.trim();
    final qtyRaw = _qtyCtrl.text.trim();

    late final List<ShoppingListItem> drafts;
    late final double addedTotal;
    if (multiLines.length > 1) {
      drafts = multiLines;
      addedTotal = multiLines.fold<double>(0, (s, i) => s + i.lineTotal);
    } else {
      final evaluated = priceRaw.isEmpty ? null : _priceCtrl.completeAmount;
      if (priceRaw.isNotEmpty && (evaluated == null || evaluated <= 0)) {
        _priceFocus.requestFocus();
        showAppSnackBar(context, l10n.shoppingItemInvalidNumber);
        return;
      }

      final qty = qtyRaw.isEmpty ? 1.0 : ShoppingQuantity.parse(qtyRaw);
      if (qty == null) {
        _qtyFocus.requestFocus();
        showAppSnackBar(context, l10n.shoppingItemInvalidNumber);
        return;
      }

      final draft = _draft(list.id);
      drafts = [draft];
      addedTotal = (draft.price ?? 0) * draft.quantity;
    }

    final willExceed =
        list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount <= list.budgetLimit! &&
        (list.totalAmount + addedTotal) > list.budgetLimit!;

    AppHaptics.light();
    final unit = _quickUnit;
    _addingItem = true;
    try {
      final ok = await _insert(list, drafts);
      if (!ok || !mounted) return;
      // A new draft may already be in progress while the database was busy.
      if (_nameCtrl.text.trim() != name ||
          _priceCtrl.text.trim() != priceRaw ||
          _qtyCtrl.text.trim() != qtyRaw ||
          unit != _quickUnit) {
        return;
      }
      _selected = null;
      _literal = false;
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
            style: result.style,
            tint: result.tint,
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
    final notice = prepareUndoNotice(
      context,
      '${nextArchived ? l10n.shoppingListArchivedToast : l10n.shoppingListRestoredToast} · ${list.title}',
      bottomMargin: 16,
    );
    if (await notifier.setArchived(list.id, nextArchived)) {
      notice(() async {
        await notifier.setArchived(list.id, !nextArchived);
      });
    }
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
    final notice = prepareUndoNotice(
      context,
      '${l10n.shoppingItemDeletedToast} · ${item.name}',
      bottomMargin: MediaQuery.viewInsetsOf(context).bottom > 0 ? 16 : 142,
    );
    if (await notifier.deleteItem(item)) {
      notice(() => notifier.undoDeletion(item.listId, [item]));
    }
  }

  Future<void> _clearChecked(ShoppingList list) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    AppHaptics.medium();
    final notice = prepareUndoNotice(
      context,
      l10n.shoppingListCheckedClearedToast,
      bottomMargin: 142,
    );
    final deleted = await notifier.deleteCheckedItems(list.id);
    if (deleted.isNotEmpty) {
      notice(() => notifier.undoDeletion(list.id, deleted));
    }
  }

  Future<bool> _transferToTransaction(
    ShoppingList list,
    Wallet? wallet, {
    bool completing = false,
  }) async {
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
            linkedNewId =
                mounted &&
                ref
                        .read(shoppingListNotifierProvider)
                        .listById(list.id)
                        ?.linkedTransactionId ==
                    txId;
          }
        },
      ),
    );

    if (completing) return saved == true && linkedNewId;
    if (saved == true && linkedNewId && mounted && !list.isArchived) {
      showAppSnackBar(
        context,
        l10n.shoppingListTransferredPrompt,
        action: SnackBarAction(
          label: l10n.shoppingListArchiveAction,
          onPressed: () async {
            if (mounted) await _toggleArchive(list);
          },
        ),
      );
    }
    return linkedNewId;
  }

  Future<void> _openLinkedTransaction(ShoppingList list, Transaction tx) async {
    await SettingTransaction.openForm(
      context,
      TransactionFormArguments(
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
    if (ref.read(transactionNotifierProvider).error != null) {
      showAppSnackBar(context, l10n.error);
      return;
    }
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
    final notice = prepareUndoNotice(
      context,
      '${l10n.shoppingListDeletedToast} · ${list.title}',
      bottomMargin: 100,
    );
    final deleted = await notifier.deleteList(list.id);
    if (deleted == null) return;
    notice(() => notifier.undoDeletion(list.id, deleted.$2, list: deleted.$1));
    if (mounted) context.pop();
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
    final items = state.itemsByListId[list.id] ?? const <ShoppingListItem>[];
    if (itemsLoaded &&
        (_currency != wallet?.currency?.code ||
            !identical(items, _lastItems))) {
      _scheduleHistory(items, wallet?.currency?.code);
    }
    final itemQuery = _itemSearchCtrl.text.trim().toLowerCase();
    bool matchesQuery(ShoppingListItem i) =>
        itemQuery.isEmpty || i.name.toLowerCase().contains(itemQuery);
    final unchecked = items
        .where((i) => !i.isChecked && matchesQuery(i))
        .toList();
    final checked = items.where((i) => i.isChecked && matchesQuery(i)).toList();
    if (_order != 0) {
      unchecked.sort((a, b) {
        final c = switch (_order) {
          1 => departmentOf(a).index.compareTo(departmentOf(b).index),
          2 => a.key.compareTo(b.key),
          3 => b.lineTotal.compareTo(a.lineTotal),
          _ => (a.price == null ? 0 : 1).compareTo(b.price == null ? 0 : 1),
        };
        return c == 0 ? a.sort.compareTo(b.sort) : c;
      });
    }
    final canReorder = _order == 0 && !list.isArchived && itemQuery.isEmpty;
    final txWallet = _linkedTx != null
        ? _findWalletById(_linkedTx!.walletId, wallets)
        : null;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showCompactSticky =
        (_showStickySummary || keyboardOpen) &&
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
                case 'sort':
                  await _pickSortOrder(l10n);
                case 'template':
                  await _saveTemplate(list, items);
                case 'clear':
                  await _clearSuggestions();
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
              PopupMenuItem(
                value: 'sort',
                child: Row(
                  children: [
                    const Icon(Icons.sort_rounded, size: 18),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _sortLabels(l10n)[_order],
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (items.isNotEmpty)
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
      body: LayoutBuilder(
        builder: (context, limits) => Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: showCompactSticky && limits.maxHeight > 270
                  ? ShoppingStickySummaryStrip(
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
                            AnimatedSize(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOut,
                              alignment: Alignment.topCenter,
                              child: !keyboardOpen
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        ShoppingSummaryLimitCard(
                                          list: list,
                                          currencySymbol: symbol,
                                          roundUp: roundUp,
                                          canEditLimit: !list.isArchived,
                                          onSetLimitTap: () => _editList(list),
                                          items: items,
                                        ),
                                        if (!list.isArchived &&
                                            list.checkedCount > 0) ...[
                                          AppSpaces.v12,
                                          FilledButton.tonalIcon(
                                            style: FilledButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(48),
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: _finishing
                                                ? null
                                                : () => _finish(
                                                    list,
                                                    wallet,
                                                    items,
                                                  ),
                                            icon: const Icon(Icons.done_all),
                                            label: Text(l10n.shopFinish),
                                          ),
                                        ],
                                        if ((!list.isArchived &&
                                                list.checkedCount == 0) ||
                                            list.linkedTransactionId !=
                                                null) ...[
                                          AppSpaces.v12,
                                          ShoppingTransactionLinkSection(
                                            list: list,
                                            linkedTx: _linkedTx,
                                            isLoadingLinkedTx:
                                                _isLoadingLinkedTx,
                                            listWallet: wallet,
                                            txWallet: txWallet ?? wallet,
                                            onTransferTap: () =>
                                                _transferToTransaction(
                                                  list,
                                                  wallet,
                                                ),
                                            onOpenLinkedTap: _linkedTx == null
                                                ? null
                                                : () => _openLinkedTransaction(
                                                    list,
                                                    _linkedTx!,
                                                  ),
                                            onSyncAmountTap: _linkedTx == null
                                                ? null
                                                : () => _syncLinkedAmount(
                                                    list,
                                                    _linkedTx!,
                                                  ),
                                            onUnlinkTap: () async {
                                              await ref
                                                  .read(
                                                    shoppingListNotifierProvider
                                                        .notifier,
                                                  )
                                                  .linkTransaction(
                                                    list.id,
                                                    null,
                                                  );
                                            },
                                          ),
                                        ],
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            if (items.isNotEmpty) ...[
                              AppSpaces.v12,
                              Row(
                                children: [
                                  if (!list.isArchived) ...[
                                    Expanded(
                                      child: AppSearchField(
                                        controller: _itemSearchCtrl,
                                        hint: l10n.searchItemsHint,
                                        compact: true,
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  _ListActionPill(
                                    icon: Icons.sort_rounded,
                                    label: _sortLabels(l10n)[_order],
                                    onTap: () => _pickSortOrder(l10n),
                                  ),
                                ],
                              ),
                            ],
                            if (!itemsLoaded && list.totalCount > 0 ||
                                items.isEmpty ||
                                unchecked.isNotEmpty ||
                                (unchecked.isEmpty && checked.isEmpty))
                              AppSpaces.v12,
                            if (!itemsLoaded && list.totalCount > 0)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (items.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: EmptyStateView(
                                  icon: Icons.add_shopping_cart_rounded,
                                  iconBuilder: (color) => NavIcon(
                                    kind: NavIconKind.lists,
                                    color: color,
                                    isActive: true,
                                    size: 34,
                                  ),
                                  title: l10n.shoppingListEmptyItemsTitle,
                                  subtitle: l10n.shoppingListEmptyItemsSubtitle,
                                ),
                              )
                            else if (unchecked.isEmpty && checked.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: Center(
                                  child: Text(
                                    l10n.searchNothingFound,
                                    style: AppTextStyle.bodyMd(
                                      color: AppColors.onSurfaceVariant(
                                        context,
                                      ),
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
                                  final ids = unchecked
                                      .map((i) => i.id)
                                      .toList();
                                  final moved = ids.removeAt(oldIndex);
                                  ids.insert(newIndex, moved);
                                  ref
                                      .read(
                                        shoppingListNotifierProvider.notifier,
                                      )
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
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final item = unchecked[index];
                                  final row = _buildItemRow(
                                    list,
                                    item,
                                    symbol,
                                    roundUp,
                                  );
                                  if (_order != 1 ||
                                      index > 0 &&
                                          departmentOf(unchecked[index - 1]) ==
                                              departmentOf(item)) {
                                    return row;
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          4,
                                          14,
                                          4,
                                          6,
                                        ),
                                        child: Text(
                                          departmentName(
                                            departmentOf(item),
                                            l10n,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                      ),
                                      row,
                                    ],
                                  );
                                }, childCount: unchecked.length),
                              ),
                      ),
                    if (unchecked.isNotEmpty)
                      SliverToBoxAdapter(
                        child: SizedBox(key: _uncheckedEnd, height: 4),
                      ),
                    if (itemsLoaded && checked.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: AppRadius.smAll,
                                  onTap: () =>
                                      setState(() => _collapsed = !_collapsed),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _collapsed
                                              ? Icons.expand_more
                                              : Icons.expand_less,
                                          size: 20,
                                          color: AppColors.onSurfaceVariant(
                                            context,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            l10n.shoppingListCheckedSection(
                                              checked.length,
                                            ),
                                            style: AppTextStyle.labelMd(
                                              color: AppColors.onSurfaceVariant(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (!list.isArchived)
                                TextButton(
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: Size.zero,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                  ),
                                  onPressed: () => ref
                                      .read(
                                        shoppingListNotifierProvider.notifier,
                                      )
                                      .setAllItemsChecked(list.id, false),
                                  child: Text(
                                    l10n.shoppingListUncheckAllAction,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (!_collapsed)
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
            if (!list.isArchived)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: limits.maxHeight * 0.86),
                child: SingleChildScrollView(
                  child: ShoppingQuickAddBar(
                    tools: _tools(list, symbol),
                    suggestions: _suggestions(list, symbol),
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
                    onBulkAdd: () => _openBulkImport(list, symbol),
                  ),
                ),
              ),
          ],
        ),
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
      onOptions: () => _options(list, item, symbol),
      onQuantity: () => _quantity(item),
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

  List<String> _sortLabels(AppLocalizations l10n) => [
    l10n.shopManual,
    l10n.categoriesTitle,
    l10n.shoppingItemNameLabel,
    l10n.shoppingItemPriceHint,
    l10n.shopMissing,
  ];

  Future<void> _pickSortOrder(AppLocalizations l10n) async {
    final labels = _sortLabels(l10n);
    final picked = await appBottomSheet<int>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, label) in labels.indexed)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(
                label,
                style: AppTextStyle.bodyLg(
                  color: i == _order
                      ? AppColors.primary(context)
                      : AppColors.onSurface(context),
                ),
              ),
              trailing: i == _order
                  ? Icon(Icons.check_rounded, color: AppColors.primary(context))
                  : null,
              onTap: () => Navigator.of(context).pop(i),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      AppHaptics.selection();
      setState(() => _order = picked);
    }
  }
}

class _ListActionPill extends StatelessWidget {
  const _ListActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.onSurfaceVariant(context);
    return SizedBox(
      height: 38,
      child: Material(
        color: AppColors.surfaceContainerLowest(context),
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.outlineVariant(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.labelMd(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
