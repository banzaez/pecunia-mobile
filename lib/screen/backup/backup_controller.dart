import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sqlite_file.dart';

enum BackupSnackType {
  saved,
  restored,
  formatError,
  cancelled,
  error,
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// BackupNotifier
// ---------------------------------------------------------------------------

class BackupNotifier extends Notifier<BackupState> {
  @override
  BackupState build() {
    final sqlProvider = ref.read(sqlProviderProvider);
    Future.microtask(() async {
      try {
        final file = File(sqlProvider.databasePath);
        final sizeKb = await file.exists() ? (await file.length()) ~/ 1024 : 0;
        if (!ref.mounted) return;
        state = state.copyWith(filename: sqlProvider.filename, sizeKb: sizeKb);
      } catch (_) {}
    });
    return const BackupState();
  }

  Future<void> _refreshSize() async {
    try {
      final file = File(ref.read(sqlProviderProvider).databasePath);
      final sizeKb = await file.exists() ? (await file.length()) ~/ 1024 : 0;
      if (!ref.mounted) return;
      state = state.copyWith(sizeKb: sizeKb);
    } catch (_) {}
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

  // -----------BACKUP---------------------------------------------------------------------------

  Future<void> archiving() async {
    state = state.copyWith(isLoading: true, clearSnack: true);
    File? backupFile;
    try {
      final sqlProvider = ref.read(sqlProviderProvider);
      final backupPath = await sqlProvider.createBackupSnapshot();
      backupFile = File(backupPath);

      final savedPath = await FilePicker.saveFile(
        fileName: "pecunia_backup_${DateTime.now().toFormat("yyyyMMdd")}.db",
        bytes: await backupFile.readAsBytes(),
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

      state = state.copyWith(
        isLoading: false,
        snackType: BackupSnackType.saved,
        isError: false,
      );
    } catch (e) {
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

  Future<void> _deleteWalSidecars(String dbPath) async {
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  Future<bool> recovery() async {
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
    return restoreFromPath(path);
  }

  Future<bool> restoreFromPath(String path) async {
    final backupFile = File(path);

    if (!await isSqliteFile(backupFile) ||
        !await SQLProvider.validateBackupDatabase(path)) {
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

      await backupFile.copy(dbPath);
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
    } catch (e) {
      if (await rollbackFile.exists()) {
        try {
          await _deleteWalSidecars(dbPath);
          await rollbackFile.copy(dbPath);
        } catch (_) {}
      }
      try {
        await sqlProvider.init();
        if (ref.mounted) {
          await _refreshAll();
        }
      } catch (_) {}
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
