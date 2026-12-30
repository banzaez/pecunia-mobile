import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

class RecurringNotifier extends Notifier<List<RecurringRule>> {
  var _isProcessing = false;
  int _requestId = 0;
  bool _hasLoaded = false;

  @override
  List<RecurringRule> build() {
    _requestId = 0;
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((event) async {
      if (!ref.mounted) return;
      if (event is WalletDeletedEvent) {
        await refresh();
      }
    });
    ref.onDispose(unsubscribe);
    final initial = ref.read(initialAppDataProvider);
    if (initial != null) {
      _hasLoaded = true;
      return List<RecurringRule>.from(initial.recurringRules);
    }
    _hasLoaded = false;
    return const [];
  }

  Future<void> refresh() async {
    final reqId = ++_requestId;
    final rules = await ref
        .read(sqlProviderProvider)
        .userData
        .selectAllRecurringRules();
    if (!ref.mounted || reqId != _requestId) return;
    _hasLoaded = true;
    state = List<RecurringRule>.from(rules);
  }

  Future<void> addRule(RecurringRule rule) async {
    if (!rule.amount.isFinite || rule.amount == 0) return;
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    final rules = await sql.userData.selectAllRecurringRules();
    if (!ref.mounted || reqId != _requestId) return;
    _hasLoaded = true;
    state = List<RecurringRule>.from(rules);
  }

  Future<void> updateRule(RecurringRule rule) async {
    if (!rule.amount.isFinite || rule.amount == 0) return;
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertRecurringRule(rule);
    final rules = await sql.userData.selectAllRecurringRules();
    if (!ref.mounted || reqId != _requestId) return;
    _hasLoaded = true;
    state = List<RecurringRule>.from(rules);
  }

  Future<void> togglePause(String id) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final updated = state[index].copyWith(isPaused: !state[index].isPaused);
    await updateRule(updated);
  }

  Future<void> removeRule(String id) async {
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.deleteRecurringRule(id);
    final rules = await sql.userData.selectAllRecurringRules();
    if (!ref.mounted || reqId != _requestId) return;
    _hasLoaded = true;
    state = List<RecurringRule>.from(rules);
  }

  /// Generates any due transactions up to [now] and advances rule schedules.
  Future<int> processDueRules([DateTime? now]) async {
    if (_isProcessing) return 0;
    _isProcessing = true;
    try {
      if (!_hasLoaded) {
        await refresh();
        if (!ref.mounted) return 0;
      }
      if (state.isEmpty) return 0;

      final sql = ref.read(sqlProviderProvider);
      final validWalletIds = (await sql.wallets.selectAll())
          .map((w) => w.id)
          .toSet();
      if (!ref.mounted) return 0;

      final categoryState = ref.read(categoryNotifierProvider);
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
          toInsert.add(
            rule.toTransaction(next, resolveCategory: categoryState.findById),
          );
          next = rule.advanceDate(next);
          ruleChanged = true;
          safety++;
        }
        if (ruleChanged) {
          dirtyRules.add(rule.copyWith(nextRunDate: next));
        }
      }

      if (toInsert.isEmpty) return 0;

      final reqId = ++_requestId;
      await sql.userData.commitRecurringRun(toInsert, dirtyRules);
      if (!ref.mounted) return 0;

      final rules = await sql.userData.selectAllRecurringRules();
      if (!ref.mounted) return toInsert.length;
      if (reqId == _requestId) {
        _hasLoaded = true;
        state = List<RecurringRule>.from(rules);
      }
      await ref
          .read(dataChangeBusProvider)
          .emit(const RecurringTransactionsCreatedEvent());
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
