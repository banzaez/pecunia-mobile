import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

/// Stores per-category monthly spending limits (categoryId -> limit) in SQLite.
class BudgetNotifier extends Notifier<Map<int, double>> {
  @override
  Map<int, double> build() {
    return Map<int, double>.from(ref.read(sqlProviderProvider).cachedBudgets);
  }

  Future<void> setBudget(int categoryId, double? limit) async {
    final sql = ref.read(sqlProviderProvider);
    final next = Map<int, double>.from(state);
    if (limit == null || limit <= 0) {
      next.remove(categoryId);
      await sql.userData.deleteBudget(categoryId);
    } else {
      next[categoryId] = limit;
      await sql.userData.upsertBudget(categoryId, limit);
    }
    sql.cachedBudgets = next;
    state = next;
  }
}

final budgetNotifierProvider =
    NotifierProvider<BudgetNotifier, Map<int, double>>(BudgetNotifier.new);
