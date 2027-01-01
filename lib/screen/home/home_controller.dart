import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/date_period.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_logger.dart';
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
  final DatePeriod? customRange;
  final List<Transaction>? periodTransactions;
  final AnalyticsTotal? periodTotal;
  final double? previousMonthExpense;
  final List<double>? balanceHistory;
  final bool isPeriodLoading;
  final bool isSearching;
  final String searchQuery;
  final List<Transaction>? searchResults;
  final bool isSearchLoading;
  final bool hasMoreSearch;
  final TransactionType? typeFilter;

  const HomeState({
    this.currentWallet,
    this.isInitializing = true,
    this.period = HomePeriodType.thisMonth,
    this.customRange,
    this.periodTransactions,
    this.periodTotal,
    this.previousMonthExpense,
    this.balanceHistory,
    this.isPeriodLoading = false,
    this.isSearching = false,
    this.searchQuery = '',
    this.searchResults,
    this.isSearchLoading = false,
    this.hasMoreSearch = false,
    this.typeFilter,
  });

  DatePeriod get activeRange {
    final now = DateTime.now();
    switch (period) {
      case HomePeriodType.thisMonth:
        return DatePeriod(start: now.startOfMonth, end: now.endOfMonth);
      case HomePeriodType.lastMonth:
        final prevMonth = DateTime(now.year, now.month - 1, 1);
        return DatePeriod(
          start: prevMonth.startOfMonth,
          end: prevMonth.endOfMonth,
        );
      case HomePeriodType.custom:
        final range = customRange;
        if (range != null) {
          return DatePeriod(
            start: range.start.startOfDay,
            end: range.end.endOfDay,
          );
        }
        return DatePeriod(start: now.startOfMonth, end: now.endOfMonth);
    }
  }

  HomeState copyWith({
    Wallet? currentWallet,
    bool? isInitializing,
    HomePeriodType? period,
    DatePeriod? customRange,
    List<Transaction>? periodTransactions,
    bool clearPeriodTransactions = false,
    AnalyticsTotal? periodTotal,
    double? previousMonthExpense,
    bool clearPeriodTotal = false,
    List<double>? balanceHistory,
    bool clearBalanceHistory = false,
    bool? isPeriodLoading,
    bool? isSearching,
    String? searchQuery,
    List<Transaction>? searchResults,
    bool clearSearchResults = false,
    bool? isSearchLoading,
    bool? hasMoreSearch,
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
    previousMonthExpense: clearPeriodTotal || period != null
        ? null
        : previousMonthExpense ?? this.previousMonthExpense,
    periodTotal: clearPeriodTotal ? null : (periodTotal ?? this.periodTotal),
    balanceHistory: clearBalanceHistory
        ? null
        : (balanceHistory ?? this.balanceHistory),
    isPeriodLoading: isPeriodLoading ?? this.isPeriodLoading,
    isSearching: isSearching ?? this.isSearching,
    searchQuery: searchQuery ?? this.searchQuery,
    searchResults: clearSearchResults
        ? null
        : (searchResults ?? this.searchResults),
    isSearchLoading: isSearchLoading ?? this.isSearchLoading,
    hasMoreSearch: !clearSearchResults && (hasMoreSearch ?? this.hasMoreSearch),
    typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
  );
}

// ---------------------------------------------------------------------------
// HomeNotifier
// ---------------------------------------------------------------------------

class HomeNotifier extends Notifier<HomeState> {
  int _loadRequestId = 0;
  int _searchRequestId = 0;
  bool _recurringProcessed = false;
  String Function(FinanceCategory)? _lastCategoryNameResolver;
  Timer? _searchDebounce;

  @override
  HomeState build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    // Listen wallet changes
    ref.listen(walletNotifierProvider, (prev, next) {
      if (next.wallets.isNotEmpty) {
        _onWalletsChanged(next.wallets);
      } else {
        state = state.copyWith(isInitializing: true);
      }
    });

    // Re-sync period data when transactions mutate
    ref.listen(transactionNotifierProvider.select((s) => s.revision), (
      prev,
      next,
    ) {
      if (prev != next && state.currentWallet != null) {
        _loadPeriodData();
        if (state.isSearching && state.searchQuery.trim().isNotEmpty) {
          _refreshSearchResults();
        }
      }
    });

