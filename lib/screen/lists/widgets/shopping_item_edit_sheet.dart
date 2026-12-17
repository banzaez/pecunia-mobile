import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

Future<ShoppingListItem?> showShoppingItemEditSheet(
  BuildContext context, {
  required ShoppingListItem item,
  String? currencySymbol,
  bool roundUp = false,
  bool focusPrice = false,
}) {
  return appBottomSheet<ShoppingListItem>(
    context,
    _ShoppingItemEditBody(
      item: item,
      currencySymbol: currencySymbol,
      roundUp: roundUp,
      focusPrice: focusPrice,
    ),
  );
}

class _ShoppingItemEditBody extends StatefulWidget {
  const _ShoppingItemEditBody({
    required this.item,
    this.currencySymbol,
    this.roundUp = false,
    this.focusPrice = false,
  });

  final ShoppingListItem item;
  final String? currencySymbol;
  final bool roundUp;
  final bool focusPrice;

  @override
  State<_ShoppingItemEditBody> createState() => _ShoppingItemEditBodyState();
}

class _ShoppingItemEditBodyState extends State<_ShoppingItemEditBody> {
  late final TextEditingController _nameCtrl;
  late final NumberEditingController _priceCtrl;
  late final TextEditingController _qtyCtrl;
  ShoppingItemUnit? _unit;
  String? _nameError;
  String? _priceError;
  String? _qtyError;

  @override
  void initState() {
    super.initState();
    _unit = widget.item.unit;
    _nameCtrl = TextEditingController(text: widget.item.name);
    _priceCtrl = NumberEditingController();
    if (widget.item.price != null && widget.item.price! > 0) {
      _priceCtrl.text = AmountExpressionParser.formatResult(widget.item.price!);
    }
    final initialQty = widget.item.quantity > 0 ? widget.item.quantity : 1.0;
    _qtyCtrl = TextEditingController(
      text: AmountExpressionParser.formatResult(initialQty),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  double? _parseQty() {
    final normalized = _qtyCtrl.text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final val = double.tryParse(normalized);
    if (val == null || !val.isFinite || val <= 0) return null;
    return val;
  }

  void _changeQty(double delta) {
    AppHaptics.selection();
    final current = _parseQty() ?? 1.0;
    final next = (current + delta).clamp(1.0, 9999.0);
    setState(() {
      _qtyError = null;
      _qtyCtrl.text = AmountExpressionParser.formatResult(next);
    });
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    final priceRaw = _priceCtrl.text.trim();
    final parsedPrice = priceRaw.isEmpty
        ? null
        : AmountExpressionParser.evaluate(priceRaw);
    final parsedQty = _parseQty();

    String? nextNameError;
    String? nextPriceError;
    String? nextQtyError;

    if (name.isEmpty) {
      nextNameError = l10n.shoppingItemNameRequired;
    }
    if (priceRaw.isNotEmpty && (parsedPrice == null || parsedPrice <= 0)) {
      nextPriceError = l10n.shoppingItemInvalidNumber;
    }
    if (parsedQty == null) {
      nextQtyError = l10n.shoppingItemInvalidNumber;
    }

    if (nextNameError != null ||
        nextPriceError != null ||
        nextQtyError != null) {
      setState(() {
        _nameError = nextNameError;
        _priceError = nextPriceError;
        _qtyError = nextQtyError;
      });
      return;
    }

    AppHaptics.light();
    Navigator.of(context).pop(
      widget.item.copyWith(
        name: name,
        price: parsedPrice,
        clearPrice: parsedPrice == null,
        quantity: parsedQty!,
        unit: _unit,
        clearUnit: _unit == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sym = widget.currencySymbol ?? '';
    final livePrice = AmountExpressionParser.evaluate(_priceCtrl.text);
    final liveQty = _parseQty();
    final showLiveTotal =
        livePrice != null &&
        livePrice > 0 &&
        liveQty != null &&
        (liveQty - 1.0).abs() > 1e-6;
    final currentQty = liveQty ?? 1.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.shoppingItemEditTitle,
            textAlign: TextAlign.center,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          AppSpaces.v16,
          TextField(
            controller: _nameCtrl,
            autofocus: !widget.focusPrice,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            decoration: InputDecoration(
              labelText: l10n.shoppingItemNameLabel,
              errorText: _nameError,
              filled: true,
              fillColor: AppColors.surfaceContainerLow(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
            ),
          ),
          AppSpaces.v12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _priceCtrl,
                  autofocus: widget.focusPrice,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[0-9.,+\-*/×÷− ]'),
                    ),
                  ],
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _priceError = null),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.shoppingItemPriceLabel,
                    errorText: _priceError,
                    suffixText: sym.isNotEmpty ? sym : null,
                    filled: true,
                    fillColor: AppColors.surfaceContainerLow(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppColors.outlineVariant(context),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppColors.outlineVariant(context),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _qtyError != null
                              ? AppColors.errorOnSurface(context)
                              : AppColors.outlineVariant(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: currentQty > 1
                                ? () => _changeQty(-1)
                                : null,
                            icon: const Icon(Icons.remove_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 40,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _qtyCtrl,
                              textAlign: TextAlign.center,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              onChanged: (_) =>
                                  setState(() => _qtyError = null),
                              onSubmitted: (_) => _submit(),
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
                            onPressed: () => _changeQty(1),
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
                    ),
                    if (_qtyError != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _qtyError!,
                        style: AppTextStyle.labelSm(
                          color: AppColors.errorOnSurface(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (showLiveTotal) ...[
            const SizedBox(height: 8),
            Text(
              l10n.shoppingItemLineTotal(
                (livePrice * liveQty).formatCurrency(
                  widget.currencySymbol,
                  roundUp: widget.roundUp,
                ),
              ),
              textAlign: TextAlign.end,
              style: AppTextStyle.labelMd(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ],
          AppSpaces.v12,
          DropdownButtonFormField<ShoppingItemUnit>(
            initialValue: _unit ?? ShoppingItemUnit.pcs,
            decoration: InputDecoration(
              labelText: l10n.shoppingItemUnitLabel,
              filled: true,
              fillColor: AppColors.surfaceContainerLow(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
            ),
            items: [
              for (final u in ShoppingItemUnit.values)
                DropdownMenuItem(value: u, child: Text(u.localizedName(l10n))),
            ],
            onChanged: (u) =>
                setState(() => _unit = u == ShoppingItemUnit.pcs ? null : u),
          ),
          AppSpaces.v20,
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.primary(context),
              foregroundColor: AppColors.onPrimary(context),
              shape: const StadiumBorder(),
            ),
            onPressed: _submit,
            child: Text(
              l10n.settingTranSave,
              style: AppTextStyle.titleMd(color: AppColors.onPrimary(context)),
            ),
          ),
        ],
      ),
    );
  }
}
