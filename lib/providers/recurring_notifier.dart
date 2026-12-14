import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';

class RecurringNotifier extends Notifier<List<RecurringRule>> {
  static const _storageKey = 'recurring_rules_v1';

  @override
  List<RecurringRule> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RecurringRule.fromJson)
          .where((r) => r.id.isNotEmpty && r.walletId > 0 && r.amount != 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<RecurringRule> rules) async {
    state = rules;
    final encoded = jsonEncode(rules.map((e) => e.toJson()).toList());
    await ref.read(sharedPreferencesProvider).setString(_storageKey, encoded);
  }

  Future<void> addRule(RecurringRule rule) async {
    await _save([...state, rule]);
  }

  Future<void> removeRule(String id) async {
    await _save(state.where((r) => r.id != id).toList());
  }

  /// Generates any due transactions up to [now] and advances rule schedules.
  Future<int> processDueRules([DateTime? now]) async {
    if (state.isEmpty) return 0;
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final toInsert = <Transaction>[];
    final updatedRules = <RecurringRule>[];
    var changed = false;

    for (final rule in state) {
      var next = DateTime(
        rule.nextRunDate.year,
        rule.nextRunDate.month,
        rule.nextRunDate.day,
      );
      var safety = 0;
      while (!next.isAfter(today) && safety < 24) {
        toInsert.add(rule.toTransaction(next));
        next = rule.advanceDate(next);
        changed = true;
        safety++;
      }
      updatedRules.add(rule.copyWith(nextRunDate: next));
    }

    if (!changed || toInsert.isEmpty) return 0;

    await ref.read(sqlProviderProvider).transactions.addBatch(values: toInsert);
    await _save(updatedRules);
    await ref.read(transactionNotifierProvider.notifier).refreshAll();
    return toInsert.length;
  }
}

final recurringNotifierProvider =
    NotifierProvider<RecurringNotifier, List<RecurringRule>>(
      RecurringNotifier.new,
    );