    final prefs = ref.read(sharedPreferencesProvider);
    final lastPeriod =
        HomePeriodType.values
            .where((e) => e.name == prefs.getString('home.period'))
            .firstOrNull ??
        HomePeriodType.thisMonth;
    final range = prefs.getStringList('home.range');
    final start = range?.length == 2 ? DateTime.tryParse(range!.first) : null;
    final end = range?.length == 2 ? DateTime.tryParse(range!.last) : null;
    final custom = start != null && end != null && !end.isBefore(start)
        ? DatePeriod(start: start, end: end)
        : null;
    HomeState initial(Wallet? wallet) => HomeState(
      currentWallet: wallet,
      isInitializing: wallet == null,
      period: lastPeriod == HomePeriodType.custom && custom == null
          ? HomePeriodType.thisMonth
          : lastPeriod,
      customRange: custom,
      typeFilter: TransactionType.values
          .where((e) => e.name == prefs.getString('home.type'))
          .firstOrNull,
    );
    // Initial load
    final wallets = ref.read(walletNotifierProvider).wallets;
    if (wallets.isNotEmpty) {
      final firstWallet = wallets.first;
      Future.microtask(() {
        if (!ref.mounted) return;
        _selectWallet(firstWallet);
        _processRecurringOnce();
      });
      return initial(firstWallet);
    }

