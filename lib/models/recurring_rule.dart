import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction.dart';

enum RecurringFrequency {
  weekly,
  monthly;

  static RecurringFrequency fromName(String? value) =>
      RecurringFrequency.values.firstWhere(
        (e) => e.name == value,
        orElse: () => RecurringFrequency.monthly,
      );
}

class RecurringRule {
  final String id;
  final int walletId;
  final double amount;
  final int categoryId;
  final int? subcategoryId;
  final String description;
  final RecurringFrequency frequency;
  final DateTime nextRunDate;
  final bool isPaused;
  final int? anchorDay;
  int get scheduledDay => anchorDay ?? nextRunDate.day;

  ({int count, DateTime next}) missedBefore(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    var date = nextRunDate;
    var count = 0;
    while (date.isBefore(today)) {
      date = advanceDate(date);
      count++;
    }
    return (count: count, next: date);
  }

  const RecurringRule({
    required this.id,
    required this.walletId,
    required this.amount,
    required this.categoryId,
    this.subcategoryId,
    this.description = '',
    required this.frequency,
    required this.nextRunDate,
    this.isPaused = false,
    this.anchorDay,
  });

  DateTime advanceDate(DateTime from) =>
      nextDate(frequency, from, scheduledDay);

  static DateTime nextDate(
    RecurringFrequency frequency,
    DateTime from,
    int scheduledDay,
  ) {
    switch (frequency) {
      case RecurringFrequency.weekly:
        return DateTime(from.year, from.month, from.day + 7);
      case RecurringFrequency.monthly:
        final targetMonth = from.month + 1;
        final targetYear = from.year + (targetMonth > 12 ? 1 : 0);
        final normalizedMonth = targetMonth > 12 ? 1 : targetMonth;
        final maxDays = DateTime(targetYear, normalizedMonth + 1, 0).day;
        final day = scheduledDay.clamp(1, maxDays);
        return DateTime(targetYear, normalizedMonth, day);
    }
  }

  Transaction toTransaction(
    DateTime date, {
    FinanceCategory? Function(int id)? resolveCategory,
  }) {
    final lookup = resolveCategory ?? FinanceCategories.getCategoryById;
    final category =
        lookup(categoryId) ??
        (amount >= 0
            ? FinanceCategories.otherIncome
            : FinanceCategories.otherExpenses);
    final subcategory = subcategoryId != null ? lookup(subcategoryId!) : null;
    return Transaction(
      id: 0,
      walletId: walletId,
      amount: amount,
      category: category,
      subcategory: subcategory,
      description: description,
      createdAt: date,
    );
  }

  RecurringRule copyWith({
    String? id,
    int? walletId,
    double? amount,
    int? categoryId,
    int? subcategoryId,
    String? description,
    RecurringFrequency? frequency,
    DateTime? nextRunDate,
    bool? isPaused,
  }) => RecurringRule(
    id: id ?? this.id,
    walletId: walletId ?? this.walletId,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    subcategoryId: subcategoryId ?? this.subcategoryId,
    description: description ?? this.description,
    frequency: frequency ?? this.frequency,
    nextRunDate: nextRunDate ?? this.nextRunDate,
    anchorDay: scheduledDay,
    isPaused: isPaused ?? this.isPaused,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'walletId': walletId,
    'amount': amount,
    'categoryId': categoryId,
    'subcategoryId': subcategoryId,
    'description': description,
    'frequency': frequency.name,
    'anchorDay': scheduledDay,
    'nextRunDate': nextRunDate.toIso8601String(),
    'isPaused': isPaused,
  };

  factory RecurringRule.fromJson(Map<String, dynamic> json) => RecurringRule(
    id: json['id'] as String? ?? '',
    walletId: (json['walletId'] as num?)?.toInt() ?? 0,
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
    subcategoryId: (json['subcategoryId'] as num?)?.toInt(),
    description: json['description'] as String? ?? '',
    frequency: RecurringFrequency.fromName(json['frequency'] as String?),
    nextRunDate:
        DateTime.tryParse(json['nextRunDate'] as String? ?? '') ??
        DateTime.now(),
    anchorDay: (json['anchorDay'] as num?)?.toInt(),
    isPaused: json['isPaused'] as bool? ?? false,
  );
}
