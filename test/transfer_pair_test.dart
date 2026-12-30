import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transfer/transfer_arguments.dart';
import 'package:pecunia/screen/transfer/transfer_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('migration v7 transfer backfill', () {
    test(
      'adds transfer_group_id and pairs only unambiguous legacy transfers',
      () async {
        final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
        addTearDown(db.close);
        await db.execute(
          'CREATE TABLE wallets (_id INTEGER PRIMARY KEY, name TEXT NOT NULL, currency TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE transactions ('
          '_id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'wallet_id INTEGER NOT NULL, '
          'amount DOUBLE NOT NULL, '
          'category_id INTEGER NOT NULL, '
          'subcategory_id INTEGER, '
          'created_at TEXT NOT NULL, '
          'description TEXT NOT NULL)',
        );
        await db.insert('wallets', {'_id': 1, 'name': 'A', 'currency': 'USD'});
        await db.insert('wallets', {'_id': 2, 'name': 'B', 'currency': 'USD'});

        final transferId = FinanceCategories.transfer.id;
        Future<void> insertTx(
          int walletId,
          double amount,
          int categoryId,
          String description,
          String createdAt,
        ) => db.insert('transactions', {
          'wallet_id': walletId,
          'amount': amount,
          'category_id': categoryId,
          'created_at': createdAt,
          'description': description,
        });

        // Clean pair: same description and second, opposite signs, 2 wallets.
        await insertTx(
          1,
          -100,
          transferId,
          'Transfer A to B',
          '2026-01-01T10:00:00',
        );
        await insertTx(
          2,
          100,
          transferId,
          'Transfer A to B',
          '2026-01-01T10:00:00',
        );
        // Orphan: counterpart already deleted.
        await insertTx(1, -5, transferId, 'Solo', '2026-01-02T10:00:00');
        // Ambiguous: three rows share description and second.
        await insertTx(1, -10, transferId, 'Triple', '2026-01-03T10:00:00');
        await insertTx(2, 10, transferId, 'Triple', '2026-01-03T10:00:00');
        await insertTx(1, 10, transferId, 'Triple', '2026-01-03T10:00:00');
        // Not a transfer category.
        await insertTx(
          1,
          -20,
          FinanceCategories.foodAndDrinks.id,
          'Food',
          '2026-01-04T10:00:00',
        );
        await insertTx(
          2,
          20,
          FinanceCategories.foodAndDrinks.id,
          'Food',
          '2026-01-04T10:00:00',
        );
        // Same description but different dates.
        await insertTx(1, -7, transferId, 'Split', '2026-01-05T10:00:00');
        await insertTx(2, 7, transferId, 'Split', '2026-01-06T10:00:00');

        await SqlMigrations.onUpgrade(db, 6, 7);

        final rows = await db.query('transactions', orderBy: '_id ASC');
        expect(rows[0]['transfer_group_id'], rows[0]['_id']);
        expect(rows[1]['transfer_group_id'], rows[0]['_id']);
        for (final row in rows.skip(2)) {
          expect(row['transfer_group_id'], isNull, reason: 'row ${row['_id']}');
        }

        // Idempotent: a second run must not change anything.
        await SqlMigrations.backfillTransferGroups(db);
        final again = await db.query('transactions', orderBy: '_id ASC');
        expect(
          again.map((r) => r['transfer_group_id']).toList(),
          rows.map((r) => r['transfer_group_id']).toList(),
        );
      },
    );
  });

  group('transfer pair operations', () {
    late Directory tempDir;
    late SQLProvider sql;
    late ProviderContainer container;
    late int fromWalletId;
    late int toWalletId;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_pair_test_');
      sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );
      fromWalletId = (await sql.wallets.selectAll()).first.id;
      toWalletId = await sql.wallets.add(
        value: Wallet.empty().copyWith(name: 'Second'),
      );
      await container
          .read(transactionNotifierProvider.notifier)
          .changeWallet(fromWalletId);
    });

    tearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    Transaction leg(int walletId, double amount) => Transaction(
      walletId: walletId,
      amount: amount,
      category: FinanceCategories.transfer,
      createdAt: DateTime(2026, 3, 1, 12),
      description: 'Test transfer',
    );

    test('addTransferSQL links both legs with one group id', () async {
      final notifier = container.read(transactionNotifierProvider.notifier);
      await notifier.addTransferSQL(
        leg(fromWalletId, -100),
        leg(toWalletId, 100),
      );

      final from = (await sql.transactions.selectByWalletId(fromWalletId))
          .single;
      final to = (await sql.transactions.selectByWalletId(toWalletId)).single;
      expect(from.transferGroupId, isNotNull);
      expect(to.transferGroupId, from.transferGroupId);
      expect(
        await sql.transactions.selectByTransferGroupId(from.transferGroupId!),
        hasLength(2),
      );
    });

    test(
      'deleteSQL removes the whole pair and restoreTransactions brings it back',
      () async {
        final notifier = container.read(transactionNotifierProvider.notifier);
        await notifier.addTransferSQL(
          leg(fromWalletId, -100),
          leg(toWalletId, 100),
        );
        final from = (await sql.transactions.selectByWalletId(fromWalletId))
            .single;
        final groupId = from.transferGroupId!;

        final deleted = await notifier.deleteSQL(from.id);
        expect(deleted, hasLength(2));
        expect(await sql.transactions.selectByWalletId(fromWalletId), isEmpty);
        expect(await sql.transactions.selectByWalletId(toWalletId), isEmpty);

        final restoredIds = await notifier.restoreTransactions(deleted);
        expect(restoredIds, hasLength(2));
        final restored = await sql.transactions.selectByTransferGroupId(
          groupId,
        );
        expect(restored, hasLength(2));
        expect(restored.map((t) => t.id).toSet(), restoredIds.toSet());
        expect(restored.every((t) => t.transferGroupId == groupId), isTrue);
      },
    );

    test('updateTransferSQL updates both legs keeping ids and group', () async {
      final notifier = container.read(transactionNotifierProvider.notifier);
      await notifier.addTransferSQL(
        leg(fromWalletId, -100),
        leg(toWalletId, 100),
      );
      final from = (await sql.transactions.selectByWalletId(fromWalletId))
          .single;
      final to = (await sql.transactions.selectByWalletId(toWalletId)).single;

      final newDate = DateTime(2026, 3, 2, 9);
      await notifier.updateTransferSQL(
        from.copyWith(amount: -200, createdAt: newDate, description: 'edited'),
        to.copyWith(amount: 200, createdAt: newDate, description: 'edited'),
      );

      final updatedFrom = (await sql.transactions.selectByWalletId(
        fromWalletId,
      )).single;
      final updatedTo = (await sql.transactions.selectByWalletId(toWalletId))
          .single;
      expect(updatedFrom.id, from.id);
      expect(updatedTo.id, to.id);
      expect(updatedFrom.amount, -200);
      expect(updatedTo.amount, 200);
      expect(updatedFrom.description, 'edited');
      expect(updatedTo.description, 'edited');
      expect(updatedFrom.createdAt, newDate);
      expect(updatedTo.createdAt, newDate);
      expect(updatedFrom.transferGroupId, from.transferGroupId);
      expect(updatedTo.transferGroupId, from.transferGroupId);
      expect(container.read(transactionNotifierProvider).error, isNull);
    });

    test('deleteSQL of a regular transaction deletes only that row', () async {
      final notifier = container.read(transactionNotifierProvider.notifier);
      final id = await sql.transactions.add(
        value: Transaction(
          walletId: fromWalletId,
          amount: -10,
          category: FinanceCategories.foodAndDrinks,
          createdAt: DateTime(2026, 3, 1),
          description: 'coffee',
        ),
      );
      final deleted = await notifier.deleteSQL(id);
      expect(deleted, hasLength(1));
      expect(await sql.transactions.selectByWalletId(fromWalletId), isEmpty);
    });
  });

  group('TransferScreen edit mode', () {
    late Directory tempDir;
    late SQLProvider sql;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_pair_ui_');
      sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
    });

    tearDown(() async {
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    Widget buildApp(ProviderContainer container, TransferArguments args) {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      context.push(AppRoute.transfer.path, extra: args),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: AppRoute.transfer.path,
            builder: (_, state) => TransferScreen(
              args: state.extra is TransferArguments
                  ? state.extra as TransferArguments
                  : null,
            ),
          ),
        ],
      );
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
        ),
      );
    }

    Future<(Transaction, Transaction, ProviderContainer)> setupPair(
      WidgetTester tester,
    ) async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );
      addTearDown(container.dispose);
      final (from, to) = (await tester.runAsync(() async {
        await container
            .read(walletNotifierProvider.notifier)
            .addSQL(Wallet.empty().copyWith(name: 'Second'));
        final wallets = await sql.wallets.selectAll();
        final fromWallet = wallets.first;
        final toWallet = wallets.firstWhere((w) => w.id != fromWallet.id);
        await container
            .read(transactionNotifierProvider.notifier)
            .changeWallet(fromWallet.id);
        await container
            .read(transactionNotifierProvider.notifier)
            .addTransferSQL(
              Transaction(
                walletId: fromWallet.id,
                amount: -150,
                category: FinanceCategories.transfer,
                createdAt: DateTime(2026, 3, 1, 12),
                description: 'Test transfer',
              ),
              Transaction(
                walletId: toWallet.id,
                amount: 150,
                category: FinanceCategories.transfer,
                createdAt: DateTime(2026, 3, 1, 12),
                description: 'Test transfer',
              ),
            );
        final fromTx = (await sql.transactions.selectByWalletId(fromWallet.id))
            .single;
        final toTx = (await sql.transactions.selectByWalletId(toWallet.id))
            .single;
        return (fromTx, toTx);
      }))!;
      return (from, to, container);
    }

    Future<void> waitForTransferPop(WidgetTester tester) async {
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        if (find.byType(TransferScreen).evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();
    }

    testWidgets('prefills the pair and saves both legs on Done', (
      tester,
    ) async {
      final (from, to, container) = await setupPair(tester);
      await tester.pumpWidget(
        buildApp(container, TransferArguments(from: from, to: to)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(TransferScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, '150'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Test transfer'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, '150'), '200');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await waitForTransferPop(tester);
      expect(find.byType(TransferScreen), findsNothing);

      final (updatedFrom, updatedTo) = (await tester.runAsync(() async {
        final f = (await sql.transactions.selectByWalletId(from.walletId))
            .single;
        final t = (await sql.transactions.selectByWalletId(to.walletId)).single;
        return (f, t);
      }))!;
      expect(updatedFrom.id, from.id);
      expect(updatedTo.id, to.id);
      expect(updatedFrom.amount, -200);
      expect(updatedTo.amount, 200);
      expect(updatedFrom.transferGroupId, from.transferGroupId);
      expect(updatedTo.transferGroupId, from.transferGroupId);
      expect(updatedFrom.description, 'Test transfer');
      expect(updatedTo.description, 'Test transfer');
    });

    testWidgets('deletes the whole pair and Undo restores both legs', (
      tester,
    ) async {
      final (from, to, container) = await setupPair(tester);
      await tester.pumpWidget(
        buildApp(container, TransferArguments(from: from, to: to)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await waitForTransferPop(tester);
      expect(find.byType(TransferScreen), findsNothing);

      final afterDelete = (await tester.runAsync(() async {
        final f = await sql.transactions.selectByWalletId(from.walletId);
        final t = await sql.transactions.selectByWalletId(to.walletId);
        return (f, t);
      }))!;
      expect(afterDelete.$1, isEmpty);
      expect(afterDelete.$2, isEmpty);

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      final restored = await tester.runAsync(
        () => sql.transactions.selectByTransferGroupId(from.transferGroupId!),
      );
      expect(restored, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  });
}
