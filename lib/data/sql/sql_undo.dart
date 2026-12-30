import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

typedef UndoOperation = Future<void> Function();
typedef RegisterUndo = void Function(UndoOperation restore);
typedef _Row = Map<String, Object?>;

/// In-memory before-images for the rows removed by a delete and the foreign
/// keys cleared by SQLite. Insert parents first. Never overwrite a newer link.
class DeletedRows {
  DeletedRows(this._db);
  final sql.Database _db;
  final _rows = <String, List<_Row>>{};
  final _links = <(String, String, List<_Row>)>[];
  final paymentLoans = <int>{};

  Future<void> capture(
    sql.Transaction tx,
    String table,
    String where,
    List<Object?> args,
  ) async {
    final rows = await tx.query(table, where: where, whereArgs: args);
    _rows[table] = rows;
    if (table == 'loan_payments') {
      paymentLoans.addAll(rows.map((r) => r['loan_id'] as int));
    }
  }

  Future<void> _captureLinks(
    sql.Transaction tx,
    String table,
    String column,
    String where,
    List<Object?> args,
  ) async {
    final rows = await tx.query(
      table,
      columns: ['_id', column, if (table == 'loan_payments') 'loan_id'],
      where: where,
      whereArgs: args,
    );
    if (rows.isEmpty) return;
    _links.add((table, column, rows));
    if (table == 'loan_payments') {
      paymentLoans.addAll(rows.map((r) => r['loan_id'] as int));
    }
  }

  Future<void> captureTransactions(
    sql.Transaction tx,
    String where,
    List<Object?> args,
  ) async {
    await capture(tx, 'transactions', where, args);
    final affected = 'IN (SELECT _id FROM transactions WHERE $where)';
    await _captureLinks(
      tx,
      'loan_payments',
      'transaction_id',
      'transaction_id $affected',
      args,
    );
    await _captureLinks(
      tx,
      'shopping_lists',
      'linked_transaction_id',
      'linked_transaction_id $affected',
      args,
    );
  }

  Future<void> deleteWallet(int id) => _db.transaction((tx) async {
    await capture(tx, 'wallets', '_id=?', [id]);
    await captureTransactions(tx, 'wallet_id=?', [id]);
    for (final table in ['opening_balances', 'goals', 'pinned_presets']) {
      await capture(tx, table, 'wallet_id=?', [id]);
    }
    await capture(
      tx,
      'goal_entries',
      'goal_id IN (SELECT id FROM goals WHERE wallet_id=?)',
      [id],
    );
    await capture(tx, 'recurring_rules', 'wallet_id=?', [id]);
    for (final table in ['shopping_lists', 'loans', 'loan_payments']) {
      await _captureLinks(tx, table, 'wallet_id', 'wallet_id=?', [id]);
    }
    final count = await tx.delete(
      'wallets',
      where: '_id=? AND (SELECT COUNT(*) FROM wallets)>1',
      whereArgs: [id],
    );
    if (count != 1) throw StateError('Wallet unavailable');
  });

  Future<void> deleteLoan(int id) => _db.transaction((tx) async {
    await capture(tx, 'loans', '_id=?', [id]);
    await capture(tx, 'loan_payments', 'loan_id=?', [id]);
    if (await tx.delete('loans', where: '_id=?', whereArgs: [id]) != 1) {
      throw StateError('Loan unavailable');
    }
  });

  Future<void> deleteTransactions(List<int> ids) => _db.transaction((tx) async {
    final where = '_id IN (${List.filled(ids.length, '?').join(',')})';
    await captureTransactions(tx, where, ids);
    if (await tx.delete('transactions', where: where, whereArgs: ids) !=
        ids.length) {
      throw StateError('Transaction unavailable');
    }
  });

  Future<void> restore({Future<void> Function(sql.Transaction)? after}) =>
      _db.transaction((tx) async {
        final batch = tx.batch();
        for (final entry in _rows.entries) {
          for (final row in entry.value) {
            batch.insert(entry.key, row);
          }
        }
        for (final (table, column, rows) in _links) {
          for (final row in rows) {
            batch.update(
              table,
              {column: row[column]},
              where: '_id=? AND $column IS NULL',
              whereArgs: [row['_id']],
            );
          }
        }
        await batch.commit(noResult: true);
        await after?.call(tx);
      });
}
