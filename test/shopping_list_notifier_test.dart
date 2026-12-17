import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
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
    tempDir = await Directory.systemTemp.createTemp('pecunia_shop_notifier_');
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

  test(
    'refreshLists loads lists and loadItems tracks loadedItemListIds',
    () async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final listId = await notifier.createList(
        title: 'Groceries',
        budgetLimit: 50,
      );
      expect(listId, isNotNull);

      await notifier.refreshLists();
      await notifier.loadItems(listId!);
      final state = container.read(shoppingListNotifierProvider);
      expect(state.hasLoadedLists, isTrue);
      expect(state.loadedItemListIds.contains(listId), isTrue);
      expect(state.listById(listId)?.title, 'Groceries');
    },
  );

  test('rapid concurrent toggleItem calls preserve both toggles', () async {
    final notifier = container.read(shoppingListNotifierProvider.notifier);
    final listId = (await notifier.createList(title: 'Rapid'))!;
    await notifier.addItem(listId: listId, name: 'Milk', price: 10);
    await notifier.addItem(listId: listId, name: 'Bread', price: 20);

    final items = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[listId]!;
    expect(items.length, 2);

    await Future.wait([
      notifier.toggleItem(items[0]),
      notifier.toggleItem(items[1]),
    ]);

    final updatedList = container
        .read(shoppingListNotifierProvider)
        .listById(listId)!;
    final updatedItems = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[listId]!;
    expect(updatedList.checkedCount, 2);
    expect(updatedList.checkedAmount, 30);
    expect(updatedItems.every((i) => i.isChecked), isTrue);
  });

  test('deleteItem removes synchronously before DB await and restoreItem restores', () async {
    final notifier = container.read(shoppingListNotifierProvider.notifier);
    final listId = (await notifier.createList(title: 'Undo Test'))!;
    await notifier.addItem(
      listId: listId,
      name: 'Apples',
      price: 15,
      quantity: 2,
    );

    final item = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[listId]!
        .single;

    final deleteFuture = notifier.deleteItem(item);
    // Synchronously removed from state immediately (required for Dismissible).
    expect(
      container.read(shoppingListNotifierProvider).itemsByListId[listId],
      isEmpty,
    );
    expect(await deleteFuture, isTrue);

    final restored = await notifier.restoreItem(item);
    expect(restored, isTrue);
    final afterRestore = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[listId]!;
    expect(afterRestore.length, 1);
    expect(afterRestore.single.name, 'Apples');
    expect(afterRestore.single.price, 15);
    expect(afterRestore.single.quantity, 2);
    expect(afterRestore.single.id, isNot(item.id));
  });

  test(
    'updateItem normalizes name, non-positive price, and quantity',
    () async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final listId = (await notifier.createList(title: 'Normalize'))!;
      await notifier.addItem(listId: listId, name: 'Tea', price: 10);

      final item = container
          .read(shoppingListNotifierProvider)
          .itemsByListId[listId]!
          .single;

      final ok = await notifier.updateItem(
        item.copyWith(name: '  Green Tea  ', price: 0, quantity: 0),
      );
      expect(ok, isTrue);
      final updated = container
          .read(shoppingListNotifierProvider)
          .itemsByListId[listId]!
          .single;
      expect(updated.name, 'Green Tea');
      expect(updated.price, isNull);
      expect(updated.quantity, 1.0);
    },
  );

  test(
    'deleting linked transaction or wallet refreshes shopping lists',
    () async {
      final walletNotifier = container.read(walletNotifierProvider.notifier);
      await walletNotifier.refreshWallets();
      await walletNotifier.addSQL(
        Wallet(
          id: 0,
          name: 'Secondary',
          currency: CurrencyService().findByCode('EUR'),
          description: '',
          showBalance: true,
          isRoundUp: false,
        ),
      );
      final wallets = container.read(walletNotifierProvider).wallets;
      final secondaryWallet = wallets.last;

      final txNotifier = container.read(transactionNotifierProvider.notifier);
      await txNotifier.changeWallet(secondaryWallet.id);
      final txId = (await txNotifier.addSQL(
        Transaction(
          walletId: secondaryWallet.id,
          amount: -40,
          category: FinanceCategories.foodAndDrinks,
          createdAt: DateTime.now(),
          description: 'Market',
        ),
      ))!;

      final shopNotifier = container.read(
        shoppingListNotifierProvider.notifier,
      );
      final listId = (await shopNotifier.createList(
        title: 'Market List',
        walletId: secondaryWallet.id,
      ))!;
      await shopNotifier.linkTransaction(listId, txId);
      expect(
        container
            .read(shoppingListNotifierProvider)
            .listById(listId)
            ?.linkedTransactionId,
        txId,
      );

      final removed = await txNotifier.deleteSQL(txId);
      expect(
        container
            .read(shoppingListNotifierProvider)
            .listById(listId)
            ?.linkedTransactionId,
        isNull,
      );

      expect(await txNotifier.restoreTransactions(removed), [txId]);
      expect(
        container
            .read(shoppingListNotifierProvider)
            .listById(listId)
            ?.linkedTransactionId,
        txId,
      );
      late Future<void> Function() undo;
      await walletNotifier.deleteSQL(
        secondaryWallet.id,
        registerUndo: (restore) => undo = restore,
      );
      expect(
        container.read(shoppingListNotifierProvider).listById(listId)?.walletId,
        isNull,
      );
      await undo();
      final list = container
          .read(shoppingListNotifierProvider)
          .listById(listId)!;
      expect(list.walletId, secondaryWallet.id);
      expect(list.linkedTransactionId, txId);
      expect((await sqlProvider.transactions.selectById(txId))?.amount, -40);
    },
  );
}
