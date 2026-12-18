import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transactions/transactions_arguments.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class AnalyticsState {
  final List<Analytics> category;
  final List<Analytics> subcategory;
  final DateTime date;
  final DateType period;
  final DateTimeRange? customRange;
  final AnalyticsFilter filter;
  final bool isLoading;
  final String? error;
  final List<int> valuesYear;
  final List<int> valuesMonth;
  final List<int> valuesDay;
  final double? previousTotal;
  final Map<String, double> allWalletsTotals;

  AnalyticsState({
    this.category = const [],
    this.subcategory = const [],
    DateTime? date,
    this.period = DateType.year,
    this.customRange,
    this.filter = AnalyticsFilter.total,
    this.isLoading = false,
    this.error,
    this.valuesYear = const [],
    this.valuesMonth = const [],
    this.valuesDay = const [],
    this.previousTotal,
    this.allWalletsTotals = const {},
  }) : date = date ?? DateTime.now();

  AnalyticsState copyWith({
    List<Analytics>? category,
    List<Analytics>? subcategory,
    DateTime? date,
    DateType? period,
    DateTimeRange? customRange,
    bool clearCustomRange = false,
    AnalyticsFilter? filter,
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<int>? valuesYear,
    List<int>? valuesMonth,
    List<int>? valuesDay,
    double? previousTotal,
    bool clearPreviousTotal = false,
    Map<String, double>? allWalletsTotals,
  }) => AnalyticsState(
    category: category ?? this.category,
    subcategory: subcategory ?? this.subcategory,
    date: date ?? this.date,
    period: period ?? this.period,
    customRange: clearCustomRange ? null : (customRange ?? this.customRange),
    filter: filter ?? this.filter,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
    valuesYear: valuesYear ?? this.valuesYear,
    valuesMonth: valuesMonth ?? this.valuesMonth,
    valuesDay: valuesDay ?? this.valuesDay,
    previousTotal: clearPreviousTotal
        ? null
        : (previousTotal ?? this.previousTotal),
    allWalletsTotals: allWalletsTotals ?? this.allWalletsTotals,
  );

  // ----------DATA-------------------------------------------------------------------------------

  // Built-in subcategories encode the parent in the first two digits.
  // Custom categories supply it explicitly. Keep income and expense separate.
  late final _children = _indexSubcategories();

  Map<(int, bool), List<Analytics>> _indexSubcategories() {
    final index = <(int, bool), List<Analytics>>{};
    for (final row in subcategory) {
      final child = row.category;
      if (child == null) continue;
      final parent =
          child.parentId ??
          (child.id >= 100 && child.id <= 999 ? child.id ~/ 10 : null);
      if (parent == null) continue;
      index.putIfAbsent((parent, row.total > 0), () => []).add(row);
    }
    return index;
  }

  List<Analytics> childrenOf(Analytics parent) {
    final id = parent.category?.id;
    if (id == null) return const [];
    final rows = _children[(id, parent.total > 0)];
    if (rows == null) return const [];
    final missing = parent.count - rows.fold<int>(0, (n, row) => n + row.count);
    if (missing <= 0) return rows;
    final remainder =
        parent.total - rows.fold<double>(0, (n, row) => n + row.total);
    return [...rows, Analytics(null, remainder, parent.date, missing)];
  }

  late final AnalyticsTotal periodTotals = _sumBySign();

  AnalyticsTotal _sumBySign() {
    var income = 0.0;
    var expense = 0.0;
    for (final item in category) {
      if (item.total > 0) {
        income += item.total;
      } else {
        expense += item.total;
      }
    }
    return AnalyticsTotal(income + expense, income, expense);
  }

  double get total => periodTotals.total;

  double? get deltaPercent {
    final prev = previousTotal;
    if (prev == null || prev == 0) return null;
    if (filter == AnalyticsFilter.total) {
      return ((total - prev) / prev.abs()) * 100;
    }
    return ((total.abs() - prev.abs()) / prev.abs()) * 100;
  }

  List<DateTime> get previousInterval {
    final range = customRange;
    if (range != null) {
      final startUtc = DateTime.utc(
        range.start.year,
        range.start.month,
        range.start.day,
      );
      final endUtc = DateTime.utc(
        range.end.year,
        range.end.month,
        range.end.day,
      );
      final days = endUtc.difference(startUtc).inDays + 1;
      final prevEnd = DateTime(
        range.start.year,
        range.start.month,
        range.start.day - 1,
      ).endOfDay;
      final prevStart = DateTime(
        range.start.year,
        range.start.month,
        range.start.day - days,
      ).startOfDay;
      return [prevStart, prevEnd];
    }
    return switch (period) {
      DateType.year => [
        DateTime(date.year - 1).startOfYear,
        DateTime(date.year - 1).endOfYear,
      ],
      DateType.month => [
        DateTime(date.year, date.month - 1, 1).startOfMonth,
        DateTime(date.year, date.month - 1, 1).endOfMonth,
      ],
      DateType.day || DateType.hour || DateType.minute => [
        DateTime(date.year, date.month, date.day - 1).startOfDay,
        DateTime(date.year, date.month, date.day - 1).endOfDay,
      ],
    };
  }

  List<DateTime> get interval {
    final range = customRange;
    if (range != null) {
      return [range.start.startOfDay, range.end.endOfDay];
    }
    return switch (period) {
      DateType.year => [date.startOfYear, date.endOfYear],
      DateType.month => [date.startOfMonth, date.endOfMonth],
      DateType.day ||
      DateType.hour ||
      DateType.minute => [date.startOfDay, date.endOfDay],
    };
  }

  String periodStr(String locale) {
    final range = customRange;
    if (range != null) {
      return formatDateRange(range.start, range.end, locale);
    }
    return switch (period) {
      DateType.year => date.toFormat("yyyy", locale: locale),
      DateType.month => date.toFormat("MMMM yyyy", locale: locale),
      DateType.day ||
      DateType.hour ||
      DateType.minute => date.toFormat("dd MMMM yyyy", locale: locale),
    };
  }
}

