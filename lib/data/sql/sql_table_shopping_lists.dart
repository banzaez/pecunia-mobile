import 'dart:convert';

import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/util/sql_fun.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLTableShoppingLists {
  SQLTableShoppingLists(this._database);

  final sql.Database _database;

  static const listsTableName = 'shopping_lists';
  static const itemsTableName = 'shopping_list_items';

  // shopping_lists columns
  static const String columnId = '_id';
  static const String columnTitle = 'title';
  static const String columnWalletId = 'wallet_id';
  static const String columnBudgetLimit = 'budget_limit';
  static const String columnIsArchived = 'is_archived';
  static const String columnLinkedTransactionId = 'linked_transaction_id';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // shopping_list_items columns
  static const String columnItemId = '_id';
  static const String columnListId = 'list_id';
  static const String columnItemName = 'name';
  static const String columnPrice = 'price';
  static const String columnQuantity = 'quantity';
  static const String columnIsChecked = 'is_checked';
  static const String columnSort = 'sort';
  static const String columnUnit = 'unit';

  static const String _selectListsWithAggregates =
      '''
    SELECT
      l.$columnId,
      l.$columnTitle,l.style,l.tint,
      l.$columnWalletId,
      l.$columnBudgetLimit,
      l.$columnIsArchived,
      l.$columnLinkedTransactionId,
      l.$columnCreatedAt,
      l.$columnUpdatedAt,
      COUNT(i.$columnItemId) AS total_count,
      COALESCE(SUM(CASE WHEN i.$columnIsChecked = 1 THEN 1 ELSE 0 END), 0) AS checked_count,
      COALESCE(SUM(COALESCE(CASE WHEN i.is_checked=1 THEN i.actual_price END,i.$columnPrice, 0) * i.$columnQuantity), 0) AS total_amount,
      COALESCE(SUM(CASE WHEN i.$columnIsChecked = 1 THEN COALESCE(CASE WHEN i.is_checked=1 THEN i.actual_price END,i.$columnPrice, 0) * i.$columnQuantity ELSE 0 END), 0) AS checked_amount
    FROM $listsTableName l
    LEFT JOIN $itemsTableName i ON i.$columnListId = l.$columnId
  ''';

  // ----------LISTS-----------------------------------------------------------------------------

  Future<List<ShoppingList>> selectAll({bool? isArchived}) async {
    final whereClause = isArchived == null
        ? ''
        : 'WHERE l.$columnIsArchived = ?';
    final args = isArchived == null ? null : [isArchived ? 1 : 0];
    final rows = await _database.rawQuery('''
      $_selectListsWithAggregates
      $whereClause
      GROUP BY l.$columnId
      ORDER BY l.$columnUpdatedAt DESC, l.$columnId DESC
      ''', args);
    return rows.map(ShoppingList.fromMap).toList();
  }

  Future<ShoppingList?> selectById(int id) async {
    final rows = await _database.rawQuery(
      '''
      $_selectListsWithAggregates
      WHERE l.$columnId = ?
      GROUP BY l.$columnId
      LIMIT 1
      ''',
      [id],
    );
    if (rows.isEmpty) return null;
    return ShoppingList.fromMap(rows.first);
  }

  Future<ShoppingList?> selectByLinkedTransactionId(int transactionId) async {
    final rows = await _database.rawQuery(
      '''
      $_selectListsWithAggregates
      WHERE l.$columnLinkedTransactionId = ?
      GROUP BY l.$columnId
      LIMIT 1
      ''',
      [transactionId],
    );
    if (rows.isEmpty) return null;
    return ShoppingList.fromMap(rows.first);
  }

  Future<int> insertList(ShoppingList list) async {
    final map = list.toMap()..remove(columnId);
    return _database.insert(listsTableName, map);
  }

  Future<void> updateList(ShoppingList list) async {
    final updated = list.copyWith(updatedAt: DateTime.now());
    final map = updated.toMap()
      ..remove(columnId)
      ..remove(columnCreatedAt);
    await _database.update(
      listsTableName,
      map,
      where: '$columnId = ?',
      whereArgs: [list.id],
    );
  }

  Future<void> setArchived(int id, bool archived) async {
    await _database.update(
      listsTableName,
      {
        columnIsArchived: archived ? 1 : 0,
        columnUpdatedAt: fromDateTime(DateTime.now()),
      },
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<void> setLinkedTransaction(int listId, int? transactionId) async {
    await _database.update(
      listsTableName,
      {
        columnLinkedTransactionId: transactionId,
        columnUpdatedAt: fromDateTime(DateTime.now()),
      },
      where: '$columnId = ?',
      whereArgs: [listId],
    );
  }

  Future<Set<int>> selectAllLinkedTransactionIds({
    int? excludeListId,
    bool includeLoanPayments = false,
  }) async {
    final rows = await _database.query(
      listsTableName,
      columns: [columnLinkedTransactionId],
      where: excludeListId == null
          ? '$columnLinkedTransactionId IS NOT NULL'
          : '$columnLinkedTransactionId IS NOT NULL AND $columnId != ?',
      whereArgs: excludeListId == null ? null : [excludeListId],
    );
    final ids = rows
        .map((r) => (r[columnLinkedTransactionId] as num?)?.toInt())
        .whereType<int>()
        .toSet();
    if (includeLoanPayments) {
      final payments = await _database.rawQuery(
        'SELECT transaction_id FROM loan_payments WHERE transaction_id IS NOT NULL',
      );
      ids.addAll(payments.map((row) => row['transaction_id'] as int));
    }
    return ids;
  }

  Future<int> duplicateList(
    int sourceListId, {
    required String newTitle,
  }) async {
    return _database.transaction((txn) async {
      final listRows = await txn.query(
        listsTableName,
        where: '$columnId = ?',
        whereArgs: [sourceListId],
        limit: 1,
      );
      if (listRows.isEmpty) {
        throw StateError('Source shopping list $sourceListId not found');
      }
      final source = listRows.first;
      final now = fromDateTime(DateTime.now());
      final newListId = await txn.insert(listsTableName, {
        columnTitle: newTitle.trim(),
        'style': source['style'],
        'tint': source['tint'],
        columnWalletId: source[columnWalletId],
        columnBudgetLimit: source[columnBudgetLimit],
        columnIsArchived: 0,
        columnLinkedTransactionId: null,
        columnCreatedAt: now,
        columnUpdatedAt: now,
      });

      final items = await txn.query(
        itemsTableName,
        where: '$columnListId = ?',
        whereArgs: [sourceListId],
        orderBy: '$columnSort ASC, $columnItemId ASC',
      );
      final batch = txn.batch();
      for (final item in items) {
        batch.insert(itemsTableName, {
          columnListId: newListId,
          columnItemName: item[columnItemName],
          columnPrice: item[columnIsChecked] == 1
              ? item['actual_price'] ?? item[columnPrice]
              : item[columnPrice],
          'department': item['department'],
          'barcode': item['barcode'],
          'estimated': 1,
          columnQuantity: item[columnQuantity],
          columnIsChecked: 0,
          columnSort: item[columnSort],
          columnUnit: item[columnUnit],
        });
      }
      await batch.commit(noResult: true);
      return newListId;
    });
  }

  Future<void> deleteList(int id) async {
    await _database.delete(
      listsTableName,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // ----------ITEMS-----------------------------------------------------------------------------

  Future<List<ShoppingListItem>> selectItems(int listId) async {
    final rows = await _database.query(
      itemsTableName,
      where: '$columnListId = ?',
      whereArgs: [listId],
      orderBy: '$columnIsChecked ASC, $columnSort ASC, $columnItemId ASC',
    );
    return rows.map(ShoppingListItem.fromMap).toList();
  }

  Future<int> insertItem(ShoppingListItem item) async {
    return _database.transaction((txn) async {
      var sort = item.sort;
      if (sort <= 0) {
        final res = await txn.rawQuery(
          'SELECT COALESCE(MAX($columnSort), 0) + 1 AS next_sort '
          'FROM $itemsTableName WHERE $columnListId = ?',
          [item.listId],
        );
        sort = (res.first['next_sort'] as num?)?.toInt() ?? 1;
      }
      final map = item.copyWith(sort: sort).toMap()..remove(columnItemId);
      final id = await txn.insert(itemsTableName, map);
      await _touchList(txn, item.listId);
      return id;
    });
  }

  Future<void> updateItem(ShoppingListItem item) async {
    await _database.transaction((txn) async {
      final map = item.toMap()..remove(columnItemId);
      await txn.update(
        itemsTableName,
        map,
        where: '$columnItemId = ?',
        whereArgs: [item.id],
      );
      await _touchList(txn, item.listId);
    });
  }

  Future<void> toggleItemChecked(int itemId, int listId, bool isChecked) async {
    await _database.transaction((txn) async {
      await txn.update(
        itemsTableName,
        {columnIsChecked: isChecked ? 1 : 0},
        where: '$columnItemId = ?',
        whereArgs: [itemId],
      );
      await _touchList(txn, listId);
    });
  }

  Future<void> deleteItem(int itemId, int listId) async {
    await _database.transaction((txn) async {
      await txn.delete(
        itemsTableName,
        where: '$columnItemId = ?',
        whereArgs: [itemId],
      );
      await _touchList(txn, listId);
    });
  }

  Future<void> setAllItemsChecked(int listId, bool isChecked) async {
    await _database.transaction((txn) async {
      await txn.update(
        itemsTableName,
        {columnIsChecked: isChecked ? 1 : 0},
        where: '$columnListId = ?',
        whereArgs: [listId],
      );
      await _touchList(txn, listId);
    });
  }

  /// Deletes checked items and returns them (for Undo).
  Future<List<ShoppingListItem>> deleteCheckedItems(int listId) async {
    return _database.transaction((txn) async {
      final rows = await txn.query(
        itemsTableName,
        where: '$columnListId = ? AND $columnIsChecked = 1',
        whereArgs: [listId],
        orderBy: '$columnSort ASC, $columnItemId ASC',
      );
      await txn.delete(
        itemsTableName,
        where: '$columnListId = ? AND $columnIsChecked = 1',
        whereArgs: [listId],
      );
      await _touchList(txn, listId);
      return rows.map(ShoppingListItem.fromMap).toList();
    });
  }

  /// Persists a new order for the given items (sort = position + 1).
  Future<void> reorderItems(int listId, List<int> orderedItemIds) async {
    if (orderedItemIds.isEmpty) return;
    await _database.transaction((txn) async {
      for (var i = 0; i < orderedItemIds.length; i++) {
        await txn.update(
          itemsTableName,
          {columnSort: i + 1},
          where: '$columnItemId = ? AND $columnListId = ?',
          whereArgs: [orderedItemIds[i], listId],
        );
      }
      await _touchList(txn, listId);
    });
  }

  /// Re-inserts items preserving checked state, sort and unit (Undo of
  /// clear-checked).
  Future<void> insertItemsBatch(
    List<ShoppingListItem> items, {
    bool updateExisting = false,
  }) async {
    if (items.isEmpty) return;
    await _database.transaction((txn) async {
      final batch = txn.batch();
      for (final item in items) {
        if (item.listId != items.first.listId ||
            !item.quantity.isFinite ||
            !item.lineTotal.isFinite) {
          throw ArgumentError('Invalid shopping batch');
        }
        if (updateExisting && item.id > 0) {
          final count = await txn.update(
            itemsTableName,
            item.toMap()..remove(columnItemId),
            where: '_id=? AND list_id=? AND is_checked=0',
            whereArgs: [item.id, item.listId],
          );
          if (count != 1) {
            throw StateError('Shopping item changed during import');
          }
          continue;
        }
        batch.insert(
          itemsTableName,
          item.copyWith(id: 0).toMap()..remove(columnItemId),
        );
      }
      await batch.commit(noResult: true);
      await _touchList(txn, items.first.listId);
    });
  }

  /// Restores a deleted list with its items under a new id (Undo of delete).
  Future<int> restoreList(
    ShoppingList list,
    List<ShoppingListItem> items,
  ) async {
    return _database.transaction((txn) async {
      final now = DateTime.now();
      final newListId = await txn.insert(
        listsTableName,
        list.copyWith(id: 0, createdAt: now, updatedAt: now).toMap()
          ..remove(columnId),
      );
      final batch = txn.batch();
      for (final item in items) {
        batch.insert(
          itemsTableName,
          item.copyWith(id: 0, listId: newListId).toMap()..remove(columnItemId),
        );
      }
      await batch.commit(noResult: true);
      return newListId;
    });
  }

  Future<List<Map<String, Object?>>> history() =>
      _database.query('shopping_history', orderBy: 'seen DESC,_id DESC');
  Future<List<Map<String, Object?>>> historyFor(Set<int> ids) async {
    final rows = <Map<String, Object?>>[];
    final pending = ids.toList();
    for (var i = 0; i < pending.length; i += 500) {
      final batch = pending.skip(i).take(500).toList();
      rows.addAll(
        await _database.query(
          'shopping_history',
          where: '_id IN (${List.filled(batch.length, "?").join(",")})',
          whereArgs: batch,
        ),
      );
    }
    return rows;
  }

  Future<void> pin(int id, bool value) async {
    // Recreate the entry when pinning a product after clearing suggestions.
    if (value) {
      await _database.rawUpdate(
        'UPDATE shopping_list_items SET name=name WHERE _id=? AND NOT EXISTS (SELECT 1 FROM shopping_history WHERE _id=?)',
        [id, id],
      );
    }
    await _database.update(
      'shopping_history',
      {'pinned': value ? 1 : 0},
      where: '_id=?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, Object?>>> clearHistory() =>
      _database.transaction((tx) async {
        final rows = await tx.query('shopping_history');
        await tx.delete('shopping_history');
        return rows;
      });

  Future<void> restoreHistory(List<Map<String, Object?>> rows) async {
    final batch = _database.batch();
    for (final row in rows) {
      batch.insert(
        'shopping_history',
        row,
        conflictAlgorithm: sql.ConflictAlgorithm.ignore,
      );
      if (row['pinned'] == 1) {
        batch.update(
          'shopping_history',
          {'pinned': 1},
          where: '_id=?',
          whereArgs: [row['_id']],
        );
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> restoreTemplate(Map<String, Object?> template) async {
    await _database.insert(
      'shopping_templates',
      Map.of(template)..remove('_id'),
    );
  }

  Future<void> saveTemplate(
    ShoppingList list,
    List<ShoppingListItem> items,
  ) async {
    await _database.insert('shopping_templates', {
      'title': list.title,
      'payload': jsonEncode({
        'list': list.toMap(),
        'items': items.map((i) => i.draft(0).toMap()).toList(),
      }),
    });
  }

  Future<List<Map<String, Object?>>> templates() =>
      _database.query('shopping_templates', orderBy: '_id DESC');
  Future<void> removeTemplate(int id) async {
    await _database.delete(
      'shopping_templates',
      where: '_id=?',
      whereArgs: [id],
    );
  }

  Future<({int id, List<int> moved})?> finish(
    ShoppingList list, {
    required bool archive,
    required bool move,
  }) async {
    return _database.transaction((txn) async {
      final now = fromDateTime(DateTime.now());
      ({int id, List<int> moved})? result;
      if (move) {
        final id = await txn.insert(listsTableName, {
          columnTitle: list.title,
          columnWalletId: list.walletId,
          columnCreatedAt: now,
          columnUpdatedAt: now,
          'style': list.style,
          'tint': list.tint,
        });
        final count = await txn.update(
          itemsTableName,
          {columnListId: id},
          where: 'list_id=? AND is_checked=0',
          whereArgs: [list.id],
        );
        if (count == 0) throw StateError('No remaining items');
        final moved = await txn.query(
          itemsTableName,
          columns: ['_id'],
          where: 'list_id=?',
          whereArgs: [id],
        );
        result = (id: id, moved: moved.map((r) => r['_id'] as int).toList());
      }
      await txn.update(
        listsTableName,
        {columnIsArchived: archive ? 1 : 0, columnUpdatedAt: now},
        where: '_id=?',
        whereArgs: [list.id],
      );
      return result;
    });
  }

  Future<void> undoFinish(
    ShoppingList original,
    ({int id, List<int> moved})? transfer,
  ) async {
    await _database.transaction((tx) async {
      final count = await tx.update(
        listsTableName,
        {'is_archived': original.isArchived ? 1 : 0},
        where: '_id=?',
        whereArgs: [original.id],
      );
      if (count == 0) throw StateError('List unavailable');
      if (transfer == null) return;
      final batch = tx.batch();
      for (final id in transfer.moved) {
        batch.update(
          itemsTableName,
          {'list_id': original.id},
          where: '_id=? AND list_id=? AND is_checked=0',
          whereArgs: [id, transfer.id],
        );
      }
      await batch.commit(noResult: true);
      // A user may already have edited the newly created list.
      await tx.delete(
        listsTableName,
        where: "_id=? AND created_at=updated_at AND linked_transaction_id IS NULL AND NOT EXISTS (SELECT 1 FROM shopping_list_items WHERE list_id=?)",
        whereArgs: [transfer.id, transfer.id],
      );
    });
  }

  Future<void> _touchList(sql.DatabaseExecutor txn, int listId) async {
    await txn.update(
      listsTableName,
      {columnUpdatedAt: fromDateTime(DateTime.now())},
      where: '$columnId = ?',
      whereArgs: [listId],
    );
  }
}
