import 'package:pecunia/l10n/app_localizations.dart';

enum ShoppingItemUnit {
  pcs,
  kg,
  g,
  l,
  ml,
  pack;

  static ShoppingItemUnit? fromCode(String? code) => switch (code) {
    'pcs' => ShoppingItemUnit.pcs,
    'kg' => ShoppingItemUnit.kg,
    'g' => ShoppingItemUnit.g,
    'l' => ShoppingItemUnit.l,
    'ml' => ShoppingItemUnit.ml,
    'pack' => ShoppingItemUnit.pack,
    _ => null,
  };

  String get code => name;

  String localizedName(AppLocalizations l10n) => switch (this) {
    ShoppingItemUnit.pcs => l10n.shoppingUnitPcs,
    ShoppingItemUnit.kg => l10n.shoppingUnitKg,
    ShoppingItemUnit.g => l10n.shoppingUnitG,
    ShoppingItemUnit.l => l10n.shoppingUnitL,
    ShoppingItemUnit.ml => l10n.shoppingUnitMl,
    ShoppingItemUnit.pack => l10n.shoppingUnitPack,
  };
}
