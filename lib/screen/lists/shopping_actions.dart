part of 'shopping_list_detail_screen.dart';

extension _ShoppingActions on _ShoppingListDetailScreenState {
  AppLocalizations get _l => AppLocalizations.of(context);
  ShoppingInput get _parser => ShoppingInput({
    for (final u in ShoppingItemUnit.values)
      u.localizedName(_l).toLowerCase(): u,
  });
  ShoppingListItem _draft(int id) {
    final item = _parser.parse(_nameCtrl.text, id, literal: _literal);
    final qty = ShoppingQuantity.parse(_qtyCtrl.text);
    final selected = _selected?.key == item.key ? _selected : null;
    return item.copyWith(
      estimated:
          selected?.estimated == true &&
          selected?.price == _priceCtrl.completeAmount,
      barcode: selected?.barcode,
      quantity: qty == 1 ? item.quantity : qty,
      unit: _quickUnit,
      price: _priceCtrl.completeAmount,
      department: _history.recent[item.key]?.department,
    );
  }

  Future<bool> _insert(ShoppingList list, List<ShoppingListItem> drafts) async {
    final state = ref.read(shoppingListNotifierProvider);
    final existing = state.itemsByListId[list.id] ?? [];
    final notifier = ref.read(shoppingListNotifierProvider.notifier);
    var sort = existing.fold<int>(0, (m, i) => i.sort > m ? i.sort : m);
    final additions = [
      for (final i in drafts)
        i.copyWith(
          id: 0,
          listId: list.id,
          sort: ++sort,
          department: i.department ?? _history.recent[i.key]?.department,
        ),
    ];
    final batch = ShoppingBatch(existing, additions);
    if (batch.matches.isEmpty) return notifier.applyBatch(additions);
    final l = _l;
    final merge = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          drafts.first.isChecked
              ? l.shoppingListCheckedTotalLabel
              : l.shopMerge,
        ),
        content: SingleChildScrollView(child: Text(batch.matches.join('\n'))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.shopAdd),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              drafts.first.isChecked ? l.shoppingListEditAction : l.shopMerge,
            ),
          ),
        ],
      ),
    );
    if (merge == null || !mounted) return false;
    return notifier.applyBatch(merge ? batch.items : additions);
  }

  Widget _suggestions(ShoppingList list, String? symbol) => ListenableBuilder(
    listenable: Listenable.merge([_nameCtrl, _priceCtrl, _qtyCtrl, _nameFocus]),
    builder: (c, _) {
      final raw = _nameCtrl.text.trim();
      if (raw.isEmpty && !_nameFocus.hasFocus) return const SizedBox.shrink();
      final parsed = _parser.parse(raw, list.id);
      final l = _l;
      final suggestions = _history.suggestions(raw);
      if (parsed.name == raw && suggestions.isEmpty) {
        return const SizedBox.shrink();
      }
      final labels = <String>{};
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            if (parsed.name != raw) ...[
              FilterChip(
                label: Text(l.shopLiteral),
                selected: _literal,
                onSelected: (v) => _change(() => _literal = v),
              ),
              const SizedBox(width: 8),
              ActionChip(
                label: Text(describeItem(_draft(list.id), l, symbol)),
                onPressed: () {
                  final draft = _draft(list.id);
                  _change(() {
                    _literal = true;
                    _nameCtrl.text = draft.name;
                    _quickUnit = draft.unit;
                    _qtyCtrl.text = ShoppingQuantity.format(draft.quantity);
                    if (draft.price != null) {
                      _priceCtrl.text = ShoppingQuantity.format(draft.price!);
                    }
                  });
                },
              ),
            ],
            for (final item in suggestions) ...[
              if (labels.add(_group(item)))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    _group(item),
                    style: Theme.of(c).textTheme.labelSmall,
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ActionChip(
                  label: Text(describeItem(item, l, symbol)),
                  onPressed: () async {
                    if (raw.isNotEmpty) {
                      _change(() {
                        _nameCtrl.text = item.name;
                        _literal = true;
                        _quickUnit = item.unit;
                        _qtyCtrl.text = ShoppingQuantity.format(item.quantity);
                        _priceCtrl.text = item.price == null
                            ? ''
                            : ShoppingQuantity.format(item.price!);
                        _selected = item;
                      });
                    } else if (!_addingItem) {
                      _addingItem = true;
                      try {
                        await _insert(list, [item]);
                      } finally {
                        _addingItem = false;
                      }
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      );
    },
  );

  String _group(ShoppingListItem i) => _history.pins.containsKey(i.key)
      ? _l.shopPin
      : (_history.counts[i.key] ?? 0) > 1
      ? _l.shopFrequent
      : _l.shopRecent;

  Widget _tools(ShoppingList list, String? symbol) {
    final l = _l;
    if (_scanning) {
      return const SizedBox.square(
        dimension: 26,
        child: CircularProgressIndicator(),
      );
    }
    return PopupMenuButton<String>(
      tooltip: l.shopBulk,
      icon: const Icon(Icons.add_circle_outline),
      onSelected: (action) => _import(list, symbol, action),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'bulk', child: Text(l.shopBulk)),
        if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb)
          for (final (code, title) in [
            ('barcode', l.shopBarcode),
            ('receipt', l.shopReceipt),
          ])
            for (final source in ImageSource.values)
              PopupMenuItem(
                value: '$code-${source.name}',
                child: Row(
                  children: [
                    Icon(
                      source == ImageSource.camera
                          ? Icons.photo_camera_outlined
                          : Icons.photo_library_outlined,
                    ),
                    const SizedBox(width: 10),
                    Flexible(child: Text(title)),
                  ],
                ),
              ),
      ],
    );
  }

  Future<void> _import(ShoppingList list, String? symbol, String action) async {
    final l = _l;
    String text = '';
    if (action != 'bulk') {
      _change(() => _scanning = true);
      try {
        final receipt = action.startsWith('receipt');
        final result = await readShoppingPhoto(
          receipt,
          ImageSource.values.byName(action.split('-').last),
        );
        if (!mounted || result == null) return;
        if (!receipt) {
          final known = _history.codes[result];
          final item = await showShoppingItemEditSheet(
            context,
            item:
                known?.draft(list.id) ??
                ShoppingListItem(listId: list.id, name: '', barcode: result),
            currencySymbol: symbol,
          );
          if (item != null && mounted) await _insert(list, [item]);
          return;
        }
        text = ShoppingInput.receipt(result);
        if (text.isEmpty) {
          showAppSnackBar(context, l.shopScanError);
          text = result;
        }
      } catch (_) {
        if (mounted) showAppSnackBar(context, l.shopScanError);
        return;
      } finally {
        _change(() => _scanning = false);
      }
    }
    if (!mounted) return;
    final items = await appBottomSheet<List<ShoppingListItem>>(
      context,
      ShoppingImport(
        parser: _parser,
        listId: list.id,
        text: text,
        receipt: action.startsWith("receipt"),
        symbol: symbol,
      ),
    );
    if (items != null && mounted) await _insert(list, items);
  }

  Future<void> _saveTemplate(
    ShoppingList list,
    List<ShoppingListItem> items,
  ) async {
    final l = _l;
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .saveTemplate(list, items);
      if (mounted) {
        showAppSnackBar(context, '✓ ${l.shopTemplate} · ${list.title}');
      }
    } catch (_) {
      if (mounted) showAppSnackBar(context, l.error);
    }
  }

  Future<void> _clearSuggestions() async {
    final l = _l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${l.shopClear} · ${l.shopHistory}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(l.dialogDeleteCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.dialogDeleteDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final table = ref.read(sqlProviderProvider).shoppingLists;
    final notice = prepareUndoNotice(
      context,
      '${l.undoDeleted} · ${l.shopHistory}',
    );
    final rows = await table.clearHistory();
    if (rows.isNotEmpty) {
      notice(() async {
        await table.restoreHistory(rows);
        if (mounted) await _reloadHistory();
      });
    }
    if (mounted) await _reloadHistory();
  }

  Future<void> _quantity(ShoppingListItem item) async {
    final qty = await appBottomSheet<double>(context, _QuantitySheet(item));
    if (qty != null && mounted && qty != item.quantity) {
      await ref
          .read(shoppingListNotifierProvider.notifier)
          .updateItem(item.copyWith(quantity: qty));
    }
  }

  Future<void> _options(
    ShoppingList list,
    ShoppingListItem item,
    String? symbol,
  ) async {
    final l = _l;
    final pinned = _history.pins[item.key];
    final prices = (_history.prices[(item.key, item.unit)] ?? [])
        .where((i) => i.id != item.id)
        .take(12)
        .toList();
    final current = item.effectivePrice;
    final previous = prices.firstOrNull?.effectivePrice;
    final change = previous != null && previous > 0 && current != null
        ? (current / previous - 1) * 100
        : null;
    final action = await appBottomSheet<String>(
      context,
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(item.name),
              subtitle: Text(departmentName(departmentOf(item), l)),
            ),
            ListTile(
              leading: Icon(pinned == null ? Icons.star_outline : Icons.star),
              title: Text(l.shopPin),
              onTap: () => Navigator.pop(context, 'pin'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.dialogDeleteDelete),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
            if (prices.isNotEmpty) ...[
              ListTile(
                title: Text(l.shopHistory),
                trailing: change == null
                    ? null
                    : Text(
                        '${change > 0 ? "+" : ""}${change.toStringAsFixed(1)}%',
                      ),
              ),
              for (final i in prices)
                ListTile(
                  dense: true,
                  title: Text(
                    '${i.effectivePrice!.formatCurrency(symbol)} / ${(i.unit ?? ShoppingItemUnit.pcs).localizedName(l)}',
                  ),
                  subtitle: _history.dates[i.id] == null
                      ? null
                      : Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(_history.dates[i.id]!),
                        ),
                  trailing: SizedBox(
                    width: 112,
                    child: Text(
                      ref
                              .read(shoppingListNotifierProvider)
                              .listById(i.listId)
                              ?.title ??
                          '',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'delete') await _deleteItem(item);
    if (action == 'pin') {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .pin(pinned ?? item.id, pinned == null);
      if (mounted) await _reloadHistory();
    }
  }

  Widget _forecast(
    ShoppingList list,
    List<ShoppingListItem> items,
    String? symbol,
  ) {
    final l = _l;
    final plan = items.fold<double>(
      0,
      (sum, i) => sum + (i.price ?? 0) * i.quantity,
    );
    final missing = items.where((i) => i.effectivePrice == null).length;
    final estimated =
        missing > 0 ||
        items.any(
          (i) => i.estimated && (!i.isChecked || i.actualPrice == null),
        );
    final delta = list.totalAmount - plan;
    if (!estimated && delta.abs() < 0.005 && list.checkedCount == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          Text('${l.shopPlan} ${plan.formatCurrency(symbol)}'),
          Text(
            '${l.shopForecast} ${estimated ? "≈" : ""}${list.totalAmount.formatCurrency(symbol)}${delta.abs() < 0.005 ? "" : " (${delta > 0 ? "+" : ""}${delta.formatCurrency(symbol)})"}',
          ),
          if (list.budgetLimit != null)
            Text(
              list.isLimitExceeded
                  ? l.shoppingListLimitExceededBanner(
                      list.limitOverage.formatCurrency(symbol),
                    )
                  : l.shoppingListLimitRemainingText(
                      list.limitRemaining.formatCurrency(symbol),
                    ),
            ),
          if (missing > 0) Text('${l.shopMissing} · $missing'),
        ],
      ),
    );
  }

  Future<void> _finish(
    ShoppingList list,
    Wallet? wallet,
    List<ShoppingListItem> items,
  ) async {
    if (_finishing) return;
    _change(() => _finishing = true);
    try {
      final l = _l;
      final tx = _linkedTx;
      final linked = list.linkedTransactionId != null;
      final missing = items
          .where((i) => i.isChecked && i.effectivePrice == null)
          .length;
      final canPay =
          !linked ||
          tx != null &&
              tx.id == list.linkedTransactionId &&
              tx.amount < 0 &&
              list.checkedAmount > 0 &&
              (wallet == null || wallet.id == tx.walletId);
      var pay = canPay && missing == 0 && !linked;
      var archive = true;
      var move = false;
      final ok = await appBottomSheet<bool>(
        context,
        StatefulBuilder(
          builder: (c, update) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.shopFinish, style: Theme.of(c).textTheme.titleLarge),
                Text(
                  list.checkedAmount.formatCurrency(wallet?.currency?.symbol),
                  style: Theme.of(c).textTheme.headlineMedium,
                ),
                Text(
                  l.shoppingListBoughtProgress(
                    list.checkedCount,
                    list.totalCount,
                  ),
                ),
                if (list.budgetLimit != null)
                  Text(
                    list.checkedAmount > list.budgetLimit!
                        ? l.shoppingListLimitExceededBanner(
                            (list.checkedAmount - list.budgetLimit!)
                                .formatCurrency(wallet?.currency?.symbol),
                          )
                        : l.shoppingListLimitRemainingText(
                            (list.budgetLimit! - list.checkedAmount)
                                .formatCurrency(wallet?.currency?.symbol),
                          ),
                  ),
                if (missing > 0) Text('${l.shopMissing} · $missing'),
                CheckboxListTile(
                  value: pay,
                  title: Text(
                    linked
                        ? l.shoppingListSyncAmountAction
                        : l.shoppingListTransferToExpense,
                  ),
                  subtitle: Text(wallet?.name ?? l.shoppingNoWallet),
                  onChanged: canPay ? (v) => update(() => pay = v!) : null,
                ),
                CheckboxListTile(
                  value: archive,
                  title: Text(l.shoppingListArchiveAction),
                  onChanged: (v) => update(() => archive = v!),
                ),
                if (list.totalCount > list.checkedCount)
                  CheckboxListTile(
                    value: move,
                    title: Text(l.shopMove),
                    onChanged: (v) => update(() => move = v!),
                  ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(l.shopFinish),
                ),
              ],
            ),
          ),
        ),
      );
      if (ok != true || !mounted) return;
      if (pay) {
        if (linked) {
          await _syncLinkedAmount(list, tx!);
          if (!mounted || ref.read(transactionNotifierProvider).error != null) {
            return;
          }
        } else if (!await _transferToTransaction(
          list,
          wallet,
          completing: true,
        )) {
          return;
        }
      }
      if (!mounted) return;
      final done = await ref
          .read(shoppingListNotifierProvider.notifier)
          .finish(
            list,
            archive: archive,
            move: move,
            registerUndo: prepareUndoNotice(
              context,
              archive ? l.shoppingListArchivedToast : l.shopMove,
              bottomMargin: archive ? 100 : 16,
            ),
          );
      if (done && mounted && archive && context.canPop()) context.pop();
    } finally {
      _change(() => _finishing = false);
    }
  }
}

class _QuantitySheet extends StatefulWidget {
  const _QuantitySheet(this.item);
  final ShoppingListItem item;
  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late final controller = TextEditingController(
    text: ShoppingQuantity.format(widget.item.quantity),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.item.name} · ${(widget.item.unit ?? ShoppingItemUnit.pcs).localizedName(l)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          QuantityStepper(controller: controller),
          const SizedBox(height: 12),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) {
              final qty = ShoppingQuantity.parse(value.text);
              return FilledButton(
                onPressed: qty == null
                    ? null
                    : () => Navigator.pop(context, qty),
                child: Text(l.settingTranSave),
              );
            },
          ),
        ],
      ),
    );
  }
}
