import 'package:pecunia/models/wallet.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLTableWallets {
  SQLTableWallets(this._database);

  final sql.Database _database;

  static const String tableName = "wallets";

  static const String columnId = '_id';
  static const String columnName = 'name';
  static const String columnCategoryId = 'category_id';
  static const String columnCurrency = 'currency';
  static const String columnDescription = 'description';
  static const String columnShowBalance = 'showBalance';
  static const String columnRound = 'isRoundUp';
  static const String columnSort = 'sort';

  Future<int> add({required Wallet value}) =>
      _database.insert(tableName, value.toJson()..remove(columnId));

  static Future<bool> _hasData(sql.DatabaseExecutor db, int id) async {
    final rows = await db.rawQuery(
      '''
      SELECT EXISTS(SELECT 1 FROM transactions WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM opening_balances WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM goals WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM recurring_rules WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM loans WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM loan_payments WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM shopping_lists WHERE wallet_id=?1)
        OR EXISTS(SELECT 1 FROM pinned_presets WHERE wallet_id=?1)
    ''',
      [id],
    );
    return rows.single.values.single == 1;
  }

  Future<bool> hasData(int id) => _hasData(_database, id);

  Future<void> update({required Wallet value}) =>
      _database.transaction((txn) async {
        final before = await txn.query(
          tableName,
          columns: [columnCurrency],
          where: '$columnId = ?',
          whereArgs: [value.id],
        );
        final code = before.single[columnCurrency] as String?;
        if (code != null &&
            code.isNotEmpty &&
            code != value.currency?.code &&
            await _hasData(txn, value.id)) {
          throw StateError('Cannot change currency of a populated wallet');
        }
        await txn.update(
          tableName,
          value.toJson()..remove(columnId),
          where: '$columnId = ?',
          whereArgs: [value.id],
        );
      });

  Future<void> delete({required int id}) async => await _database.delete(
    tableName,
    where: '$columnId = ?',
    whereArgs: [id],
  );

  Future<List<Wallet>> selectAll() async {
    List<Map<String, Object?>> maps = await _database.query(
      tableName,
      columns: null,
      orderBy: '$columnSort ASC, $columnId ASC',
    );

    return maps.map((e) => Wallet.fromJson(e)).toList();
  }
}
