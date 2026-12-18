import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/data/sql/sql_table_wallets.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/app_logger.dart';
import 'package:pecunia/util/backup_crypto.dart';
import 'package:pecunia/util/csv_import_parser.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sqlite_file.dart';

enum BackupSnackType {
  saved,
  restored,
  imported,
  formatError,
  wrongPassword,
  cancelled,
  error,
}

class BackupState {
  final String filename;
  final int sizeKb;
  final bool isLoading;
  final BackupSnackType? snackType;
  final bool isError;
  final int importedCount;

  const BackupState({
    this.filename = '',
    this.sizeKb = 0,
    this.isLoading = false,
    this.snackType,
    this.isError = false,
    this.importedCount = 0,
  });

  BackupState copyWith({
    String? filename,
    int? sizeKb,
    bool? isLoading,
    BackupSnackType? snackType,
    bool? isError,
    int? importedCount,
    bool clearSnack = false,
  }) => BackupState(
    filename: filename ?? this.filename,
    sizeKb: sizeKb ?? this.sizeKb,
    isLoading: isLoading ?? this.isLoading,
    snackType: clearSnack ? null : (snackType ?? this.snackType),
    isError: isError ?? this.isError,
    importedCount: importedCount ?? this.importedCount,
  );
}

class BackupNotifier extends Notifier<BackupState> {
  static const int maxImportFileBytes = 50 * 1024 * 1024;
  final BackupCrypto _crypto = BackupCrypto();

  @override
  BackupState build() {
    final sqlProvider = ref.read(sqlProviderProvider);
    Future.microtask(() async {
      try {
        final file = File(sqlProvider.databasePath);
        final sizeKb = await file.exists() ? (await file.length()) ~/ 1024 : 0;
        if (!ref.mounted) return;
        state = state.copyWith(filename: sqlProvider.filename, sizeKb: sizeKb);
      } catch (e, st) {
        AppLogger.error('Backup.sizeRefresh', e, st);
      }
    });
    return const BackupState();
  }

  Future<void> _refreshSize() async {
    try {
      final file = File(ref.read(sqlProviderProvider).databasePath);
      final sizeKb = await file.exists() ? (await file.length()) ~/ 1024 : 0;
      if (!ref.mounted) return;
      state = state.copyWith(sizeKb: sizeKb);
    } catch (e, st) {
      AppLogger.error('Backup.sizeRefresh', e, st);
    }
  }

  Future<void> _refreshAll() async {
    final prevWalletId = ref.read(transactionNotifierProvider).walletId;
    await ref.read(sqlProviderProvider).reloadUserData();
    ref.invalidate(budgetNotifierProvider);
    ref.invalidate(recurringNotifierProvider);
    ref.invalidate(currencyRateSyncProvider);
    ref.invalidate(currencyRateNotifierProvider);
    ref.invalidate(shoppingListNotifierProvider);
    await ref.read(shoppingListNotifierProvider.notifier).refreshLists();
    ref.invalidate(loanNotifierProvider);
    await ref.read(loanNotifierProvider.notifier).refreshLoans();
    await ref.read(categoryNotifierProvider.notifier).refresh();
    await ref.read(walletNotifierProvider.notifier).refreshWallets();
    if (!ref.mounted) return;
    final currentWalletId = ref.read(transactionNotifierProvider).walletId;
    if (currentWalletId == prevWalletId) {
      await ref.read(transactionNotifierProvider.notifier).refreshAll();
    }
  }

  Future<void> archiving({String? password}) async {
    if (state.isLoading) return;
    if (password == null || password.isEmpty) {
      state = state.copyWith(snackType: BackupSnackType.error, isError: true);
      return;
    }

    state = state.copyWith(isLoading: true, clearSnack: true);
    File? backupFile;
    try {
      final sqlProvider = ref.read(sqlProviderProvider);
      final backupPath = await sqlProvider.createBackupSnapshot();
      backupFile = File(backupPath);
      final plainBytes = await backupFile.readAsBytes();
      await _deleteTempParent(backupFile);
      backupFile = null;

      final outBytes = await _crypto.encrypt(plainBytes, passphrase: password);

      final savedPath = await FilePicker.saveFile(
        fileName:
            'pecunia_backup_${DateTime.now().toFormat("yyyyMMdd")}.pecunia',
        bytes: outBytes,
      );

      if (!ref.mounted) return;
      if (savedPath == null) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.cancelled,
          isError: false,
        );
        return;
      }

