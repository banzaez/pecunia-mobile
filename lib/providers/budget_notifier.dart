import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

/// Stores per-category monthly spending limits (categoryId -> limit) in SQLite.
class BudgetNotifier extends Notifier<Map<int, double>> {
  @override
  Map<int, double> build() {
    return Map<int, double>.from(ref.read(sqlProviderProvider).cachedBudgets);
  }

  Future<void> restoreBudget(int categoryId, double limit) async {
    if (!state.containsKey(categoryId)) await setBudget(categoryId, limit);
  }

  Future<void> setBudget(int categoryId, double? limit) async {
    if (limit != null && !limit.isFinite) return;
    final sql = ref.read(sqlProviderProvider);
    if (limit == null || limit <= 0) {
      await sql.userData.deleteBudget(categoryId);
    } else {
      await sql.userData.upsertBudget(categoryId, limit);
    }
    await sql.reloadUserData();
    if (!ref.mounted) return;
    state = Map<int, double>.from(sql.cachedBudgets);
  }
}

final budgetNotifierProvider =
    NotifierProvider<BudgetNotifier, Map<int, double>>(BudgetNotifier.new);
