import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/balance_sparkline.dart';
import 'package:pecunia/util/ext_datetime.dart';

enum HomePeriodType { thisMonth, lastMonth, custom }

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class HomeState {
  final Wallet? currentWallet;
  final bool isInitializing;
  final HomePeriodType period;
  final DateTimeRange? customRange;
  final List<Transaction>? periodTransactions;
  final AnalyticsTotal? periodTotal;
  final List<double>? balanceHistory;
  final bool isPeriodLoading;
  final bool isSearching;
  final String searchQuery;
  final TransactionType? typeFilter;

  const HomeState({
    this.currentWallet,
    this.isInitializing = true,
    this.period = HomePeriodType.thisMonth,
    this.customRange,
    this.periodTransactions,
    this.periodTotal,
    this.balanceHistory,
    this.isPeriodLoading = false,
    this.isSearching = false,
    this.searchQuery = '',
    this.typeFilter,
  });

  DateTimeRange get activeRange {
    final now = DateTime.now();
    switch (period) {
      case HomePeriodType.thisMonth:
        return DateTimeRange(start: now.startOfMonth, end: now.endOfMonth);
      case HomePeriodType.lastMonth:
        final prevMonth = DateTime(now.year, now.month - 1, 1);
        return DateTimeRange(
          start: prevMonth.startOfMonth,
          end: prevMonth.endOfMonth,
        );
      case HomePeriodType.custom:
        final range = customRange;
        if (range != null) {
          return DateTimeRange(
            start: range.start.startOfDay,
            end: range.end.endOfDay,
          );
        }
        return DateTimeRange(start: now.startOfMonth, end: now.endOfMonth);
    }
  }

  HomeState copyWith({
    Wallet? currentWallet,
    bool? isInitializing,
    HomePeriodType? period,
    DateTimeRange? customRange,
    List<Transaction>? periodTransactions,
    bool clearPeriodTransactions = false,
    AnalyticsTotal? periodTotal,
    bool clearPeriodTotal = false,
    List<double>? balanceHistory,
    bool clearBalanceHistory = false,
    bool? isPeriodLoading,
    bool? isSearching,
    String? searchQuery,
    TransactionType? typeFilter,
    bool clearTypeFilter = false,
  }) => HomeState(
    currentWallet: currentWallet ?? this.currentWallet,
    isInitializing: isInitializing ?? this.isInitializing,
    period: period ?? this.period,
    customRange: customRange ?? this.customRange,
    periodTransactions: clearPeriodTransactions
        ? null
        : (periodTransactions ?? this.periodTransactions),
    periodTotal: clearPeriodTotal ? null : (periodTotal ?? this.periodTotal),
    balanceHistory: clearBalanceHistory
        ? null
        : (balanceHistory ?? this.balanceHistory),
    isPeriodLoading: isPeriodLoading ?? this.isPeriodLoading,
    isSearching: isSearching ?? this.isSearching,
    searchQuery: searchQuery ?? this.searchQuery,
    typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
  );
}

// ---------------------------------------------------------------------------
// HomeNotifier
// ---------------------------------------------------------------------------

class HomeNotifier extends Notifier<HomeState> {
  int _loadRequestId = 0;

  @override
  HomeState build() {
    // Listen wallet changes
    ref.listen(walletNotifierProvider, (prev, next) {
      if (next.wallets.isNotEmpty) {
        _onWalletsChanged(next.wallets);
      } else {
        state = const HomeState(isInitializing: true);
      }
    });

    // Re-sync period data when transactions mutate
    ref.listen(
      transactionNotifierProvider.select((s) => s.revision),
      (prev, next) {
        if (prev != next && state.currentWallet != null) {
          _loadPeriodData();
        }
      },
    );

    // Initial load
    final wallets = ref.read(walletNotifierProvider).wallets;
    if (wallets.isNotEmpty) {
      final firstWallet = wallets.first;
      Future.microtask(() {
        if (!ref.mounted) return;
        _selectWallet(firstWallet);
      });
      return HomeState(currentWallet: firstWallet, isInitializing: false);
    }

    return const HomeState(isInitializing: true);
  }

