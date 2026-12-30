import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLTableCategories {
  SQLTableCategories(this._database);

  final sql.Database _database;

  static const String tableName = 'categories';
  static const String columnId = '_id';
  static const String columnParentId = 'parent_id';
  static const String columnType = 'type';
  static const String columnName = 'name';
  static const String columnIconKey = 'icon_key';
  static const String columnIsArchived = 'is_archived';
  static const String columnSort = 'sort';

  static const String hiddenTableName = 'hidden_categories';
  static const String columnHiddenCategoryId = 'category_id';

  static String _typeToSql(TransactionType type) =>
      type == TransactionType.income ? 'income' : 'expense';

  static TransactionType _typeFromSql(Object? value) =>
      value == 'income' ? TransactionType.income : TransactionType.expense;

  static FinanceCategory _fromRow(Map<String, Object?> row) => FinanceCategory(
    row[columnId]! as int,
    row[columnName]! as String,
    const [],
    iconKey:
        (row[columnIconKey] as String?) ?? CategoryIconHelper.defaultIconKey,
    parentId: row[columnParentId] as int?,
    type: _typeFromSql(row[columnType]),
    isCustom: true,
    isArchived: ((row[columnIsArchived] as int?) ?? 0) == 1,
  );

  Future<List<FinanceCategory>> selectAll({bool includeArchived = true}) async {
    final rows = await _database.query(
      tableName,
      where: includeArchived ? null : '$columnIsArchived = 0',
      orderBy: '$columnSort ASC, $columnId ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Map<int, FinanceCategory>> selectMapByIds(Iterable<int> ids) async {
    final uniqueIds = ids.toSet().toList();
    if (uniqueIds.isEmpty) return const {};
    final placeholders = List.filled(uniqueIds.length, '?').join(', ');
    final rows = await _database.query(
      tableName,
      where: '$columnId IN ($placeholders)',
      whereArgs: uniqueIds,
    );
    return {
      for (final row in rows) row[columnId]! as int: _fromRow(row),
    };
  }

  Future<FinanceCategory> insert({
    required String name,
    required TransactionType type,
    required String iconKey,
    int? parentId,
  }) async {
    final trimmed = name.trim();
    final id = await _database.insert(tableName, {
      columnParentId: parentId,
      columnType: _typeToSql(type),
      columnName: trimmed,
      columnIconKey: iconKey,
      columnIsArchived: 0,
      columnSort: 0,
    });
    return FinanceCategory(
      id,
      trimmed,
      const [],
      iconKey: iconKey,
      parentId: parentId,
      type: type,
      isCustom: true,
      isArchived: false,
    );
  }

  Future<void> update({
    required int id,
    required String name,
    required String iconKey,
  }) async {
    await _database.update(
      tableName,
      {columnName: name.trim(), columnIconKey: iconKey},
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<void> setArchived(int id, {required bool archived}) async {
    final archivedInt = archived ? 1 : 0;
    await _database.transaction((txn) async {
      await txn.update(
        tableName,
        {columnIsArchived: archivedInt},
        where: '$columnId = ?',
        whereArgs: [id],
      );
      if (archived) {
        await txn.update(
          tableName,
          {columnIsArchived: 1},
          where: '$columnParentId = ?',
          whereArgs: [id],
        );
      }
    });
  }

  Future<Set<int>> selectHiddenIds() async {
    final rows = await _database.query(hiddenTableName);
    return rows.map((row) => row[columnHiddenCategoryId]! as int).toSet();
  }

  Future<void> setHidden(int categoryId, {required bool hidden}) async {
    if (hidden) {
      await _database.insert(hiddenTableName, {
        columnHiddenCategoryId: categoryId,
      }, conflictAlgorithm: sql.ConflictAlgorithm.ignore);
    } else {
      await _database.delete(
        hiddenTableName,
        where: '$columnHiddenCategoryId = ?',
        whereArgs: [categoryId],
      );
    }
  }
}
