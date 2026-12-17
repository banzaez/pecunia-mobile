import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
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
    tempDir = await Directory.systemTemp.createTemp('pecunia_tran_notifier_');
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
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

  test('deleteSQL updates analyticsTotal and revision even for transactions beyond first page', () async {
    final walletId = (await sqlProvider.wallets.selectAll()).first.id;
    final baseDate = DateTime.now();

    // Insert 55 transactions so the oldest ones fall outside pageSize (50).
    final batch = List.generate(
      55,
      (i) => Transaction(
        walletId: walletId,
        amount: -10,
        category: FinanceCategories.foodAndDrinks,
        createdAt: baseDate.subtract(Duration(minutes: i)),
        description: 'item $i',
      ),
    );
    await sqlProvider.transactions.addBatch(values: batch);

    final notifier = container.read(transactionNotifierProvider.notifier);
    await notifier.changeWallet(walletId);

    final initialState = container.read(transactionNotifierProvider);
    expect(initialState.transactions.length, TransactionState.pageSize);
    expect(initialState.analyticsTotal.total, -550);

    // Find the oldest transaction (outside the loaded 50 items).
    final all = await sqlProvider.transactions.selectByWalletId(walletId);
    final oldest = all.last;
    expect(initialState.transactions.any((t) => t.id == oldest.id), isFalse);

    final prevRevision = initialState.revision;
    await notifier.deleteSQL(oldest.id);

    final updatedState = container.read(transactionNotifierProvider);
    expect(updatedState.analyticsTotal.total, -540);
    expect(updatedState.revision, greaterThan(prevRevision));
  });

  test(
    'addSQL does not mutate input Transaction walletId when walletId is 0',
    () async {
      final walletId = (await sqlProvider.wallets.selectAll()).first.id;
      final notifier = container.read(transactionNotifierProvider.notifier);
      await notifier.changeWallet(walletId);

      final tx = Transaction(
        walletId: 0,
        amount: -25,
        category: FinanceCategories.foodAndDrinks,
        createdAt: DateTime.now(),
        description: 'coffee',
      );

      await notifier.addSQL(tx);
      expect(tx.walletId, 0);
      expect(
        container
            .read(transactionNotifierProvider)
            .transactions
            .single
            .walletId,
        walletId,
      );
    },
  );
}
