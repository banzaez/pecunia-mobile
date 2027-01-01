import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/lists/lists_screen.dart';
import 'package:pecunia/screen/lists/shopping_list_detail_screen.dart';
import 'package:pecunia/screen/lists/widgets/shopping_item_edit_sheet.dart';
import 'package:pecunia/screen/lists/widgets/shopping_quick_add_bar.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_form_sheet.dart';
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
    tempDir = await Directory.systemTemp.createTemp('pecunia_shop_ui_');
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

  testWidgets(
    'Dismissible swipe deletes item without error and Undo restores it',
    (tester) async {
      final listId = await tester.runAsync(() async {
        final notifier = container.read(shoppingListNotifierProvider.notifier);
        final id = (await notifier.createList(title: 'Weekly'))!;
        await notifier.addItem(listId: id, name: 'Milk', price: 12);
        return id;
      });

      await tester.pumpWidget(
        wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
      );
      await flushDb(tester);

      expect(find.text('Milk'), findsOneWidget);

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('Milk'), findsNothing);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await flushDb(tester);

      expect(find.text('Milk'), findsOneWidget);
    },
  );

  testWidgets('Exact budget limit shows Limit reached instead of Over by 0', (
    tester,
  ) async {
    final listId = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(title: 'Exact', budgetLimit: 100))!;
      await notifier.addItem(listId: id, name: 'Cheese', price: 100);
      return id;
    });

    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
    );
    await flushDb(tester);

    expect(find.text('Limit reached'), findsOneWidget);
    expect(find.textContaining('Limit exceeded'), findsNothing);
  });

  testWidgets('Shopping mode checks items by name and hides editing tools', (
    tester,
  ) async {
    final id = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(title: 'Groceries'))!;
      await notifier.addItem(listId: id, name: 'Apples', price: 5);
      return id;
    });
    final cached = container.read(shoppingListNotifierProvider);
    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: id!)),
    );
    await waitUntil(tester, () {
      final refreshed = container.read(shoppingListNotifierProvider);
      return !identical(refreshed.lists, cached.lists) &&
          !identical(refreshed.itemsByListId, cached.itemsByListId);
    });
    await waitUntil(tester, () => find.text('Apples').evaluate().isNotEmpty);
    await tester.tap(find.byTooltip('Shopping mode'));
    await tester.pumpAndSettle();
    expect(find.byType(ShoppingQuickAddBar), findsNothing);
    await tester.tap(find.text('Apples'));
    await waitUntil(
      tester,
      () => find.text('Bought (1)').evaluate().isNotEmpty,
    );
    expect(find.text('Bought (1)'), findsOneWidget);
    await tester.tap(find.byTooltip('Shopping mode'));
    await tester.pumpAndSettle();
    expect(find.byType(ShoppingQuickAddBar), findsOneWidget);
  });

  testWidgets('Unchecked purchases show a projected overrun', (tester) async {
    final listId = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(title: 'Weekly', budgetLimit: 10))!;
      await notifier.addItem(listId: id, name: 'Bread', price: 2);
      await notifier.toggleItem(
        (await sqlProvider.shoppingLists.selectItems(id)).single,
      );
      await notifier.addItem(listId: id, name: 'Fruit', price: 27);
      return id;
    });
    final cached = container.read(shoppingListNotifierProvider);
    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
    );
    await waitUntil(tester, () {
      final refreshed = container.read(shoppingListNotifierProvider);
      return !identical(refreshed.lists, cached.lists) &&
          !identical(refreshed.itemsByListId, cached.itemsByListId);
    });
    await waitUntil(
      tester,
      () =>
          find.textContaining('Projected overrun of 19').evaluate().isNotEmpty,
    );
    expect(find.textContaining('Projected overrun of 19'), findsOneWidget);
    expect(find.textContaining('Limit exceeded'), findsNothing);
  });

  testWidgets('Budget projection includes unchecked items', (tester) async {
    final listId = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(
        title: 'Weekly',
        budgetLimit: 120,
      ))!;
      await notifier.addItem(listId: id, name: 'Bread', price: 49);
      await notifier.toggleItem(
        (await sqlProvider.shoppingLists.selectItems(id)).single,
      );
      await notifier.addItem(listId: id, name: 'Milk', price: 40);
      return id;
    });
    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
    );
    await flushDb(tester);
    expect(find.textContaining('After all purchases · 31'), findsOneWidget);
    expect(find.textContaining('Remaining: 71'), findsNothing);
    expect(find.text('Bread'), findsNothing);
    await tester.ensureVisible(find.text('Bought (1)'));
    await tester.tap(find.text('Bought (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('Archived list shows read-only banner and hides quick-add bar', (
    tester,
  ) async {
    final listId = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(title: 'Old Trip'))!;
      await notifier.addItem(listId: id, name: 'Bread', price: 5);
      await notifier.setArchived(id, true);
      return id;
    });

    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
    );
    await flushDb(tester);

    expect(find.text('Archived list — read-only'), findsOneWidget);
    expect(find.text('Add item...'), findsNothing);
    expect(find.byType(Dismissible), findsNothing);
  });

  testWidgets('Editing an unbound shopping list keeps the wallet optional', (
    tester,
  ) async {
    await tester.runAsync(
      () => container.read(walletNotifierProvider.notifier).refreshWallets(),
    );
    final now = DateTime.now();
    ShoppingListFormResult? result;
    await tester.pumpWidget(
      wrapWithRouter(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showShoppingListFormSheet(
                  context,
                  existing: ShoppingList(
                    title: 'Market',
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('No wallet'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result!.walletId, isNull);
  });

  testWidgets('Quick-add bar supports entering quantity and price directly', (
    tester,
  ) async {
    final listId = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      return (await notifier.createList(title: 'Groceries'))!;
    });

    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: listId!)),
    );
    await flushDb(tester);

    tester.view.physicalSize = const Size(320, 580);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(ShoppingQuickAddBar),
      matching: find.byType(TextField),
    );
    expect(fields, findsOneWidget);
    await tester.tap(fields.first);
    await tester.pumpAndSettle();
    expect(fields, findsNWidgets(3));

    await tester.enterText(fields.at(0), 'Apples');
    await tester.enterText(fields.at(1), '2.5');
    await tester.enterText(fields.at(2), '10');
    await tester.pump();

    expect(find.text('Total: 25.00'), findsOneWidget);
    await tester.enterText(fields.first, 'Milk 2 l 50\nCheese');
    await tester.pumpAndSettle();
    expect(fields, findsOneWidget);
    expect(find.textContaining('No price · 1'), findsOneWidget);
    expect(find.textContaining('100.00'), findsWidgets);
    expect(find.text('Total: 25.00'), findsNothing);
    await tester.enterText(fields.first, 'Apples');
    await tester.pumpAndSettle();
    expect(find.text('Total: 25.00'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
    await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
    await waitUntil(
      tester,
      () =>
          (container.read(shoppingListNotifierProvider).itemsByListId[listId] ??
                  const [])
              .isNotEmpty,
    );

    expect(find.text('Apples'), findsOneWidget);
    expect(find.text('×2.5'), findsOneWidget);
    expect(find.textContaining('25'), findsWidgets);

    final items = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[listId]!;
    expect(items.single.quantity, 2.5);
    expect(items.single.price, 10);
    expect(items.single.lineTotal, 25);

    final qtyField = tester.widget<TextField>(fields.at(1));
    expect(qtyField.controller?.text, '1');
  });

  testWidgets(
    'ShoppingListFormSheet and ShoppingItemEditSheet fit compact 360x480 and validate numbers',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 480));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrapWithRouter(
          Scaffold(
            body: Builder(
              builder: (ctx) => Column(
                children: [
                  TextButton(
                    onPressed: () => showShoppingListFormSheet(ctx),
                    child: const Text('Open List Form'),
                  ),
                  TextButton(
                    onPressed: () => showShoppingItemEditSheet(
                      ctx,
                      item: const ShoppingListItem(
                        id: 1,
                        listId: 1,
                        name: 'Coffee',
                        price: 10,
                        quantity: 2,
                      ),
                    ),
                    child: const Text('Open Item Form'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open List Form'));
      await tester.pumpAndSettle();
      await flushDb(tester);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField).first, 'Groceries');
      await tester.enterText(find.byType(TextField).last, '12..5');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid number'), findsOneWidget);

      Navigator.of(tester.element(find.text('Save'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Item Form'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ListsScreen has no duplicate AppBar + and uses contextual bottom nav action',
    (tester) async {
      await tester.pumpWidget(wrapWithRouter(const ListsScreen()));
      await flushDb(tester);

      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(find.byType(HomeHeaderButton), findsOneWidget);
      final addBtn = find.byType(NavAddIcon);
      expect(addBtn, findsOneWidget);

      await tester.tap(addBtn);
      await tester.pumpAndSettle();
      expect(find.text('New list'), findsWidgets);

      Navigator.of(tester.element(find.text('List name'))).pop();
      await tester.pumpAndSettle();

      await tester.longPress(addBtn);
      await tester.pumpAndSettle();
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('New list'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('smart input, literal names and bulk preview save parsed rows', (
    tester,
  ) async {
    final id = await tester.runAsync(
      () => container
          .read(shoppingListNotifierProvider.notifier)
          .createList(title: 'Weekly'),
    );
    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: id!)),
    );
    await flushDb(tester);
    final input = find
        .descendant(
          of: find.byType(ShoppingQuickAddBar),
          matching: find.byType(TextField),
        )
        .first;
    Future<void> waitForCount(int count) => waitUntil(
      tester,
      () =>
          (container.read(shoppingListNotifierProvider).itemsByListId[id] ??
                  const [])
              .length ==
          count,
    );

    await tester.enterText(input, 'Apples 2,5 kg 32');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
    await waitForCount(1);
    await tester.enterText(input, 'iPhone 16');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep names as typed'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
    await waitForCount(2);
    await tester.tap(find.byKey(const ValueKey('quick_add_bulk_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      '1. Bread 20\n• Eggs 10 pcs',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add · 2'));
    await waitForCount(4);
    final items = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[id]!;
    expect(items.map((i) => i.name), ['Apples', 'iPhone 16', 'Bread', 'Eggs']);
    expect(items.first.lineTotal, 80);
    expect(items.last.quantity, 10);
    expect(items[1].price, isNull);

    await tester.enterText(input, 'Milk 2 l 50\n- Cheese 0.5 kg');
    await tester.pumpAndSettle();
    expect(find.text('Add · 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quick_add_submit_btn')));
    await waitForCount(6);
    final updated = container
        .read(shoppingListNotifierProvider)
        .itemsByListId[id]!;
    expect(updated.map((i) => i.name), [
      'Apples',
      'iPhone 16',
      'Bread',
      'Eggs',
      'Milk',
      'Cheese',
    ]);
    expect(updated[4].quantity, 2);
    expect(updated[4].price, 50);
    expect(updated[5].quantity, 0.5);
  });
  testWidgets('template picker creates editable weekly groceries', (
    tester,
  ) async {
    ShoppingListFormResult? result;
    await tester.pumpWidget(
      wrapWithRouter(
        Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () async {
                result = await showShoppingListFormSheet(c);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await flushDb(tester);
    await tester.tap(find.text('Template'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Milk · Bread · Eggs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await flushDb(tester);
    expect(result!.items.map((i) => i.name), ['Milk', 'Bread', 'Eggs']);
    expect(result!.items.any((i) => i.isChecked), isFalse);
  });

  testWidgets('checkout can archive without expense and move remaining rows', (
    tester,
  ) async {
    final id = await tester.runAsync(() async {
      final notifier = container.read(shoppingListNotifierProvider.notifier);
      final id = (await notifier.createList(title: 'Weekend'))!;
      await notifier.addItem(listId: id, name: 'Milk', price: 10);
      await notifier.addItem(listId: id, name: 'Apples');
      await notifier.toggleItem(
        (await sqlProvider.shoppingLists.selectItems(id)).first,
      );
      return id;
    });
    await tester.pumpWidget(
      wrapWithRouter(ShoppingListDetailScreen(listId: id!)),
    );
    await flushDb(tester);
    await tester.tap(find.text('Finish shopping'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.tap(find.text('Move remaining items to a new list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish shopping').last);
    await waitUntil(
      tester,
      () =>
          container
              .read(shoppingListNotifierProvider)
              .archivedLists
              .isNotEmpty &&
          container.read(shoppingListNotifierProvider).activeLists.length == 1,
    );
    final state = container.read(shoppingListNotifierProvider);
    expect(state.archivedLists.single.id, id);
    expect(state.activeLists.single.totalCount, 1);
    expect(state.archivedLists.single.linkedTransactionId, isNull);
    await tester.tap(find.text('Undo'));
    await waitUntil(
      tester,
      () =>
          container.read(shoppingListNotifierProvider).archivedLists.isEmpty &&
          container.read(shoppingListNotifierProvider).activeLists.length ==
              1 &&
          container.read(shoppingListNotifierProvider).activeLists.single.id ==
              id,
    );
    final restored = container.read(shoppingListNotifierProvider);
    expect(restored.activeLists.single.id, id);
    expect(restored.activeLists.single.totalCount, 2);
    expect(restored.archivedLists, isEmpty);
  });
}
