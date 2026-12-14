import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/backup_crypto.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sqlite_file.dart';

enum BackupSnackType {
  saved,
  restored,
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

  const BackupState({
    this.filename = '',
    this.sizeKb = 0,
    this.isLoading = false,
    this.snackType,
    this.isError = false,
  });

  BackupState copyWith({
    String? filename,
    int? sizeKb,
    bool? isLoading,
    BackupSnackType? snackType,
    bool? isError,
    bool clearSnack = false,
  }) => BackupState(
    filename: filename ?? this.filename,
    sizeKb: sizeKb ?? this.sizeKb,
    isLoading: isLoading ?? this.isLoading,
    snackType: clearSnack ? null : (snackType ?? this.snackType),
    isError: isError ?? this.isError,
  );
}

class BackupNotifier extends Notifier<BackupState> {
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
        debugPrint('Backup size refresh failed: $e\n$st');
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
      debugPrint('Backup size refresh failed: $e\n$st');
    }
  }

  Future<void> _refreshAll() async {
    final prevWalletId = ref.read(transactionNotifierProvider).walletId;
    await ref.read(categoryNotifierProvider.notifier).refresh();
    await ref.read(walletNotifierProvider.notifier).refreshWallets();
    if (!ref.mounted) return;
    final currentWalletId = ref.read(transactionNotifierProvider).walletId;
    if (currentWalletId == prevWalletId) {
      await ref.read(transactionNotifierProvider.notifier).refreshAll();
    }
  }

  Future<void> archiving({String? password}) async {
    state = state.copyWith(isLoading: true, clearSnack: true);
    File? backupFile;
    try {
      final sqlProvider = ref.read(sqlProviderProvider);
      final backupPath = await sqlProvider.createBackupSnapshot();
      backupFile = File(backupPath);
      final plainBytes = await backupFile.readAsBytes();

      final passphrase = (password != null && password.isNotEmpty)
          ? password
          : sqlProvider.passphrase;
      final outBytes = passphrase == null
          ? plainBytes
          : await _crypto.encrypt(plainBytes, passphrase: passphrase);
      final extension = passphrase == null ? 'db' : 'pecunia';

      final savedPath = await FilePicker.saveFile(
        fileName:
            'pecunia_backup_${DateTime.now().toFormat("yyyyMMdd")}.$extension',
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
      debugPrint('Backup archiving failed: $e\n$st');
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.error,
        isError: true,
      );
    } finally {
      if (backupFile != null && await backupFile.parent.exists()) {
        await backupFile.parent.delete(recursive: true);
      }
    }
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
    state = state.copyWith(isLoading: true, clearSnack: true);
    try {
      final sql = ref.read(sqlProviderProvider);
      final transactions = await sql.transactions.selectAll();
      final wallets = ref.read(walletNotifierProvider).wallets;
      final walletMap = {for (final w in wallets) w.id: w};

      final buffer = StringBuffer('\uFEFF');
      buffer.writeln('Date,Wallet,Currency,Type,Category,Subcategory,Amount,Description');

      String csvEscape(String raw) {
        final escaped = raw.replaceAll('"', '""');
        return '"$escaped"';
      }

      for (final t in transactions) {
        final wallet = walletMap[t.walletId];
        final walletName = wallet?.name ?? '';
        final currency = wallet?.currency?.code ?? '';
        final type = t.amount >= 0 ? 'income' : 'expense';
        final cat = t.category?.localizedName(l10n) ?? '';
        final sub = t.subcategory?.localizedName(l10n) ?? '';
        buffer.writeln([
          csvEscape(t.createdAt.toIso8601String()),
          csvEscape(walletName),
          csvEscape(currency),
          csvEscape(type),
          csvEscape(cat),
          csvEscape(sub),
          t.amount.toStringAsFixed(2),
          csvEscape(t.description),
        ].join(','));
      }

      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
      final savedPath = await FilePicker.saveFile(
        fileName: 'pecunia_export_${DateTime.now().toFormat("yyyyMMdd")}.csv',
        bytes: bytes,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType:
            savedPath == null ? BackupSnackType.cancelled : BackupSnackType.saved,
        isError: false,
      );
    } catch (e, st) {
      debugPrint('CSV export failed: $e\n$st');
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.error,
        isError: true,
      );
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
    final sourceFile = File(path);
    Directory? tempDir;
    var sqlitePath = path;

    try {
      final raw = await sourceFile.readAsBytes();
      final backupVer = _crypto.backupVersion(raw);
      if (backupVer != null) {
        final String? passphrase;
        if (backupVer == BackupCrypto.version) {
          passphrase = await onPasswordRequired?.call();
          if (passphrase == null || passphrase.isEmpty) {
            return false;
          }
        } else {
          passphrase = ref.read(sqlProviderProvider).passphrase;
          if (passphrase == null) {
            state = state.copyWith(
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
          state = state.copyWith(
            snackType: BackupSnackType.wrongPassword,
            isError: true,
          );
          return false;
        }
        tempDir = await Directory.systemTemp.createTemp('pecunia_restore_');
        sqlitePath = '${tempDir.path}/restore.db';
        await File(sqlitePath).writeAsBytes(plain, flush: true);
      } else if (!await isSqliteFile(sourceFile)) {
        state = state.copyWith(
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return false;
      }

      if (!await SQLProvider.validateBackupDatabase(sqlitePath)) {
        state = state.copyWith(
          snackType: BackupSnackType.formatError,
          isError: true,
        );
        return false;
      }

      state = state.copyWith(isLoading: true, clearSnack: true);
      final sqlProvider = ref.read(sqlProviderProvider);
      final dbPath = sqlProvider.databasePath;
      final rollbackFile = File('$dbPath.rollback');

      try {
        await sqlProvider.close();
        await _deleteWalSidecars(dbPath);

        final currentDb = File(dbPath);
        if (await currentDb.exists()) {
          await currentDb.copy(rollbackFile.path);
        }

        await File(sqlitePath).copy(dbPath);
        await sqlProvider.init();
        await _refreshAll();
        await _refreshSize();
        if (!ref.mounted) return true;
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.restored,
          isError: false,
        );
        return true;
      } catch (e, st) {
        debugPrint('Backup restore failed: $e\n$st');
        if (await rollbackFile.exists()) {
          try {
            await _deleteWalSidecars(dbPath);
            await rollbackFile.copy(dbPath);
          } catch (rollbackError, rollbackSt) {
            debugPrint('Backup rollback failed: $rollbackError\n$rollbackSt');
          }
        }
        try {
          await sqlProvider.init();
          if (ref.mounted) {
            await _refreshAll();
          }
        } catch (reinitError, reinitSt) {
          debugPrint('Backup re-init failed: $reinitError\n$reinitSt');
        }
        if (!ref.mounted) return false;
        state = state.copyWith(
          isLoading: false,
          snackType: BackupSnackType.error,
          isError: true,
        );
        return false;
      } finally {
        if (await rollbackFile.exists()) {
          try {
            await rollbackFile.delete();
          } catch (cleanupError, cleanupSt) {
            debugPrint('Rollback cleanup failed: $cleanupError\n$cleanupSt');
          }
        }
      }
    } catch (e, st) {
      debugPrint('Backup restore prepare failed: $e\n$st');
      state = state.copyWith(
        snackType: BackupSnackType.formatError,
        isError: true,
      );
      return false;
    } finally {
      if (tempDir != null && await tempDir.exists()) {
        await tempDir.delete(recursive: true);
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
