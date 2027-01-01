import 'package:pecunia/data/sql/sql_table_categories.dart';
import 'package:pecunia/data/sql/sql_table_loans.dart';
import 'package:pecunia/data/sql/sql_table_shopping_lists.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/data/sql/sql_table_user_data.dart';
import 'package:pecunia/data/sql/sql_table_wallets.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

/// Текущая версия схемы БД. При изменении схемы увеличить и добавить шаг в [_migrateTo].
abstract final class SqlMigrations {
  static const int currentVersion = 14;

  static Future<void> onCreate(sql.Database db) async {
    final existingWallets = await db.rawQuery(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' AND name = '${SQLTableWallets.tableName}' LIMIT 1",
    );
    if (existingWallets.isNotEmpty) {
      // Recover gracefully if user_version was reset to 0 (e.g. by sqlcipher_export)
      // while the schema and user data already exist.
      await onUpgrade(db, 1, currentVersion);
      return;
    }

    await db.execute(
      "CREATE TABLE ${SQLTableWallets.tableName} ("
      "${SQLTableWallets.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableWallets.columnName} TEXT(100) DEFAULT 'New' NOT NULL,"
      "${SQLTableWallets.columnCategoryId} INTEGER,"
      "${SQLTableWallets.columnCurrency} TEXT(10) DEFAULT 'USD' NOT NULL,"
      "${SQLTableWallets.columnDescription} TEXT(250) DEFAULT '' NOT NULL,"
      "${SQLTableWallets.columnShowBalance} BOOLEAN DEFAULT '1' NOT NULL,"
      "${SQLTableWallets.columnRound} BOOLEAN DEFAULT '1' NOT NULL,"
      "${SQLTableWallets.columnSort} INTEGER DEFAULT '0' NOT NULL)",
    );

    await db.execute(
      "CREATE TABLE ${SQLTableTransactions.tableName} ("
      "${SQLTableTransactions.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableTransactions.columnWalletId} INTEGER NOT NULL REFERENCES ${SQLTableWallets.tableName}(${SQLTableWallets.columnId}) ON DELETE CASCADE,"
      "${SQLTableTransactions.columnAmount} DOUBLE NOT NULL,"
      "${SQLTableTransactions.columnCategoryId} INTEGER NOT NULL,"
      "${SQLTableTransactions.columnSubCategoryId} INTEGER,"
      "${SQLTableTransactions.columnCreatedAt} TEXT DEFAULT (strftime('%Y-%m-%dT%H:%M:%S', 'now', 'localtime')),"
      "${SQLTableTransactions.columnDescription} TEXT(250) NOT NULL,"
      "${SQLTableTransactions.columnTransferGroupId} INTEGER)",
    );

    await db.execute(
      "CREATE INDEX idx_transactions_wallet_created "
      "ON ${SQLTableTransactions.tableName} "
      "(${SQLTableTransactions.columnWalletId}, ${SQLTableTransactions.columnCreatedAt} DESC)",
    );

    await db.execute(
      "CREATE INDEX idx_transactions_created_at "
      "ON ${SQLTableTransactions.tableName} (${SQLTableTransactions.columnCreatedAt})",
    );

    await db.execute(
      "CREATE INDEX idx_transactions_transfer_group "
      "ON ${SQLTableTransactions.tableName} (${SQLTableTransactions.columnTransferGroupId})",
    );

    await _createCategoriesTables(db);
    await _createUserDataTables(db);
    await _createExchangeRateCacheTables(db);
    await _createShoppingListsTables(db);
    await _createLoansTables(db);
    await _shoppingTools(db);
    await _paymentSchedule(db);
    await _planning(db);
    await _personalize(db);

    await db.execute("INSERT INTO ${SQLTableWallets.tableName} DEFAULT VALUES");
  }

