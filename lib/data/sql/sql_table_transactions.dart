import 'package:pecunia/util/amount_search.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sql_fun.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLTableTransactions {
  SQLTableTransactions(this._database);

  final sql.Database _database;

  static const tableName = "transactions";

  static const String columnId = '_id';
  static const String columnWalletId = 'wallet_id';
  static const String columnAmount = 'amount';
  static const String columnCategoryId = 'category_id';
  static const String columnSubCategoryId = 'subcategory_id';
  static const String columnCreatedAt = 'created_at';
  static const String columnDescription = 'description';
  static const String columnTransferGroupId = 'transfer_group_id';

  // ----------CRUD-----------------------------------------------------------------------------

  Future<int> add({required Transaction value}) =>
      _database.insert(tableName, value.toJson()..remove(columnId));

  Future<List<int>> addBatch({required List<Transaction> values}) async {
    if (values.isEmpty) return const [];
    return _database.transaction((txn) async {
      final batch = txn.batch();
      for (final value in values) {
        batch.insert(tableName, value.toJson()..remove(columnId));
      }
      final results = await batch.commit();
      return results.whereType<int>().toList();
    });
  }

  Future<void> update({required Transaction value}) async =>
      await _database.update(
        tableName,
        value.toJson()..remove(columnId),
        where: '$columnId = ?',
        whereArgs: [value.id],
      );

  Future<void> updateBatch({required List<Transaction> values}) async {
    if (values.isEmpty) return;
    await _database.transaction((txn) async {
      for (final value in values) {
        await txn.update(
          tableName,
          value.toJson()..remove(columnId),
          where: '$columnId = ?',
          whereArgs: [value.id],
        );
      }
    });
  }

  Future<void> delete({required int id}) async => await _database.delete(
    tableName,
    where: '$columnId = ?',
    whereArgs: [id],
  );

  Future<void> deleteBatch({required List<int> ids}) async {
    if (ids.isEmpty) return;
    final placeholders = List.filled(ids.length, '?').join(', ');
    await _database.delete(
      tableName,
      where: '$columnId IN ($placeholders)',
      whereArgs: ids,
    );
  }

  // ----------QUERY-----------------------------------------------------------------------------

  Future<Transaction?> selectById(int id) async {
    final result = await _database.query(
      tableName,
      where: '$columnId = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Transaction.fromJson(result.first);
  }

  Future<List<Transaction>> selectByTransferGroupId(int groupId) async {
    final result = await _database.query(
      tableName,
      where: '$columnTransferGroupId = ?',
      whereArgs: [groupId],
      orderBy: '$columnId ASC',
    );
    return result.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<List<Transaction>> selectByWalletId(
    int walletId, {
    int? limit,
    int? offset,
  }) async {
    List<Map<String, Object?>> result = await _database.query(
      tableName,
      columns: null,
      where: "$columnWalletId = ?",
      whereArgs: [walletId],
      orderBy: "$columnCreatedAt DESC, $columnId DESC",
      limit: limit,
      offset: offset,
    );

    return result.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<List<Transaction>> selectExpensesByWalletId(
    int walletId, {
    int? limit,
    int? offset,
  }) async {
    final result = await _database.query(
      tableName,
      columns: null,
      where: '$columnWalletId = ? AND $columnAmount < 0',
      whereArgs: [walletId],
      orderBy: '$columnCreatedAt DESC, $columnId DESC',
      limit: limit,
      offset: offset,
    );
    return result.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<int> countByWalletId(int walletId) async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) AS count FROM $tableName WHERE $columnWalletId = ?',
      [walletId],
    );
    return (result.first['count'] as int?) ?? 0;
  }

  Future<List<Transaction>> selectByWalletIdAndCategoryAndByPeriod(
    int walletId,
    int categoryId,
    DateTime startDate,
    DateTime endDate, {
    AnalyticsFilter filter = AnalyticsFilter.total,
  }) async {
    final filterClause = switch (filter) {
      AnalyticsFilter.income => 'AND $columnAmount > 0',
      AnalyticsFilter.expenses => 'AND $columnAmount < 0',
      AnalyticsFilter.total => '',
    };
    List<Map<String, Object?>> result = await _database.query(
      tableName,
      columns: null,
      where:
          "$columnWalletId = ? AND ($columnCategoryId = ? OR $columnSubCategoryId = ?) AND $columnCreatedAt BETWEEN ? AND ? $filterClause",
      whereArgs: [
        walletId,
        categoryId,
        categoryId,
        fromDateTime(startDate),
        fromDateTime(endDate),
      ],
      orderBy: "$columnCreatedAt DESC, $columnId DESC",
    );

    return result.map((e) => Transaction.fromJson(e)).toList();
  }

  // ----------AVAILABLE DATES------------------------------------------------------------------

  Future<List<int>> availableYears(int walletId) async {
    final result = await _database.rawQuery(
      "SELECT DISTINCT CAST(strftime('%Y', $columnCreatedAt) AS INTEGER) AS y "
      "FROM $tableName WHERE $columnWalletId = ? ORDER BY y DESC",
      [walletId],
    );
    return result.map((r) => r['y']).whereType<int>().toList();
  }

  Future<List<int>> availableMonths(int walletId, int year) async {
    final start = fromDateTime(DateTime(year, 1, 1));
    final end = fromDateTime(DateTime(year + 1, 1, 1));
    final result = await _database.rawQuery(
      "SELECT DISTINCT CAST(strftime('%m', $columnCreatedAt) AS INTEGER) AS m "
      "FROM $tableName WHERE $columnWalletId = ? "
      "AND $columnCreatedAt >= ? AND $columnCreatedAt < ? ORDER BY m",
      [walletId, start, end],
    );
    return result.map((r) => r['m']).whereType<int>().toList();
  }

  Future<List<int>> availableDays(int walletId, int year, int month) async {
    final start = fromDateTime(DateTime(year, month, 1));
    final end = fromDateTime(
      month == 12 ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1),
    );
    final result = await _database.rawQuery(
      "SELECT DISTINCT CAST(strftime('%d', $columnCreatedAt) AS INTEGER) AS d "
      "FROM $tableName WHERE $columnWalletId = ? "
      "AND $columnCreatedAt >= ? AND $columnCreatedAt < ? ORDER BY d",
      [walletId, start, end],
    );
    return result.map((r) => r['d']).whereType<int>().toList();
  }

  // --------------------------------------------------------------------------------------------

  Future<AnalyticsTotal> selectTotalByWallet(int walletId) async {
    final now = DateTime.now();
    return selectTotalByWalletForPeriod(
      walletId,
      startDate: now.startOfMonth,
      endDate: now.endOfMonth,
    );
  }

  /// `total` is the all-time wallet balance; only `income`/`expense` are
  /// restricted to [startDate]..[endDate] (balance header + period flows).
  Future<AnalyticsTotal> selectTotalByWalletForPeriod(
    int walletId, {
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = fromDateTime(startDate);
    final end = fromDateTime(endDate);

    final List<Map<String, Object?>> result = await _database.rawQuery(
      '''
      SELECT
        SUM($columnAmount) AS total,
        SUM(CASE WHEN $columnAmount > 0 AND $columnCreatedAt BETWEEN ? AND ?
            THEN $columnAmount ELSE 0 END) AS income,
        SUM(CASE WHEN $columnAmount < 0 AND $columnCreatedAt BETWEEN ? AND ?
            THEN $columnAmount ELSE 0 END) AS expense
      FROM $tableName
      WHERE $columnWalletId = ?
      ''',
      [start, end, start, end, walletId],
    );

    return result.isEmpty
        ? AnalyticsTotal(0, 0, 0)
        : AnalyticsTotal.fromJson(result.first);
  }

  Future<List<Transaction>> selectByWalletIdAndPeriod(
    int walletId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final result = await _database.query(
      tableName,
      columns: null,
      where: '$columnWalletId = ? AND $columnCreatedAt BETWEEN ? AND ?',
      whereArgs: [walletId, fromDateTime(startDate), fromDateTime(endDate)],
      orderBy: '$columnCreatedAt DESC, $columnId DESC',
    );
    return result.map((e) => Transaction.fromJson(e)).toList();
  }

  /// Sum of all transactions grouped by wallet id.
  Future<Map<int, double>> selectTotalsAllWallets() async {
    final result = await _database.rawQuery('''
      SELECT $columnWalletId AS wallet_id, COALESCE(SUM($columnAmount), 0) AS total
      FROM $tableName
      GROUP BY $columnWalletId
      ''');
    return {
      for (final row in result)
        if (row['wallet_id'] is int)
          row['wallet_id']! as int: (row['total'] as num?)?.toDouble() ?? 0.0,
    };
  }

  /// Sum of all transactions strictly before [beforeDate] for [walletId].
  Future<double> selectBalanceBefore(int walletId, DateTime beforeDate) async {
    final result = await _database.rawQuery(
      '''
      SELECT COALESCE(SUM($columnAmount), 0) AS balance
      FROM $tableName
      WHERE $columnWalletId = ? AND $columnCreatedAt < ?
      ''',
      [walletId, fromDateTime(beforeDate)],
    );
    if (result.isEmpty) return 0.0;
    return (result.first['balance'] as num?)?.toDouble() ?? 0.0;
  }

  Future<Map<int, double>> selectAllBalancesBefore(DateTime beforeDate) async {
    final rows = await _database.rawQuery(
      '''
      SELECT $columnWalletId, COALESCE(SUM($columnAmount), 0) AS balance
      FROM $tableName
      WHERE $columnCreatedAt < ?
      GROUP BY $columnWalletId
      ''',
      [fromDateTime(beforeDate)],
    );
    final map = <int, double>{};
    for (final row in rows) {
      final walletId = (row[columnWalletId] as num?)?.toInt();
      if (walletId != null) {
        map[walletId] = (row['balance'] as num?)?.toDouble() ?? 0.0;
      }
    }
    return map;
  }

  /// Full-database search for [walletId] matching description, amount, or
  /// [matchingCategoryIds] (Unicode case-insensitive).
  Future<List<Transaction>> searchByWalletId(
    int walletId,
    String query, {
    List<int> matchingCategoryIds = const [],
    int limit = 150,
    TransactionType? type,
    Transaction? before,
  }) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return const [];
    final catSet = matchingCategoryIds.toSet();

    // Unicode case-insensitive matching must stay in Dart (SQLite LIKE only
    // folds ASCII), so scan in chunks to bound memory and stop early.
    const chunkSize = 500;
    final matches = <Transaction>[];
    final amount = AmountSearch(trimmed);
    final sign = switch (type) {
      TransactionType.income => 'AND amount > 0',
      TransactionType.expense => 'AND amount < 0',
      _ => '',
    };
    String? date = before == null ? null : fromDateTime(before.createdAt);
    int? id = before?.id;
    while (matches.length < limit) {
      final rows = await _database.query(
        tableName,
        where:
            'wallet_id = ? $sign ${date == null ? "" : "AND (created_at < ? OR (created_at = ? AND _id < ?))"}',
        whereArgs: [
          walletId,
          if (date != null) ...[date, date, id],
        ],
        orderBy: '$columnCreatedAt DESC, $columnId DESC',
        limit: chunkSize,
      );
      if (rows.isEmpty) break;

      for (final row in rows) {
        final tx = Transaction.fromJson(row);
        final descMatch = tx.description.toLowerCase().contains(trimmed);
        final amountMatch = amount.matches(tx.amount);
        final catMatch =
            catSet.isNotEmpty &&
            ((tx.category != null && catSet.contains(tx.category!.id)) ||
                (tx.subcategory != null &&
                    catSet.contains(tx.subcategory!.id)));
        if (descMatch || amountMatch || catMatch) {
          matches.add(tx);
          if (matches.length >= limit) break;
        }
      }
      if (rows.length < chunkSize) break;
      date = rows.last[columnCreatedAt] as String;
      id = rows.last[columnId] as int;
    }
    return matches;
  }

  /// Returns all transactions across all wallets ordered by date descending.
  Future<List<Transaction>> selectAll() async {
    final result = await _database.query(
      tableName,
      orderBy: '$columnCreatedAt DESC, $columnId DESC',
    );
    return result.map((e) => Transaction.fromJson(e)).toList();
  }
}