// ---------------------------------------------------------------------------
// AnalyticsNotifier
// ---------------------------------------------------------------------------

class AnalyticsNotifier extends Notifier<AnalyticsState> {
  int _refreshGeneration = 0;

  @override
  AnalyticsState build() {
    ref.listen(
      transactionNotifierProvider.select((s) => (s.walletId, s.revision)),
      (prev, next) {
        if (next.$1 <= 0) return;
        if (prev == null) return;
        if (prev.$1 != next.$1 || prev.$2 != next.$2) {
          _refreshAll();
        }
      },
    );

    final walletId = ref.read(transactionNotifierProvider).walletId;
    if (walletId > 0) {
      Future.microtask(_refreshAll);
    }

    return AnalyticsState(date: DateTime.now().startOfDay);
  }

  int get _walletId => ref.read(transactionNotifierProvider).walletId;

  Future<void> _refreshAll() async {
    if (_walletId <= 0) return;

    final generation = ++_refreshGeneration;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await Future.wait([
        _refreshAnalytics(generation),
        _loadAvailableYears(generation),
        _loadAvailableMonths(generation),
        _loadAvailableDays(generation),
      ]);
    } catch (e) {
      if (generation == _refreshGeneration) {
        state = state.copyWith(error: e.toString());
      }
    } finally {
      if (generation == _refreshGeneration) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<void> _refreshAnalytics([int? generation]) async {
    final gen = generation ?? ++_refreshGeneration;
    if (_walletId <= 0) return;

    try {
      final prevInterval = state.previousInterval;
      final interval = state.interval;
      final source = ref.read(sqlProviderProvider).analytics;
      final filter = state.filter;
      final results = await Future.wait([
        for (final detail in [false, true])
          source.selectByWalletId(
            walletId: _walletId,
            filter: filter,
            detail: detail,
            splitBySign: filter == AnalyticsFilter.total,
            startDate: interval.first,
            endDate: interval.last,
          ),
        source.selectByWalletId(
          walletId: _walletId,
          filter: filter,
          startDate: prevInterval.first,
          endDate: prevInterval.last,
        ),
      ]);
      if (gen != _refreshGeneration) return;
      ref.read(selectedCategoryIndexProvider.notifier).reset();
      final prevList = results[2];
      final prevTotal = prevList.fold<double>(0.0, (acc, e) => acc + e.total);
      final allTotals = await _loadAllWalletsTotals();
      if (gen != _refreshGeneration) return;
      state = state.copyWith(
        category: results[0],
        subcategory: results[1],
        previousTotal: prevTotal,
        allWalletsTotals: allTotals,
        clearError: true,
      );
    } catch (e) {
      if (gen != _refreshGeneration) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> _loadAvailableYears([int? generation]) async {
    final gen = generation ?? _refreshGeneration;
    if (_walletId <= 0) return;

    final years = await ref
        .read(sqlProviderProvider)
        .transactions
        .availableYears(_walletId);
    if (gen != _refreshGeneration) return;
    state = state.copyWith(valuesYear: years);
  }

  Future<void> _loadAvailableMonths([int? generation]) async {
    final gen = generation ?? _refreshGeneration;
    if (_walletId <= 0) return;

    final months = await ref
        .read(sqlProviderProvider)
        .transactions
        .availableMonths(_walletId, state.date.year);
    if (gen != _refreshGeneration) return;
    state = state.copyWith(valuesMonth: months);
  }

  Future<void> _loadAvailableDays([int? generation]) async {
    final gen = generation ?? _refreshGeneration;
    if (_walletId <= 0) return;

    final days = await ref
        .read(sqlProviderProvider)
        .transactions
        .availableDays(_walletId, state.date.year, state.date.month);
    if (gen != _refreshGeneration) return;
    state = state.copyWith(valuesDay: days);
  }

  void setFilter(AnalyticsFilter value) {
    if (state.filter == value) return;
    ref.read(selectedCategoryIndexProvider.notifier).reset();
    state = state.copyWith(
      filter: value,
      category: const [],
      subcategory: const [],
      clearPreviousTotal: true,
      isLoading: true,
      clearError: true,
    );
    final generation = ++_refreshGeneration;
    _applyFilterChange(generation);
  }

  Future<void> _applyFilterChange(int generation) async {
    try {
      await _refreshAnalytics(generation);
    } finally {
      if (generation == _refreshGeneration) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  void setDate(DateTime value, DateType type) {
    ref.read(selectedCategoryIndexProvider.notifier).reset();
    final prev = state.date;
    state = state.copyWith(
      date: value.startOfDay,
      period: type,
      clearCustomRange: true,
      isLoading: true,
      clearError: true,
    );
    final generation = ++_refreshGeneration;
    _applyDateChange(generation, value, prev);
  }

  void setCustomRange(DateTimeRange range) {
    ref.read(selectedCategoryIndexProvider.notifier).reset();
    state = state.copyWith(
      customRange: range,
      isLoading: true,
      clearError: true,
    );
    final generation = ++_refreshGeneration;
    _applyFilterChange(generation);
  }

  void clearCustomRange() {
    if (state.customRange == null) return;
    ref.read(selectedCategoryIndexProvider.notifier).reset();
    state = state.copyWith(
      clearCustomRange: true,
      isLoading: true,
      clearError: true,
    );
    final generation = ++_refreshGeneration;
    _applyFilterChange(generation);
  }

  Future<void> _applyDateChange(
    int generation,
    DateTime value,
    DateTime prev,
  ) async {
    try {
      await _refreshAnalytics(generation);
      if (generation != _refreshGeneration) return;
      if (value.year != prev.year) {
        await Future.wait([
          _loadAvailableMonths(generation),
          _loadAvailableDays(generation),
        ]);
      } else if (value.month != prev.month) {
        await _loadAvailableDays(generation);
      }
    } finally {
      if (generation == _refreshGeneration) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  void shiftPeriod(int delta) {
    final range = state.customRange;
    if (range != null) {
      final startUtc = DateTime.utc(
        range.start.year,
        range.start.month,
        range.start.day,
      );
      final endUtc = DateTime.utc(
        range.end.year,
        range.end.month,
        range.end.day,
      );
      final days = endUtc.difference(startUtc).inDays + 1;
      final offset = days * delta;
      setCustomRange(
        DateTimeRange(
          start: DateTime(
            range.start.year,
            range.start.month,
            range.start.day + offset,
          ),
          end: DateTime(
            range.end.year,
            range.end.month,
            range.end.day + offset,
          ),
        ),
      );
      return;
    }

    final DateTime nextDate;
    switch (state.period) {
      case DateType.year:
        final targetYear = state.date.year + delta;
        final maxDay = DateTime(targetYear, state.date.month + 1, 0).day;
        nextDate = DateTime(
          targetYear,
          state.date.month,
          math.min(state.date.day, maxDay),
        );
      case DateType.month:
        final rawMonth = state.date.month + delta;
        final monthStart = DateTime(state.date.year, rawMonth, 1);
        final maxDay = DateTime(monthStart.year, monthStart.month + 1, 0).day;
        nextDate = DateTime(
          monthStart.year,
          monthStart.month,
          math.min(state.date.day, maxDay),
        );
      case DateType.day || DateType.hour || DateType.minute:
        nextDate = DateTime(
          state.date.year,
          state.date.month,
          state.date.day + delta,
        );
    }
    setDate(nextDate, state.period);
  }

  TransactionsArguments? buildDetailsArgs(
    int categoryId, {
    AnalyticsFilter? section,
  }) {
    if (categoryId <= 0 || _walletId <= 0) return null;
    return TransactionsArguments(
      walletId: _walletId,
      categoryId: categoryId,
      startDate: state.interval.first,
      endDate: state.interval.last,
      filter: section ?? state.filter,
    );
  }

  Future<Map<String, double>> _loadAllWalletsTotals() async {
    final wallets = ref.read(walletNotifierProvider).wallets;
    if (wallets.length <= 1) return const {};
    final totalsByWallet = await ref
        .read(sqlProviderProvider)
        .transactions
        .selectTotalsAllWallets();
    final totals = <String, double>{};
    for (final wallet in wallets) {
      if (wallet.id <= 0) continue;
      final code = wallet.currency?.code.toUpperCase() ?? '';
      totals[code] = (totals[code] ?? 0) + (totalsByWallet[wallet.id] ?? 0.0);
    }
    return totals;
  }

  void clearError() => state = state.copyWith(clearError: true);
}

class SelectedCategoryIndex extends Notifier<int?> {
  @override
  int? build() => null;

  void setIndex(int? value) => state = value;
  void reset() => state = null;
}

final selectedCategoryIndexProvider =
    NotifierProvider<SelectedCategoryIndex, int?>(SelectedCategoryIndex.new);

final analyticsNotifierProvider =
    NotifierProvider<AnalyticsNotifier, AnalyticsState>(AnalyticsNotifier.new);
