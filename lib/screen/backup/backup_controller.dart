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
import 'package:pecunia/providers/transaction_session.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/screen/transaction_form/pinned_presets.dart';
import 'package:pecunia/util/app_logger.dart';
import 'package:pecunia/util/backup_crypto.dart';
import 'package:pecunia/util/csv_import_parser.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sqlite_file.dart';

part 'backup_csv_actions.dart';
part 'backup_restore_actions.dart';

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
    await ref.read(budgetNotifierProvider.notifier).refresh();
    ref.invalidate(planProvider);
    ref.invalidate(draftsProvider);
    ref.invalidate(highlightProvider);
    ref.invalidate(pinnedProvider);
    await ref.read(recurringNotifierProvider.notifier).refresh();
    await ref.read(currencyRateSyncProvider.notifier).refresh();
    await ref.read(currencyRateNotifierProvider.notifier).refresh();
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
      final bytes = await _buildTransactionsCsvBytes(
        ref.read(sqlProviderProvider),
        l10n,
      );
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
      final categoryState = ref.read(categoryNotifierProvider);
      final importedCount = await _importCsvRowsIntoDb(
        sql: ref.read(sqlProviderProvider),
        preview: preview,
        l10n: l10n,
        defaultCurrency: ref.read(settingsNotifierProvider).currency,
        allIncome: categoryState.activeCategories(TransactionType.income),
        allExpense: categoryState.activeCategories(TransactionType.expense),
      );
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

    Directory? tempDir;
    try {
      final sqlProvider = ref.read(sqlProviderProvider);
      final prepared = await _prepareRestoreFile(
        path: path,
        crypto: _crypto,
        devicePassphrase: sqlProvider.passphrase,
        maxBytes: maxImportFileBytes,
        onPasswordRequired: onPasswordRequired,
      );
      if (prepared is _PreparedRestoreFailed) {
        if (ref.mounted) {
          state = state.copyWith(
            isLoading: false,
            snackType: prepared.snackType,
            isError: prepared.isError,
          );
        }
        return false;
      }
      final ready = prepared as _PreparedRestoreReady;
      tempDir = ready.tempDir;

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
        await File(ready.sqlitePath).copy(incomingFile.path);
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
        await _rollbackDatabaseRestore(
          sqlProvider: sqlProvider,
          dbPath: dbPath,
          incomingFile: incomingFile,
          rollbackFile: rollbackFile,
        );
        try {
          await sqlProvider.init();
          if (ref.mounted) await _refreshAll();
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
        // failed: startup recovery (_recoverRollbackIfNeeded) still needs it.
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
