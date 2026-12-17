import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/util/shopping_input.dart';

const shoppingIcons = [
  Icons.shopping_bag_outlined,
  Icons.shopping_cart_outlined,
  Icons.home_outlined,
  Icons.medication_outlined,
  Icons.card_giftcard,
  Icons.build_outlined,
  Icons.flight,
];
const shoppingColors = [
  Colors.deepOrange,
  Colors.teal,
  Colors.blue,
  Colors.purple,
  Colors.pink,
  Colors.amber,
];
List<String> shoppingTitles(AppLocalizations l) => [
  l.shoppingListsTitle,
  l.rfcGroceries,
  l.shopHousehold,
  l.rfcMedicine,
  l.rfcGifts,
  l.rfcRepairsAndMaintenance,
  l.rfcTravelAndVacations,
];
String departmentName(Department d, AppLocalizations l) => [
  l.shopProduce,
  l.shopDairy,
  l.shopMeat,
  l.shopDrinks,
  l.shopPantry,
  l.shopHousehold,
  l.shopOther,
][d.index];
