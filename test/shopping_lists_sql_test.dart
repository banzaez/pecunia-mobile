import 'package:pecunia/util/shopping_input.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_open.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<SQLProvider> createTestSql() async {
    final tempDir = await Directory.systemTemp.createTemp('pecunia_shop_');
    final dbPath = '${tempDir.path}/pecunia.db';
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });
    final sql = SQLProvider(encrypt: false, databasePath: dbPath);
    await sql.init();
    addTearDown(sql.close);
    return sql;
  }

  test('large purchase history updates only the requested products', () async {
    final sql = await createTestSql();
    final db = sql.database;
    await db.execute('''WITH RECURSIVE ids(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM ids WHERE i<10000)
      INSERT INTO shopping_history (_id,list_id,name,quantity,price,is_checked,currency,seen,pinned)
      SELECT i,1,'Product '||i,1,10,1,'USD',i,i=1 FROM ids''');
    final history = ShoppingHistory(await sql.shoppingLists.history(), 'USD');
    expect(history.suggestions('').first.name, 'Product 1');
    await db.execute(
      'UPDATE shopping_history SET price=15, seen=10001 WHERE _id BETWEEN 2 AND 21',
    );
    final changes = await sql.shoppingLists.historyFor({
      for (var id = 2; id <= 21; id++) id,
    });
    expect(changes, hasLength(20));
    history.updateRows(changes);
    final suggestions = history.suggestions('');
    expect(suggestions, hasLength(24));
    expect(suggestions.first.name, 'Product 1');
    expect(suggestions[1].name, 'Product 21');
    expect(suggestions[1].price, 15);
    expect(history.suggestions('product 9999').single.price, 10);
  });

  test(
    'SqlMigrations upgrades v5 database to v6 and validates backup',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('pecunia_mig_v6_');
      final dbPath = '${tempDir.path}/v5.db';
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final db = await openPecuniaDatabase(
        dbPath,
        password: null,
        version: 5,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE wallets (_id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT DEFAULT \'New\' NOT NULL, category_id INTEGER, currency TEXT DEFAULT \'USD\' NOT NULL, description TEXT DEFAULT \'\' NOT NULL, showBalance BOOLEAN DEFAULT 1 NOT NULL, isRoundUp BOOLEAN DEFAULT 1 NOT NULL, sort INTEGER DEFAULT 0 NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE transactions (_id INTEGER PRIMARY KEY AUTOINCREMENT, wallet_id INTEGER NOT NULL, amount DOUBLE NOT NULL, category_id INTEGER NOT NULL, subcategory_id INTEGER, created_at TEXT, description TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE categories (_id INTEGER PRIMARY KEY AUTOINCREMENT, parent_id INTEGER, type TEXT NOT NULL, name TEXT NOT NULL, icon_key TEXT NOT NULL DEFAULT \'category\', is_archived INTEGER NOT NULL DEFAULT 0, sort INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE hidden_categories (category_id INTEGER PRIMARY KEY)',
          );
          await db.execute(
            'CREATE TABLE category_budgets (category_id INTEGER PRIMARY KEY, monthly_limit DOUBLE NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE recurring_rules (id TEXT PRIMARY KEY, wallet_id INTEGER NOT NULL, amount DOUBLE NOT NULL, category_id INTEGER NOT NULL, subcategory_id INTEGER, description TEXT NOT NULL DEFAULT \'\', frequency TEXT NOT NULL, next_run_date TEXT NOT NULL, is_paused INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE currency_rates (pair_key TEXT PRIMARY KEY, rate DOUBLE NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE exchange_rate_cache (code TEXT PRIMARY KEY, rate_per_usd DOUBLE NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE exchange_rate_meta (id INTEGER PRIMARY KEY CHECK (id = 1), selected_source TEXT NOT NULL DEFAULT \'fawazAhmed\', last_fetched_source TEXT, last_fetched_at TEXT, rates_date TEXT)',
          );
          await db.execute('INSERT INTO wallets DEFAULT VALUES');
        },
      );
      await db.close();

      final sql = SQLProvider(encrypt: false, databasePath: dbPath);
      await sql.init();
      addTearDown(sql.close);

      final version = await sql.database.rawQuery('PRAGMA user_version');
      expect(version.first.values.first, SqlMigrations.currentVersion);
      expect(await SQLProvider.validateBackupDatabase(dbPath), isTrue);
    },
  );

  test(
    'Shopping list CRUD, aggregates, limit flags, and archive work',
    () async {
      final sql = await createTestSql();
      final now = DateTime.now();

      final listId = await sql.shoppingLists.insertList(
        ShoppingList(
          title: 'Groceries',
          walletId: 1,
          budgetLimit: 100,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final milkId = await sql.shoppingLists.insertItem(
        ShoppingListItem(listId: listId, name: 'Milk', price: 30, quantity: 2),
      );
      await sql.shoppingLists.insertItem(
        ShoppingListItem(listId: listId, name: 'Bread', price: 25, quantity: 1),
      );

      var fetched = await sql.shoppingLists.selectById(listId);
      expect(fetched, isNotNull);
      expect(fetched!.totalCount, 2);
      expect(fetched.checkedCount, 0);
      expect(fetched.totalAmount, 85);
      expect(fetched.checkedAmount, 0);
      expect(fetched.effectiveTotal, 85);
      expect(fetched.isLimitWarning, isTrue);
      expect(fetched.isLimitExceeded, isFalse);

      await sql.shoppingLists.toggleItemChecked(milkId, listId, true);
      fetched = await sql.shoppingLists.selectById(listId);
      expect(fetched!.checkedCount, 1);
      expect(fetched.checkedAmount, 60);
      expect(fetched.effectiveTotal, 60);

      await sql.shoppingLists.setArchived(listId, true);
      final active = await sql.shoppingLists.selectAll(isArchived: false);
      final archived = await sql.shoppingLists.selectAll(isArchived: true);
      expect(active, isEmpty);
      expect(archived.length, 1);
      expect(archived.first.id, listId);
    },
  );

  test(
    'ON DELETE CASCADE deletes items and ON DELETE SET NULL clears linked tx',
    () async {
      final sql = await createTestSql();
      final now = DateTime.now();

      final txId = await sql.transactions.add(
        value: Transaction(
          walletId: 1,
          amount: -120,
          category: FinanceCategories.foodAndDrinks,
          createdAt: now,
          description: 'Groceries',
        ),
      );

      final listId = await sql.shoppingLists.insertList(
        ShoppingList(
          title: 'Weekly',
          walletId: 1,
          linkedTransactionId: txId,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await sql.shoppingLists.insertItem(
        ShoppingListItem(listId: listId, name: 'Apples', price: 40),
      );

      final byTx = await sql.shoppingLists.selectByLinkedTransactionId(txId);
      expect(byTx?.id, listId);

      // Deleting linked transaction sets linked_transaction_id to NULL without deleting list.
      await sql.transactions.delete(id: txId);
      final afterTxDelete = await sql.shoppingLists.selectById(listId);
      expect(afterTxDelete, isNotNull);
      expect(afterTxDelete!.linkedTransactionId, isNull);

      // Deleting list cascades to shopping_list_items.
      await sql.shoppingLists.deleteList(listId);
      final itemsAfterListDelete = await sql.shoppingLists.selectItems(listId);
      expect(itemsAfterListDelete, isEmpty);
    },
  );

  test('Exact budget limit sets isLimitReached without overage and effectiveTotal handles unpriced checked items', () async {
    final sql = await createTestSql();
    final now = DateTime.now();

    final listId = await sql.shoppingLists.insertList(
      ShoppingList(
        title: 'Exact Limit',
        walletId: 1,
        budgetLimit: 100,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final unpricedId = await sql.shoppingLists.insertItem(
      ShoppingListItem(listId: listId, name: 'Water', price: null),
    );
    await sql.shoppingLists.insertItem(
      ShoppingListItem(listId: listId, name: 'Coffee', price: 100),
    );

    var fetched = await sql.shoppingLists.selectById(listId);
    expect(fetched!.isLimitExceeded, isFalse);
    expect(fetched.isLimitReached, isTrue);
    expect(fetched.limitOverage, 0);

    // Checking an unpriced item sets checkedCount > 0 and checkedAmount == 0,
    // so effectiveTotal must be 0 (not the unbought Coffee's 100).
    await sql.shoppingLists.toggleItemChecked(unpricedId, listId, true);
    fetched = await sql.shoppingLists.selectById(listId);
    expect(fetched!.checkedCount, 1);
    expect(fetched.checkedAmount, 0);
    expect(fetched.effectiveTotal, 0);
  });

  test(
    'duplicateList, bulk item ops, atomic sort, and expense queries work',
    () async {
      final sql = await createTestSql();
      final now = DateTime.now();

      final txExpenseId = await sql.transactions.add(
        value: Transaction(
          walletId: 1,
          amount: -50,
          category: FinanceCategories.foodAndDrinks,
          createdAt: now,
          description: 'Expense 1',
        ),
      );
      await sql.transactions.add(
        value: Transaction(
          walletId: 1,
          amount: 200,
          category: FinanceCategories.salary,
          createdAt: now,
          description: 'Income 1',
        ),
      );

      final listId = await sql.shoppingLists.insertList(
        ShoppingList(
          title: 'Base List',
          walletId: 1,
          budgetLimit: 300,
          linkedTransactionId: txExpenseId,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await sql.shoppingLists.insertItem(
        ShoppingListItem(
          listId: listId,
          name: 'Item A',
          price: 10,
          quantity: 2,
        ),
      );
      await sql.shoppingLists.insertItem(
        ShoppingListItem(listId: listId, name: 'Item B', price: 25),
      );

      final items = await sql.shoppingLists.selectItems(listId);
      expect(items.map((e) => e.sort).toList(), [1, 2]);

      await sql.shoppingLists.setAllItemsChecked(listId, true);
      var fetched = await sql.shoppingLists.selectById(listId);
      expect(fetched!.checkedCount, 2);

      final dupId = await sql.shoppingLists.duplicateList(
        listId,
        newTitle: 'Base List Copy',
      );
      final dup = await sql.shoppingLists.selectById(dupId);
      expect(dup, isNotNull);
      expect(dup!.isArchived, isFalse);
      expect(dup.linkedTransactionId, isNull);
      expect(dup.budgetLimit, 300);
      expect(dup.totalCount, 2);
      expect(dup.checkedCount, 0);

      await sql.shoppingLists.deleteCheckedItems(listId);
      fetched = await sql.shoppingLists.selectById(listId);
      expect(fetched!.totalCount, 0);

      final linkedIds = await sql.shoppingLists.selectAllLinkedTransactionIds();
      expect(linkedIds, {txExpenseId});
      final linkedExcluded = await sql.shoppingLists
          .selectAllLinkedTransactionIds(excludeListId: listId);
      expect(linkedExcluded, isEmpty);

      final expenses = await sql.transactions.selectExpensesByWalletId(1);
      expect(expenses.length, 1);
      expect(expenses.first.id, txExpenseId);
    },
  );
  test('checkout keeps plan, actual, templates, favorites and moves only remaining items', () async {
    final sql = await createTestSql();
    final table = sql.shoppingLists;
    final now = DateTime.now();
    final id = await table.insertList(
      ShoppingList(
        title: 'A',
        style: 3,
        tint: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final first = await table.insertItem(
      ShoppingListItem(
        listId: id,
        name: 'Milk',
        quantity: 2,
        price: 10,
        actualPrice: 12,
        barcode: '123',
        department: 'dairy',
      ),
    );
    await table.insertItem(
      ShoppingListItem(listId: id, name: 'Tea', price: 15),
    );
    expect((await table.selectById(id))!.totalAmount, 35);
    await table.pin(first, true);
    await table.toggleItemChecked(first, id, true);
    final list = (await table.selectById(id))!;
    expect(list.totalAmount, 39);
    expect(list.checkedAmount, 24);
    expect(list.style, 3);
    expect(
      (await table.history()).where((r) => r['pinned'] == 1).single['barcode'],
      '123',
    );
    await table.saveTemplate(list, await table.selectItems(id));
    await table.finish(list, archive: true, move: true);
    expect((await table.selectById(id))!.isArchived, isTrue);
    final next = (await table.selectAll(isArchived: false)).single;
    expect((await table.selectItems(next.id)).single.name, 'Tea');
    expect((await table.selectItems(id)).single.price, 10);
    await expectLater(
      table.finish(list, archive: true, move: true),
      throwsStateError,
    );
    expect((await table.selectAll()).length, 2);
    await table.clearHistory();
    expect(await table.history(), isEmpty);
    expect((await table.templates()).single['title'], 'A');
    expect((await table.selectItems(id)).single.actualPrice, 12);
  });
  test('upgrade from v9 preserves checked quantities and seeds currency history once', () async {
    final db = await openPecuniaDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute(
      'CREATE TABLE wallets (_id INTEGER PRIMARY KEY, currency TEXT)',
    );
    await db.execute(
      'CREATE TABLE shopping_lists (_id INTEGER PRIMARY KEY, wallet_id INTEGER, updated_at TEXT)',
    );
    await db.execute(
      'CREATE TABLE shopping_list_items (_id INTEGER PRIMARY KEY, list_id INTEGER, name TEXT, price REAL, quantity REAL, unit TEXT, is_checked INTEGER)',
    );
    await db.execute("INSERT INTO wallets VALUES(2,'UAH')");
    await db.execute("INSERT INTO shopping_lists VALUES(1,2,'2026-11-05')");
    await db.execute(
      "INSERT INTO shopping_list_items VALUES(8,1,'Rice',35,2.5,'kg',1)",
    );
    await SqlMigrations.onUpgrade(db, 9, 10);
    final row = (await db.query('shopping_history')).single;
    expect(row['currency'], 'UAH');
    expect(ShoppingListItem.fromMap(row).lineTotal, 87.5);
    await db.delete('shopping_history');
    await SqlMigrations.onUpgrade(db, 9, 10);
    expect(await db.query('shopping_history'), isEmpty);
    await db.update('shopping_list_items', {'actual_price': 36});
    expect(
      ShoppingListItem.fromMap((await db.query('shopping_history')).single)
          .lineTotal,
      90,
    );
  });
}