      await _markBackupTimestamp();
      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.saved,
        isError: false,
      );
    } catch (e, st) {
      AppLogger.error('Backup.archive', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.error,
        isError: true,
      );
    } finally {
      if (backupFile != null) {
        await _deleteTempParent(backupFile);
      }
    }
  }

  Future<void> _deleteTempParent(File file) async {
    try {
      if (await file.parent.exists()) {
        await file.parent.delete(recursive: true);
      }
    } catch (_) {}
  }

  static const lastBackupKey = 'last_backup_at_v1';

  Future<void> _markBackupTimestamp() async {
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setInt(lastBackupKey, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {}
  }

  /// Exports all transactions to a UTF-8 CSV file (with BOM for Excel).
  Future<void> exportCsv(AppLocalizations l10n) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearSnack: true);
    try {
      final sql = ref.read(sqlProviderProvider);
      final transactions = await sql.transactions.selectAll();
      final wallets = await sql.wallets.selectAll();
      final walletMap = {for (final w in wallets) w.id: w};

      final buffer = StringBuffer('\uFEFF');
      buffer.writeln(
        'Date,Wallet,Currency,Type,Category,Subcategory,Amount,Description',
      );

      String csvEscape(String raw) {
        final trimmedLeft = raw.trimLeft();
        final needsFormulaPrefix =
            trimmedLeft.isNotEmpty &&
            const ['=', '+', '-', '@', '\t', '\r'].contains(trimmedLeft[0]);
        final neutralized = needsFormulaPrefix ? "'$raw" : raw;
        final escaped = neutralized.replaceAll('"', '""');
        return '"$escaped"';
      }

      for (final t in transactions) {
        final wallet = walletMap[t.walletId];
        final walletName = wallet?.name ?? '';
        final currency = wallet?.currency?.code ?? '';
        final type = t.amount >= 0 ? 'income' : 'expense';
        final cat = t.category?.localizedName(l10n) ?? '';
        final sub = t.subcategory?.localizedName(l10n) ?? '';
        buffer.writeln(
          [
            csvEscape(t.createdAt.toIso8601String()),
            csvEscape(walletName),
            csvEscape(currency),
            csvEscape(type),
            csvEscape(cat),
            csvEscape(sub),
            t.amount.toStringAsFixed(2),
            csvEscape(t.description),
          ].join(','),
        );
      }

      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
      final savedPath = await FilePicker.saveFile(
        fileName: 'pecunia_export_${DateTime.now().toFormat("yyyyMMdd")}.csv',
        bytes: bytes,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType: savedPath == null
            ? BackupSnackType.cancelled
            : BackupSnackType.saved,
        isError: false,
      );
    } catch (e, st) {
      AppLogger.error('Backup.csvExport', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.error,
        isError: true,
      );
    }
  }

  /// Picks a CSV file and parses it into a preview without writing to DB.
  Future<CsvImportPreview?> pickAndParseCsv() async {
    if (state.isLoading) return null;
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv'],
    );
    if (result.isEmpty) return null;

    final path = result.single.path;
    if (path == null) {
      state = state.copyWith(
        snackType: BackupSnackType.formatError,
        isError: true,
      );
      return null;
    }

    try {
      final file = File(path);
      if (await file.length() > maxImportFileBytes) {
        state = state.copyWith(
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return null;
      }
      final content = await file.readAsString();
      final wallets = await ref.read(sqlProviderProvider).wallets.selectAll();
      final existingNames = wallets.map((w) => w.name).toSet();
      return CsvImportParser.parse(content, existingWalletNames: existingNames);
    } catch (e, st) {
      AppLogger.error('Backup.csvParse', e, st);
      if (ref.mounted) {
        state = state.copyWith(
          snackType: BackupSnackType.formatError,
          isError: true,
        );
      }
      return null;
    }
  }

  /// Imports a parsed [CsvImportPreview] into SQLite, creating missing wallets if needed.
  Future<int> importCsvPreview(
    CsvImportPreview preview,
    AppLocalizations l10n,
  ) async {
    if (preview.rows.isEmpty || state.isLoading) return 0;
    state = state.copyWith(isLoading: true, clearSnack: true);
    try {
      final sql = ref.read(sqlProviderProvider);
      final existingWallets = await sql.wallets.selectAll();
      final walletByLower = <String, Wallet>{
        for (final w in existingWallets) w.name.trim().toLowerCase(): w,
      };
      final fallbackWallet = existingWallets.isNotEmpty
          ? existingWallets.first
          : null;
      final defaultCurrency = ref.read(settingsNotifierProvider).currency;
      const currencyService = CurrencyService();

      final categoryState = ref.read(categoryNotifierProvider);
      final allIncome = categoryState.activeCategories(TransactionType.income);
      final allExpense = categoryState.activeCategories(
        TransactionType.expense,
      );

      FinanceCategory matchCategory(
        String name,
        String subName,
        bool isIncome,
      ) {
        final pool = isIncome ? allIncome : allExpense;
        final lower = name.trim().toLowerCase();
        if (lower.isEmpty) {
          return isIncome
              ? FinanceCategories.otherIncome
              : FinanceCategories.otherExpenses;
        }
        for (final cat in pool) {
          if (cat.localizedName(l10n).toLowerCase() == lower) {
            return cat;
          }
        }
        return isIncome
            ? FinanceCategories.otherIncome
            : FinanceCategories.otherExpenses;
      }

      FinanceCategory? matchSubcategory(
        FinanceCategory parent,
        String subName,
      ) {
        final lower = subName.trim().toLowerCase();
        if (lower.isEmpty) return null;
        for (final sub in parent.subcategories) {
          if (sub.localizedName(l10n).toLowerCase() == lower) {
            return sub;
          }
        }
        return null;
      }

      var importedCount = 0;
      await sql.database.transaction((txn) async {
        final transactions = <Transaction>[];
        for (final row in preview.rows) {
          Wallet? wallet;
          if (row.walletName.isNotEmpty) {
            final key = row.walletName.trim().toLowerCase();
            wallet = walletByLower[key];
            if (wallet == null) {
              final currency =
                  currencyService.findByCode(row.currencyCode) ??
                  defaultCurrency;
              final newWallet = Wallet(
                name: row.walletName,
                currency: currency,
                description: '',
                showBalance: true,
                isRoundUp: false,
              );
              final newId = await txn.insert(
                SQLTableWallets.tableName,
                newWallet.toJson()..remove(SQLTableWallets.columnId),
              );
              wallet = Wallet(
                id: newId,
                name: newWallet.name,
                currency: newWallet.currency,
                description: newWallet.description,
                showBalance: newWallet.showBalance,
                isRoundUp: newWallet.isRoundUp,
              );
              walletByLower[key] = wallet;
            }
          } else {
            wallet = fallbackWallet;
          }

          if (wallet == null) continue;

          final cat = matchCategory(
            row.categoryName,
            row.subcategoryName,
            row.isIncome,
          );
          final sub = matchSubcategory(cat, row.subcategoryName);

          transactions.add(
            Transaction(
              id: 0,
              walletId: wallet.id,
              amount: row.amount,
              category: cat,
              subcategory: sub,
              description: row.description,
              createdAt: row.date,
            ),
          );
        }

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
        importedCount = transactions.length;
      });

      await _refreshAll();
      await _refreshSize();
      if (!ref.mounted) return importedCount;

      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.imported,
        importedCount: importedCount,
        isError: false,
      );
      return importedCount;
    } catch (e, st) {
      AppLogger.error('Backup.csvImport', e, st);
      if (ref.mounted) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.error,
          isError: true,
        );
      }
      return 0;
    }
  }

  Future<void> _deleteWalSidecars(String dbPath) async {
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  Future<bool> recovery({
    Future<String?> Function()? onPasswordRequired,
  }) async {
    final result = await FilePicker.pickFiles();
    if (result.isEmpty) return false;

    final path = result.single.path;
    if (path == null) {
      state = state.copyWith(
        snackType: BackupSnackType.formatError,
        isError: true,
      );
      return false;
    }
    return restoreFromPath(path, onPasswordRequired: onPasswordRequired);
  }

  Future<bool> restoreFromPath(
    String path, {
    Future<String?> Function()? onPasswordRequired,
  }) async {
    if (state.isLoading) return false;
    state = state.copyWith(isLoading: true, clearSnack: true);

    final sourceFile = File(path);
    Directory? tempDir;
    var sqlitePath = path;

    try {
      if (!await sourceFile.exists() ||
          await sourceFile.length() > maxImportFileBytes) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return false;
      }

      final raw = await sourceFile.readAsBytes();
      final backupVer = _crypto.backupVersion(raw);
      if (backupVer != null) {
        final String? passphrase;
        if (BackupCrypto.requiresPassword(backupVer)) {
          passphrase = await onPasswordRequired?.call();
          if (passphrase == null || passphrase.isEmpty) {
            if (ref.mounted) {
              state = state.copyWith(isLoading: false);
            }
            return false;
          }
        } else {
          passphrase = ref.read(sqlProviderProvider).passphrase;
          if (passphrase == null) {
            state = state.copyWith(
              isLoading: false,
              snackType: BackupSnackType.formatError,
              isError: true,
            );
            return false;
          }
        }

        final Uint8List plain;
        try {
          plain = await _crypto.decrypt(raw, passphrase: passphrase);
        } on SecretBoxAuthenticationError {
          if (ref.mounted) {
            state = state.copyWith(
              isLoading: false,
              snackType: BackupSnackType.wrongPassword,
              isError: true,
            );
          }
          return false;
        }
        tempDir = await Directory.systemTemp.createTemp('pecunia_restore_');
        sqlitePath = '${tempDir.path}/restore.db';
        await File(sqlitePath).writeAsBytes(plain, flush: true);
      } else if (!await isSqliteFile(sourceFile)) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return false;
      }

      if (!await SQLProvider.validateBackupDatabase(sqlitePath)) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return false;
      }

      final sqlProvider = ref.read(sqlProviderProvider);
      final dbPath = sqlProvider.databasePath;
      final rollbackFile = File('$dbPath.rollback');
      final incomingFile = File('$dbPath.incoming');
      var restoreCommitted = false;

      try {
        await sqlProvider.close();

        final currentDb = File(dbPath);
        if (await currentDb.exists()) {
          await currentDb.copy(rollbackFile.path);
        }
        await _deleteWalSidecars(dbPath);

        if (await incomingFile.exists()) {
          await incomingFile.delete();
        }
        await File(sqlitePath).copy(incomingFile.path);
        await incomingFile.rename(dbPath);

        await sqlProvider.init();
        await _refreshAll();
        await _refreshSize();
        restoreCommitted = true;
        if (!ref.mounted) return true;
        unawaited(ref.read(currencyRateSyncProvider.notifier).syncIfNeeded());
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.restored,
          isError: false,
        );
        return true;
      } catch (e, st) {
        AppLogger.error('Backup.restore', e, st);
        try {
          await sqlProvider.close();
        } catch (_) {}
        if (await incomingFile.exists()) {
          try {
            await incomingFile.delete();
          } catch (_) {}
        }
        if (await rollbackFile.exists()) {
          try {
            await _deleteWalSidecars(dbPath);
            final currentDb = File(dbPath);
            if (await currentDb.exists()) {
              await currentDb.delete();
            }
            await rollbackFile.rename(dbPath);
          } catch (rollbackError, rollbackSt) {
            AppLogger.error('Backup.rollback', rollbackError, rollbackSt);
          }
        }
        try {
          await sqlProvider.init();
          if (ref.mounted) {
            await _refreshAll();
          }
        } catch (reinitError, reinitSt) {
          AppLogger.error('Backup.reinit', reinitError, reinitSt);
        }
        if (!ref.mounted) return false;
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.error,
          isError: true,
        );
        return false;
      } finally {
        // Keep .rollback when the restore failed and the rollback rename also
        // failed: it may be the only copy of the old database, and startup
        // recovery (_recoverRollbackIfNeeded) still needs it.
        if (restoreCommitted && await rollbackFile.exists()) {
          try {
            await rollbackFile.delete();
          } catch (cleanupError, cleanupSt) {
            AppLogger.error('Backup.rollbackCleanup', cleanupError, cleanupSt);
          }
        }
      }
    } catch (e, st) {
      AppLogger.error('Backup.restorePrepare', e, st);
      if (ref.mounted) {
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.formatError,
          isError: true,
        );
      }
      return false;
    } finally {
      if (tempDir != null && await tempDir.exists()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  void clearSnack() => state = state.copyWith(clearSnack: true);

  void showMessage(BackupSnackType type, {bool isError = false}) {
    state = state.copyWith(snackType: type, isError: isError);
  }
}

final backupNotifierProvider = NotifierProvider<BackupNotifier, BackupState>(
  BackupNotifier.new,
);
