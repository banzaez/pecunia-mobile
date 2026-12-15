import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';

class RecurringNotifier extends Notifier<List<RecurringRule>> {
  @override
  List<RecurringRule> build() {
    return List<RecurringRule>.from(
      ref.read(sqlProviderProvider).cachedRecurringRules,
    );
  }

  Future<void> addRule(RecurringRule rule) async {
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    final next = [...state, rule];
    sql.cachedRecurringRules = next;
    state = next;
  }

  Future<void> updateRule(RecurringRule rule) async {
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    final next = [
      for (final item in state)
        if (item.id == rule.id) rule else item,
    ];
    sql.cachedRecurringRules = next;
    state = next;
  }

  Future<void> togglePause(String id) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final updated = state[index].copyWith(isPaused: !state[index].isPaused);
    await updateRule(updated);
  }

  Future<void> removeRule(String id) async {
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.deleteRecurringRule(id);
    final next = state.where((r) => r.id != id).toList();
    sql.cachedRecurringRules = next;
    state = next;
  }

  /// Generates any due transactions up to [now] and advances rule schedules.
  Future<int> processDueRules([DateTime? now]) async {
    if (state.isEmpty) return 0;
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final toInsert = <Transaction>[];
    final updatedRules = <RecurringRule>[];
    final dirtyRules = <RecurringRule>[];
    var changed = false;

    for (final rule in state) {
      if (rule.isPaused) {
        updatedRules.add(rule);
        continue;
      }
      var next = DateTime(
        rule.nextRunDate.year,
        rule.nextRunDate.month,
        rule.nextRunDate.day,
      );
      var safety = 0;
      var ruleChanged = false;
      while (!next.isAfter(today) && safety < 24) {
        toInsert.add(rule.toTransaction(next));
        next = rule.advanceDate(next);
        changed = true;
        ruleChanged = true;
        safety++;
      }
      final updatedRule = ruleChanged ? rule.copyWith(nextRunDate: next) : rule;
      updatedRules.add(updatedRule);
      if (ruleChanged) {
        dirtyRules.add(updatedRule);
      }
    }

    if (!changed || toInsert.isEmpty) return 0;

    final sql = ref.read(sqlProviderProvider);
    await sql.transactions.addBatch(values: toInsert);
    for (final rule in dirtyRules) {
      await sql.userData.upsertRecurringRule(rule);
    }
    sql.cachedRecurringRules = updatedRules;
    state = updatedRules;
    await ref.read(transactionNotifierProvider.notifier).refreshAll();
    return toInsert.length;
  }
}

final recurringNotifierProvider =
    NotifierProvider<RecurringNotifier, List<RecurringRule>>(
      RecurringNotifier.new,
    );
