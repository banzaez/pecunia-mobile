part of 'shopping_list_detail_screen.dart';

extension _ShoppingActions on _ShoppingListDetailScreenState {
  AppLocalizations get _l => AppLocalizations.of(context);
  ShoppingInput get _parser {
    final l = _l;
    if (_cachedParser != null && _parserLocale == l.localeName) {
      return _cachedParser!;
    }
    _parserLocale = l.localeName;
    return _cachedParser = ShoppingInput({
      for (final u in ShoppingItemUnit.values)
        u.localizedName(l).toLowerCase(): u,
    });
  }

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
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        title: Text(
          drafts.first.isChecked
              ? l.shoppingListCheckedTotalLabel
              : l.shopMerge,
          style: AppTextStyle.titleLg(color: AppColors.onSurface(c)),
        ),
        content: SingleChildScrollView(
          child: Text(
            batch.matches.join('\n'),
            style: AppTextStyle.bodyMd(color: AppColors.onSurfaceVariant(c)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.shopAdd),
          ),
          FilledButton(
            style: FilledButton.styleFrom(shape: const StadiumBorder()),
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
      final l = _l;
      if (raw.contains('\n') || raw.contains('\r')) {
        final lines = _parser.lines(raw, list.id, literal: _literal);
        if (lines.length > 1) {
          final total = lines.fold<double>(
            0,
            (sum, item) => sum + item.lineTotal,
          );
          final missing = lines.where((i) => i.effectivePrice == null).length;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                ActionChip(
                  label: Text('${l.shopAdd} · ${lines.length}'),
                  onPressed: () => _addQuickItem(list),
                ),
                const SizedBox(width: 8),
                Text(
                  [
                    if (total > 0) total.formatCurrency(symbol),
                    if (missing > 0) '${l.shopMissing} · $missing',
                  ].join('  '),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l.shopLiteral),
                  selected: _literal,
                  onSelected: (v) => _change(() => _literal = v),
                ),
              ],
            ),
          );
        }
      }
      final parsed = _parser.parse(raw, list.id);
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
                    style: AppTextStyle.labelSm(
                      color: AppColors.onSurfaceVariant(c),
                    ),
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

  Widget? _tools(ShoppingList list, String? symbol) {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      return null;
    }
    final l = _l;
    if (_scanning) {
      return const SizedBox.square(
        dimension: 26,
        child: CircularProgressIndicator(),
      );
    }
    return PopupMenuButton<ImageSource>(
      tooltip: l.shopReceipt,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      onSelected: (source) => _scanReceipt(list, symbol, source),
      itemBuilder: (_) => [
        for (final source in ImageSource.values)
          PopupMenuItem(
            value: source,
            child: Row(
              children: [
                Icon(
                  source == ImageSource.camera
                      ? Icons.photo_camera_outlined
                      : Icons.photo_library_outlined,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    source == ImageSource.camera ? l.shopCamera : l.shopGallery,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow(context),
          borderRadius: AppRadius.mdAll,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.document_scanner_outlined,
          size: 20,
          color: AppColors.onSurfaceVariant(context),
        ),
      ),
    );
  }

  Future<void> _scanReceipt(
    ShoppingList list,
    String? symbol,
    ImageSource source,
  ) async {
    final l = _l;
    String text;
    _change(() => _scanning = true);
    try {
      final result = await readReceiptPhoto(source, locale: l.localeName);
      if (!mounted || result == null) return;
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
    if (!mounted) return;
    await _openBulkImport(list, symbol, text: text, receipt: true);
  }

  Future<void> _openBulkImport(
    ShoppingList list,
    String? symbol, {
    String text = '',
    bool receipt = false,
  }) async {
    final items = await appBottomSheet<List<ShoppingListItem>>(
      context,
      ShoppingImport(
        parser: _parser,
        listId: list.id,
        text: text,
        receipt: receipt,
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
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        title: Text(
          '${l.shopClear} · ${l.shopHistory}',
          style: AppTextStyle.titleLg(color: AppColors.onSurface(c)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(l.dialogDeleteCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.errorOnSurface(c),
            ),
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
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              item.name,
              textAlign: TextAlign.center,
              style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
            ),
            const SizedBox(height: 4),
            Text(
              departmentName(departmentOf(item), l),
              textAlign: TextAlign.center,
              style: AppTextStyle.bodySm(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
            AppSpaces.v16,
            AppCard(
              padding: EdgeInsets.zero,
              radius: AppRadius.xlAll,
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      leading: Icon(
                        pinned == null
                            ? Icons.star_outline_rounded
                            : Icons.star_rounded,
                        color: pinned == null
                            ? AppColors.onSurface(context)
                            : AppColors.warningColor(context),
                      ),
                      title: Text(
                        l.shopPin,
                        style: AppTextStyle.bodyMd(
                          color: AppColors.onSurface(context),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, 'pin'),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.outlineVariant(context),
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.errorOnSurface(context),
                      ),
                      title: Text(
                        l.dialogDeleteDelete,
                        style: AppTextStyle.bodyMd(
                          color: AppColors.errorOnSurface(context),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, 'delete'),
                    ),
                  ],
                ),
              ),
            ),
            if (prices.isNotEmpty) ...[
              AppSpaces.v16,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l.shopHistory,
                      style: AppTextStyle.labelMd(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    if (change != null)
                      Text(
                        '${change > 0 ? "+" : ""}${change.toStringAsFixed(1)}%',
                        style: AppTextStyle.labelSm(
                          color: change > 0
                              ? AppColors.errorOnSurface(context)
                              : AppColors.incomeOnSurface(context),
                        ),
                      ),
                  ],
                ),
              ),
              AppSpaces.v8,
              AppCard(
                padding: EdgeInsets.zero,
                radius: AppRadius.xlAll,
                color: AppColors.surfaceContainerLow(context),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (idx, i) in prices.indexed) ...[
                      if (idx > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.outlineVariant(context),
                        ),
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 2,
                        ),
                        title: Text(
                          '${i.effectivePrice!.formatCurrency(symbol)} / ${(i.unit ?? ShoppingItemUnit.pcs).localizedName(l)}',
                          style: AppTextStyle.monoMd(
                            color: AppColors.onSurface(context),
                          ),
                        ),
                        subtitle: _history.dates[i.id] == null
                            ? null
                            : Text(
                                MaterialLocalizations.of(context)
                                    .formatMediumDate(_history.dates[i.id]!),
                                style: AppTextStyle.bodySm(
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                        trailing: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 112),
                          child: Text(
                            ref
                                    .read(shoppingListNotifierProvider)
                                    .listById(i.listId)
                                    ?.title ??
                                '',
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.bodySm(
                              color: AppColors.onSurfaceVariant(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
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
      final symbol = wallet?.currency?.symbol;
      final roundUp = wallet?.isRoundUp ?? false;
      final overLimit =
          list.budgetLimit != null && list.checkedAmount > list.budgetLimit!;
      final ok = await appBottomSheet<bool>(
        context,
        StatefulBuilder(
          builder: (c, update) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.shopFinish,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.titleLg(color: AppColors.onSurface(c)),
                ),
                AppSpaces.v16,
                AppCard(
                  padding: const EdgeInsets.all(16),
                  radius: AppRadius.xlAll,
                  color: AppColors.surfaceContainerLow(c),
                  borderColor: overLimit
                      ? AppColors.errorOnSurface(c).withValues(alpha: 0.45)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.shoppingListCheckedTotalLabel,
                                  style: AppTextStyle.labelMd(
                                    color: AppColors.onSurfaceVariant(c),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  list.checkedAmount.formatCurrency(
                                    symbol,
                                    roundUp: roundUp,
                                  ),
                                  style: AppTextStyle.displayLgMobile(
                                    color: overLimit
                                        ? AppColors.errorOnSurface(c)
                                        : AppColors.onSurface(c),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer(c),
                              borderRadius: AppRadius.fullAll,
                            ),
                            child: Text(
                              l.shoppingListBoughtProgress(
                                list.checkedCount,
                                list.totalCount,
                              ),
                              style: AppTextStyle.labelSm(
                                color: AppColors.onSurfaceVariant(c),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (list.budgetLimit != null) ...[
                        AppSpaces.v12,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: overLimit
                                ? AppColors.errorContainer(c)
                                : AppColors.surfaceContainer(c),
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                overLimit
                                    ? Icons.warning_amber_rounded
                                    : Icons.account_balance_wallet_outlined,
                                size: 16,
                                color: overLimit
                                    ? AppColors.errorOnSurface(c)
                                    : AppColors.onSurfaceVariant(c),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  overLimit
                                      ? l.shoppingListLimitExceededBanner(
                                          (list.checkedAmount -
                                                  list.budgetLimit!)
                                              .formatCurrency(
                                                symbol,
                                                roundUp: roundUp,
                                              ),
                                        )
                                      : l.shoppingListLimitRemainingText(
                                          (list.budgetLimit! -
                                                  list.checkedAmount)
                                              .formatCurrency(
                                                symbol,
                                                roundUp: roundUp,
                                              ),
                                        ),
                                  style: AppTextStyle.bodySm(
                                    color: overLimit
                                        ? AppColors.errorOnSurface(c)
                                        : AppColors.onSurfaceVariant(c),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (missing > 0) ...[
                        AppSpaces.v8,
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.warningColor(c),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${l.shopMissing} · $missing',
                                style: AppTextStyle.bodySm(
                                  color: AppColors.warningColor(c),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpaces.v12,
                AppCard(
                  padding: EdgeInsets.zero,
                  radius: AppRadius.xlAll,
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _FinishOptionTile(
                          icon: Icons.receipt_long_outlined,
                          value: pay,
                          title: linked
                              ? l.shoppingListSyncAmountAction
                              : l.shoppingListTransferToExpense,
                          subtitle: wallet?.name ?? l.shoppingNoWallet,
                          onChanged: canPay
                              ? (v) => update(() => pay = v!)
                              : null,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.outlineVariant(c),
                        ),
                        _FinishOptionTile(
                          icon: Icons.inventory_2_outlined,
                          value: archive,
                          title: l.shoppingListArchiveAction,
                          onChanged: (v) => update(() => archive = v!),
                        ),
                        if (list.totalCount > list.checkedCount) ...[
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.outlineVariant(c),
                          ),
                          _FinishOptionTile(
                            icon: Icons.drive_file_move_outlined,
                            value: move,
                            title: l.shopMove,
                            onChanged: (v) => update(() => move = v!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                AppSpaces.v20,
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: AppColors.primary(c),
                    foregroundColor: AppColors.onPrimary(c),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(
                    l.shopFinish,
                    style: AppTextStyle.titleMd(color: AppColors.onPrimary(c)),
                  ),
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
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${widget.item.name} · ${(widget.item.unit ?? ShoppingItemUnit.pcs).localizedName(l)}',
            textAlign: TextAlign.center,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          AppSpaces.v16,
          Center(child: QuantityStepper(controller: controller)),
          AppSpaces.v20,
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) {
              final qty = ShoppingQuantity.parse(value.text);
              return FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: AppColors.primary(context),
                  foregroundColor: AppColors.onPrimary(context),
                  shape: const StadiumBorder(),
                ),
                onPressed: qty == null
                    ? null
                    : () => Navigator.pop(context, qty),
                child: Text(
                  l.settingTranSave,
                  style: AppTextStyle.titleMd(
                    color: qty == null
                        ? AppColors.onSurfaceVariant(context)
                        : AppColors.onPrimary(context),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FinishOptionTile extends StatelessWidget {
  const _FinishOptionTile({
    required this.icon,
    required this.value,
    required this.title,
    this.subtitle,
    required this.onChanged,
  });

  final IconData icon;
  final bool value;
  final String title;
  final String? subtitle;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final muted = AppColors.onSurfaceVariant(context);
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary(context),
      checkboxShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      visualDensity: const VisualDensity(vertical: -1),
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer(context),
          borderRadius: AppRadius.mdAll,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.onSurface(context) : muted,
        ),
      ),
      title: Text(
        title,
        style: AppTextStyle.bodyMd(
          color: enabled ? AppColors.onSurface(context) : muted,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTextStyle.bodySm(color: muted)),
    );
  }
}
