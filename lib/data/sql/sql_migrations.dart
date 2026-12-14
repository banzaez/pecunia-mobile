import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

import 'package:pecunia/data/sql/sql_table_categories.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/data/sql/sql_table_wallets.dart';
import 'package:pecunia/models/finance_categories.dart';

/// Текущая версия схемы БД. При изменении схемы увеличить и добавить шаг в [_migrateTo].
abstract final class SqlMigrations {
  static const int currentVersion = 3;

  static Future<void> onCreate(sql.Database db) async {
    final existingWallets = await db.rawQuery(
      "SELECT 1 FROM sqlite_master "
      "WHERE type = 'table' AND name = '${SQLTableWallets.tableName}' LIMIT 1",
    );
    if (existingWallets.isNotEmpty) {
      // Recover gracefully if user_version was reset to 0 (e.g. by sqlcipher_export)
      // while the schema and user data already exist.
      await db.execute(
        "CREATE INDEX IF NOT EXISTS idx_transactions_created_at "
        "ON ${SQLTableTransactions.tableName} (${SQLTableTransactions.columnCreatedAt})",
      );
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
      "${SQLTableTransactions.columnCreatedAt} TEXT DEFAULT CURRENT_TIMESTAMP,"
      "${SQLTableTransactions.columnDescription} TEXT(250) NOT NULL)",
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

    await _createCategoriesTables(db);

    await db.execute(
      "INSERT INTO ${SQLTableWallets.tableName} DEFAULT VALUES",
    );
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
    }
  }
}
