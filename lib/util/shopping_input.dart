import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/util/shopping_quantity.dart';

enum Department { produce, dairy, meat, drinks, pantry, household, other }

const _departmentTerms = [
  [
    'яблок',
    'яблук',
    'банан',
    'карто',
    'помид',
    'томат',
    'огур',
    'огір',
    'лук',
    'цибул',
    'морков',
    'моркв',
    'apple',
    'banana',
    'potato',
    'tomato',
    'fruit',
    'carrot',
  ],
  [
    'молок',
    'сир',
    'сыр',
    'творог',
    'йогур',
    'сметан',
    'кефір',
    'кефир',
    'milk',
    'cheese',
    'yogurt',
  ],
  [
    'мяс',
    'м’яс',
    'куриц',
    'курк',
    'рыб',
    'риб',
    'колбас',
    'ковбас',
    'meat',
    'fish',
    'chicken',
    'beef',
  ],
  [
    'вод',
    'сок',
    'сік',
    'кофе',
    'кав',
    'чай',
    'water',
    'juice',
    'coffee',
    'tea',
  ],
  [
    'хлеб',
    'хліб',
    'яйц',
    'рис',
    'мука',
    'борошн',
    'макарон',
    'соль',
    'сіль',
    'сахар',
    'цукор',
    'bread',
    'egg',
    'flour',
    'pasta',
    'rice',
  ],
  ['мыло', 'мило', 'шамп', 'порошок', 'soap', 'detergent', 'shampoo'],
];

