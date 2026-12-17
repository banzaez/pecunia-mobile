import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/util/shopping_input.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/util/ext_double.dart';

Future<String?> readShoppingPhoto(bool receipt, ImageSource source) async {
  final photo = await ImagePicker().pickImage(
    source: source,
    maxWidth: 2200,
    maxHeight: 2800,
    requestFullMetadata: false,
  );
  if (photo == null) return null;
  final text = await const MethodChannel('pecunia/shopping')
      .invokeMethod<String>(
        receipt ? 'receipt' : 'barcode',
        await photo.readAsBytes(),
      );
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.receipt ? l.shopReceipt : l.shopBulk,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: text,
            autofocus: text.isEmpty,
            minLines: 3,
            maxLines: 6,
            onChanged: (v) => setState(() => text = v),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText:
                  '${l.shoppingItemNameLabel} 2 ${l.shoppingUnitKg} 45\n${l.shoppingItemNameLabel} 28',
            ),
          ),
          CheckboxListTile(
            value: literal,
            title: Text(l.shopLiteral),
            onChanged: (v) => setState(() => literal = v!),
          ),
          if (widget.receipt)
            Text(
              '${l.shoppingListCheckedTotalLabel} · ${items.fold<double>(0, (sum, i) => sum + i.lineTotal).formatCurrency(widget.symbol)}',
            ),
          FilledButton(
            onPressed: items.isEmpty
                ? null
                : () => Navigator.pop(context, items),
            child: Text('${l.shopAdd} · ${items.length}'),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(describeItem(item, l, widget.symbol)),
            ),
        ],
      ),
    );
  }
}
