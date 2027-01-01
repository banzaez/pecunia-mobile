import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

class CategoryChange {
  const CategoryChange(this.category, this.income, this.current, this.previous);
  final FinanceCategory category;
  final bool income;
  final double current;
  final double previous;
  double get diff => current - previous;

  static List<CategoryChange> compare(
    List<Analytics> current,
    List<Analytics> previous,
  ) {
    if (previous.isEmpty) return [];
    final a = {
      for (final row in current) (row.category?.id, row.total > 0): row,
    };
    final b = {
      for (final row in previous) (row.category?.id, row.total > 0): row,
    };
    final result = <CategoryChange>[];
    for (final key in {...a.keys, ...b.keys}) {
      final cat = (a[key] ?? b[key])?.category;
      if (cat == null) continue;
      final change = CategoryChange(
        cat,
        key.$2,
        a[key]?.total.abs() ?? 0,
        b[key]?.total.abs() ?? 0,
      );
      if (change.diff.abs() >= 0.005) result.add(change);
    }
    return result..sort((x, y) => y.diff.abs().compareTo(x.diff.abs()));
  }
}

class AnalyticsState {
  final List<CategoryChange> changes;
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
  final double? comparisonTotal;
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
    this.comparisonTotal,
    this.previousTotal,
    this.changes = const [],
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
    double? comparisonTotal,
    double? previousTotal,
    List<CategoryChange>? changes,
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
    comparisonTotal: clearPreviousTotal
        ? null
        : comparisonTotal ?? this.comparisonTotal,
    changes: clearPreviousTotal ? const [] : changes ?? this.changes,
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
    final current = comparisonTotal ?? total;
    if (filter == AnalyticsFilter.total) {
      return ((current - prev) / prev.abs()) * 100;
    }
    return ((current.abs() - prev.abs()) / prev.abs()) * 100;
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

  // A partial month and its predecessor must cover the same number of days.
  ({DateTime current, DateTime previous}) comparisonEnds(DateTime now) {
    final current = interval.last;
    final previous = previousInterval.last;
    if (customRange == null &&
        period == DateType.year &&
        current.year == now.year &&
        !(now.month == 12 && now.day == 31)) {
      // Use elapsed calendar days so leap years and DST do not skew the comparison.
      final days = DateTime.utc(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime.utc(now.year)).inDays;
      return (
        current: DateTime(now.year, 1, days + 1).endOfDay,
        previous: DateTime(previous.year, 1, days + 1).endOfDay,
      );
    }
    if (customRange != null ||
        period != DateType.month ||
        current.year != now.year ||
        current.month != now.month ||
        now.day == current.day) {
      return (current: current, previous: previous);
    }
    final day = math.min(now.day, previous.day);
    return (
      current: DateTime(now.year, now.month, day).endOfDay,
      previous: DateTime(previous.year, previous.month, day).endOfDay,
    );
  }

  String periodStr(String locale) {
    final range = customRange;
    if (range != null) {
      return formatDateRange(range.start, range.end, locale);
    }
    return switch (period) {
      DateType.year => date.toFormat("yyyy", locale: locale),
      DateType.month => date.toFormat("LLLL yyyy", locale: locale),
      DateType.day ||
      DateType.hour ||
      DateType.minute => date.toFormat("dd MMMM yyyy", locale: locale),
    };
  }
}
