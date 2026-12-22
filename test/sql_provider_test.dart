import 'package:pecunia/models/transaction_type.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late SQLProvider sqlProvider;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pecunia_sql_provider_test_',
    );
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sqlProvider.init();
  });

  tearDown(() async {
    await sqlProvider.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'wallet search pages same-date rows and filters before limiting',
    () async {
      final wallet = (await sqlProvider.wallets.selectAll()).first.id;
      final sql = sqlProvider.transactions;
      await sql.addBatch(
        values: [
          for (var i = 0; i < 152; i++)
            Transaction(
              walletId: wallet,
              amount: i == 0 ? 1234.5 : -1234.5,
              category: FinanceCategories.salary,
              createdAt: DateTime(2026),
              description: 'sample',
            ),
        ],
      );
      final page = await sql.searchByWalletId(wallet, '1 234,50');
      expect(page, hasLength(150));
      final next = await sql.searchByWalletId(
        wallet,
        '1 234,50',
        before: page.last,
      );
      expect(next, hasLength(2));
      expect([...page, ...next].map((tx) => tx.id).toSet(), hasLength(152));
      expect(
        (await sql.searchByWalletId(
          wallet,
          '1234,50',
          type: TransactionType.income,
        )).single.amount,
        1234.5,
      );
      expect(
        await sql.searchByWalletId(
          wallet,
          '-1234.5',
          type: TransactionType.income,
        ),
        isEmpty,
      );
    },
  );

  test('init creates default wallet', () async {
    final wallets = await sqlProvider.wallets.selectAll();
    expect(wallets, hasLength(1));
    expect(wallets.first.id, greaterThan(0));
  });

  test('selectByWalletId supports pagination', () async {
    final walletId = (await sqlProvider.wallets.selectAll()).first.id;

    for (var i = 0; i < 55; i++) {
      await sqlProvider.transactions.add(
        value: Transaction(
          walletId: walletId,
          amount: i.toDouble(),
          category: FinanceCategories.salary,
          createdAt: DateTime(2024, 1, 1, 12, i % 60),
          description: 'tx $i',
        ),
      );
    }

    final firstPage = await sqlProvider.transactions.selectByWalletId(
      walletId,
      limit: 50,
      offset: 0,
    );
    final secondPage = await sqlProvider.transactions.selectByWalletId(
      walletId,
      limit: 50,
      offset: 50,
    );
    final total = await sqlProvider.transactions.countByWalletId(walletId);

    expect(firstPage, hasLength(50));
    expect(secondPage, hasLength(5));
    expect(total, 55);
  });

  test('addBatch inserts transfer atomically', () async {
    final wallets = await sqlProvider.wallets.selectAll();
    final walletId = wallets.first.id;

    final from = Transaction(
      walletId: walletId,
      amount: -100,
      category: FinanceCategories.transfer,
      createdAt: DateTime.now(),
      description: 'transfer out',
    );
    final to = Transaction(
      walletId: walletId,
      amount: 100,
      category: FinanceCategories.transfer,
      createdAt: DateTime.now(),
      description: 'transfer in',
    );

    await sqlProvider.transactions.addBatch(values: [from, to]);

    final list = await sqlProvider.transactions.selectByWalletId(walletId);
    expect(list, hasLength(2));
    expect(list.map((e) => e.amount).toList()..sort(), [-100.0, 100.0]);
  });

  test('createBackupSnapshot produces valid sqlite file', () async {
    final backupPath = await sqlProvider.createBackupSnapshot();
    addTearDown(() => File(backupPath).deleteSync());

    final file = File(backupPath);
    expect(await file.exists(), isTrue);

    final bytes = await file.openRead(0, 16).first;
    final header = String.fromCharCodes(bytes);
    expect(header.startsWith('SQLite format 3'), isTrue);
    expect(await SQLProvider.validateBackupDatabase(backupPath), isTrue);
  });

  test(
    'validateBackupDatabase rejects sqlite db without pecunia tables',
    () async {
      final foreignPath = '${tempDir.path}/foreign.db';
      final db = await databaseFactory.openDatabase(foreignPath);
      await db.execute('CREATE TABLE other (id INTEGER PRIMARY KEY)');
      await db.close();

      expect(await SQLProvider.validateBackupDatabase(foreignPath), isFalse);
    },
  );

  test(
    'validateBackupDatabase rejects v3 db missing categories table',
    () async {
      final brokenPath = '${tempDir.path}/broken_v3.db';
      final brokenProvider = SQLProvider(
        encrypt: false,
        databasePath: brokenPath,
      );
      await brokenProvider.init();
      await brokenProvider.database.execute('DROP TABLE categories');
      await brokenProvider.close();

      expect(await SQLProvider.validateBackupDatabase(brokenPath), isFalse);
    },
  );

  test(
    'validateBackupDatabase rejects v9+ db missing loans table',
    () async {
      final brokenPath = '${tempDir.path}/broken_v9.db';
      final brokenProvider = SQLProvider(
        encrypt: false,
        databasePath: brokenPath,
      );
      await brokenProvider.init();
      await brokenProvider.database.execute('DROP TABLE loan_payments');
      await brokenProvider.database.execute('DROP TABLE loans');
      await brokenProvider.close();

      expect(await SQLProvider.validateBackupDatabase(brokenPath), isFalse);
    },
  );

  test(
    'availableMonths and availableDays return sorted distinct dates',
    () async {
      final walletId = (await sqlProvider.wallets.selectAll()).first.id;
      await sqlProvider.transactions.addBatch(
        values: [
          Transaction(
            walletId: walletId,
            amount: -10,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2025, 3, 15, 10, 0),
            description: 'a',
          ),
          Transaction(
            walletId: walletId,
            amount: -20,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2025, 3, 5, 12, 0),
            description: 'b',
          ),
          Transaction(
            walletId: walletId,
            amount: -30,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2025, 11, 1, 9, 0),
            description: 'c',
          ),
        ],
      );

      expect(await sqlProvider.transactions.availableYears(walletId), [2025]);
      expect(await sqlProvider.transactions.availableMonths(walletId, 2025), [
        3,
        11,
      ]);
      expect(await sqlProvider.transactions.availableDays(walletId, 2025, 3), [
        5,
        15,
      ]);
    },
  );

  test(
    'init recovers when existing database has user_version reset to 0',
    () async {
      await sqlProvider.database.execute('PRAGMA user_version = 0');
      final dbPath = sqlProvider.databasePath;
      await sqlProvider.close();

      final reopened = SQLProvider(encrypt: false, databasePath: dbPath);
      await reopened.init();
      addTearDown(reopened.close);

      final wallets = await reopened.wallets.selectAll();
      expect(wallets, hasLength(1));

      final versionRows = await reopened.database.rawQuery(
        'PRAGMA user_version',
      );
      expect(versionRows.first.values.first, greaterThan(0));
    },
  );

  test('onUpgrade from v1 creates idx_transactions_created_at index', () async {
    await sqlProvider.database.execute(
      'DROP INDEX IF EXISTS idx_transactions_created_at',
    );
    await sqlProvider.database.execute('PRAGMA user_version = 1');
    final dbPath = sqlProvider.databasePath;
    await sqlProvider.close();

    final reopened = SQLProvider(encrypt: false, databasePath: dbPath);
    await reopened.init();
    addTearDown(reopened.close);

    final indexes = await reopened.database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_transactions_created_at'",
    );
    expect(indexes, hasLength(1));
  });
}
