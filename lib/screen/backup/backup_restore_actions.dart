part of 'backup_controller.dart';

Future<void> _deleteWalSidecars(String dbPath) async {
  for (final suffix in const ['-wal', '-shm']) {
    final sidecar = File('$dbPath$suffix');
    if (await sidecar.exists()) {
      await sidecar.delete();
    }
  }
}

sealed class _PreparedRestoreResult {
  const _PreparedRestoreResult();
}

final class _PreparedRestoreReady extends _PreparedRestoreResult {
  const _PreparedRestoreReady(this.sqlitePath, this.tempDir);
  final String sqlitePath;
  final Directory? tempDir;
}

final class _PreparedRestoreFailed extends _PreparedRestoreResult {
  const _PreparedRestoreFailed(this.snackType, {this.isError = true});
  final BackupSnackType? snackType;
  final bool isError;
}

Future<_PreparedRestoreResult> _prepareRestoreFile({
  required String path,
  required BackupCrypto crypto,
  required String? devicePassphrase,
  required int maxBytes,
  Future<String?> Function()? onPasswordRequired,
}) async {
  final sourceFile = File(path);
  if (!await sourceFile.exists() || await sourceFile.length() > maxBytes) {
    return const _PreparedRestoreFailed(BackupSnackType.formatError);
  }

  final raw = await sourceFile.readAsBytes();
  final backupVer = crypto.backupVersion(raw);
  if (backupVer != null) {
    final String? passphrase;
    if (BackupCrypto.requiresPassword(backupVer)) {
      passphrase = await onPasswordRequired?.call();
      if (passphrase == null || passphrase.isEmpty) {
        return const _PreparedRestoreFailed(null, isError: false);
      }
    } else {
      passphrase = devicePassphrase;
      if (passphrase == null) {
        return const _PreparedRestoreFailed(BackupSnackType.formatError);
      }
    }

    final Uint8List plain;
    try {
      plain = await crypto.decrypt(raw, passphrase: passphrase);
    } on SecretBoxAuthenticationError {
      return const _PreparedRestoreFailed(BackupSnackType.wrongPassword);
    }
    final tempDir = await Directory.systemTemp.createTemp('pecunia_restore_');
    final sqlitePath = '${tempDir.path}/restore.db';
    await File(sqlitePath).writeAsBytes(plain, flush: true);
    if (!await SQLProvider.validateBackupDatabase(sqlitePath)) {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
      return const _PreparedRestoreFailed(BackupSnackType.formatError);
    }
    return _PreparedRestoreReady(sqlitePath, tempDir);
  }

  if (!await isSqliteFile(sourceFile) ||
      !await SQLProvider.validateBackupDatabase(path)) {
    return const _PreparedRestoreFailed(BackupSnackType.formatError);
  }
  return _PreparedRestoreReady(path, null);
}

Future<void> _rollbackDatabaseRestore({
  required SQLProvider sqlProvider,
  required String dbPath,
  required File incomingFile,
  required File rollbackFile,
}) async {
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
}
