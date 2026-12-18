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

}
