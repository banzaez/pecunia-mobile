import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';

/// Category identity stays independent of sorting, locale and transaction sign.
abstract final class CategoryColors {
  static final _colors = <int, Color>{
    FinanceCategories.salary.id: const Color(0xff087c67),
    FinanceCategories.bonuses.id: const Color(0xffac6b08),
    FinanceCategories.gifts.id: const Color(0xffb44882),
    FinanceCategories.sales.id: const Color(0xff336bb7),
    FinanceCategories.investments.id: const Color(0xff684cbd),
    FinanceCategories.rent.id: const Color(0xff87633a),
    FinanceCategories.freelance.id: const Color(0xff15788b),
    FinanceCategories.dividends.id: const Color(0xff48783e),
    FinanceCategories.taxRefunds.id: const Color(0xff59699d),
    FinanceCategories.cashback.id: const Color(0xff8a529a),
    FinanceCategories.otherIncome.id: const Color(0xff52736d),
    FinanceCategories.foodAndDrinks.id: const Color(0xffbf571d),
    FinanceCategories.transport.id: const Color(0xff246fba),
    FinanceCategories.housing.id: const Color(0xff996621),
    FinanceCategories.clothingAndFootwear.id: const Color(0xff9656a5),
    FinanceCategories.health.id: const Color(0xffbf4066),
    FinanceCategories.entertainment.id: const Color(0xff7448c5),
    FinanceCategories.sportsAndFitness.id: const Color(0xff438038),
    FinanceCategories.education.id: const Color(0xff4d60bb),
    FinanceCategories.loansAndDebts.id: const Color(0xff9c493f),
    FinanceCategories.pets.id: const Color(0xff996048),
    FinanceCategories.giftsAndCharity.id: const Color(0xffaf4081),
    FinanceCategories.internetAndCommunication.id: const Color(0xff087a96),
    FinanceCategories.personalExpenses.id: const Color(0xff5366ad),
    FinanceCategories.investmentsExpenses.id: const Color(0xff107960),
    FinanceCategories.otherExpenses.id: const Color(0xff686779),
    FinanceCategories.transfer.id: const Color(0xff4d7085),
    FinanceCategories.auto.id: const Color(0xff297590),
  };

  static Color of(BuildContext context, FinanceCategory? category) {
    final id = category?.parentId ?? category?.id ?? 0;
    final base =
        _colors[id] ??
        (id >= FinanceCategories.customIdStart
            ? HSLColor.fromAHSL(1, (id * 137.508) % 360, 0.52, 0.37).toColor()
            : const Color(0xff696678));
    return Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(base, Colors.white, 0.46)!
        : base;
  }

  static Color tint(BuildContext context, Color color) => color.withValues(
    alpha: Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.12,
  );
}