  void _onWalletsChanged(List<Wallet> wallets) {
    final currentId = state.currentWallet?.id;
    final stillExists =
        currentId != null && wallets.any((w) => w.id == currentId);

    if (!stillExists) {
      _selectWallet(wallets.first);
      state = state.copyWith(
        currentWallet: wallets.first,
        isInitializing: false,
      );
    } else {
      final updated = wallets.firstWhere((w) => w.id == currentId);
      ref.read(settingsNotifierProvider.notifier).setRoundUp(updated.isRoundUp);
      state = state.copyWith(currentWallet: updated, isInitializing: false);
    }
  }

  void _selectWallet(Wallet wallet) {
    ref.read(settingsNotifierProvider.notifier).setRoundUp(wallet.isRoundUp);
    final currentWalletId = ref.read(transactionNotifierProvider).walletId;
    if (currentWalletId != wallet.id) {
      ref.read(transactionNotifierProvider.notifier).changeWallet(wallet.id);
    }
    Future.microtask(() {
      if (!ref.mounted) return;
      _loadPeriodData(walletIdOverride: wallet.id);
    });
  }

  void selectWallet(Wallet wallet) {
    _selectWallet(wallet);
    state = state.copyWith(
      currentWallet: wallet,
      isInitializing: false,
      clearPeriodTransactions: true,
      clearPeriodTotal: true,
      clearBalanceHistory: true,
    );
  }

  void setPeriod(HomePeriodType period, {DateTimeRange? customRange}) {
    AppHaptics.selection();
    state = state.copyWith(
      period: period,
      customRange: customRange ?? state.customRange,
    );
    _loadPeriodData();
  }

  void toggleSearch() {
    AppHaptics.selection();
    final next = !state.isSearching;
    state = state.copyWith(
      isSearching: next,
      searchQuery: next ? state.searchQuery : '',
    );
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query);
  }

  void cycleTypeFilter() {
    AppHaptics.selection();
    switch (state.typeFilter) {
      case null:
        state = state.copyWith(typeFilter: TransactionType.expense);
      case TransactionType.expense:
        state = state.copyWith(typeFilter: TransactionType.income);
      case TransactionType.income:
        state = state.copyWith(clearTypeFilter: true);
    }
  }

  Future<void> _loadPeriodData({int? walletIdOverride}) async {
    final walletId = walletIdOverride ?? state.currentWallet?.id;
    if (walletId == null || walletId <= 0) return;

    final requestId = ++_loadRequestId;
    final range = state.activeRange;

    state = state.copyWith(isPeriodLoading: true);
    try {
      final sql = ref.read(sqlProviderProvider).transactions;
      final results = await Future.wait<Object>([
        sql.selectByWalletIdAndPeriod(walletId, range.start, range.end),
        sql.selectTotalByWalletForPeriod(
          walletId,
          startDate: range.start,
          endDate: range.end,
        ),
        sql.selectBalanceBefore(walletId, range.start),
      ]);
      if (!ref.mounted ||
          requestId != _loadRequestId ||
          state.currentWallet?.id != walletId) {
        return;
      }
      final txs = results[0] as List<Transaction>;
      final startBalance = results[2] as double;
      final history = buildBalanceSparklinePoints(
        startBalance: startBalance,
        periodTransactions: txs,
        startDate: range.start,
        endDate: range.end,
      );
      state = state.copyWith(
        periodTransactions: txs,
        periodTotal: results[1] as AnalyticsTotal,
        balanceHistory: history,
        isPeriodLoading: false,
      );
    } catch (_) {
      if (!ref.mounted || requestId != _loadRequestId) return;
      state = state.copyWith(isPeriodLoading: false);
    }
  }

  // -----------GETTERS---------------------------------------------------------

  List<Wallet> get wallets => ref.read(walletNotifierProvider).wallets;
  AnalyticsTotal get total =>
      state.periodTotal ?? ref.read(transactionNotifierProvider).analyticsTotal;
  List<Transaction> get transactions =>
      state.periodTransactions ??
      ref.read(transactionNotifierProvider).transactions;

  int get currentIndex =>
      wallets.indexWhere((e) => e.id == state.currentWallet?.id);

  // -----------SWIPE-----------------------------------------------------------

  /// [direction]: -1 — предыдущий кошелёк, +1 — следующий.
  void stepWallet(int direction) {
    if (direction == 0) return;
    final wallets = ref.read(walletNotifierProvider).wallets;
    if (wallets.isEmpty) return;
    final index = (currentIndex + direction).clamp(0, wallets.length - 1);
    if (index == currentIndex) return;
    AppHaptics.selection();
    selectWallet(wallets[index]);
  }
}

final homeNotifierProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
