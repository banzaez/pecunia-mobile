part of 'shopping_list_detail_screen.dart';

extension _ShoppingListDetailActions on _ShoppingListDetailScreenState {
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
      if (unit != null) _change(() => _quickUnit = null);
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
      notice(() async {
        await notifier.undoDeletion(list.id, deleted);
        _change(() => _collapsed = false);
      });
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
            await notifier.refreshLists();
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
    _change(() => _linkedTx = updatedTx);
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
}
