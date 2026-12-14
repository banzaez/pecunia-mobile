import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/settings_notifier.dart';

/// Stores per-category monthly spending limits (categoryId -> limit).
class BudgetNotifier extends Notifier<Map<int, double>> {
  static const _storageKey = 'category_budgets_v1';

  @override
  Map<int, double> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <int, double>{};
      for (final entry in decoded.entries) {
        final id = int.tryParse(entry.key);
        final val = (entry.value as num?)?.toDouble();
        if (id != null && val != null && val > 0) {
          result[id] = val;
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  Future<void> setBudget(int categoryId, double? limit) async {
    final next = Map<int, double>.from(state);
    if (limit == null || limit <= 0) {
      next.remove(categoryId);
    } else {
      next[categoryId] = limit;
    }
    state = next;
    final encoded = jsonEncode(
      next.map((key, value) => MapEntry(key.toString(), value)),
    );
    await ref.read(sharedPreferencesProvider).setString(_storageKey, encoded);
  }
}

final budgetNotifierProvider =
    NotifierProvider<BudgetNotifier, Map<int, double>>(BudgetNotifier.new);
