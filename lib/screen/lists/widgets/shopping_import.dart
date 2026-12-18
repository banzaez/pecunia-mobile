import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/shopping_input.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_card.dart';

Future<String?> readReceiptPhoto(ImageSource source, {String? locale}) async {
  final photo = await ImagePicker().pickImage(
    source: source,
    maxWidth: 2200,
    maxHeight: 2800,
    requestFullMetadata: false,
  );
  if (photo == null) return null;
  final text = await const MethodChannel('pecunia/shopping')
      .invokeMethod<String>('receipt', {
        'bytes': await photo.readAsBytes(),
        'locale': ?locale,
      });
  if (text == null || text.trim().isEmpty) throw const FormatException();
  return text;
}

String describeItem(ShoppingListItem i, AppLocalizations l, String? symbol) {
  final quantity = ShoppingQuantity.format(i.quantity);
  final unit = (i.unit ?? ShoppingItemUnit.pcs).localizedName(l);
  return '${i.name} · $quantity $unit${i.price == null ? "" : " × ${i.estimated ? "≈" : ""}${i.price!.formatCurrency(symbol)}"}';
}

class ShoppingImport extends StatefulWidget {
  const ShoppingImport({
    super.key,
    required this.parser,
    required this.listId,
    this.text = '',
    this.symbol,
    this.receipt = false,
  });
  final ShoppingInput parser;
  final int listId;
  final String text;
  final String? symbol;
  final bool receipt;
  @override
  State<ShoppingImport> createState() => _ShoppingImportState();
}

class _ShoppingImportState extends State<ShoppingImport> {
  late String text = widget.text;
  bool literal = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = widget.parser.lines(
      text,
      widget.listId,
      literal: literal,
      receipt: widget.receipt,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.receipt ? l.shopReceipt : l.shopBulk,
            textAlign: TextAlign.center,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          AppSpaces.v16,
          TextFormField(
            initialValue: text,
            autofocus: text.isEmpty,
            minLines: 3,
            maxLines: 6,
            onChanged: (v) => setState(() => text = v),
            decoration: InputDecoration(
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
              hintText:
                  '${l.shoppingItemNameLabel} 2 ${l.shoppingUnitKg} 45\n${l.shoppingItemNameLabel} 28',
            ),
          ),
          AppSpaces.v12,
          AppCard(
            padding: EdgeInsets.zero,
            radius: AppRadius.lgAll,
            clipBehavior: Clip.antiAlias,
            child: Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
                value: literal,
                activeColor: AppColors.primary(context),
                checkboxShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                visualDensity: const VisualDensity(vertical: -1),
                title: Text(
                  l.shopLiteral,
                  style: AppTextStyle.bodyMd(
                    color: AppColors.onSurface(context),
                  ),
                ),
                onChanged: (v) => setState(() => literal = v!),
              ),
            ),
          ),
          if (widget.receipt) ...[
            AppSpaces.v12,
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: AppColors.surfaceContainerLow(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l.shoppingListCheckedTotalLabel,
                    style: AppTextStyle.labelMd(
                      color: AppColors.onSurfaceVariant(context),
                    ),
                  ),
                  Text(
                    items
                        .fold<double>(0, (sum, i) => sum + i.lineTotal)
                        .formatCurrency(widget.symbol),
                    style: AppTextStyle.monoMd(
                      color: AppColors.onSurface(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AppSpaces.v16,
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.primary(context),
              foregroundColor: AppColors.onPrimary(context),
              shape: const StadiumBorder(),
            ),
            onPressed: items.isEmpty
                ? null
                : () => Navigator.pop(context, items),
            child: Text(
              '${l.shopAdd} · ${items.length}',
              style: AppTextStyle.titleMd(
                color: items.isEmpty
                    ? AppColors.onSurfaceVariant(context)
                    : AppColors.onPrimary(context),
              ),
            ),
          ),
          if (items.isNotEmpty) ...[
            AppSpaces.v16,
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: AppColors.surfaceContainerLow(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(
                        describeItem(item, l, widget.symbol),
                        style: AppTextStyle.bodyMd(
                          color: AppColors.onSurface(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
