import 'dart:convert';
import 'dart:io' as io;

import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/data/sql/database_key_store.dart';
import 'package:pecunia/data/sql/sql_analytics.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_open.dart';
import 'package:pecunia/data/sql/sql_table_categories.dart';
import 'package:pecunia/data/sql/sql_table_loans.dart';
import 'package:pecunia/data/sql/sql_table_shopping_lists.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/data/sql/sql_table_user_data.dart';
import 'package:pecunia/data/sql/sql_table_wallets.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/util/sqlite_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

class SQLProvider {
  SQLProvider({
    String? databasePath,
    this.encrypt = true,
    DatabaseKeyStore? keyStore,
  }) : _customDatabasePath = databasePath,
       _keyStore = keyStore ?? DatabaseKeyStore();

  final String? _customDatabasePath;
  final bool encrypt;
  final DatabaseKeyStore _keyStore;

  sql.Database? _database;
  sql.Database get database => _database!;

  late SQLAnalytics analytics;
  late SQLTableCategories categories;
  late SQLTableLoans loans;
  late SQLTableShoppingLists shoppingLists;
  late SQLTableTransactions transactions;
  late SQLTableUserData userData;
  late SQLTableWallets wallets;

  Map<int, double> cachedBudgets = const {};
  List<RecurringRule> cachedRecurringRules = const [];
  Map<String, double> cachedCurrencyRates = const {};
  Map<String, double> cachedApiCurrencyRates = const {};
  ExchangeRateSyncMeta cachedRateSyncMeta = const ExchangeRateSyncMeta();

  late String _databasePath;
  String get databasePath => _databasePath;

  final String _filename = 'pecunia.db';
  String get filename => _filename;

  String? _passphrase;
  String? get passphrase => _passphrase;

  bool isLoading = false;

