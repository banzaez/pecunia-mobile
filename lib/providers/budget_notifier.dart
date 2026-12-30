import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

/// Stores per-category monthly spending limits (categoryId -> limit) in SQLite.
class BudgetNotifier extends Notifier<Map<int, double>> {
  int _requestId = 0;

  @override
  Map<int, double> build() {
    _requestId = 0;
    final initial = ref.read(initialAppDataProvider);
    if (initial != null) {
      return Map<int, double>.from(initial.budgets);
    }
    return const {};
  }

  Future<void> refresh() async {
    final reqId = ++_requestId;
    final budgets = await ref
        .read(sqlProviderProvider)
        .userData
        .selectAllBudgets();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<int, double>.from(budgets);
  }

  Future<void> restoreBudget(int categoryId, double limit) async {
    if (!state.containsKey(categoryId)) await setBudget(categoryId, limit);
  }

  Future<void> setBudget(int categoryId, double? limit) async {
    if (limit != null && !limit.isFinite) return;
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    if (limit == null || limit <= 0) {
      await sql.userData.deleteBudget(categoryId);
    } else {
      await sql.userData.upsertBudget(categoryId, limit);
    }
    final budgets = await sql.userData.selectAllBudgets();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<int, double>.from(budgets);
  }
}

final budgetNotifierProvider =
    NotifierProvider<BudgetNotifier, Map<int, double>>(BudgetNotifier.new);
