import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/util/shopping_quantity.dart';

enum Department { produce, dairy, meat, drinks, pantry, household, other }

Department departmentOf(ShoppingListItem item) {
  for (final d in Department.values) {
    if (d.name == item.department) return d;
  }
  const terms = [
    'яблок яблук банан карто помид томат огур огір лук цибул морков моркв apple banana potato tomato fruit carrot',
    'молок сир сыр творог йогур сметан кефір кефир milk cheese yogurt',
    'мяс м’яс куриц курк рыб риб колбас ковбас meat fish chicken beef',
    'вод сок сік кофе кав чай water juice coffee tea',
    'хлеб хліб яйц рис мука борошн макарон соль сіль сахар цукор bread egg flour pasta rice',
    'мыло мило шамп порошок soap detergent shampoo',
  ];
  for (var i = 0; i < terms.length; i++) {
    if (item.key
        .split(' ')
        .any((word) => terms[i].split(' ').any(word.startsWith))) {
      return Department.values[i];
    }
  }
  return Department.other;
}

class ShoppingInput {
  ShoppingInput([Map<String, ShoppingItemUnit> localized = const {}]) {
    units.addAll(localized);
    final suffix = units.keys.map(RegExp.escape).join('|');
    pattern = RegExp(
      '^(.+?)\\s+(?:($number)\\s*($suffix)\\.?(?:\\s+|\$))?(?:[@×x]?[ ]*($number)\\s*[₴₽€£\$]?)?\$',
      caseSensitive: false,
    );
  }
  static const number = r'\d+(?:[.,]\d+)?';
  final units = {
    for (final u in ShoppingItemUnit.values) u.name: u,
    'шт': ShoppingItemUnit.pcs,
    'кг': ShoppingItemUnit.kg,
    'г': ShoppingItemUnit.g,
    'л': ShoppingItemUnit.l,
    'мл': ShoppingItemUnit.ml,
    'упак': ShoppingItemUnit.pack,
    'уп': ShoppingItemUnit.pack,
  };
  late final RegExp pattern;
  ShoppingListItem parse(String text, int id, {bool literal = false}) {
    final raw = text.trim();
    final plain = ShoppingListItem(listId: id, name: raw);
    if (literal) return plain;
    final m = pattern.firstMatch(raw);
    if (m == null) return plain;
    final qty = ShoppingQuantity.parse(m[2] ?? '1');
    final price = ShoppingQuantity.parse(m[4] ?? '');
    if (qty == null ||
        m[4] != null && price == null ||
        !(qty * (price ?? 1)).isFinite) {
      return plain;
    }
    final unit = units[m[3]?.toLowerCase()];
    return ShoppingListItem(
      listId: id,
      name: m[1]!.trim(),
      quantity: qty,
      unit: unit == ShoppingItemUnit.pcs ? null : unit,
      price: price,
    );
  }

  List<ShoppingListItem> lines(
    String text,
    int id, {
    bool literal = false,
    bool receipt = false,
  }) => text
      .split(RegExp(r'[\r\n]+'))
      .map(
        (line) => line.trim().replaceFirst(
          RegExp(r'^(?:[-*•✓☐☑]|\d+[.)]|\[[ xX]\])\s+'),
          '',
        ),
      )
      .where((s) => s.isNotEmpty)
      .map((s) {
        final item = parse(s, id, literal: literal);
        // A receipt normally ends with the line total, not a unit price.
        if (!receipt || item.price == null) return item;
        final unitPrice = item.price! / item.quantity;
        if (!unitPrice.isFinite) return ShoppingListItem(listId: id, name: s);
        return item.copyWith(
          price: unitPrice,
          actualPrice: unitPrice,
          isChecked: true,
        );
      })
      .toList();

  static String receipt(String text) {
    final total = RegExp(
      r'^(?:итог|всего|разом|сума|усього|всього|до сплати|пдв|ндс|решта|здача|сдача|total|subtotal|tax|cash|change|к оплате)',
      caseSensitive: false,
    );
    final price = RegExp(
      r'^(.+?)\s+(\d+[.,]\d{2})(?:\s*[A-Za-zА-Яа-я₴₽€$]{1,3})?$',
    );
    return text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => !total.hasMatch(s))
        .map(price.firstMatch)
        .whereType<RegExpMatch>()
        .where((m) => m[1]!.contains(RegExp(r'[a-zA-Zа-яА-ЯіІїЇ]')))
        .map((m) => '${m[1]} @${m[2]}')
        .join('\n');
  }
}

