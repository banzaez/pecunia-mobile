import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/data/sql/sql_table_shopping_lists.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/lists/lists_screen.dart';
import 'package:pecunia/screen/lists/shopping_list_detail_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('hero limit metric', () {
    ShoppingList list({double total = 0, double checked = 0, double? limit}) =>
        ShoppingList(
          title: 'L',
          budgetLimit: limit,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          totalAmount: total,
          checkedAmount: checked,
          checkedCount: checked > 0 ? 1 : 0,
        );

    test('follows purchased amount once anything is bought', () {
      final l = list(total: 150, checked: 40, limit: 100);
      expect(l.heroAmount, 40);
      expect(l.isHeroExceeded, isFalse);
      expect(l.isLimitExceeded, isTrue);
      expect(l.isHeroWarning, isFalse);
      expect(l.heroProgress, closeTo(0.4, 1e-9));
    });

    test('falls back to planned total when nothing is bought', () {
      final l = list(total: 120, limit: 100);
      expect(l.heroAmount, 120);
      expect(l.isHeroExceeded, isTrue);
      expect(l.heroLimitOverage, closeTo(20, 1e-9));
    });

    test('warns at 80% of the hero metric', () {
      final l = list(total: 200, checked: 85, limit: 100);
      expect(l.isHeroWarning, isTrue);
      expect(l.isHeroExceeded, isFalse);
      expect(l.heroLimitRemaining, closeTo(15, 1e-9));
    });
  });

  group('data layer', () {
    late Directory tempDir;
    late SQLProvider sql;
    late ProviderContainer container;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_shop_ux_');
      sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );
    });

    tearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('migration v8 adds unit column and unit round-trips', () async {
      final info = await sql.database.rawQuery(
        'PRAGMA table_info(${SQLTableShoppingLists.itemsTableName})',
      );
      expect(info.any((r) => r['name'] == 'unit'), isTrue);

      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final listId = (await notifier.createList(title: 'Units'))!;
      await notifier.addItem(
        listId: listId,
        name: 'Apples',
        price: 3,
        quantity: 2,
        unit: ShoppingItemUnit.kg,
      );
      final items = await sql.shoppingLists.selectItems(listId);
      expect(items.single.unit, ShoppingItemUnit.kg);
      expect(items.single.quantity, 2);

      final copyId = (await notifier.duplicateList(listId, newTitle: 'Copy'))!;
      final copied = await sql.shoppingLists.selectItems(copyId);
      expect(copied.single.unit, ShoppingItemUnit.kg);
    });

    test('reorderItems persists the new order', () async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final listId = (await notifier.createList(title: 'Order'))!;
      await notifier.addItem(listId: listId, name: 'A');
      await notifier.addItem(listId: listId, name: 'B');
      await notifier.addItem(listId: listId, name: 'C');
      final items = await sql.shoppingLists.selectItems(listId);
      final ids = items.map((i) => i.id).toList();

      await notifier.reorderItems(listId, [ids[2], ids[0], ids[1]]);

      final reordered = await sql.shoppingLists.selectItems(listId);
      expect(reordered.map((i) => i.name).toList(), ['C', 'A', 'B']);
    });

    test(
      'deleteCheckedItems returns rows and restoreItems brings them back',
      () async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final listId = (await notifier.createList(title: 'Checked'))!;
        await notifier.addItem(listId: listId, name: 'Milk', price: 2);
        await notifier.addItem(listId: listId, name: 'Bread', price: 1);
        final items = await sql.shoppingLists.selectItems(listId);
        await notifier.toggleItem(items.first);

        final deleted = await notifier.deleteCheckedItems(listId);
        expect(deleted, hasLength(1));
        expect(deleted.single.name, 'Milk');
        expect(deleted.single.isChecked, isTrue);
        expect(await sql.shoppingLists.selectItems(listId), hasLength(1));

        expect(await notifier.restoreItems(deleted), isTrue);
        final restored = await sql.shoppingLists.selectItems(listId);
        expect(restored, hasLength(2));
        expect(restored.where((i) => i.isChecked).single.name, 'Milk');
      },
    );

    test(
      'deleteList returns a snapshot and restoreList recreates it',
      () async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final listId = (await notifier.createList(title: 'Doomed'))!;
        await notifier.addItem(listId: listId, name: 'Eggs', price: 4);

        final deleted = await notifier.deleteList(listId);
        expect(deleted, isNotNull);
        expect(deleted!.$1.title, 'Doomed');
        expect(deleted.$2, hasLength(1));
        expect(await sql.shoppingLists.selectById(listId), isNull);

        final newId = await notifier.restoreList(deleted.$1, deleted.$2);
        expect(newId, isNotNull);
        expect(newId, isNot(listId));
        final restored = await sql.shoppingLists.selectById(newId!);
        expect(restored!.title, 'Doomed');
        final items = await sql.shoppingLists.selectItems(newId);
        expect(items.single.name, 'Eggs');
      },
    );

    test(
      'restoreList drops a link to a transaction deleted meanwhile',
      () async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final walletId = (await sql.wallets.selectAll()).first.id;
        final listId = (await notifier.createList(title: 'Linked'))!;
        final txId = await sql.transactions.add(
          value: Transaction(
            walletId: walletId,
            amount: -10,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime(2026, 3, 1),
            description: 'expense',
          ),
        );
        await notifier.linkTransaction(listId, txId);

        final deleted = await notifier.deleteList(listId);
        await sql.transactions.delete(id: txId);
        final newId = await notifier.restoreList(deleted!.$1, deleted.$2);

        final restored = await sql.shoppingLists.selectById(newId!);
        expect(restored!.linkedTransactionId, isNull);
      },
    );
  });

  group('widget UX', () {
    late Directory tempDir;
    late SQLProvider sqlProvider;
    late ProviderContainer container;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_shop_ux_ui_');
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

    Future<void> flushDb(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> waitUntil(
      WidgetTester tester,
      bool Function() condition, {
      Duration timeout = const Duration(seconds: 5),
    }) async {
      final deadline = DateTime.now().add(timeout);
      while (!condition()) {
        if (DateTime.now().isAfter(deadline)) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
      }
    }

    Widget wrapWithRouter(Widget child) {
      final router = GoRouter(
        initialLocation: '/',
        routes: [GoRoute(path: '/', builder: (_, _) => child)],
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

    testWidgets('ListsScreen search filters lists by title', (tester) async {
      await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        await notifier.createList(title: 'Groceries');
        await notifier.createList(title: 'Hardware store');
      });

      await tester.pumpWidget(wrapWithRouter(const ListsScreen()));
      await flushDb(tester);

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Hardware store'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'hard');
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsNothing);
      expect(find.text('Hardware store'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
    });

    testWidgets('unbound list shows amounts without a currency symbol', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final id = (await notifier.createList(title: 'No wallet'))!;
        await notifier.addItem(listId: id, name: 'Milk', price: 12);
      });

      await tester.pumpWidget(wrapWithRouter(const ListsScreen()));
      await flushDb(tester);

      expect(find.text('Total · 12.00'), findsOneWidget);
      expect(find.textContaining(r'$'), findsNothing);
    });

    testWidgets('quick-add supports units and row shows them', (tester) async {
      final listId = await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        return (await notifier.createList(title: 'Units'))!;
      });

      await tester.pumpWidget(
        wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
      );
      await flushDb(tester);

      await tester.tap(find.text('pcs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('kg').last);
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Apples');
      await tester.enterText(fields.at(1), '2');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
      await waitUntil(
        tester,
        () =>
            (container
                        .read(shoppingListNotifierProvider)
                        .itemsByListId[listId] ??
                    const [])
                .isNotEmpty,
      );

      expect(find.text('×2 kg'), findsOneWidget);
      expect(find.text('pcs'), findsOneWidget);
      final items = container
          .read(shoppingListNotifierProvider)
          .itemsByListId[listId]!;
      expect(items.single.unit, ShoppingItemUnit.kg);
    });

    testWidgets('clear bought offers Undo that restores checked items', (
      tester,
    ) async {
      final listId = await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final id = (await notifier.createList(title: 'Clear'))!;
        await notifier.addItem(listId: id, name: 'Milk', price: 2);
        await notifier.addItem(listId: id, name: 'Bread', price: 1);
        final items = await sqlProvider.shoppingLists.selectItems(id);
        await notifier.toggleItem(items.first);
        return id;
      });

      await tester.pumpWidget(
        wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
      );
      await flushDb(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear bought'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await flushDb(tester);

      expect(find.text('Milk'), findsNothing);
      expect(find.text('Bread'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await flushDb(tester);

      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Bought (1)'), findsOneWidget);
    });

    testWidgets('unchecked items expose drag handles and can be reordered', (
      tester,
    ) async {
      final listId = await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final id = (await notifier.createList(title: 'Reorder'))!;
        await notifier.addItem(listId: id, name: 'First');
        await notifier.addItem(listId: id, name: 'Second');
        return id;
      });

      await tester.pumpWidget(
        wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
      );
      await flushDb(tester);

      expect(find.byIcon(Icons.drag_handle_rounded), findsNWidgets(2));

      final handleCenter = tester.getCenter(
        find.byIcon(Icons.drag_handle_rounded).first,
      );
      final gesture = await tester.startGesture(handleCenter);
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 15));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await flushDb(tester);

      final items = await tester.runAsync(
        () => sqlProvider.shoppingLists.selectItems(listId),
      );
      expect(items!.map((i) => i.name).toList(), ['Second', 'First']);
    });
  });
}
