import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/util/backup_crypto.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

class _NoopRateFetcher implements CurrencyRateFetcher {
  @override
  Future<CurrencyRatesFetchResult> fetch(CurrencyRateSource source) async {
    throw const CurrencyRateFetchException('Offline in test');
  }
}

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
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sqlProvider.init();
    container = ProviderContainer(
      overrides: [
        sqlProviderProvider.overrideWithValue(sqlProvider),
        currencyRateFetcherProvider.overrideWithValue(_NoopRateFetcher()),
      ],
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
    final futureProvider = SQLProvider(
      encrypt: false,
      databasePath: futureDbPath,
    );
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
    final emptyProvider = SQLProvider(
      encrypt: false,
      databasePath: emptyWalletsDbPath,
    );
    await emptyProvider.init();
    await emptyProvider.database.execute('DELETE FROM wallets');
    await emptyProvider.close();

    final isValid = await SQLProvider.validateBackupDatabase(
      emptyWalletsDbPath,
    );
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
    expect(
      (await sqlProvider.transactions.selectByWalletId(walletId)).length,
      2,
    );

    final ok = await container
        .read(backupNotifierProvider.notifier)
        .restoreFromPath(backupPath);

    expect(ok, isTrue);
    final restored = await sqlProvider.transactions.selectByWalletId(walletId);
    expect(restored.length, 1);
    expect(restored.single.description, 'from backup');
    expect(File('${sqlProvider.databasePath}.rollback').existsSync(), isFalse);
  });

  test('restoreFromPath restores password-encrypted v2 backup', () async {
    final walletId = (await sqlProvider.wallets.selectAll()).first.id;
    await sqlProvider.transactions.add(
      value: Transaction(
        walletId: walletId,
        amount: -250,
        category: FinanceCategories.foodAndDrinks,
        createdAt: DateTime(2025, 2, 1),
        description: 'encrypted backup tx',
      ),
    );
    final snapshotPath = await sqlProvider.createBackupSnapshot();
    final encryptedBytes = await BackupCrypto().encrypt(
      await File(snapshotPath).readAsBytes(),
      passphrase: 'my-secret-password',
    );
    final pecuniaPath = '${tempDir.path}/portable.pecunia';
    await File(pecuniaPath).writeAsBytes(encryptedBytes, flush: true);

    await sqlProvider.transactions.add(
      value: Transaction(
        walletId: walletId,
        amount: -10,
        category: FinanceCategories.transport,
        createdAt: DateTime(2025, 2, 2),
        description: 'extra',
      ),
    );

    final wrongOk = await container
        .read(backupNotifierProvider.notifier)
        .restoreFromPath(pecuniaPath, onPasswordRequired: () async => 'wrong');
    expect(wrongOk, isFalse);
    expect(
      container.read(backupNotifierProvider).snackType,
      BackupSnackType.wrongPassword,
    );

    final ok = await container
        .read(backupNotifierProvider.notifier)
        .restoreFromPath(
          pecuniaPath,
          onPasswordRequired: () async => 'my-secret-password',
        );
    expect(ok, isTrue);

    final restored = await sqlProvider.transactions.selectByWalletId(walletId);
    expect(restored, hasLength(1));
    expect(restored.single.description, 'encrypted backup tx');
  });

  test(
    'restoreFromPath preserves budgets, recurring rules, and currency rates',
    () async {
      final walletId = (await sqlProvider.wallets.selectAll()).first.id;
      await container
          .read(budgetNotifierProvider.notifier)
          .setBudget(FinanceCategories.foodAndDrinks.id, 1500);
      await container
          .read(recurringNotifierProvider.notifier)
          .addRule(
            RecurringRule(
              id: 'rule-1',
              walletId: walletId,
              amount: -19.99,
              categoryId: FinanceCategories.housing.id,
              description: 'Streaming',
              frequency: RecurringFrequency.monthly,
              nextRunDate: DateTime(2026, 5, 1),
            ),
          );
      await container
          .read(currencyRateNotifierProvider.notifier)
          .setDirectRate('EUR', 'USD', 1.12);

      final snapshotPath = await sqlProvider.createBackupSnapshot();

      // Clear current data
      await container
          .read(budgetNotifierProvider.notifier)
          .setBudget(FinanceCategories.foodAndDrinks.id, null);
      await container
          .read(recurringNotifierProvider.notifier)
          .removeRule('rule-1');
      await container
          .read(currencyRateNotifierProvider.notifier)
          .resetAllRates();

      expect(container.read(budgetNotifierProvider), isEmpty);
      expect(container.read(recurringNotifierProvider), isEmpty);
      expect(container.read(currencyRateNotifierProvider), isEmpty);

      final ok = await container
          .read(backupNotifierProvider.notifier)
          .restoreFromPath(snapshotPath);
      expect(ok, isTrue);

      expect(
        container.read(
          budgetNotifierProvider,
        )[FinanceCategories.foodAndDrinks.id],
        1500,
      );
      expect(container.read(recurringNotifierProvider), hasLength(1));
      expect(
        container.read(recurringNotifierProvider).single.description,
        'Streaming',
      );
      expect(container.read(currencyRateNotifierProvider)['EUR_USD'], 1.12);
    },
  );
}
