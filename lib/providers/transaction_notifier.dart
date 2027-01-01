import 'package:pecunia/data/sql/sql_undo.dart';

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class TransactionState {
  static const int pageSize = 50;

  final int walletId;
  final List<Transaction> transactions;
  final AnalyticsTotal analyticsTotal;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int revision;
  final String? error;

  const TransactionState({
    this.walletId = 0,
    this.transactions = const [],
    AnalyticsTotal? analyticsTotal,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.revision = 0,
    this.error,
  }) : analyticsTotal = analyticsTotal ?? const AnalyticsTotal(0, 0, 0);

  TransactionState copyWith({
    int? walletId,
    List<Transaction>? transactions,
    AnalyticsTotal? analyticsTotal,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? revision,
    String? error,
    bool clearError = false,
  }) => TransactionState(
    walletId: walletId ?? this.walletId,
    transactions: transactions ?? this.transactions,
    analyticsTotal: analyticsTotal ?? this.analyticsTotal,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    revision: revision ?? this.revision,
    error: clearError ? null : (error ?? this.error),
  );
}

// ---------------------------------------------------------------------------
// TransactionNotifier
// ---------------------------------------------------------------------------

class TransactionNotifier extends Notifier<TransactionState> {
  bool _loadMoreInFlight = false;
  int _syncRequestId = 0;

  @override
  TransactionState build() {
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((
      event,
    ) async {
      if (!ref.mounted) return;
      switch (event) {
        case WalletDeletedEvent():
          notifyExternalMutation();
        case LoanPaymentMutatedEvent(
          :final walletId,
          :final transactionChanged,
          :final isRestore,
        ):
          if (!transactionChanged) return;
          if ((walletId != null && state.walletId == walletId) ||
              (isRestore && state.walletId > 0)) {
            await refreshAll();
          } else {
            notifyExternalMutation();
          }
        case CategoryUpdatedEvent():
          if (state.walletId > 0) {
            await refreshAll();
          }
        case RecurringTransactionsCreatedEvent():
          await refreshAll();
        case TransactionsDeletedEvent():
          break;
      }
    });
    ref.onDispose(unsubscribe);
    return const TransactionState();
  }

  // -----------WALLET-SELECTION-----------------------------------------------

  Future<void> changeWallet(int walletId) async {
    _syncRequestId++;
    if (walletId <= 0) {
      state = state.copyWith(
        walletId: 0,
        transactions: const [],
        analyticsTotal: const AnalyticsTotal(0, 0, 0),
        hasMore: false,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
      return;
    }
    state = state.copyWith(walletId: walletId, isLoadingMore: false);
    await _syncCurrentWallet(showLoading: true, resetPagination: true);
  }

  // -----------SQL------------------------------------------------------------

  Future<void> refreshAll() async {
    await _syncCurrentWallet(showLoading: true, resetPagination: true);
  }

  /// Перезагружает загруженный диапазон списка и итоги без сброса пагинации
  /// при мутациях, затрагивающих текущий кошелёк.
  Future<void> _syncCurrentWallet({
    bool showLoading = false,
    bool resetPagination = false,
  }) async {
    final walletId = state.walletId;
    if (walletId <= 0) return;

    final reqId = ++_syncRequestId;
    if (showLoading) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }

    try {
      final sql = ref.read(sqlProviderProvider).transactions;
      final targetLimit = resetPagination
          ? TransactionState.pageSize
          : math.max(TransactionState.pageSize, state.transactions.length);

      final results = await Future.wait<Object>([
        sql.selectByWalletId(walletId, limit: targetLimit + 1, offset: 0),
        sql.selectTotalByWallet(walletId),
      ]);

      final fetched = results[0] as List<Transaction>;
      final hasMore = fetched.length > targetLimit;
      final list = hasMore ? fetched.sublist(0, targetLimit) : fetched;
      final analyticsTotal = results[1] as AnalyticsTotal;

      if (!ref.mounted ||
          reqId != _syncRequestId ||
          state.walletId != walletId) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        transactions: list,
        hasMore: hasMore,
        analyticsTotal: analyticsTotal,
        revision: state.revision + 1,
      );
    } catch (e) {
      if (!ref.mounted ||
          reqId != _syncRequestId ||
          state.walletId != walletId) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  bool _affectsCurrentWallet(int walletId) => walletId == state.walletId;

  bool _transferAffectsCurrentWallet(Transaction from, Transaction to) =>
      _affectsCurrentWallet(from.walletId) ||
      _affectsCurrentWallet(to.walletId);

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.isLoading ||
        _loadMoreInFlight) {
      return;
    }

