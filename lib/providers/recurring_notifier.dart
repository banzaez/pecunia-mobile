import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';

class RecurringNotifier extends Notifier<List<RecurringRule>> {
  var _isProcessing = false;

  @override
  List<RecurringRule> build() {
    return List<RecurringRule>.from(
      ref.read(sqlProviderProvider).cachedRecurringRules,
    );
  }

  Future<void> addRule(RecurringRule rule) async {
    if (!rule.amount.isFinite || rule.amount == 0) return;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    if (!ref.mounted) return;
    final next = [
      for (final item in state)
        if (item.id != rule.id) item,
      rule,
    ];
    sql.cachedRecurringRules = next;
    state = next;
  }

  Future<void> updateRule(RecurringRule rule) async {
    if (!rule.amount.isFinite || rule.amount == 0) return;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    if (!ref.mounted) return;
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
    if (!ref.mounted) return;
    final next = state.where((r) => r.id != id).toList();
    sql.cachedRecurringRules = next;
    state = next;
  }

  /// Generates any due transactions up to [now] and advances rule schedules.
  Future<int> processDueRules([DateTime? now]) async {
    if (_isProcessing || state.isEmpty) return 0;
    _isProcessing = true;
    try {
      final sql = ref.read(sqlProviderProvider);
      final validWalletIds =
          (await sql.wallets.selectAll()).map((w) => w.id).toSet();
      if (!ref.mounted) return 0;

      final current = now ?? DateTime.now();
      final today = DateTime(current.year, current.month, current.day);
      final toInsert = <Transaction>[];
      final dirtyRules = <RecurringRule>[];

      for (final rule in state) {
        if (rule.isPaused || !validWalletIds.contains(rule.walletId)) {
          continue;
        }
        if (!rule.amount.isFinite || rule.amount == 0) continue;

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
          ruleChanged = true;
          safety++;
        }
        if (ruleChanged) {
          dirtyRules.add(rule.copyWith(nextRunDate: next));
        }
      }

      if (toInsert.isEmpty) return 0;

      await sql.userData.commitRecurringRun(toInsert, dirtyRules);
      if (!ref.mounted) return 0;

      final freshRules = await sql.userData.selectAllRecurringRules();
      if (!ref.mounted) return toInsert.length;
      sql.cachedRecurringRules = freshRules;
      state = freshRules;
      await ref.read(transactionNotifierProvider.notifier).refreshAll();
      return toInsert.length;
    } finally {
      _isProcessing = false;
    }
  }
}

final recurringNotifierProvider =
    NotifierProvider<RecurringNotifier, List<RecurringRule>>(
      RecurringNotifier.new,
    );
