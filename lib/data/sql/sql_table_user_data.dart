import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;

/// SQLite storage for category budgets, recurring rules, and currency rates.
/// Keeping these in SQLite ensures they are encrypted at rest and included in `.pecunia` backups.
class SQLTableUserData {
  SQLTableUserData(this._database);

  final sql.Database _database;

  static const String budgetsTableName = 'category_budgets';
  static const String columnCategoryId = 'category_id';
  static const String columnMonthlyLimit = 'monthly_limit';

  static const String recurringTableName = 'recurring_rules';
  static const String columnRuleId = 'id';
  static const String columnWalletId = 'wallet_id';
  static const String columnAmount = 'amount';
  static const String columnRuleCategoryId = 'category_id';
  static const String columnSubcategoryId = 'subcategory_id';
  static const String columnDescription = 'description';
  static const String columnFrequency = 'frequency';
  static const String columnNextRunDate = 'next_run_date';
  static const String columnIsPaused = 'is_paused';

  static const String ratesTableName = 'currency_rates';
  static const String columnRateKey = 'rate_key';
  static const String columnRate = 'rate';

  static const String apiRatesTableName = 'exchange_rate_cache';
  static const String columnApiRateCode = 'code';
  static const String columnApiRatePerUsd = 'rate_per_usd';

  static const String rateMetaTableName = 'exchange_rate_meta';
  static const String columnMetaId = 'id';
  static const String columnSelectedSource = 'selected_source';
  static const String columnLastFetchedSource = 'last_fetched_source';
  static const String columnLastFetchedAt = 'last_fetched_at';
  static const String columnRatesDate = 'rates_date';

  // --- Budgets ---

  Future<Map<int, double>> selectAllBudgets() async {
    final rows = await _database.query(budgetsTableName);
    final result = <int, double>{};
    for (final row in rows) {
      final id = (row[columnCategoryId] as num?)?.toInt();
      final limit = (row[columnMonthlyLimit] as num?)?.toDouble();
      if (id != null && limit != null && limit.isFinite && limit > 0) {
        result[id] = limit;
      }
    }
    return result;
  }