Department departmentOf(ShoppingListItem item) {
  for (final d in Department.values) {
    if (d.name == item.department) return d;
  }
  final words = item.key.split(' ');
  for (var i = 0; i < _departmentTerms.length; i++) {
    final terms = _departmentTerms[i];
    if (words.any((word) => terms.any(word.startsWith))) {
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
      '^(.+?)\\s+(?:($number)\\s*($suffix)\\.?(?:\\s+|\$))?(?:[@×x]?[ ]*($number)\\s*(?:\\p{Sc})?)?\$',
      caseSensitive: false,
      unicode: true,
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

  static final _receiptTotalPattern = RegExp(
    r'^(?:'
    r'итог[оа]?|всего|сумма|к\s*оплате|ндс|сдача|наличн\p{L}*|безнал\p{L}*|карт[аой]\p{L}*|'
    r'разом|усього|всього|сума|до\s*сплати|пдв|решта|здача|готівк\p{L}*|'
    r'total|subtotal|tax|vat|cash|change|card|balance|amount\s*due|'
    r'iva|impuesto|efectivo|cambio|tarjeta|a\s*pagar|importe|'
    r'sous-total|tva|espèces|rendu|monnaie|carte|net\s*à\s*payer|montant|'
    r'summe|gesamt|zwischensumme|mwst|ust|bar|wechselgeld|rückgeld|zu\s*zahlen|'
    r'suma|łącznie|podsuma|ptu|gotówka|reszta|karta|do\s*zapłaty|'
    r'dinheiro|troco|cartão|totale|subtotale|contanti|resto|importo|'
    r'toplam|ara\s*toplam|kdv|nakit|para\s*üstü|kart|ödenecek|'
    r'合計|小計|消費税|税込|お預り|お釣り|現金|カード|'
    r'합계|소계|부가세|현금|거스름돈|카드|총액|결제금액|'
    r'合计|總計|小计|税|稅|现金|現金|找零|实付|實付|'
    r'المجموع|الإجمالي|الإجمالى|الفرعي|الضريبة|نقدا|الباقي|المدفوع|بطاقة'
    r')(?:[\s:*=]|$)',
    caseSensitive: false,
    unicode: true,
  );
  static final _receiptPricePattern = RegExp(
    r'^(.+?)\s+((?:\d{1,3}(?:[ \u00A0]\d{3})+|\d+)(?:[.,]\d{2})?)(?:\s*(\p{Sc}|\p{L}{1,4}|\*))?$',
    unicode: true,
  );
  static final _hasLetterPattern = RegExp(r'\p{L}', unicode: true);
  static final _currencySymbolPattern = RegExp(r'^\p{Sc}$', unicode: true);
  static final _decimalPartPattern = RegExp(r'[.,]\d{2}$');

  static bool _isValidReceiptPrice(RegExpMatch m) {
    final amount = m[2]!;
    if (_decimalPartPattern.hasMatch(amount)) return true;
    final suffix = m[3];
    if (suffix != null) {
      return suffix == '*' || _currencySymbolPattern.hasMatch(suffix);
    }
    return amount.length >= 2;
  }

  static String receipt(String text) {
    return text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => !_receiptTotalPattern.hasMatch(s))
        .map(_receiptPricePattern.firstMatch)
        .whereType<RegExpMatch>()
        .where(
          (m) => _hasLetterPattern.hasMatch(m[1]!) && _isValidReceiptPrice(m),
        )
        .map((m) => '${m[1]} @${m[2]!.replaceAll(RegExp(r'[ \u00A0]'), '')}')
        .join('\n');
  }
}

class ShoppingHistory {
  ShoppingHistory(List<Map<String, Object?>> rows, this.currency) {
    _index(rows);
  }
  final String? currency;
  final _keyById = <int, String>{};
  final _byKey = <String, Map<int, Map<String, Object?>>>{};

  // Rebuild only the affected product groups, including both names on rename.
  void updateRows(List<Map<String, Object?>> changes) {
    _rankedKeys = null;
    final keys = <String>{};
    for (final row in changes) {
      final item = ShoppingListItem.fromMap(row);
      final old = _keyById[item.id];
      if (old != null) {
        _byKey[old]?.remove(item.id);
        keys.add(old);
      }
      dates.remove(item.id);
      (_byKey[item.key] ??= {})[item.id] = row;
      keys.add(item.key);
    }
    for (final key in keys) {
      recent.remove(key);
      counts.remove(key);
      pins.remove(key);
      for (final unit in [null, ...ShoppingItemUnit.values]) {
        prices.remove((key, unit));
      }
      final rows = _byKey.remove(key)!.values.toList()
        ..sort((a, b) {
          final order = ((b['seen'] as int?) ?? 0).compareTo(
            (a['seen'] as int?) ?? 0,
          );
          return order != 0
              ? order
              : (b['_id'] as int).compareTo(a['_id'] as int);
        });
      _index(rows);
    }
  }

  void _index(List<Map<String, Object?>> rows) {
    for (final row in rows) {
      final item = ShoppingListItem.fromMap(row);
      _keyById[item.id] = item.key;
      (_byKey[item.key] ??= {})[item.id] = row;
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
      if (same &&
          item.isChecked &&
          (!item.estimated || item.actualPrice != null) &&
          item.effectivePrice != null) {
        prices.putIfAbsent((item.key, item.unit), () => []).add(item);
      }
    }
  }

  final dates = <int, DateTime>{};
  final recent = <String, ShoppingListItem>{};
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

  List<String>? _rankedKeys;
  List<String> _rankProducts() {
    final matches = recent.keys.toList();

    int rank(String k) => pins.containsKey(k)
        ? 0
        : counts[k]! > 1
        ? 1
        : 2;
    matches.sort((a, b) {
      final cmp = rank(a).compareTo(rank(b));
      if (cmp != 0) return cmp;
      final freq = counts[b]!.compareTo(counts[a]!);
      if (freq != 0) return freq;
      final first = _byKey[a]!.values.first;
      final second = _byKey[b]!.values.first;
      final order = ((second['seen'] as int?) ?? 0).compareTo(
        (first['seen'] as int?) ?? 0,
      );
      return order != 0
          ? order
          : (second['_id'] as int).compareTo(first['_id'] as int);
    });
    return matches;
  }

  List<ShoppingListItem> suggestions(String query) {
    final needle = query.trim().toLowerCase();
    final ranked = _rankedKeys ??= _rankProducts();
    return ranked
        .where((key) => key.contains(needle))
        .take(24)
        .map((key) => refresh(recent[key]!))
        .toList();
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