    _loadMoreInFlight = true;
    final walletId = state.walletId;
    final startRevision = state.revision;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final sql = ref.read(sqlProviderProvider).transactions;
      final offset = state.transactions.length;
      final fetched = await sql.selectByWalletId(
        walletId,
        limit: TransactionState.pageSize + 1,
        offset: offset,
      );
      if (!ref.mounted || state.walletId != walletId) return;
      if (state.revision != startRevision) {
        state = state.copyWith(isLoadingMore: false);
        return;
      }
      final hasMore = fetched.length > TransactionState.pageSize;
      final pageItems = hasMore
          ? fetched.sublist(0, TransactionState.pageSize)
          : fetched;
      final existingIds = state.transactions.map((t) => t.id).toSet();
      final uniqueNew = pageItems.where((t) => !existingIds.contains(t.id));
      final merged = [...state.transactions, ...uniqueNew];
      state = state.copyWith(
        transactions: merged,
        hasMore: hasMore,
        isLoadingMore: false,
      );
    } catch (e) {
      if (!ref.mounted || state.walletId != walletId) return;
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    } finally {
      _loadMoreInFlight = false;
    }
  }

  Future<int?> addSQL(Transaction transaction, {int? shoppingListId}) async {
    final showLoading = state.transactions.isEmpty;
    if (showLoading) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }
    try {
      final effective = transaction.walletId == 0
          ? transaction.copyWith(walletId: state.walletId)
          : transaction;
      final table = ref.read(sqlProviderProvider).transactions;
      final insertedId = shoppingListId == null
          ? await table.add(value: effective)
          : await table.addForShoppingList(effective, shoppingListId);
      if (!ref.mounted) return insertedId;
      if (_affectsCurrentWallet(effective.walletId)) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(
          isLoading: showLoading ? false : state.isLoading,
          revision: state.revision + 1,
        );
      }
      return insertedId;
    } catch (e) {
      if (!ref.mounted) return null;
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<void> updateSQL(Transaction transaction) async {
    state = state.copyWith(clearError: true);
    try {
      final effective = transaction.walletId == 0
          ? transaction.copyWith(walletId: state.walletId)
          : transaction;
      await ref.read(sqlProviderProvider).transactions.update(value: effective);
      if (!ref.mounted) return;
      if (state.walletId > 0) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(revision: state.revision + 1);
      }
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  /// Deletes the transaction and, when it belongs to a transfer group, the
  /// whole pair. Returns the deleted rows (empty on failure) for Undo.
  Future<List<Transaction>> deleteSQL(int id) async {
    state = state.copyWith(clearError: true);
    try {
      final sql = ref.read(sqlProviderProvider).transactions;
      final target = await sql.selectById(id);
      final groupId = target?.transferGroupId;
      final pair = groupId != null
          ? await sql.selectByTransferGroupId(groupId)
          : const <Transaction>[];
      final deleted = pair.isNotEmpty ? pair : <Transaction>[?target];
      if (deleted.isEmpty) return const [];
      final snapshot = DeletedRows(ref.read(sqlProviderProvider).database);
      final deletedIds = deleted.map((t) => t.id).toList();
      await snapshot.deleteTransactions(deletedIds);
      _deletedRows[deleted] = snapshot;
      if (!ref.mounted) return deleted;
      await ref
          .read(dataChangeBusProvider)
          .emit(
            TransactionsDeletedEvent(
              transactionIds: deletedIds.toSet(),
              affectedLoanIds: snapshot.paymentLoans,
              isRestore: false,
            ),
          );
      if (!ref.mounted) return deleted;
      if (state.walletId > 0) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(revision: state.revision + 1);
      }
      return deleted;
    } catch (e) {
      if (!ref.mounted) return const [];
      state = state.copyWith(error: e.toString());
      return const [];
    }
  }

  // The UI owns the deletion result for the duration of the Undo notice.
  final _deletedRows = Expando<DeletedRows>();

  /// Restore the original IDs and foreign keys when a snapshot is available.
  Future<List<int>> restoreTransactions(List<Transaction> transactions) async {
    if (transactions.isEmpty) return const [];
    state = state.copyWith(clearError: true);
    try {
      final snapshot = _deletedRows[transactions];
      final List<int> ids;
      if (snapshot != null) {
        await snapshot.restore();
        ids = transactions.map((t) => t.id).toList();
        if (!ref.mounted) return ids;
        await ref
            .read(dataChangeBusProvider)
            .emit(
              TransactionsDeletedEvent(
                transactionIds: ids.toSet(),
                affectedLoanIds: snapshot.paymentLoans,
                isRestore: true,
              ),
            );
      } else {
        ids = await ref
            .read(sqlProviderProvider)
            .transactions
            .addBatch(
              values: [for (final t in transactions) t.copyWith(id: 0)],
            );
      }
      if (!ref.mounted) return ids;
      if (transactions.any((t) => _affectsCurrentWallet(t.walletId))) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(revision: state.revision + 1);
      }
      return ids;
    } catch (e) {
      if (!ref.mounted) return const [];
      state = state.copyWith(error: e.toString());
      return const [];
    }
  }

  Future<void> addTransferSQL(Transaction from, Transaction to) async {
    state = state.copyWith(clearError: true);
    try {
      final groupId =
          from.transferGroupId ??
          to.transferGroupId ??
          DateTime.now().microsecondsSinceEpoch;
      await ref
          .read(sqlProviderProvider)
          .transactions
          .addBatch(
            values: [
              from.copyWith(transferGroupId: groupId),
              to.copyWith(transferGroupId: groupId),
            ],
          );
      if (!ref.mounted) return;
      if (_transferAffectsCurrentWallet(from, to)) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(revision: state.revision + 1);
      }
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTransferSQL(Transaction from, Transaction to) async {
    state = state.copyWith(clearError: true);
    try {
      await ref
          .read(sqlProviderProvider)
          .transactions
          .updateBatch(values: [from, to]);
      if (!ref.mounted) return;
      if (_transferAffectsCurrentWallet(from, to)) {
        await _syncCurrentWallet();
      } else {
        state = state.copyWith(revision: state.revision + 1);
      }
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  void notifyExternalMutation() {
    state = state.copyWith(revision: state.revision + 1);
  }

  Future<List<Transaction>> selectByWalletIdAndCategoryAndByPeriod(
    int walletId,
    int categoryId,
    DateTime startDate,
    DateTime endDate, {
    AnalyticsFilter filter = AnalyticsFilter.total,
  }) => ref
      .read(sqlProviderProvider)
      .transactions
      .selectByWalletIdAndCategoryAndByPeriod(
        walletId,
        categoryId,
        startDate,
        endDate,
        filter: filter,
      );

  void clearError() => state = state.copyWith(clearError: true);
}

final transactionNotifierProvider =
    NotifierProvider<TransactionNotifier, TransactionState>(
      TransactionNotifier.new,
    );
