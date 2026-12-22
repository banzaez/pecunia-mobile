import 'package:pecunia/util/app_snackbars.dart';

import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/util/shopping_input.dart';

import 'shopping_options.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

class ShoppingListFormResult {
  const ShoppingListFormResult({
    required this.title,
    this.style = 0,
    this.tint = 0,
    this.items = const [],
    this.walletId,
    this.budgetLimit,
  });

  final String title;
  final int style, tint;
  final List<ShoppingListItem> items;
  final int? walletId;
  final double? budgetLimit;
}

Future<ShoppingListFormResult?> showShoppingListFormSheet(
  BuildContext context, {
  ShoppingList? existing,
}) {
  return appBottomSheet<ShoppingListFormResult>(
    context,
    _ShoppingListFormBody(existing: existing),
    edgeToEdge: true,
  );
}

class _ShoppingListFormBody extends ConsumerStatefulWidget {
  const _ShoppingListFormBody({this.existing});

  final ShoppingList? existing;

  @override
  ConsumerState<_ShoppingListFormBody> createState() =>
      _ShoppingListFormBodyState();
}

class _ShoppingListFormBodyState extends ConsumerState<_ShoppingListFormBody> {
  late final TextEditingController _titleCtrl;
  late final NumberEditingController _limitCtrl;
  int? _walletId;
  int _style = 0, _tint = 0;
  List<Map<String, Object?>> _templates = [];
  List<ShoppingListItem> _items = [];
  int? _sourceWallet;
  bool _busy = false;
  Future<void> _loadOptions() async {
    try {
      final table = ref.read(sqlProviderProvider).shoppingLists;
      final templates = await table.templates();
      final lists = await table.selectAll();
      if (!mounted) return;
      setState(() {
        _templates = List.of(templates);
        if (lists.isNotEmpty && !_walletTouched) {
          lists.sort((a, b) => b.id.compareTo(a.id));
          _walletId = lists.first.walletId;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _titleError = AppLocalizations.of(context).error);
      }
    }
  }

  bool _walletTouched = false;

  Widget _presets(AppLocalizations l) {
    final choices = [
      (
        '${l.rfcGroceries} · ${l.tranRepeatWeekly}',
        1,
        [l.shopMilk, l.shopBread, l.shopEggs],
      ),
      (
        '${l.rfcGroceries} · ${l.tranRepeatMonthly}',
        1,
        [l.shopRice, l.shopPasta, l.shopOil],
      ),
      (l.shopHousehold, 2, [l.shopSoap, l.shopDetergent, l.shopBags]),
      (l.rfcTravelAndVacations, 6, [l.shopWater, l.shopSnacks, l.shopWipes]),
    ];
    return PopupMenuButton<int>(
      onSelected: (index) => setState(() {
        final (title, style, names) = choices[index];
        _titleCtrl.text = title;
        _style = style;
        _sourceWallet = _walletId;
        _items = [
          for (final (i, name) in names.indexed)
            ShoppingListItem(
              listId: 0,
              name: name,
              sort: i + 1,
              department: switch (index) {
                0 when i == 0 => 'dairy',
                2 => 'household',
                3 when i == 0 => 'drinks',
                3 when i == 2 => 'household',
                _ => 'pantry',
              },
            ),
        ];
      }),
      itemBuilder: (_) => [
        for (final (i, preset) in choices.indexed)
          PopupMenuItem(
            value: i,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(preset.$1),
              subtitle: Text(preset.$3.join(' · ')),
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.playlist_add),
            const SizedBox(width: 6),
            Text(l.shopTemplate),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }

  void _choose(Map<String, Object?> row) {
    final data = jsonDecode(row['payload'] as String) as Map<String, Object?>;
    final list = ShoppingList.fromMap(data['list'] as Map<String, Object?>);
    final rawItems = data['items'] as List<Object?>;
    setState(() {
      _titleCtrl.text = list.title;
      _walletTouched = true;
      _sourceWallet = _walletId = list.walletId;
      _limitCtrl.text = list.budgetLimit == null
          ? ''
          : AmountExpressionParser.formatResult(list.budgetLimit!);
      _style = list.style;
      _tint = list.tint;
      _items = [
        for (final i in rawItems)
          ShoppingListItem.fromMap(i as Map<String, Object?>),
      ];
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.existing == null && !_initialized) {
      _initialized = true;
      final l = AppLocalizations.of(context);
      _titleCtrl.text =
          '${l.shoppingListsTitle} · ${DateFormat.MMMd(l.localeName).format(DateTime.now())}';
      _titleCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _titleCtrl.text.length,
      );
    }
  }

  bool _initialized = false;
  final _titleKey = GlobalKey();
  final _limitKey = GlobalKey();
  String? _titleError;
  String? _limitError;

  @override
  void initState() {
    super.initState();
    _style = widget.existing?.style ?? 0;
    _tint = widget.existing?.tint ?? 0;
    if (widget.existing == null) _loadOptions();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _limitCtrl = NumberEditingController();
    final existingLimit = widget.existing?.budgetLimit;
    if (existingLimit != null && existingLimit > 0) {
      _limitCtrl.text = AmountExpressionParser.formatResult(existingLimit);
    }
    final activeWalletId = ref.read(transactionNotifierProvider).walletId;
    final wallets = ref.read(walletNotifierProvider).wallets;
    _walletId = widget.existing != null
        ? widget.existing!.walletId
        : activeWalletId > 0
        ? activeWalletId
        : wallets.firstOrNull?.id;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(int? resolvedWalletId) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final title = _titleCtrl.text.trim();
    final limitRaw = _limitCtrl.text.trim();
    final parsedLimit = limitRaw.isEmpty ? null : _limitCtrl.completeAmount;

    String? nextTitleError;
    String? nextLimitError;
    if (title.isEmpty) {
      nextTitleError = l10n.shoppingListTitleRequired;
    }
    if (limitRaw.isNotEmpty && (parsedLimit == null || parsedLimit <= 0)) {
      nextLimitError = l10n.shoppingItemInvalidNumber;
    }
    if (nextTitleError != null || nextLimitError != null) {
      setState(() {
        _titleError = nextTitleError;
        _limitError = nextLimitError;
      });
      revealField(context, nextTitleError != null ? _titleKey : _limitKey);
      return;
    }

    var items = _items;
    if (items.isNotEmpty) {
      _busy = true;
      try {
        final wallets = ref.read(walletNotifierProvider).wallets;
        String? currency(int? id) =>
            wallets.where((w) => w.id == id).firstOrNull?.currency?.code;
        if (currency(_sourceWallet) != currency(resolvedWalletId)) {
          items = [
            for (final i in items)
              i.copyWith(clearPrice: true, estimated: false),
          ];
        }
        final history = ShoppingHistory(
          await ref.read(sqlProviderProvider).shoppingLists.history(),
          currency(resolvedWalletId),
        );
        items = items.map(history.refresh).toList();
      } catch (_) {
        if (mounted) setState(() => _titleError = l10n.error);
        return;
      } finally {
        _busy = false;
      }
      if (!mounted) return;
    }
    AppHaptics.light();
    Navigator.of(context).pop(
      ShoppingListFormResult(
        title: title,
        style: _style,
        tint: _tint,
        items: items,
        walletId: resolvedWalletId,
        budgetLimit: parsedLimit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    Wallet? selectedWallet;
    for (final w in wallets) {
      if (w.id == _walletId) {
        selectedWallet = w;
        break;
      }
    }
    final currencySymbol = selectedWallet?.currency?.symbol ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    widget.existing == null
                        ? l10n.shoppingListCreateTitle
                        : l10n.shoppingListEditTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.titleLg(
                      color: AppColors.onSurface(context),
                    ),
                  ),
                ),
                if (widget.existing == null)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _presets(l10n),
                        for (final t in _templates)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 6),
                            child: InputChip(
                              label: Text(t['title'] as String),
                              onPressed: () => _choose(t),
                              onDeleted: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: Text(t['title'] as String),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(c),
                                        child: Text(l10n.dialogDeleteCancel),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(c, true),
                                        child: Text(l10n.dialogDeleteDelete),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true && mounted && context.mounted) {
                                  final table = ref
                                      .read(sqlProviderProvider)
                                      .shoppingLists;
                                  final notice = prepareUndoNotice(
                                    context,
                                    '${l10n.undoDeleted} · ${l10n.shopTemplate} · ${t["title"]}',
                                  );
                                  await table.removeTemplate(t['_id'] as int);
                                  notice(() async {
                                    await table.restoreTemplate(t);
                                    final templates = await table.templates();
                                    if (mounted) {
                                      setState(
                                        () => _templates = List.of(templates),
                                      );
                                    }
                                  });
                                  if (mounted) {
                                    setState(
                                      () => _templates.removeWhere(
                                        (row) => row['_id'] == t['_id'],
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                if (_items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow(context),
                        borderRadius: AppRadius.mdAll,
                        border: Border.all(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${l10n.shopTemplate} · ${_items.length}',
                                  style: AppTextStyle.labelMd(
                                    color: AppColors.onSurface(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _items.map((i) => i.name).join(' · '),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.bodySm(
                                    color: AppColors.onSurfaceVariant(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.onSurfaceVariant(context),
                            ),
                            onPressed: () => setState(() => _items = []),
                          ),
                        ],
                      ),
                    ),
                  ),
                AppSpaces.v16,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    key: _titleKey,
                    controller: _titleCtrl,
                    selectAllOnFocus: widget.existing == null,
                    autofocus: false,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_titleError != null) {
                        setState(() => _titleError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: l10n.shoppingListNameLabel,
                      hintText: l10n.shoppingListNameHint,
                      errorText: _titleError,
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow(context),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.mdAll,
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.mdAll,
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      for (final (i, title) in shoppingTitles(l10n).indexed)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: i < shoppingIcons.length - 1 ? 8 : 0,
                          ),
                          child: _StyleChip(
                            icon: shoppingIcons[i],
                            label: title,
                            isSelected: _style == i,
                            onTap: () => setState(() {
                              if (widget.existing == null && _items.isEmpty) {
                                _titleCtrl.text = title;
                              }
                              _style = i;
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    children: [
                      for (final (i, color) in shoppingColors.indexed)
                        IconButton(
                          onPressed: () => setState(() => _tint = i),
                          icon: Icon(
                            _tint == i
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: color,
                          ),
                        ),
                    ],
                  ),
                ),

                AppSpaces.v12,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    key: _limitKey,
                    controller: _limitCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9.,+\-*/×÷− ]'),
                      ),
                    ],
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_limitError != null) {
                        setState(() => _limitError = null);
                      }
                    },
                    onSubmitted: (_) => _submit(selectedWallet?.id),
                    decoration: InputDecoration(
                      labelText: l10n.shoppingListLimitLabel,
                      hintText: l10n.shoppingListLimitHint,
                      errorText: _limitError,
                      suffixText: currencySymbol.isNotEmpty
                          ? currencySymbol
                          : null,
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow(context),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.mdAll,
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.mdAll,
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                    ),
                  ),
                ),
                if (wallets.isNotEmpty) ...[
                  AppSpaces.v12,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: DropdownButtonFormField<int>(
                      key: ValueKey(_walletId),
                      initialValue: selectedWallet?.id ?? 0,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.shoppingListWalletLabel,
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow(context),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.mdAll,
                          borderSide: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.mdAll,
                          borderSide: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                      ),
                      items: [
                        DropdownMenuItem<int>(
                          value: 0,
                          child: Text(l10n.shoppingNoWallet),
                        ),
                        for (final w in wallets)
                          DropdownMenuItem<int>(
                            value: w.id,
                            child: Text(
                              [w.name, ?w.currency?.code].join(' · '),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        _walletTouched = true;
                        setState(() => _walletId = value == 0 ? null : value);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.primary(context),
              foregroundColor: AppColors.onPrimary(context),
              shape: const StadiumBorder(),
            ),
            onPressed: () => _submit(selectedWallet?.id),
            child: Text(
              l10n.settingTranSave,
              style: AppTextStyle.titleMd(color: AppColors.onPrimary(context)),
            ),
          ),
        ),
      ],
    );
  }
}

class _StyleChip extends StatelessWidget {
  const _StyleChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.inverseSurface(context)
        : AppColors.surfaceContainerLow(context);
    final fgColor = isSelected
        ? AppColors.inverseOnSurface(context)
        : AppColors.onSurface(context);
    final iconColor = isSelected
        ? AppColors.inverseOnSurface(context)
        : AppColors.primary(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: isSelected ? bgColor : AppColors.outlineVariant(context),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: iconColor),
                const SizedBox(width: 6),
                Text(label, style: AppTextStyle.labelMd(color: fgColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
