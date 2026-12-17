import 'package:pecunia/util/sql_fun.dart';

class ShoppingList {
  const ShoppingList({
    this.id = 0,
    required this.title,
    this.style = 0,
    this.tint = 0,
    this.walletId,
    this.budgetLimit,
    this.isArchived = false,
    this.linkedTransactionId,
    required this.createdAt,
    required this.updatedAt,
    this.totalCount = 0,
    this.checkedCount = 0,
    this.totalAmount = 0,
    this.checkedAmount = 0,
  });

  final int id;
  final String title;
  final int style, tint;
  final int? walletId;
  final double? budgetLimit;
  final bool isArchived;
  final int? linkedTransactionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Aggregated summary fields populated by SQLite join/group queries.
  final int totalCount;
  final int checkedCount;
  final double totalAmount;
  final double checkedAmount;

  double get effectiveTotal => checkedCount > 0 ? checkedAmount : totalAmount;

  double? get limitProgress => (budgetLimit != null && budgetLimit! > 0)
      ? totalAmount / budgetLimit!
      : null;

  double? get checkedLimitProgress => (budgetLimit != null && budgetLimit! > 0)
      ? checkedAmount / budgetLimit!
      : null;

  bool get isLimitExceeded =>
      budgetLimit != null &&
      budgetLimit! > 0 &&
      totalAmount > budgetLimit! + 1e-9;

  bool get isLimitReached =>
      budgetLimit != null &&
      budgetLimit! > 0 &&
      !isLimitExceeded &&
      totalAmount >= budgetLimit! - 1e-9;

  bool get isLimitWarning =>
      limitProgress != null && limitProgress! >= 0.8 && !isLimitExceeded;

  bool get isCheckedLimitExceeded =>
      budgetLimit != null &&
      budgetLimit! > 0 &&
      checkedAmount > budgetLimit! + 1e-9;

  double get limitOverage => isLimitExceeded ? totalAmount - budgetLimit! : 0;

  double get limitRemaining =>
      (budgetLimit != null && totalAmount < budgetLimit!)
      ? budgetLimit! - totalAmount
      : 0;

  /// The metric the UI highlights: purchased amount once anything is bought,
  /// otherwise the planned total. Hero amount, limit chips and banners must
  /// all use this same metric so they never contradict each other.
  bool get hasCheckedAmount => checkedAmount > 0;
  double get heroAmount => hasCheckedAmount ? checkedAmount : totalAmount;

  double? get heroProgress => (budgetLimit != null && budgetLimit! > 0)
      ? heroAmount / budgetLimit!
      : null;

  bool get isHeroExceeded =>
      budgetLimit != null &&
      budgetLimit! > 0 &&
      heroAmount > budgetLimit! + 1e-9;

  bool get isHeroReached =>
      budgetLimit != null &&
      budgetLimit! > 0 &&
      !isHeroExceeded &&
      heroAmount >= budgetLimit! - 1e-9;

  bool get isHeroWarning =>
      heroProgress != null && heroProgress! >= 0.8 && !isHeroExceeded;

  double get heroLimitOverage => isHeroExceeded ? heroAmount - budgetLimit! : 0;

  double get heroLimitRemaining =>
      (budgetLimit != null && heroAmount < budgetLimit!)
      ? budgetLimit! - heroAmount
      : 0;

  ShoppingList copyWith({
    int? id,
    String? title,
    int? style,
    int? tint,
    int? walletId,
    bool clearWalletId = false,
    double? budgetLimit,
    bool clearBudgetLimit = false,
    bool? isArchived,
    int? linkedTransactionId,
    bool clearLinkedTransactionId = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalCount,
    int? checkedCount,
    double? totalAmount,
    double? checkedAmount,
  }) => ShoppingList(
    id: id ?? this.id,
    title: title ?? this.title,
    style: style ?? this.style,
    tint: tint ?? this.tint,
    walletId: clearWalletId ? null : (walletId ?? this.walletId),
    budgetLimit: clearBudgetLimit ? null : (budgetLimit ?? this.budgetLimit),
    isArchived: isArchived ?? this.isArchived,
    linkedTransactionId: clearLinkedTransactionId
        ? null
        : (linkedTransactionId ?? this.linkedTransactionId),
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    totalCount: totalCount ?? this.totalCount,
    checkedCount: checkedCount ?? this.checkedCount,
    totalAmount: totalAmount ?? this.totalAmount,
    checkedAmount: checkedAmount ?? this.checkedAmount,
  );

  factory ShoppingList.fromMap(Map<String, Object?> map) => ShoppingList(
    id: (map['_id'] as num?)?.toInt() ?? 0,
    style: map['style'] as int? ?? 0,
    tint: map['tint'] as int? ?? 0,
    title: (map['title'] as String?) ?? '',
    walletId: (map['wallet_id'] as num?)?.toInt(),
    budgetLimit: (map['budget_limit'] as num?)?.toDouble(),
    isArchived: ((map['is_archived'] as num?)?.toInt() ?? 0) != 0,
    linkedTransactionId: (map['linked_transaction_id'] as num?)?.toInt(),
    createdAt: _parseDateOrEpoch(map['created_at']),
    updatedAt: _parseDateOrEpoch(map['updated_at']),
    totalCount: (map['total_count'] as num?)?.toInt() ?? 0,
    checkedCount: (map['checked_count'] as num?)?.toInt() ?? 0,
    totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0.0,
    checkedAmount: (map['checked_amount'] as num?)?.toDouble() ?? 0.0,
  );

  static DateTime _parseDateOrEpoch(Object? raw) {
    if (raw is String && raw.isNotEmpty) {
      try {
        return toDateTime(raw);
      } catch (_) {}
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  Map<String, Object?> toMap() => {
    '_id': id,
    'title': title,
    'style': style,
    'tint': tint,
    'wallet_id': walletId,
    'budget_limit': budgetLimit,
    'is_archived': isArchived ? 1 : 0,
    'linked_transaction_id': linkedTransactionId,
    'created_at': fromDateTime(createdAt),
    'updated_at': fromDateTime(updatedAt),
  };
}
