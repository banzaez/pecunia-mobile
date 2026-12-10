import 'package:pecunia/models/currency.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/util/sql_fun.dart';

part 'wallet.g.dart';

@JsonSerializable()
class Wallet {
  static bool boolFromSql(dynamic value) {
    if (value == null) return true;
    if (value is bool) return value;
    if (value is num) return value.toInt() == 1;
    return true;
  }

  static int boolToSql(bool value) => value ? 1 : 0;

  @JsonKey(name: "_id")
  int id;
  String name;
  @JsonKey(name: "category_id", fromJson: toCategory, toJson: fromCategory)
  FinanceCategory? category;
  @JsonKey(fromJson: toCurrency, toJson: fromCurrency)
  Currency? currency;
  String description;
  @JsonKey(defaultValue: true, fromJson: boolFromSql, toJson: boolToSql)
  bool showBalance;
  @JsonKey(defaultValue: true, fromJson: boolFromSql, toJson: boolToSql)
  bool isRoundUp;

  Wallet({
    this.id = 0,
    required this.name,
    this.category,
    required this.currency,
    required this.description,
    required this.showBalance,
    required this.isRoundUp,
  });

  factory Wallet.empty() => Wallet(
        name: "",
        currency: null,
        description: "",
        showBalance: true,
        isRoundUp: true,
      );

  Wallet copyWith({
    int? id,
    String? name,
    FinanceCategory? category,
    Currency? currency,
    String? description,
    bool? showBalance,
    bool? isRoundUp,
  }) =>
      Wallet(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        currency: currency ?? this.currency,
        description: description ?? this.description,
        showBalance: showBalance ?? this.showBalance,
        isRoundUp: isRoundUp ?? this.isRoundUp,
      );

  factory Wallet.fromJson(Map<String, dynamic> json) => _$WalletFromJson(json);

  Map<String, dynamic> toJson() => _$WalletToJson(this);

  @override
  String toString() => "id: $id, name: $name, currency: $currency, description: $description";
}
