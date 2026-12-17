import 'package:pecunia/models/shopping_item_unit.dart';

class ShoppingListItem {
  const ShoppingListItem({
    this.id = 0,
    required this.listId,
    required this.name,
    this.price,
    this.quantity = 1.0,
    this.isChecked = false,
    this.sort = 0,
    this.unit,
  });

  final int id;
  final int listId;
  final String name;
  final double? price;
  final double quantity;
  final bool isChecked;
  final int sort;

  /// Null means pieces (displayed as a plain ×N multiplier).
  final ShoppingItemUnit? unit;

  double get lineTotal => (price ?? 0) * quantity;

  ShoppingListItem copyWith({
    int? id,
    int? listId,
    String? name,
    double? price,
    bool clearPrice = false,
    double? quantity,
    bool? isChecked,
    int? sort,
    ShoppingItemUnit? unit,
    bool clearUnit = false,
  }) => ShoppingListItem(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    name: name ?? this.name,
    price: clearPrice ? null : (price ?? this.price),
    quantity: quantity ?? this.quantity,
    isChecked: isChecked ?? this.isChecked,
    sort: sort ?? this.sort,
    unit: clearUnit ? null : (unit ?? this.unit),
  );

  factory ShoppingListItem.fromMap(Map<String, Object?> map) =>
      ShoppingListItem(
        id: (map['_id'] as num?)?.toInt() ?? 0,
        listId: (map['list_id'] as num?)?.toInt() ?? 0,
        name: (map['name'] as String?) ?? '',
        price: (map['price'] as num?)?.toDouble(),
        quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
        isChecked: ((map['is_checked'] as num?)?.toInt() ?? 0) != 0,
        sort: (map['sort'] as num?)?.toInt() ?? 0,
        unit: ShoppingItemUnit.fromCode(map['unit'] as String?),
      );

  Map<String, Object?> toMap() => {
    '_id': id,
    'list_id': listId,
    'name': name,
    'price': price,
    'quantity': quantity,
    'is_checked': isChecked ? 1 : 0,
    'sort': sort,
    'unit': unit?.code,
  };
}
