import 'package:pecunia/data/sql/sql_table_categories.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/util/sql_fun.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLAnalytics {
  SQLAnalytics(this._database, [SQLTableCategories? categories])
    : _categories = categories ?? SQLTableCategories(_database);

  final sql.Database _database;
  final SQLTableCategories _categories;

  // ----------FILTERS---------------------------------------------------------------------------

  String _filterByAmount(AnalyticsFilter filter) => switch (filter) {
    AnalyticsFilter.income => "AND ${SQLTableTransactions.columnAmount} > 0",
    AnalyticsFilter.expenses => "AND ${SQLTableTransactions.columnAmount} < 0",
    AnalyticsFilter.total => "",
  };

  // ----------QUERY-----------------------------------------------------------------------------

  Future<List<Analytics>> selectByWalletId({
    required int walletId,
    required AnalyticsFilter filter,
    required DateTime startDate,
    required DateTime endDate,
    bool detail = false,
    bool splitBySign = false,
  }) async {
    // A transfer or refund can occur on both sides of the same category.
    final signGroup = splitBySign
        ? ', (${SQLTableTransactions.columnAmount} > 0)'
        : '';
    final categoryColumn = detail
        ? SQLTableTransactions.columnSubCategoryId
        : SQLTableTransactions.columnCategoryId;
    final detailFilter = detail
        ? 'AND ${SQLTableTransactions.columnSubCategoryId} IS NOT NULL'
        : '';

    final List<Map<String, Object?>> maps = await _database.rawQuery(
      '''
      SELECT
        $categoryColumn AS category,
        COUNT(${SQLTableTransactions.columnId}) AS count,
        MIN(date(${SQLTableTransactions.columnCreatedAt}, 'start of day')) AS date,
        SUM(${SQLTableTransactions.columnAmount}) AS total
      FROM ${SQLTableTransactions.tableName}
      WHERE ${SQLTableTransactions.columnWalletId} = ?
        AND ${SQLTableTransactions.columnCreatedAt} BETWEEN ? AND ?
        $detailFilter
        ${_filterByAmount(filter)}
      GROUP BY $categoryColumn$signGroup
      ORDER BY ABS(total) DESC
      ''',
      [walletId, fromDateTime(startDate), fromDateTime(endDate)],
    );

    final missingIds = <int>{};
    for (final row in maps) {
      final catId = row['category'] as int?;
      if (catId != null && FinanceCategories.getCategoryById(catId) == null) {
        missingIds.add(catId);
      }
    }
    final customMap = missingIds.isEmpty
        ? const <int, FinanceCategory>{}
        : await _categories.selectMapByIds(missingIds);

    return [
      for (final row in maps)
        () {
          final parsed = Analytics.fromJson(row);
          final catId = row['category'] as int?;
          if (parsed.category == null && catId != null) {
            final custom = customMap[catId];
            if (custom != null) {
              return Analytics(custom, parsed.total, parsed.date, parsed.count);
            }
          }
          return parsed;
        }(),
    ];
  }
}
