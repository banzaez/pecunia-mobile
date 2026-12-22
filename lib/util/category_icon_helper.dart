import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/finance_category.dart';

/// Утилита для получения иконки по категории или её названию.
/// Централизует логику и каталог иконок для пользовательских категорий.
abstract final class CategoryIconHelper {
  static const String defaultIconKey = 'category';

  /// Курируемый каталог иконок для пользовательских категорий.
  /// В БД сохраняется строковый ключ, чтобы иконки не ломались при обновлении шрифтов.
  static const Map<String, IconData> iconCatalog = {
    'category': Icons.category_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'grocery': Icons.local_grocery_store_rounded,
    'restaurant': Icons.restaurant_rounded,
    'coffee': Icons.local_cafe_rounded,
    'bar': Icons.local_bar_rounded,
    'car': Icons.directions_car_rounded,
    'bus': Icons.directions_bus_rounded,
    'fuel': Icons.local_gas_station_rounded,
    'flight': Icons.flight_takeoff_rounded,
    'home': Icons.home_rounded,
    'utilities': Icons.water_drop_rounded,
    'repair': Icons.build_rounded,
    'health': Icons.medical_services_rounded,
    'fitness': Icons.fitness_center_rounded,
    'clothing': Icons.checkroom_rounded,
    'beauty': Icons.spa_rounded,
    'education': Icons.school_rounded,
    'games': Icons.sports_esports_rounded,
    'music': Icons.music_note_rounded,
    'movie': Icons.movie_rounded,
    'pets': Icons.pets_rounded,
    'kids': Icons.child_care_rounded,
    'gift': Icons.card_giftcard_rounded,
    'charity': Icons.favorite_rounded,
    'phone': Icons.wifi_rounded,
    'subscriptions': Icons.subscriptions_rounded,
    'work': Icons.work_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'payments': Icons.payments_rounded,
    'trending': Icons.trending_up_rounded,
    'savings': Icons.savings_rounded,
    'wallet': Icons.account_balance_wallet_rounded,
    'bank': Icons.account_balance_rounded,
    'receipt': Icons.receipt_long_rounded,
    'star': Icons.star_rounded,
  };

  static IconData getCategoryIcon(FinanceCategory? category) {
    if (category == null) return Icons.category_rounded;
    final iconKey = category.iconKey;
    if (iconKey != null && iconCatalog.containsKey(iconKey)) {
      return iconCatalog[iconKey]!;
    }
    return getIcon(category.name);
  }

  static IconData getIcon(String? name) {
    if (name == null) {
      return Icons.category_rounded;
    }
    final lower = name.toLowerCase();

    // --- Доходы ---
    if (lower.contains('salary')) {
      return Icons.payments_rounded;
    }
    if (lower.contains('bonus')) {
      return Icons.card_giftcard_rounded;
    }
    if (lower.contains('gift')) {
      return Icons.card_giftcard_rounded;
    }
    if (lower.contains('invest')) {
      return Icons.trending_up_rounded;
    }
    if (lower.contains('rent')) {
      return Icons.home_work_rounded;
    }
    if (lower.contains('freelance')) {
      return Icons.laptop_mac_rounded;
    }
    if (lower.contains('dividend')) {
      return Icons.account_balance_wallet_rounded;
    }
    if (lower.contains('cashback')) {
      return Icons.monetization_on_rounded;
    }
    if (lower.contains('income')) {
      return Icons.south_rounded;
    }

    // --- Питание ---
    if (lower.contains('food') ||
        lower.contains('restaurant') ||
        lower.contains('cafe')) {
      return Icons.restaurant_rounded;
    }
    if (lower.contains('grocer')) {
      return Icons.local_grocery_store_rounded;
    }

    // --- Транспорт ---
    if (lower.contains('publictransport') ||
        lower.contains('bus') ||
        lower.contains('metro')) {
      return Icons.directions_bus_rounded;
    }
    if (lower.contains('fuel')) {
      return Icons.local_gas_station_rounded;
    }
    if (lower.contains('parking')) {
      return Icons.local_parking_rounded;
    }
    if (lower.contains('transport')) {
      return Icons.commute_rounded;
    }
    if (lower.contains('auto') || lower.contains('car')) {
      return Icons.directions_car_rounded;
    }

    // --- Жильё ---
    if (lower.contains('utilities') || lower.contains('utility')) {
      return Icons.water_drop_rounded;
    }
    if (lower.contains('repair') || lower.contains('maintenance')) {
      return Icons.build_rounded;
    }
    if (lower.contains('housing') || lower.contains('mortgage')) {
      return Icons.home_rounded;
    }

    // --- Прочее ---
    if (lower.contains('clothing') ||
        lower.contains('footwear') ||
        lower.contains('shop')) {
      return Icons.checkroom_rounded;
    }
    if (lower.contains('medicine') ||
        lower.contains('doctor') ||
        lower.contains('health')) {
      return Icons.medical_services_rounded;
    }
    if (lower.contains('insurance')) {
      return Icons.security_rounded;
    }
    if (lower.contains('movie') ||
        lower.contains('theater') ||
        lower.contains('entertainment') ||
        lower.contains('hobby')) {
      return Icons.sports_esports_rounded;
    }
    if (lower.contains('travel') || lower.contains('vacation')) {
      return Icons.flight_takeoff_rounded;
    }
    if (lower.contains('sport') ||
        lower.contains('fitness') ||
        lower.contains('gym')) {
      return Icons.fitness_center_rounded;
    }
    if (lower.contains('education') ||
        lower.contains('course') ||
        lower.contains('learn')) {
      return Icons.school_rounded;
    }
    if (lower.contains('loan') || lower.contains('debt')) {
      return Icons.money_off_rounded;
    }
    if (lower.contains('pet') || lower.contains('vet')) {
      return Icons.pets_rounded;
    }
    if (lower.contains('charity')) {
      return Icons.favorite_rounded;
    }
    if (lower.contains('internet') ||
        lower.contains('communication') ||
        lower.contains('phone')) {
      return Icons.wifi_rounded;
    }
    if (lower.contains('personal')) {
      return Icons.person_rounded;
    }
    if (lower.contains('transfer')) {
      return Icons.swap_horiz_rounded;
    }

    return Icons.category_rounded;
  }
}