  static Future<void> _createCategoriesTables(sql.Database db) async {
    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableCategories.tableName} ("
      "${SQLTableCategories.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableCategories.columnParentId} INTEGER,"
      "${SQLTableCategories.columnType} TEXT(16) NOT NULL,"
      "${SQLTableCategories.columnName} TEXT(100) NOT NULL,"
      "${SQLTableCategories.columnIconKey} TEXT(50) NOT NULL DEFAULT 'category',"
      "${SQLTableCategories.columnIsArchived} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableCategories.columnSort} INTEGER NOT NULL DEFAULT 0)",
    );

    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_categories_parent_type "
      "ON ${SQLTableCategories.tableName} "
      "(${SQLTableCategories.columnParentId}, ${SQLTableCategories.columnType})",
    );

    await db.execute(
      "INSERT INTO sqlite_sequence (name, seq) "
      "SELECT '${SQLTableCategories.tableName}', ${FinanceCategories.customIdStart - 1} "
      "WHERE NOT EXISTS ("
      "SELECT 1 FROM sqlite_sequence WHERE name = '${SQLTableCategories.tableName}')",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableCategories.hiddenTableName} ("
      "${SQLTableCategories.columnHiddenCategoryId} INTEGER PRIMARY KEY)",
    );
  }

  static Future<void> _createUserDataTables(sql.Database db) async {
    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableUserData.budgetsTableName} ("
      "${SQLTableUserData.columnCategoryId} INTEGER PRIMARY KEY,"
      "${SQLTableUserData.columnMonthlyLimit} DOUBLE NOT NULL)",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableUserData.recurringTableName} ("
      "${SQLTableUserData.columnRuleId} TEXT PRIMARY KEY,"
      "${SQLTableUserData.columnWalletId} INTEGER NOT NULL REFERENCES ${SQLTableWallets.tableName}(${SQLTableWallets.columnId}) ON DELETE CASCADE,"
      "${SQLTableUserData.columnAmount} DOUBLE NOT NULL,"
      "${SQLTableUserData.columnRuleCategoryId} INTEGER NOT NULL,"
      "${SQLTableUserData.columnSubcategoryId} INTEGER,"
      "${SQLTableUserData.columnDescription} TEXT(250) NOT NULL DEFAULT '',"
      "${SQLTableUserData.columnFrequency} TEXT(16) NOT NULL,"
      "anchor_day INTEGER,"
      "${SQLTableUserData.columnNextRunDate} TEXT NOT NULL,"
      "${SQLTableUserData.columnIsPaused} INTEGER NOT NULL DEFAULT 0)",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableUserData.ratesTableName} ("
      "${SQLTableUserData.columnRateKey} TEXT PRIMARY KEY,"
      "${SQLTableUserData.columnRate} DOUBLE NOT NULL)",
    );
  }

  static Future<void> _createExchangeRateCacheTables(sql.Database db) async {
    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableUserData.apiRatesTableName} ("
      "${SQLTableUserData.columnApiRateCode} TEXT PRIMARY KEY,"
      "${SQLTableUserData.columnApiRatePerUsd} DOUBLE NOT NULL)",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableUserData.rateMetaTableName} ("
      "${SQLTableUserData.columnMetaId} INTEGER PRIMARY KEY CHECK (${SQLTableUserData.columnMetaId} = 1),"
      "${SQLTableUserData.columnSelectedSource} TEXT(32) NOT NULL DEFAULT 'fawazAhmed',"
      "${SQLTableUserData.columnLastFetchedSource} TEXT(32),"
      "${SQLTableUserData.columnLastFetchedAt} TEXT,"
      "${SQLTableUserData.columnRatesDate} TEXT)",
    );
  }

  static Future<void> _createShoppingListsTables(sql.Database db) async {
    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableShoppingLists.listsTableName} ("
      "${SQLTableShoppingLists.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableShoppingLists.columnTitle} TEXT(120) NOT NULL,"
      "${SQLTableShoppingLists.columnWalletId} INTEGER REFERENCES ${SQLTableWallets.tableName}(${SQLTableWallets.columnId}) ON DELETE SET NULL,"
      "${SQLTableShoppingLists.columnBudgetLimit} DOUBLE,"
      "${SQLTableShoppingLists.columnIsArchived} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableShoppingLists.columnLinkedTransactionId} INTEGER REFERENCES ${SQLTableTransactions.tableName}(${SQLTableTransactions.columnId}) ON DELETE SET NULL,"
      "${SQLTableShoppingLists.columnCreatedAt} TEXT NOT NULL,"
      "${SQLTableShoppingLists.columnUpdatedAt} TEXT NOT NULL)",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableShoppingLists.itemsTableName} ("
      "${SQLTableShoppingLists.columnItemId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableShoppingLists.columnListId} INTEGER NOT NULL REFERENCES ${SQLTableShoppingLists.listsTableName}(${SQLTableShoppingLists.columnId}) ON DELETE CASCADE,"
      "${SQLTableShoppingLists.columnItemName} TEXT(150) NOT NULL,"
      "${SQLTableShoppingLists.columnPrice} DOUBLE,"
      "${SQLTableShoppingLists.columnQuantity} DOUBLE NOT NULL DEFAULT 1,"
      "${SQLTableShoppingLists.columnIsChecked} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableShoppingLists.columnSort} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableShoppingLists.columnUnit} TEXT)",
    );

    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_shopping_lists_archived "
      "ON ${SQLTableShoppingLists.listsTableName} "
      "(${SQLTableShoppingLists.columnIsArchived}, ${SQLTableShoppingLists.columnUpdatedAt} DESC)",
    );

    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_shopping_items_list_id "
      "ON ${SQLTableShoppingLists.itemsTableName} "
      "(${SQLTableShoppingLists.columnListId}, ${SQLTableShoppingLists.columnIsChecked}, ${SQLTableShoppingLists.columnSort})",
    );
  }

  static Future<void> onUpgrade(
    sql.Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (var version = oldVersion + 1; version <= newVersion; version++) {
      await _migrateTo(db, version);
    }
  }

  static Future<void> _migrateTo(sql.Database db, int version) async {
    switch (version) {
      case 1:
        break;
      case 2:
        await db.execute(
          "CREATE INDEX IF NOT EXISTS idx_transactions_wallet_created "
          "ON ${SQLTableTransactions.tableName} "
          "(${SQLTableTransactions.columnWalletId}, ${SQLTableTransactions.columnCreatedAt} DESC)",
        );
        await db.execute(
          "CREATE INDEX IF NOT EXISTS idx_transactions_created_at "
          "ON ${SQLTableTransactions.tableName} (${SQLTableTransactions.columnCreatedAt})",
        );
        await db.execute("DROP INDEX IF EXISTS idx_transactions_wallet_id");
      case 3:
        await _createCategoriesTables(db);
      case 4:
        await _createUserDataTables(db);
      case 5:
        await _createExchangeRateCacheTables(db);
      case 6:
        await _createShoppingListsTables(db);
      case 7:
        await _addTransferGroupId(db);
      case 8:
        await _addShoppingItemUnit(db);
      case 9:
        await _createLoansTables(db);
      case 10:
        await _shoppingTools(db);
      case 11:
        await _paymentSchedule(db);
      case 12:
        await _planning(db);
      case 13:
        await _personalize(db);
      case 14:
        final columns = await db.rawQuery('PRAGMA table_info(recurring_rules)');
        if (columns.isNotEmpty &&
            !columns.any((c) => c['name'] == 'anchor_day')) {
          await db.execute(
            'ALTER TABLE recurring_rules ADD COLUMN anchor_day INTEGER',
          );
        }
    }
  }

  static Future<void> _personalize(sql.Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(goals)');
    if (!columns.any((c) => c['name'] == 'style')) {
      await db.execute(
        'ALTER TABLE goals ADD COLUMN style INTEGER NOT NULL DEFAULT 0',
      );
    }
    await db.execute("""CREATE TABLE IF NOT EXISTS opening_balances(
      wallet_id INTEGER PRIMARY KEY REFERENCES wallets(_id) ON DELETE CASCADE,
      amount REAL NOT NULL, created_at TEXT NOT NULL)""");
  }

  static Future<void> _planning(sql.Database db) async {
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS goals(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      wallet_id INTEGER NOT NULL REFERENCES wallets(_id) ON DELETE CASCADE,
      name TEXT NOT NULL, target INTEGER NOT NULL CHECK(target > 0), due TEXT)''',
    );
    await db.execute('''CREATE TABLE IF NOT EXISTS goal_entries(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
      cents INTEGER NOT NULL CHECK(cents != 0), created TEXT NOT NULL)''');
    await db.execute('''CREATE TABLE IF NOT EXISTS pinned_presets(
      wallet_id INTEGER NOT NULL REFERENCES wallets(_id) ON DELETE CASCADE,
      payload TEXT NOT NULL, UNIQUE(wallet_id, payload))''');
  }

  static Future<void> _paymentSchedule(sql.Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(loan_payments)');
    if (!columns.any((row) => row['name'] == 'base_term')) {
      await db.execute(
        'ALTER TABLE loan_payments ADD COLUMN base_term INTEGER',
      );
    }
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_payment_transaction ON loan_payments(transaction_id)',
    );
    await db.execute('''CREATE TRIGGER IF NOT EXISTS protect_loan_payment
      BEFORE UPDATE OF amount, wallet_id, created_at ON transactions
      WHEN (NEW.amount != OLD.amount OR NEW.wallet_id != OLD.wallet_id OR NEW.created_at IS NOT OLD.created_at)
        AND EXISTS (SELECT 1 FROM loan_payments WHERE transaction_id=OLD._id)
      BEGIN SELECT RAISE(ABORT, 'Linked loan payment'); END''');
  }

  static Future<void> _shoppingTools(sql.Database db) async {
    for (final entry in {
      'shopping_lists': ['style INTEGER DEFAULT 0', 'tint INTEGER DEFAULT 0'],
      'shopping_list_items': [
        'actual_price REAL',
        'department TEXT',
        'barcode TEXT',
        'estimated INTEGER DEFAULT 0',
      ],
    }.entries) {
      final columns = await db.rawQuery('PRAGMA table_info(${entry.key})');
      for (final definition in entry.value) {
        if (!columns.any((c) => c['name'] == definition.split(' ').first)) {
          await db.execute('ALTER TABLE ${entry.key} ADD COLUMN $definition');
        }
      }
    }
    await db.execute(
      'CREATE TABLE IF NOT EXISTS shopping_templates (_id INTEGER PRIMARY KEY, title TEXT, payload TEXT)',
    );
    final existing = await db.rawQuery(
      "SELECT 1 FROM sqlite_master WHERE type='table' AND name='shopping_history'",
    );
    if (existing.isNotEmpty) return;
    await db.execute(
      '''CREATE TABLE shopping_history (_id INTEGER PRIMARY KEY, list_id INTEGER, name TEXT, quantity REAL, unit TEXT, price REAL, actual_price REAL, is_checked INTEGER, department TEXT, barcode TEXT, estimated INTEGER, currency TEXT, seen INTEGER, pinned INTEGER DEFAULT 0)''',
    );
    const fields =
        'list_id,name,quantity,unit,price,actual_price,is_checked,department,barcode,estimated';
    await db.execute(
      '''INSERT INTO shopping_history (_id,$fields,currency,seen)
      SELECT i._id,${fields.split(',').map((f) => 'i.$f').join(',')},w.currency,COALESCE(CAST(strftime('%s',l.updated_at) AS INTEGER),0)
      FROM shopping_list_items i JOIN shopping_lists l ON i.list_id=l._id LEFT JOIN wallets w ON w._id=l.wallet_id''',
    );
    for (final event in ['INSERT', 'UPDATE OF $fields']) {
      await db.execute(
        '''CREATE TRIGGER remember_${event.split(' ').first} AFTER $event ON shopping_list_items
        BEGIN
          INSERT OR REPLACE INTO shopping_history (_id,$fields,currency,seen,pinned)
          VALUES(NEW._id,${fields.split(',').map((f) => 'NEW.$f').join(',')},
            (SELECT w.currency FROM shopping_lists l LEFT JOIN wallets w ON w._id=l.wallet_id WHERE l._id=NEW.list_id),
            CAST(strftime('%s','now') AS INTEGER),
            COALESCE((SELECT pinned FROM shopping_history WHERE _id=NEW._id),0));
        END''',
      );
    }
  }

  static Future<void> _createLoansTables(sql.Database db) async {
    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableLoans.loansTableName} ("
      "${SQLTableLoans.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableLoans.columnName} TEXT(120) NOT NULL,"
      "${SQLTableLoans.columnLender} TEXT(120) NOT NULL DEFAULT '',"
      "${SQLTableLoans.columnType} TEXT(24) NOT NULL DEFAULT 'annuity',"
      "${SQLTableLoans.columnCurrency} TEXT(10) NOT NULL DEFAULT 'USD',"
      "${SQLTableLoans.columnPrincipalAmount} DOUBLE NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnRemainingPrincipal} DOUBLE NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnInterestRate} DOUBLE NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnTermMonths} INTEGER NOT NULL DEFAULT 12,"
      "${SQLTableLoans.columnStartDate} TEXT NOT NULL,"
      "${SQLTableLoans.columnPaymentDay} INTEGER NOT NULL DEFAULT 1,"
      "${SQLTableLoans.columnWalletId} INTEGER REFERENCES ${SQLTableWallets.tableName}(${SQLTableWallets.columnId}) ON DELETE SET NULL,"
      "${SQLTableLoans.columnCreditLimit} DOUBLE,"
      "${SQLTableLoans.columnGracePeriodDays} INTEGER,"
      "${SQLTableLoans.columnGraceEndDate} TEXT,"
      "${SQLTableLoans.columnIsOwedToMe} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnIsArchived} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnNotes} TEXT(500) NOT NULL DEFAULT '',"
      "${SQLTableLoans.columnCreatedAt} TEXT NOT NULL,"
      "${SQLTableLoans.columnUpdatedAt} TEXT NOT NULL)",
    );

    await db.execute(
      "CREATE TABLE IF NOT EXISTS ${SQLTableLoans.paymentsTableName} ("
      "${SQLTableLoans.columnPaymentId} INTEGER PRIMARY KEY AUTOINCREMENT,"
      "${SQLTableLoans.columnLoanId} INTEGER NOT NULL REFERENCES ${SQLTableLoans.loansTableName}(${SQLTableLoans.columnId}) ON DELETE CASCADE,"
      "${SQLTableLoans.columnTotalAmount} DOUBLE NOT NULL,"
      "${SQLTableLoans.columnPrincipalPart} DOUBLE NOT NULL,"
      "${SQLTableLoans.columnInterestPart} DOUBLE NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnIsEarlyRepayment} INTEGER NOT NULL DEFAULT 0,"
      "${SQLTableLoans.columnStrategy} TEXT(24),"
      "${SQLTableLoans.columnPaymentWalletId} INTEGER REFERENCES ${SQLTableWallets.tableName}(${SQLTableWallets.columnId}) ON DELETE SET NULL,"
      "${SQLTableLoans.columnTransactionId} INTEGER REFERENCES ${SQLTableTransactions.tableName}(${SQLTableTransactions.columnId}) ON DELETE SET NULL,"
      "${SQLTableLoans.columnPaymentDate} TEXT NOT NULL,"
      "${SQLTableLoans.columnNote} TEXT(250) NOT NULL DEFAULT '')",
    );

    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_loans_archived "
      "ON ${SQLTableLoans.loansTableName} "
      "(${SQLTableLoans.columnIsArchived}, ${SQLTableLoans.columnUpdatedAt} DESC)",
    );

    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_loan_payments_loan_date "
      "ON ${SQLTableLoans.paymentsTableName} "
      "(${SQLTableLoans.columnLoanId}, ${SQLTableLoans.columnPaymentDate} DESC)",
    );
  }

  static Future<void> _addShoppingItemUnit(sql.Database db) async {
    final info = await db.rawQuery(
      'PRAGMA table_info(${SQLTableShoppingLists.itemsTableName})',
    );
    final hasColumn = info.any(
      (r) => r['name'] == SQLTableShoppingLists.columnUnit,
    );
    if (!hasColumn) {
      await db.execute(
        "ALTER TABLE ${SQLTableShoppingLists.itemsTableName} "
        "ADD COLUMN ${SQLTableShoppingLists.columnUnit} TEXT",
      );
    }
  }

  static Future<void> _addTransferGroupId(sql.Database db) async {
    final info = await db.rawQuery(
      'PRAGMA table_info(${SQLTableTransactions.tableName})',
    );
    final hasColumn = info.any(
      (r) => r['name'] == SQLTableTransactions.columnTransferGroupId,
    );
    if (!hasColumn) {
      await db.execute(
        "ALTER TABLE ${SQLTableTransactions.tableName} "
        "ADD COLUMN ${SQLTableTransactions.columnTransferGroupId} INTEGER",
      );
    }
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_transactions_transfer_group "
      "ON ${SQLTableTransactions.tableName} (${SQLTableTransactions.columnTransferGroupId})",
    );
    await backfillTransferGroups(db);
  }

  /// Conservatively pairs legacy transfers created before transfer_group_id
  /// existed: exactly two unpaired legs with the same description and
  /// created_at (to the second), opposite amount signs and different wallets.
  /// Ambiguous or orphaned rows stay unpaired.
  static Future<void> backfillTransferGroups(sql.Database db) async {
    final transferId = FinanceCategories.transfer.id;
    final groups = await db.rawQuery(
      '''
      SELECT ${SQLTableTransactions.columnDescription} AS description,
             ${SQLTableTransactions.columnCreatedAt} AS created_at,
             MIN(${SQLTableTransactions.columnId}) AS group_id
      FROM ${SQLTableTransactions.tableName}
      WHERE ${SQLTableTransactions.columnCategoryId} = ?
        AND ${SQLTableTransactions.columnTransferGroupId} IS NULL
      GROUP BY ${SQLTableTransactions.columnDescription}, ${SQLTableTransactions.columnCreatedAt}
      HAVING COUNT(*) = 2
         AND SUM(CASE WHEN ${SQLTableTransactions.columnAmount} < 0 THEN 1 ELSE 0 END) = 1
         AND SUM(CASE WHEN ${SQLTableTransactions.columnAmount} > 0 THEN 1 ELSE 0 END) = 1
         AND COUNT(DISTINCT ${SQLTableTransactions.columnWalletId}) = 2
      ''',
      [transferId],
    );
    for (final group in groups) {
      await db.execute(
        '''
        UPDATE ${SQLTableTransactions.tableName}
        SET ${SQLTableTransactions.columnTransferGroupId} = ?
        WHERE ${SQLTableTransactions.columnCategoryId} = ?
          AND ${SQLTableTransactions.columnDescription} = ?
          AND ${SQLTableTransactions.columnCreatedAt} = ?
          AND ${SQLTableTransactions.columnTransferGroupId} IS NULL
        ''',
        [
          group['group_id'],
          transferId,
          group['description'],
          group['created_at'],
        ],
      );
    }
  }
}
