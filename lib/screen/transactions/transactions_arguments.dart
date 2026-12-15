import 'package:pecunia/models/analytics_filter.dart';

class TransactionsArguments {
  final int walletId;
  final int categoryId;
  final DateTime startDate;
  final DateTime endDate;
  final AnalyticsFilter filter;

  TransactionsArguments({
    required this.walletId,
    required this.categoryId,
    required this.startDate,
    required this.endDate,
    this.filter = AnalyticsFilter.total,
  });
}
