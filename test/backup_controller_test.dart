import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_backup_test_');
    sqlProvider = SQLProvider(encrypt: false, databasePath: '${tempDir.path}/pecunia.db');
    await sqlProvider.init();
    container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
  });

  tearDown(() async {
    container.dispose();
    await sqlProvider.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('validateBackupDatabase rejects db with newer user_version', () async {
    final futureDbPath = '${tempDir.path}/future.db';
    final futureProvider = SQLProvider(encrypt: false, databasePath: futureDbPath);
    await futureProvider.init();
    await futureProvider.database.execute(
      'PRAGMA user_version = ${SqlMigrations.currentVersion + 1}',
    );
    await futureProvider.close();

    final isValid = await SQLProvider.validateBackupDatabase(futureDbPath);
    expect(isValid, isFalse);
  });

  test('validateBackupDatabase rejects db with empty wallets table', () async {
    final emptyWalletsDbPath = '${tempDir.path}/empty_wallets.db';
    final emptyProvider = SQLProvider(encrypt: false, databasePath: emptyWalletsDbPath);
    await emptyProvider.init();
    await emptyProvider.database.execute('DELETE FROM wallets');
    await emptyProvider.close();

    final isValid = await SQLProvider.validateBackupDatabase(emptyWalletsDbPath);
    expect(isValid, isFalse);
  });

  test('restoreFromPath restores valid backup database', () async {
    final walletId = (await sqlProvider.wallets.selectAll()).first.id;
    await sqlProvider.transactions.add(
      value: Transaction(
        walletId: walletId,
        amount: -100,
        category: FinanceCategories.foodAndDrinks,
        createdAt: DateTime(2025, 1, 10),
        description: 'from backup',
      ),
    );
    final backupPath = await sqlProvider.createBackupSnapshot();

    // Mutate current DB after snapshot
    await sqlProvider.transactions.add(
      value: Transaction(
        walletId: walletId,
        amount: -50,
        category: FinanceCategories.transport,
        createdAt: DateTime(2025, 1, 11),
        description: 'after backup',
      ),
    );
    expect((await sqlProvider.transactions.selectByWalletId(walletId)).length, 2);

    final ok = await container
        .read(backupNotifierProvider.notifier)
        .restoreFromPath(backupPath);

    expect(ok, isTrue);
    final restored = await sqlProvider.transactions.selectByWalletId(walletId);
    expect(restored.length, 1);
    expect(restored.single.description, 'from backup');
    expect(File('${sqlProvider.databasePath}.rollback').existsSync(), isFalse);
  });
}
