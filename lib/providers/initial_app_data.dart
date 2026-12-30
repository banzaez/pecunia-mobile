import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/recurring_rule.dart';

/// Immutable snapshot loaded once during app startup to seed Riverpod notifiers
/// without storing duplicate mutable caches inside [SQLProvider].
class InitialAppData {
  const InitialAppData({
    this.budgets = const {},
    this.recurringRules = const [],
    this.currencyRates = const {},
    this.apiCurrencyRates = const {},
    this.rateSyncMeta = const ExchangeRateSyncMeta(),
    this.customCategories = const [],
    this.hiddenBuiltInCategoryIds = const {},
  });

  final Map<int, double> budgets;
  final List<RecurringRule> recurringRules;
  final Map<String, double> currencyRates;
  final Map<String, double> apiCurrencyRates;
  final ExchangeRateSyncMeta rateSyncMeta;
  final List<FinanceCategory> customCategories;
  final Set<int> hiddenBuiltInCategoryIds;

  static Future<InitialAppData> load(SQLProvider sql) async {
    final results = await Future.wait<Object>([
      sql.userData.selectAllBudgets(),
      sql.userData.selectAllRecurringRules(),
      sql.userData.selectAllCurrencyRates(),
      sql.userData.selectAllApiRates(),
      sql.userData.selectRateSyncMeta(),
      sql.categories.selectAll(includeArchived: true),
      sql.categories.selectHiddenIds(),
    ]);

    return InitialAppData(
      budgets: results[0] as Map<int, double>,
      recurringRules: results[1] as List<RecurringRule>,
      currencyRates: results[2] as Map<String, double>,
      apiCurrencyRates: results[3] as Map<String, double>,
      rateSyncMeta: results[4] as ExchangeRateSyncMeta,
      customCategories: results[5] as List<FinanceCategory>,
      hiddenBuiltInCategoryIds: results[6] as Set<int>,
    );
  }
}

final initialAppDataProvider = Provider<InitialAppData?>((ref) => null);