class ShoppingHistory {
  ShoppingHistory(List<Map<String, Object?>> rows, String? currency) {
    for (final row in rows) {
      final item = ShoppingListItem.fromMap(row);
      final same = row['currency'] == currency;
      final seen = row['seen'] as int?;
      if (seen != null && seen > 0) {
        dates[item.id] = DateTime.fromMillisecondsSinceEpoch(seen * 1000);
      }
      final draft = item
          .draft(0)
          .copyWith(
            clearPrice: !same,
            estimated: same && item.effectivePrice != null,
          );
      recent.putIfAbsent(item.key, () => draft);
      counts.update(item.key, (n) => n + 1, ifAbsent: () => 1);
      if (row['pinned'] == 1) pins[item.key] = item.id;
      if (item.barcode != null) codes.putIfAbsent(item.barcode!, () => draft);
      if (same &&
          item.isChecked &&
          (!item.estimated || item.actualPrice != null) &&
          item.effectivePrice != null) {
        prices.putIfAbsent((item.key, item.unit), () => []).add(item);
      }
    }
  }
  final dates = <int, DateTime>{};
  final recent = <String, ShoppingListItem>{},
      codes = <String, ShoppingListItem>{};
  final pins = <String, int>{}, counts = <String, int>{};
  final prices = <(String, ShoppingItemUnit?), List<ShoppingListItem>>{};
  ShoppingListItem refresh(ShoppingListItem item) {
    final previous = prices[(item.key, item.unit)]?.firstOrNull;
    return item.copyWith(
      price: previous?.effectivePrice,
      department: recent[item.key]?.department,
      estimated: previous != null || item.estimated,
    );
  }

  List<ShoppingListItem> suggestions(String query) {
    final matches = recent.keys
        .where((s) => s.contains(query.trim().toLowerCase()))
        .toList();
    final order = {for (final (i, key) in matches.indexed) key: i};
    int rank(String k) => pins.containsKey(k)
        ? 0
        : counts[k]! > 1
        ? 1
        : 2;
    matches.sort((a, b) {
      final cmp = rank(a).compareTo(rank(b));
      if (cmp != 0) return cmp;
      final freq = counts[b]!.compareTo(counts[a]!);
      return freq != 0 ? freq : order[a]!.compareTo(order[b]!);
    });
    return matches.take(24).map((s) => refresh(recent[s]!)).toList();
  }
}

/// Combine only compatible units. Purchased lines replace a matching plan
/// with the receipt quantity and actual price, keeping the original plan.
class ShoppingBatch {
  ShoppingBatch(
    List<ShoppingListItem> existing,
    List<ShoppingListItem> drafts,
  ) {
    final rows = [...existing];
    final changed = <int>{};
    for (final draft in drafts) {
      final index = rows.indexWhere(
        (i) =>
            !i.isChecked &&
            i.key == draft.key &&
            i.unit == draft.unit &&
            (i.barcode == null ||
                draft.barcode == null ||
                draft.barcode == i.barcode) &&
            (draft.isChecked ||
                draft.price == null ||
                i.price == null ||
                draft.price == i.price),
      );
      if (index < 0) {
        changed.add(rows.length);
        rows.add(draft);
        continue;
      }
      final row = rows[index];
      changed.add(index);
      final qty = draft.isChecked
          ? draft.quantity
          : row.quantity + draft.quantity;
      matches.add(
        '${row.name} · ${ShoppingQuantity.format(row.quantity)} → ${ShoppingQuantity.format(qty)}',
      );
      rows[index] = row.copyWith(
        quantity: qty,
        barcode: draft.barcode,
        isChecked: draft.isChecked,
        price: draft.isChecked ? null : draft.price,
        actualPrice: draft.actualPrice,
        clearActual: !draft.isChecked,
        estimated:
            !draft.isChecked &&
            (row.price == null ? draft.estimated : row.estimated),
      );
    }
    items.addAll(changed.map((i) => rows[i]));
  }
  final matches = <String>[];
  final items = <ShoppingListItem>[];
}
