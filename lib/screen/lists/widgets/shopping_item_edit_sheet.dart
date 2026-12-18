import 'package:pecunia/util/shopping_input.dart';

import 'shopping_options.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/fields/quantity_stepper.dart';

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
  late Department _department;
  final _plan = NumberEditingController();
  final _nameKey = GlobalKey();
  final _priceKey = GlobalKey();
  final _qtyKey = GlobalKey();
  String? _nameError;
  String? _priceError;
  String? _qtyError;

  @override
  void initState() {
    super.initState();
    _unit = widget.item.unit;
    _department = departmentOf(widget.item);
    if (widget.item.price != null) {
      _plan.text = AmountExpressionParser.formatResult(widget.item.price!);
    }
    _nameCtrl = TextEditingController(text: widget.item.name);
    _priceCtrl = NumberEditingController();
    if (widget.item.effectivePrice != null && widget.item.effectivePrice! > 0) {
      _priceCtrl.text = AmountExpressionParser.formatResult(
        widget.item.effectivePrice!,
      );
    }
    if (widget.focusPrice) {
      _priceCtrl.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _priceCtrl.text.length,
      );
    }
    final initialQty = widget.item.quantity > 0 ? widget.item.quantity : 1.0;
    _qtyCtrl = TextEditingController(text: ShoppingQuantity.format(initialQty));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _plan.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    final priceRaw = _priceCtrl.text.trim();
    final parsedPrice = priceRaw.isEmpty ? null : _priceCtrl.completeAmount;
    final parsedQty = ShoppingQuantity.parse(_qtyCtrl.text);

    String? nextNameError;
    String? nextPriceError;
    String? nextQtyError;

    if (name.isEmpty) {
      nextNameError = l10n.shoppingItemNameRequired;
    }
    if (priceRaw.isNotEmpty && (parsedPrice == null || parsedPrice <= 0)) {
      nextPriceError = l10n.shoppingItemInvalidNumber;
    }
    if (widget.item.isChecked &&
        _plan.text.trim().isNotEmpty &&
        (_plan.completeAmount ?? 0) <= 0) {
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
      revealField(
        context,
        nextNameError != null
            ? _nameKey
            : nextPriceError != null
            ? _priceKey
            : _qtyKey,
      );
      return;
    }

    AppHaptics.light();
    Navigator.of(context).pop(
      widget.item.copyWith(
        name: name,
        price: widget.item.isChecked ? _plan.completeAmount : parsedPrice,
        clearPrice: widget.item.isChecked
            ? _plan.text.trim().isEmpty
            : parsedPrice == null,
        actualPrice: widget.item.isChecked ? parsedPrice : null,
        clearActual: !widget.item.isChecked || parsedPrice == null,
        estimated:
            widget.item.estimated &&
            !widget.item.isChecked &&
            parsedPrice == widget.item.price &&
            !widget.focusPrice,
        department: _department.name,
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
    final livePrice = _priceCtrl.completeAmount;
    final liveQty = ShoppingQuantity.parse(_qtyCtrl.text);
    final showLiveTotal =
        livePrice != null &&
        livePrice > 0 &&
        liveQty != null &&
        (liveQty - 1.0).abs() > 1e-6;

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
            key: _nameKey,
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
          AppSpaces.v12,
          TextField(
            key: _priceKey,
            controller: _priceCtrl,
            autofocus: widget.focusPrice,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-*/×÷− ]')),
            ],
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _priceError = null),
            decoration: InputDecoration(
              labelText: widget.item.isChecked
                  ? l10n.shopActual
                  : l10n.shoppingItemPriceLabel,
              errorText: _priceError,
              suffixText: sym.isNotEmpty ? sym : null,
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
          AppSpaces.v12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    QuantityStepper(
                      key: _qtyKey,
                      controller: _qtyCtrl,
                      height: 54,
                      borderColor: _qtyError != null
                          ? AppColors.errorOnSurface(context)
                          : AppColors.outlineVariant(context),
                      onSubmitted: (_) => _submit(),
                      onChanged: () => setState(() => _qtyError = null),
                      onTextChanged: () => setState(() => _qtyError = null),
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
              const SizedBox(width: 10),
              Expanded(child: _unitField(l10n)),
            ],
          ),
          AppSpaces.v12,
          if (widget.item.isChecked)
            TextField(
              controller: _plan,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${l10n.shopPlan} · ${l10n.shoppingItemPriceLabel}',
              ),
            ),
          DropdownButtonFormField<Department>(
            initialValue: _department,
            isExpanded: true,
            items: [
              for (final d in Department.values)
                DropdownMenuItem(
                  value: d,
                  child: Text(departmentName(d, l10n)),
                ),
            ],
            onChanged: (d) => setState(() => _department = d!),
          ),
          if (widget.item.barcode != null)
            Text('${l10n.shopBarcode} · ${widget.item.barcode}'),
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

  Widget _unitField(AppLocalizations l10n) => SizedBox(
    height: 54,
    child: DropdownButtonFormField<ShoppingItemUnit>(
      isExpanded: true,
      isDense: true,
      initialValue: _unit ?? ShoppingItemUnit.pcs,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 20,
        color: AppColors.onSurfaceVariant(context),
      ),
      decoration: InputDecoration(
        labelText: l10n.shoppingItemUnitLabel,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        filled: true,
        fillColor: AppColors.surfaceContainerLow(context),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.outlineVariant(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      selectedItemBuilder: (context) => [
        for (final u in ShoppingItemUnit.values)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              u.localizedName(l10n),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(height: 1.0),
            ),
          ),
      ],
      items: [
        for (final u in ShoppingItemUnit.values)
          DropdownMenuItem(value: u, child: Text(u.localizedName(l10n))),
      ],
      onChanged: (u) =>
          setState(() => _unit = u == ShoppingItemUnit.pcs ? null : u),
    ),
  );
}
