import 'package:sqflite_common/sqflite.dart' as common;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as cipher;

/// Opens a database using SQLCipher when [password] is set, otherwise prefers
/// the global `sqflite_common` factory (ffi in unit tests).
Future<Database> openPecuniaDatabase(
  String path, {
  String? password,
  int? version,
  OnDatabaseConfigureFn? onConfigure,
  OnDatabaseCreateFn? onCreate,
  OnDatabaseVersionChangeFn? onUpgrade,
  OnDatabaseOpenFn? onOpen,
  bool readOnly = false,
  bool singleInstance = true,
}) {
  final useCipher = password != null && password.isNotEmpty;
  if (useCipher) {
    return cipher.openDatabase(
      path,
      password: password,
      version: version,
      onConfigure: onConfigure,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
      onOpen: onOpen,
      readOnly: readOnly,
      singleInstance: singleInstance,
    );
  }

  final commonFactory = common.databaseFactoryOrNull;
  if (commonFactory != null) {
    return commonFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: onConfigure,
        onCreate: onCreate,
        onUpgrade: onUpgrade,
        onOpen: onOpen,
        readOnly: readOnly,
        singleInstance: singleInstance,
      ),
    );
  }

  // Device path without encryption should not happen; keep empty-password
  // SQLCipher open as a safe fallback for plaintext files.
  return cipher.openDatabase(
    path,
    password: '',
    version: version,
    onConfigure: onConfigure,
    onCreate: onCreate,
    onUpgrade: onUpgrade,
    onOpen: onOpen,
    readOnly: readOnly,
    singleInstance: singleInstance,
  );
}

Future<Database> openPecuniaReadOnlyDatabase(
  String path, {
  String? password,
}) => openPecuniaDatabase(
      path,
      password: password,
      readOnly: true,
      singleInstance: false,
    );
