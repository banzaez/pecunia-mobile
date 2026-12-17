import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/fields/quantity_stepper.dart';

class ShoppingQuickAddBar extends StatelessWidget {
  const ShoppingQuickAddBar({
    super.key,
    required this.nameController,
    required this.priceController,
    required this.qtyController,
    required this.nameFocus,
    required this.currencySymbol,
    required this.priceFocus,
    required this.qtyFocus,
    required this.unit,
    required this.onUnitChanged,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final NumberEditingController priceController;
  final TextEditingController qtyController;
  final FocusNode nameFocus;
  final FocusNode priceFocus;
  final FocusNode qtyFocus;
  final String? currencySymbol;
  final ShoppingItemUnit? unit;
  final ValueChanged<ShoppingItemUnit?> onUnitChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, math.max(bottomPadding, 10.0)),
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
                      borderRadius: AppRadius.mdAll,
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
              QuantityStepper(
                controller: qtyController,
                focusNode: qtyFocus,
                width: 116,
                onSubmitted: (_) => onSubmit(),
              ),
              const SizedBox(width: 6),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow(context),
                  borderRadius: AppRadius.mdAll,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ShoppingItemUnit>(
                    value: unit ?? ShoppingItemUnit.pcs,
                    isDense: true,
                    borderRadius: AppRadius.mdAll,
                    style: AppTextStyle.labelMd(
                      color: AppColors.onSurface(context),
                    ),
                    icon: const Icon(Icons.arrow_drop_down_rounded, size: 20),
                    items: [
                      for (final u in ShoppingItemUnit.values)
                        DropdownMenuItem(
                          value: u,
                          child: Text(u.localizedName(l10n)),
                        ),
                    ],
                    onChanged: (u) =>
                        onUnitChanged(u == ShoppingItemUnit.pcs ? null : u),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: priceController,
                  focusNode: priceFocus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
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
                      borderRadius: AppRadius.mdAll,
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