  Future<void> init() async {
    isLoading = true;
    try {
      if (_customDatabasePath != null) {
        _databasePath = _customDatabasePath;
      } else {
        final dir = await sql.getDatabasesPath();
        _databasePath = '$dir/$filename';
      }

      await _recoverRollbackIfNeeded(_databasePath);
      await _sweepOrphanedTempDirs();

      if (encrypt) {
        _passphrase = await _keyStore.getOrCreateKey();
        await _migratePlaintextIfNeeded(_databasePath, _passphrase!);
      } else {
        _passphrase = null;
      }

      final db = await openPecuniaDatabase(
        _databasePath,
        password: _passphrase,
        version: SqlMigrations.currentVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
          await db.rawQuery('PRAGMA journal_mode = WAL');
          await db.rawQuery('PRAGMA busy_timeout = 5000');
        },
        onCreate: (db, _) => SqlMigrations.onCreate(db),
        onUpgrade: SqlMigrations.onUpgrade,
      );

      _database = db;
      analytics = SQLAnalytics(_database!);
      categories = SQLTableCategories(_database!);
      loans = SQLTableLoans(_database!);
      shoppingLists = SQLTableShoppingLists(_database!);
      transactions = SQLTableTransactions(_database!);
      userData = SQLTableUserData(_database!);
      wallets = SQLTableWallets(_database!);

      FinanceCategories.setCustomCategories(
        await categories.selectAll(includeArchived: true),
      );
      FinanceCategories.setHiddenBuiltInIds(await categories.selectHiddenIds());
      await reloadUserData();
    } finally {
      isLoading = false;
    }
  }

  /// Migrates an existing unencrypted SQLite file to SQLCipher in place.
  ///
  /// Safe for upgrades: if the file is already encrypted (no clear SQLite
  /// header) or missing, this is a no-op. On failure the original plaintext
  /// file is restored from a `.pre_encrypt` backup.
  Future<void> _migratePlaintextIfNeeded(String path, String password) async {
    final file = io.File(path);
    if (!await file.exists()) return;
    if (!await isSqliteFile(file)) return;

    final encryptedPath = '$path.enc_tmp';
    final backupPath = '$path.pre_encrypt';
    final encryptedFile = io.File(encryptedPath);
    if (await encryptedFile.exists()) {
      await encryptedFile.delete();
    }

    sql.Database? plain;
    try {
      plain = await openPecuniaDatabase(path, password: '');
      await plain.rawQuery('PRAGMA wal_checkpoint(FULL)');
      final versionRows = await plain.rawQuery('PRAGMA user_version');
      final userVersion = versionRows.isNotEmpty
          ? (versionRows.first.values.first as int? ?? 0)
          : 0;

      final escapedPath = encryptedPath.replaceAll("'", "''");
      final escapedKey = password.replaceAll("'", "''");
      await plain.execute(
        "ATTACH DATABASE '$escapedPath' AS encrypted KEY '$escapedKey'",
      );
      await plain.rawQuery("SELECT sqlcipher_export('encrypted')");
      if (userVersion > 0) {
        await plain.execute('PRAGMA encrypted.user_version = $userVersion');
      }
      await plain.execute('DETACH DATABASE encrypted');
      await plain.close();
      plain = null;

      final verify = await sql.openDatabase(encryptedPath, password: password);
      try {
        final integrity = await verify.rawQuery('PRAGMA integrity_check');
        final integrityOk =
            integrity.isNotEmpty && integrity.first.values.first == 'ok';
        if (!integrityOk) {
          throw StateError('Encrypted database failed integrity check');
        }
      } finally {
        await verify.close();
      }

      await _deleteWalSidecars(path);
      if (await io.File(backupPath).exists()) {
        await io.File(backupPath).delete();
      }
      await file.rename(backupPath);
      await encryptedFile.rename(path);

      final opened = await sql.openDatabase(path, password: password);
      await opened.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' LIMIT 1",
      );
      await opened.close();

      await io.File(backupPath).delete();
      await _deleteWalSidecars(backupPath);
    } catch (e, st) {
      try {
        await plain?.close();
      } catch (_) {}
      if (await encryptedFile.exists()) {
        await encryptedFile.delete();
      }
      final backup = io.File(backupPath);
      if (await backup.exists()) {
        if (await file.exists()) {
          await file.delete();
        }
        await _deleteWalSidecars(path);
        await backup.rename(path);
      }
      Error.throwWithStackTrace(e, st);
    }
  }

  Future<void> _deleteWalSidecars(String dbPath) async {
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = io.File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  Future<void> reloadUserData() async {
    cachedBudgets = await userData.selectAllBudgets();
    cachedRecurringRules = await userData.selectAllRecurringRules();
    cachedCurrencyRates = await userData.selectAllCurrencyRates();
    cachedApiCurrencyRates = await userData.selectAllApiRates();
    cachedRateSyncMeta = await userData.selectRateSyncMeta();
  }

  /// One-time migration of budgets, recurring rules, and currency rates
  /// from SharedPreferences into SQLite so they are encrypted and backed up.
  Future<void> migrateLegacyPrefsIfNeeded(SharedPreferences prefs) async {
    const migratedKey = 'prefs_migrated_to_sql_v4';
    if (prefs.getBool(migratedKey) == true) return;

    if (cachedBudgets.isEmpty) {
      final raw = prefs.getString('category_budgets_v1');
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          for (final entry in decoded.entries) {
            final id = int.tryParse(entry.key);
            final val = (entry.value as num?)?.toDouble();
            if (id != null && val != null && val.isFinite && val > 0) {
              await userData.upsertBudget(id, val);
            }
          }
        } catch (_) {}
      }
    }

    if (cachedRecurringRules.isEmpty) {
      final raw = prefs.getString('recurring_rules_v1');
      if (raw != null && raw.isNotEmpty) {
        try {
          final walletIds = (await wallets.selectAll())
              .map((w) => w.id)
              .toSet();
          final decoded = jsonDecode(raw) as List<dynamic>;
          for (final item in decoded) {
            if (item is! Map<String, dynamic>) continue;
            final rule = RecurringRule.fromJson(item);
            if (rule.id.isNotEmpty &&
                rule.walletId > 0 &&
                walletIds.contains(rule.walletId) &&
                rule.amount.isFinite &&
                rule.amount != 0) {
              await userData.upsertRecurringRule(rule);
            }
          }
        } catch (_) {}
      }
    }

    if (cachedCurrencyRates.isEmpty) {
      final raw = prefs.getString('currency_rates_v1');
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          for (final entry in decoded.entries) {
            final val = (entry.value as num?)?.toDouble();
            if (val != null && val.isFinite && val > 0) {
              await userData.upsertCurrencyRate(entry.key.toUpperCase(), val);
            }
          }
        } catch (_) {}
      }
    }

    await reloadUserData();
    await prefs.setBool(migratedKey, true);
  }

  Future<void> _recoverRollbackIfNeeded(String dbPath) async {
    final rollback = io.File('$dbPath.rollback');
    if (!await rollback.exists()) return;
    final dbFile = io.File(dbPath);
    final dbMissingOrEmpty =
        !await dbFile.exists() || await dbFile.length() == 0;
    if (dbMissingOrEmpty) {
      await _deleteWalSidecars(dbPath);
      if (await dbFile.exists()) {
        await dbFile.delete();
      }
      await rollback.rename(dbPath);
    } else {
      try {
        await rollback.delete();
      } catch (_) {}
    }
  }

  Future<void> _sweepOrphanedTempDirs() async {
    try {
      final cutoff = DateTime.now().subtract(const Duration(hours: 1));
      await for (final entity in io.Directory.systemTemp.list()) {
        if (entity is! io.Directory) continue;
        final name = entity.path.split(io.Platform.pathSeparator).last;
        if (name.startsWith('pecunia_backup_test_')) continue;
        if (name.startsWith('pecunia_backup') ||
            name.startsWith('pecunia_restore_')) {
          try {
            final stat = await entity.stat();
            if (stat.modified.isBefore(cutoff)) {
              await entity.delete(recursive: true);
            }
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) return;
    try {
      await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (_) {}
    await db.close();
    _database = null;
  }

  /// Creates a portable plaintext SQLite snapshot for backup packaging.
  Future<String> createBackupSnapshot() async {
    final tempDir = await io.Directory.systemTemp.createTemp('pecunia_backup');
    final backupPath = '${tempDir.path}/backup_export.db';
    final escapedPath = backupPath.replaceAll("'", "''");
    final db = database;
    var attached = false;

    try {
      if (encrypt && _passphrase != null) {
        final versionRows = await db.rawQuery('PRAGMA user_version');
        final userVersion = versionRows.isNotEmpty
            ? (versionRows.first.values.first as int? ?? 0)
            : 0;
        await db.execute(
          "ATTACH DATABASE '$escapedPath' AS plain_backup KEY ''",
        );
        attached = true;
        await db.rawQuery("SELECT sqlcipher_export('plain_backup')");
        if (userVersion > 0) {
          await db.execute('PRAGMA plain_backup.user_version = $userVersion');
        }
      } else {
        await db.execute("VACUUM INTO '$escapedPath'");
      }
      return backupPath;
    } catch (_) {
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
      rethrow;
    } finally {
      if (attached) {
        try {
          await db.execute('DETACH DATABASE plain_backup');
        } catch (_) {}
      }
    }
  }

  /// Validates integrity and required tables of a backup SQLite file.
  static Future<bool> validateBackupDatabase(String path) async {
    sql.Database? db;
    try {
      db = await openPecuniaReadOnlyDatabase(path, password: null);
      final integrity = await db.rawQuery('PRAGMA integrity_check');
      final integrityOk =
          integrity.isNotEmpty && integrity.first.values.first == 'ok';
      if (!integrityOk) return false;

      final versionResult = await db.rawQuery('PRAGMA user_version');
      final userVersion = versionResult.isNotEmpty
          ? (versionResult.first.values.first as int?) ?? 0
          : 0;
      if (userVersion < 0 || userVersion > SqlMigrations.currentVersion) {
        return false;
      }

      final requiredTables = <String>[
        SQLTableWallets.tableName,
        SQLTableTransactions.tableName,
        if (userVersion >= 3) ...[
          SQLTableCategories.tableName,
          SQLTableCategories.hiddenTableName,
        ],
        if (userVersion >= 4) ...[
          SQLTableUserData.budgetsTableName,
          SQLTableUserData.recurringTableName,
          SQLTableUserData.ratesTableName,
        ],
        if (userVersion >= 5) ...[
          SQLTableUserData.apiRatesTableName,
          SQLTableUserData.rateMetaTableName,
        ],
        if (userVersion >= 6) ...[
          SQLTableShoppingLists.listsTableName,
          SQLTableShoppingLists.itemsTableName,
        ],
        if (userVersion >= 9) ...[
          SQLTableLoans.loansTableName,
          SQLTableLoans.paymentsTableName,
        ],
        if (userVersion >= 10) ...['shopping_history', 'shopping_templates'],
      ];
      final placeholders = List.filled(requiredTables.length, '?').join(', ');
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ($placeholders)",
        requiredTables,
      );
      if (tables.length != requiredTables.length) return false;

      final fkErrors = await db.rawQuery('PRAGMA foreign_key_check');
      if (fkErrors.isNotEmpty) return false;

      if (!await _hasColumns(db, SQLTableWallets.tableName, const [
        SQLTableWallets.columnId,
        SQLTableWallets.columnName,
        SQLTableWallets.columnCurrency,
      ])) {
        return false;
      }
      if (!await _hasColumns(db, SQLTableTransactions.tableName, const [
        SQLTableTransactions.columnId,
        SQLTableTransactions.columnWalletId,
        SQLTableTransactions.columnAmount,
        SQLTableTransactions.columnCategoryId,
        SQLTableTransactions.columnCreatedAt,
      ])) {
        return false;
      }

      final walletCountResult = await db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${SQLTableWallets.tableName}',
      );
      final walletCount = walletCountResult.isNotEmpty
          ? (walletCountResult.first['count'] as int?) ?? 0
          : 0;
      return walletCount > 0;
    } catch (_) {
      return false;
    } finally {
      await db?.close();
    }
  }

  static Future<bool> _hasColumns(
    sql.Database db,
    String table,
    List<String> requiredColumns,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final cols = info.map((r) => r['name']).whereType<String>().toSet();
    return requiredColumns.every(cols.contains);
  }
}
