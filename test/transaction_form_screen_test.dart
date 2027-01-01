import 'package:pecunia/screen/transaction_form/widgets/amount_keypad.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_recent_presets.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_type_control.dart';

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
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/recurring/recurring_form_screen.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  testWidgets('Keypad handles decimal input, correction and clearing', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmountKeypad(controller: controller, accent: Colors.orange),
        ),
      ),
    );
    for (final key in ['2', '.', '.', '5', '+', '×', '4']) {
      await tester.tap(find.text(key));
    }
    expect(controller.text, '2.5×4');
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    expect(controller.text, '2.5×');
    await tester.longPress(find.byIcon(Icons.backspace_outlined));
    expect(controller.text, isEmpty);
  });

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_tran_form_test_');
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

  Widget buildApp({
    required ProviderContainer container,
    required TransactionFormArguments args,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    context.push(AppRoute.transactionForm.path, extra: args),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoute.transactionForm.path,
          builder: (_, state) => TransactionFormScreen(
            args: state.extra! as TransactionFormArguments,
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

  testWidgets(
    'Recurring amount supports calculations and reveals missing category',
    (tester) async {
      tester.view.physicalSize = const Size(340, 580);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(walletNotifierProvider.notifier).refreshWallets(),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const RecurringFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '123456789,5+5');
      await tester.pumpAndSettle();
      expect(find.textContaining('= '), findsOneWidget);
      await tester.ensureVisible(find.byType(TextField).last);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the category').hitTestable(), findsOneWidget);
      expect(find.text('Enter the amount'), findsNothing);
      await tester.tap(find.text('Food & Drinks'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the category'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'large text keeps type selector and save accessible above keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        await container.read(walletNotifierProvider.notifier).refreshWallets();
        await container
            .read(transactionNotifierProvider.notifier)
            .changeWallet(1);
      });
      await tester.pumpWidget(
        buildApp(
          container: container,
          args: const TransactionFormArguments(type: TransactionType.expense),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.text('Enter the amount').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('save and add another keeps form open and restores next draft', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);
    await tester.runAsync(
      () =>
          container.read(transactionNotifierProvider.notifier).changeWallet(1),
    );
    await tester.pumpWidget(
      buildApp(
        container: container,
        args: const TransactionFormArguments(type: TransactionType.expense),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '27');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Food & Drinks'));
    await tester.tap(find.text('Food & Drinks'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save and add another'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsOneWidget);
    expect(find.text('Enter the amount'), findsOneWidget);
    final saved = await tester.runAsync(
      () => sqlProvider.transactions.selectByWalletId(1),
    );
    expect(saved!.single.amount, -27);
    await tester.enterText(find.byType(TextField).first, '45');
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(TransactionFormScreen))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Restore draft?'), findsOneWidget);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(find.text('45'), findsOneWidget);
  });

  testWidgets('validates empty form and saves new expense transaction', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    final walletId = await tester.runAsync(() async {
      final id = (await sqlProvider.wallets.selectAll()).first.id;
      await container
          .read(transactionNotifierProvider.notifier)
          .changeWallet(id);
      return id;
    });

    await tester.pumpWidget(
      buildApp(
        container: container,
        args: const TransactionFormArguments(type: TransactionType.expense),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionFormScreen), findsOneWidget);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide keyboard'));
    await tester.pumpAndSettle();
    expect(find.byType(AmountKeypad), findsNothing);
    expect(find.text('Repeat').hitTestable(), findsOneWidget);
    // A missing amount explains why saving is disabled.
    expect(find.text('Enter the amount'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '150.50');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsOneWidget);
    expect(find.text('Enter the category'), findsOneWidget);
    await tester.ensureVisible(find.text('Food & Drinks'));
    await tester.tap(find.text('Food & Drinks'));
    await tester.pumpAndSettle();

    // A collapsed category can be reopened and reselected without losing input.
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    await tester.ensureVisible(find.text('Food & Drinks'));
    await tester.tap(find.text('Food & Drinks'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    await tester.ensureVisible(find.text('Food & Drinks'));
    await tester.tap(find.text('Food & Drinks'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add_rounded), findsNothing);

    // Save and verify pop + SQLite persistence
    await tester.tap(find.text('Save'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TransactionFormScreen), findsNothing);
    final saved = await tester.runAsync(
      () => sqlProvider.transactions.selectByWalletId(walletId!),
    );
    expect(saved, isNotNull);
    expect(saved!.length, 1);
    expect(saved.single.amount, -150.5);
    expect(saved.single.category, FinanceCategories.foodAndDrinks);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'checkout keeps receipt amount and list title when picking a recent category',
    (tester) async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);
      final id = await tester.runAsync(() async {
        final id = (await sqlProvider.wallets.selectAll()).first.id;
        await sqlProvider.shoppingLists.insertList(
          ShoppingList(
            title: 'Weekend',
            walletId: id,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        await sqlProvider.transactions.add(
          value: Transaction(
            walletId: id,
            amount: -390,
            category: FinanceCategories.foodAndDrinks,
            createdAt: DateTime.now(),
            description: 'Cafe',
          ),
        );
        await container
            .read(transactionNotifierProvider.notifier)
            .changeWallet(id);
        return id;
      });
      await tester.pumpWidget(
        buildApp(
          container: container,
          args: TransactionFormArguments(
            type: TransactionType.expense,
            sourceShoppingListId: 1,
            transaction: Transaction(
              walletId: id!,
              amount: -1250,
              createdAt: DateTime.now(),
              description: 'Weekend',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionTypeControl), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(TransactionRecentPresets),
          matching: find.text('Food & Drinks'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      final saved = await tester.runAsync(
        () => sqlProvider.transactions.selectByWalletId(id),
      );
      expect(saved, hasLength(2));
      expect(saved!.first.amount, -1250);
      expect(saved.first.description, 'Weekend');
    },
  );

  testWidgets('pre-fills fields when editing existing transaction', (
    tester,
  ) async {
    final walletId = await tester.runAsync(
      () async => (await sqlProvider.wallets.selectAll()).first.id,
    );
    final existing = Transaction(
      id: 42,
      walletId: walletId!,
      amount: 750,
      category: FinanceCategories.salary,
      createdAt: DateTime(2026, 12, 10, 12, 0),
      description: 'Bonus',
    );
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      buildApp(
        container: container,
        args: TransactionFormArguments(
          type: TransactionType.income,
          transaction: existing,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('750.0'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
