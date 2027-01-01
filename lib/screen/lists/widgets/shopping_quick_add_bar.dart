import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/shopping_quantity.dart';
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
    this.onBulkAdd,
    this.emptyList = false,
    this.tools,
    this.suggestions,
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
  final VoidCallback? onBulkAdd;
  final Widget? tools, suggestions;
  final bool emptyList;

  bool get _multiple =>
      nameController.text
          .split(RegExp(r'[\r\n]+'))
          .where((line) => line.trim().isNotEmpty)
          .take(2)
          .length >
      1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(0, 10, 0, math.max(bottomPadding, 10.0)),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?suggestions,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (tools != null) ...[tools!, const SizedBox(width: 8)],
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, field) => TextField(
                      controller: nameController,
                      focusNode: nameFocus,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onEditingComplete: () {},
                      onSubmitted: (_) => onSubmit(),
                      decoration: InputDecoration(
                        hintText: field.maxWidth < 205
                            ? l10n.shoppingItemNameLabel
                            : l10n.shoppingItemAddHint,
                        hintMaxLines: 1,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        suffixIcon: onBulkAdd == null
                            ? null
                            : IconButton(
                                key: const ValueKey('quick_add_bulk_btn'),
                                tooltip: l10n.shopBulk,
                                onPressed: onBulkAdd,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.playlist_add_rounded,
                                  size: 22,
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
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
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: nameController,
                  builder: (context, value, _) {
                    final hasName = value.text.trim().isNotEmpty;
                    return Tooltip(
                      message: l10n.shoppingItemAddHint,
                      child: Material(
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
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => ListenableBuilder(
              listenable: Listenable.merge([
                nameFocus,
                priceFocus,
                qtyFocus,
                nameController,
                priceController,
                qtyController,
              ]),
              builder: (context, child) {
                final expanded =
                    (emptyList && constraints.maxWidth >= 360) ||
                    unit != null ||
                    nameFocus.hasFocus ||
                    priceFocus.hasFocus ||
                    qtyFocus.hasFocus ||
                    nameController.text.isNotEmpty ||
                    priceController.text.isNotEmpty ||
                    qtyController.text != '1';
                return expanded && !_multiple
                    ? child!
                    : const SizedBox.shrink();
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      QuantityStepper(
                        controller: qtyController,
                        focusNode: qtyFocus,
                        width: 124,
                        onSubmitted: (_) => onSubmit(),
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 74),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.only(left: 10, right: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow(context),
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<ShoppingItemUnit>(
                              value: unit ?? ShoppingItemUnit.pcs,
                              isDense: true,
                              isExpanded: true,
                              alignment: Alignment.center,
                              borderRadius: AppRadius.mdAll,
                              style: AppTextStyle.labelMd(
                                color: AppColors.onSurface(context),
                              ),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.onSurfaceVariant(context),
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
                                  DropdownMenuItem(
                                    value: u,
                                    child: Text(
                                      u.localizedName(l10n),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (u) => onUnitChanged(
                                u == ShoppingItemUnit.pcs ? null : u,
                              ),
                            ),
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
                            labelText: l10n.shoppingItemPriceHint,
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
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              nameController,
              qtyController,
              priceController,
            ]),
            builder: (context, _) {
              if (_multiple) return const SizedBox.shrink();
              final quantity = qtyController.text.trim().isEmpty
                  ? 1.0
                  : ShoppingQuantity.parse(qtyController.text);
              final price = priceController.completeAmount;
              if (priceController.text.trim().isEmpty ||
                  price == null ||
                  price <= 0 ||
                  quantity == null) {
                return const SizedBox.shrink();
              }
              final unitName = (unit ?? ShoppingItemUnit.pcs).localizedName(
                l10n,
              );
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      '${ShoppingQuantity.format(quantity)} $unitName × ${price.formatCurrency(currencySymbol)}',
                      style: AppTextStyle.bodySm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                    Text(
                      l10n.shoppingItemLineTotal(
                        (quantity * price).formatCurrency(currencySymbol),
                      ),
                      style: AppTextStyle.labelMd(
                        color: AppColors.onSurface(context),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
