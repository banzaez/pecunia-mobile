import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

class RecurringNotifier extends Notifier<List<RecurringRule>> {
  Future<void> _pending = Future.value();
  int _requestId = 0;
  bool _hasLoaded = false;

  @override
  List<RecurringRule> build() {
    _requestId = 0;
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((
      event,
    ) async {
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

  Future<void> addRule(RecurringRule rule) => updateRule(rule);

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

  Future<void> togglePause(
    String id, {
    bool includeMissed = false,
    DateTime? now,
  }) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final rule = state[index];
    final updated = rule.copyWith(
      isPaused: !rule.isPaused,
      nextRunDate: rule.isPaused && !includeMissed
          ? rule.missedBefore(now ?? DateTime.now()).next
          : rule.nextRunDate,
    );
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
    final run = _pending.then((_) => _process(now));
    _pending = run.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return run;
  }

  Future<int> _process(DateTime? now) async {
    if (!ref.mounted) return 0;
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
    final dirtyRules = <RecurringRule, DateTime>{};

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

      var ruleChanged = false;
      while (!next.isAfter(today)) {
        toInsert.add(
          rule.toTransaction(next, resolveCategory: categoryState.findById),
        );
        next = rule.advanceDate(next);
        ruleChanged = true;
      }
      if (ruleChanged) {
        dirtyRules[rule] = next;
      }
    }

    if (toInsert.isEmpty) return 0;

    final reqId = ++_requestId;
    _hasLoaded = false;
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
  }
}

final recurringNotifierProvider =
    NotifierProvider<RecurringNotifier, List<RecurringRule>>(
      RecurringNotifier.new,
    );