  Future<void> upsertBudget(int categoryId, double limit) async {
    await _database.insert(
      budgetsTableName,
      {columnCategoryId: categoryId, columnMonthlyLimit: limit},
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBudget(int categoryId) async {
    await _database.delete(
      budgetsTableName,
      where: '$columnCategoryId = ?',
      whereArgs: [categoryId],
    );
  }

  // --- Recurring Rules ---

  Future<List<RecurringRule>> selectAllRecurringRules() async {
    final rows = await _database.query(
      recurringTableName,
      orderBy: '$columnNextRunDate ASC',
    );
    return rows
        .map(
          (row) => RecurringRule(
            id: row[columnRuleId] as String? ?? '',
            walletId: (row[columnWalletId] as num?)?.toInt() ?? 0,
            amount: (row[columnAmount] as num?)?.toDouble() ?? 0,
            categoryId: (row[columnRuleCategoryId] as num?)?.toInt() ?? 0,
            subcategoryId: (row[columnSubcategoryId] as num?)?.toInt(),
            description: row[columnDescription] as String? ?? '',
            frequency: RecurringFrequency.fromName(
              row[columnFrequency] as String?,
            ),
            nextRunDate:
                DateTime.tryParse(row[columnNextRunDate] as String? ?? '') ??
                DateTime.now(),
            isPaused: ((row[columnIsPaused] as num?)?.toInt() ?? 0) != 0,
          ),
        )
        .where(
          (r) =>
              r.id.isNotEmpty &&
              r.walletId > 0 &&
              r.amount.isFinite &&
              r.amount != 0,
        )
        .toList();
  }

  Future<void> upsertRecurringRule(RecurringRule rule) async {
    await _database.insert(
      recurringTableName,
      {
        columnRuleId: rule.id,
        columnWalletId: rule.walletId,
        columnAmount: rule.amount,
        columnRuleCategoryId: rule.categoryId,
        columnSubcategoryId: rule.subcategoryId,
        columnDescription: rule.description,
        columnFrequency: rule.frequency.name,
        columnNextRunDate: rule.nextRunDate.toIso8601String(),
        columnIsPaused: rule.isPaused ? 1 : 0,
      },
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRecurringRule(String id) async {
    await _database.delete(
      recurringTableName,
      where: '$columnRuleId = ?',
      whereArgs: [id],
    );
  }

  /// Atomically inserts generated recurring [transactions] and advances [dirtyRules].
  Future<void> commitRecurringRun(
    List<Transaction> transactions,
    List<RecurringRule> dirtyRules,
  ) async {
    if (transactions.isEmpty && dirtyRules.isEmpty) return;
    await _database.transaction((txn) async {
      if (transactions.isNotEmpty) {
        final batch = txn.batch();
        for (final tx in transactions) {
          batch.insert(
            SQLTableTransactions.tableName,
            tx.toJson()..remove(SQLTableTransactions.columnId),
          );
        }
        await batch.commit(noResult: true);
      }
      if (dirtyRules.isNotEmpty) {
        final ruleBatch = txn.batch();
        for (final rule in dirtyRules) {
          ruleBatch.insert(
            recurringTableName,
            {
              columnRuleId: rule.id,
              columnWalletId: rule.walletId,
              columnAmount: rule.amount,
              columnRuleCategoryId: rule.categoryId,
              columnSubcategoryId: rule.subcategoryId,
              columnDescription: rule.description,
              columnFrequency: rule.frequency.name,
              columnNextRunDate: rule.nextRunDate.toIso8601String(),
              columnIsPaused: rule.isPaused ? 1 : 0,
            },
            conflictAlgorithm: sql.ConflictAlgorithm.replace,
          );
        }
        await ruleBatch.commit(noResult: true);
      }
    });
  }

  // --- Currency Rates ---

  Future<Map<String, double>> selectAllCurrencyRates() async {
    final rows = await _database.query(ratesTableName);
    final result = <String, double>{};
    for (final row in rows) {
      final key = (row[columnRateKey] as String?)?.toUpperCase();
      final rate = (row[columnRate] as num?)?.toDouble();
      if (key != null &&
          key.isNotEmpty &&
          rate != null &&
          rate.isFinite &&
          rate > 0) {
        result[key] = rate;
      }
    }
    return result;
  }

  Future<void> upsertCurrencyRate(String key, double rate) async {
    await _database.insert(
      ratesTableName,
      {columnRateKey: key.toUpperCase(), columnRate: rate},
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCurrencyRate(String key) async {
    await _database.delete(
      ratesTableName,
      where: '$columnRateKey = ?',
      whereArgs: [key.toUpperCase()],
    );
  }

  Future<void> clearAllCurrencyRates() async {
    await _database.delete(ratesTableName);
  }

  // --- Cached API Exchange Rates ---

  Future<Map<String, double>> selectAllApiRates() async {
    final rows = await _database.query(apiRatesTableName);
    final result = <String, double>{};
    for (final row in rows) {
      final code = (row[columnApiRateCode] as String?)?.toUpperCase();
      final rate = (row[columnApiRatePerUsd] as num?)?.toDouble();
      if (code != null &&
          code.isNotEmpty &&
          rate != null &&
          rate.isFinite &&
          rate > 0) {
        result[code] = rate;
      }
    }
    return result;
  }

  Future<ExchangeRateSyncMeta> selectRateSyncMeta() async {
    final rows = await _database.query(
      rateMetaTableName,
      where: '$columnMetaId = 1',
      limit: 1,
    );
    if (rows.isEmpty) return const ExchangeRateSyncMeta();
    final row = rows.first;
    final lastSourceRaw = row[columnLastFetchedSource] as String?;
    final lastFetchedRaw = row[columnLastFetchedAt] as String?;
    return ExchangeRateSyncMeta(
      selectedSource: CurrencyRateSource.fromName(
        row[columnSelectedSource] as String?,
      ),
      lastFetchedSource: lastSourceRaw != null
          ? CurrencyRateSource.fromName(lastSourceRaw)
          : null,
      lastFetchedAt: lastFetchedRaw != null
          ? DateTime.tryParse(lastFetchedRaw)?.toUtc()
          : null,
      ratesDate: row[columnRatesDate] as String?,
    );
  }

  Future<void> upsertRateSyncMeta(ExchangeRateSyncMeta meta) async {
    await _upsertRateSyncMetaExecutor(_database, meta);
  }

  Future<void> replaceApiRates(
    Map<String, double> rates,
    ExchangeRateSyncMeta meta,
  ) async {
    await _database.transaction((txn) async {
      await txn.delete(apiRatesTableName);
      final batch = txn.batch();
      for (final entry in rates.entries) {
        final rate = entry.value;
        if (!rate.isFinite || rate <= 0) continue;
        batch.insert(
          apiRatesTableName,
          {
            columnApiRateCode: entry.key.toUpperCase(),
            columnApiRatePerUsd: rate,
          },
          conflictAlgorithm: sql.ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
      await _upsertRateSyncMetaExecutor(txn, meta);
    });
  }

  Future<void> clearApiRates() async {
    await _database.transaction((txn) async {
      await txn.delete(apiRatesTableName);
      await txn.update(
        rateMetaTableName,
        {
          columnLastFetchedSource: null,
          columnLastFetchedAt: null,
          columnRatesDate: null,
        },
        where: '$columnMetaId = 1',
      );
    });
  }

  Future<void> _upsertRateSyncMetaExecutor(
    sql.DatabaseExecutor executor,
    ExchangeRateSyncMeta meta,
  ) async {
    await executor.insert(
      rateMetaTableName,
      {
        columnMetaId: 1,
        columnSelectedSource: meta.selectedSource.name,
        columnLastFetchedSource: meta.lastFetchedSource?.name,
        columnLastFetchedAt: meta.lastFetchedAt?.toUtc().toIso8601String(),
        columnRatesDate: meta.ratesDate,
      },
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }
}
