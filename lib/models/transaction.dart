import 'package:json_annotation/json_annotation.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/util/sql_fun.dart';

part 'transaction.g.dart';

@JsonSerializable()
class Transaction {
  @JsonKey(name: '_id')
  final int id;
  @JsonKey(name: 'wallet_id')
  final int walletId;
  final double amount;
  @JsonKey(name: 'category_id', fromJson: toCategory, toJson: fromCategory)
  final FinanceCategory? category;
  @JsonKey(name: 'subcategory_id', fromJson: toCategory, toJson: fromCategory)
  final FinanceCategory? subcategory;
  @JsonKey(name: 'created_at', fromJson: toDateTime, toJson: fromDateTime)
  final DateTime createdAt;
  @JsonKey(defaultValue: '')
  final String description;

  /// Links the two legs of a transfer so they are edited/deleted as a pair.
  @JsonKey(name: 'transfer_group_id')
  final int? transferGroupId;

  const Transaction({
    this.id = 0,
    required this.walletId,
    required this.amount,
    this.category,
    this.subcategory,
    required this.createdAt,
    required this.description,
    this.transferGroupId,
  });

  TransactionType get type =>
      amount > 0 ? TransactionType.income : TransactionType.expense;

  factory Transaction.empty() => Transaction(
    walletId: 0,
    amount: 0,
    createdAt: DateTime.now(),
    description: '',
  );

  Transaction copyWith({
    int? id,
    int? walletId,
    double? amount,
    FinanceCategory? category,
    FinanceCategory? subcategory,
    bool clearSubcategory = false,
    DateTime? createdAt,
    String? description,
    int? transferGroupId,
  }) => Transaction(
    id: id ?? this.id,
    walletId: walletId ?? this.walletId,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    subcategory: clearSubcategory ? null : (subcategory ?? this.subcategory),
    createdAt: createdAt ?? this.createdAt,
    description: description ?? this.description,
    transferGroupId: transferGroupId ?? this.transferGroupId,
  );

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);

  Map<String, dynamic> toJson() => _$TransactionToJson(this);

  @override
  String toString() =>
      'Transaction(id: $id, walletId: $walletId, amount: $amount, '
      'category: ${category?.name}, createdAt: $createdAt)';
}