    return initial(null);
  }

  void _onWalletsChanged(List<Wallet> wallets) {
    _processRecurringOnce();
    final currentId = state.currentWallet?.id;
    final stillExists =
        currentId != null && wallets.any((w) => w.id == currentId);

    if (!stillExists) {
      _searchRequestId++;
      _selectWallet(wallets.first);
      state = state.copyWith(
        currentWallet: wallets.first,
        isInitializing: false,
        clearSearchResults: true,
        isSearchLoading: false,
      );
      if (state.isSearching && state.searchQuery.trim().isNotEmpty) {
        _refreshSearchResults(walletIdOverride: wallets.first.id);
      }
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
    _searchRequestId++;
    _selectWallet(wallet);
    state = state.copyWith(
      currentWallet: wallet,
      isInitializing: false,
      clearPeriodTransactions: true,
      clearPeriodTotal: true,
      clearBalanceHistory: true,
      clearSearchResults: true,
      isSearchLoading: false,
    );
    if (state.isSearching && state.searchQuery.trim().isNotEmpty) {
      _refreshSearchResults(walletIdOverride: wallet.id);
    }
  }

  void setPeriod(HomePeriodType period, {DatePeriod? customRange}) {
    AppHaptics.selection();
    final prefs = ref.read(sharedPreferencesProvider);
    unawaited(prefs.setString('home.period', period.name));
    if (customRange != null) {
      unawaited(
        prefs.setStringList('home.range', [
          customRange.start.toIso8601String(),
          customRange.end.toIso8601String(),
        ]),
      );
    }
    state = state.copyWith(
      period: period,
      customRange: customRange ?? state.customRange,
    );
    _loadPeriodData();
  }

  void _processRecurringOnce() {
    if (_recurringProcessed) return;
    _recurringProcessed = true;
    processRecurring();
  }

  void processRecurring() {
    Future.microtask(() async {
      if (!ref.mounted) return;
      try {
        await ref.read(recurringNotifierProvider.notifier).processDueRules();
      } catch (e, st) {
        AppLogger.error('HomeNotifier._processRecurringOnce', e, st);
      }
    });
  }

  void toggleSearch() {
    AppHaptics.selection();
    final next = !state.isSearching;
    _searchRequestId++;
    _searchDebounce?.cancel();
    _searchDebounce = null;
    state = state.copyWith(
      isSearching: next,
      searchQuery: next ? state.searchQuery : '',
      clearSearchResults: !next,
      isSearchLoading: false,
    );
  }

  void setTypeFilter(TransactionType? type) {
    if (state.typeFilter == type) return;
    AppHaptics.selection();
    state = state.copyWith(typeFilter: type, clearTypeFilter: type == null);
    _saveFilter();
  }

  void _saveFilter() {
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString('home.type', state.typeFilter?.name ?? ''),
    );
  }

  void resetFilters() {
    AppHaptics.selection();
    _searchRequestId++;
    _searchDebounce?.cancel();
    _searchDebounce = null;
    state = state.copyWith(
      isSearching: false,
      searchQuery: '',
      clearSearchResults: true,
      isSearchLoading: false,
      clearTypeFilter: true,
    );
    _saveFilter();
  }

  void removeTransactionOptimistically(int id) {
    final nextPeriod = state.periodTransactions
        ?.where((t) => t.id != id)
        .toList();
    final nextSearch = state.searchResults?.where((t) => t.id != id).toList();
    state = state.copyWith(
      periodTransactions: nextPeriod,
      searchResults: nextSearch,
    );
  }

  Future<void> setSearchQuery(
    String query, {
    String Function(FinanceCategory)? categoryNameOf,
  }) async {
    if (categoryNameOf != null) {
      _lastCategoryNameResolver = categoryNameOf;
    }
    if (state.searchQuery == query) return;
    _searchRequestId++;
    _searchDebounce?.cancel();
    _searchDebounce = null;
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchRequestId++;
      state = state.copyWith(
        searchQuery: query,
        clearSearchResults: true,
        isSearchLoading: false,
      );
      return;
    }

    final walletId = state.currentWallet?.id;
    if (walletId == null || walletId <= 0) {
      state = state.copyWith(searchQuery: query);
      return;
    }

    state = state.copyWith(searchQuery: query, isSearchLoading: true);
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _searchDebounce = null;
      if (!ref.mounted) return;
      _runSearch(
        walletId: walletId,
        rawQuery: query,
        trimmed: trimmed,
        categoryNameOf: categoryNameOf ?? _lastCategoryNameResolver,
      );
    });
  }

  Future<void> _refreshSearchResults({int? walletIdOverride}) async {
    final walletId = walletIdOverride ?? state.currentWallet?.id;
    final trimmed = state.searchQuery.trim();
    if (walletId == null || walletId <= 0 || trimmed.isEmpty) return;
    await _runSearch(
      walletId: walletId,
      rawQuery: state.searchQuery,
      trimmed: trimmed,
      categoryNameOf: _lastCategoryNameResolver,
    );
  }

  Future<void> loadMoreSearch() async {
    final walletId = state.currentWallet?.id;
    if (walletId == null ||
        state.isSearchLoading ||
        !state.hasMoreSearch ||
        state.searchQuery.trim().isEmpty) {
      return;
    }
    await _runSearch(
      walletId: walletId,
      rawQuery: state.searchQuery,
      trimmed: state.searchQuery.trim(),
      categoryNameOf: _lastCategoryNameResolver,
      append: true,
    );
  }

  Future<void> _runSearch({
    bool append = false,
    required int walletId,
    required String rawQuery,
    required String trimmed,
    String Function(FinanceCategory)? categoryNameOf,
  }) async {
    const pageSize = 150;
    final previous = append
        ? state.searchResults ?? const <Transaction>[]
        : const <Transaction>[];
    final requestId = ++_searchRequestId;
    state = state.copyWith(searchQuery: rawQuery, isSearchLoading: true);

    try {
      final matchingIds = <int>{};
      if (categoryNameOf != null) {
        final q = trimmed.toLowerCase();
        for (final cat in [
          ...FinanceCategories.allCategories,
          ...ref.read(categoryNotifierProvider).customCategories,
        ]) {
          if (categoryNameOf(cat).toLowerCase().contains(q)) {
            matchingIds.add(cat.id);
          }
          for (final sub in cat.subcategories) {
            if (categoryNameOf(sub).toLowerCase().contains(q)) {
              matchingIds.add(sub.id);
            }
          }
        }
      }
      final results = await ref
          .read(sqlProviderProvider)
          .transactions
          .searchByWalletId(
            walletId,
            trimmed,
            matchingCategoryIds: matchingIds.toList(),
            type: state.typeFilter,
            before: previous.lastOrNull,
            limit: pageSize + 1,
          );
      if (!ref.mounted ||
          requestId != _searchRequestId ||
          state.currentWallet?.id != walletId) {
        return;
      }
      state = state.copyWith(
        searchResults: [...previous, ...results.take(pageSize)],
        hasMoreSearch: results.length > pageSize,
        isSearchLoading: false,
      );
    } catch (e, st) {
      AppLogger.error('HomeNotifier._runSearch', e, st);
      if (!ref.mounted || requestId != _searchRequestId) return;
      state = state.copyWith(isSearchLoading: false);
    }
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
    _saveFilter();
    _searchDebounce?.cancel();
    _refreshSearchResults();
  }

  Future<void> _loadPeriodData({int? walletIdOverride}) async {
    final walletId = walletIdOverride ?? state.currentWallet?.id;
    if (walletId == null || walletId <= 0) return;

    final requestId = ++_loadRequestId;
    final range = state.activeRange;
    final previous = DateTime(range.start.year, range.start.month - 1);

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
        if (state.period != HomePeriodType.custom)
          sql.selectTotalByWalletForPeriod(
            walletId,
            startDate: previous,
            endDate: previous.endOfMonth,
          ),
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
        previousMonthExpense: results.length > 3
            ? (results[3] as AnalyticsTotal).expense.abs()
            : null,
        balanceHistory: history,
        isPeriodLoading: false,
      );
    } catch (e, st) {
      AppLogger.error('HomeNotifier._loadPeriodData', e, st);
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
