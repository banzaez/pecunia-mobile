import 'dart:io';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_screen.dart';
import 'package:pecunia/screen/lists/shopping_list_detail_screen.dart';
import 'package:pecunia/screen/main_shell/main_shell_screen.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_screen.dart';
import 'package:pecunia/styles/app_themes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

const _materialFontsDir =
    '/Users/pavelfedorov/Documents/sdk/flutter_last/bin/cache/artifacts/material_fonts';
const _outBaseDir = 'store_screenshots/scripts/raw_screens';

Future<void> _loadFontFamily(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!await file.exists()) continue;
    final bytes = await file.readAsBytes();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFontFamily('Roboto', [
    '$_materialFontsDir/Roboto-Regular.ttf',
    '$_materialFontsDir/Roboto-Medium.ttf',
    '$_materialFontsDir/Roboto-Bold.ttf',
    '$_materialFontsDir/Roboto-Light.ttf',
    '$_materialFontsDir/Roboto-Black.ttf',
  ]);
  await _loadFontFamily('MaterialIcons', [
    '$_materialFontsDir/MaterialIcons-Regular.otf',
  ]);
  await _loadFontFamily('Onest', [
    'assets/fonts/Onest-Medium.ttf',
    'assets/fonts/Onest-SemiBold.ttf',
    'assets/fonts/Onest-Bold.ttf',
  ]);
  await _loadFontFamily('Inter', [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
  ]);
  await _loadFontFamily('IBMPlexMono', [
    'assets/fonts/IBMPlexMono-Medium.ttf',
  ]);
}

Future<void> _captureBoundary(
  WidgetTester tester,
  GlobalKey key,
  String outSubdir,
  String filename, {
  double pixelRatio = 3.0,
}) async {
  // Allow real async SQLite / Riverpod futures to complete, then pump UI frames.
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
  }
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final outPath = '$_outBaseDir/$outSubdir/$filename';
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();
    await File(outPath).writeAsBytes(pngBytes);
  });
  // ignore: avoid_print
  print('Captured $outPath');
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('en');
    Intl.defaultLocale = 'en';
    await Directory('$_outBaseDir/phone').create(recursive: true);
    await Directory('$_outBaseDir/tablet').create(recursive: true);
    await _loadFonts();
  });

  testWidgets('Capture 5 English store screenshots', (tester) async {
    late Directory tempDir;
    late SQLProvider sqlProvider;
    late int groceriesId;
    late SharedPreferences prefs;

    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('pecunia_ss_');
      sqlProvider = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia_demo.db',
      );
      await sqlProvider.init();
    });
    addTearDown(() async {
      await sqlProvider.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    const usd = Currency(
      code: 'USD',
      name: 'US Dollar',
      symbol: '\$',
      flag: '🇺🇸',
    );
    const eur = Currency(
      code: 'EUR',
      name: 'Euro',
      symbol: '€',
      flag: '🇪🇺',
    );

    await tester.runAsync(() async {
      final wallets = await sqlProvider.wallets.selectAll();
      final mainWallet = wallets.first;
      await sqlProvider.wallets.update(
        value: mainWallet.copyWith(
          name: 'Main Card',
          currency: usd,
          description: 'Daily expenses',
        ),
      );
      await sqlProvider.wallets.add(
        value: Wallet(
          name: 'Savings',
          currency: eur,
          description: 'Reserve fund',
          showBalance: true,
          isRoundUp: true,
        ),
      );
      await sqlProvider.wallets.add(
        value: Wallet(
          name: 'Cash',
          currency: usd,
          description: 'Pocket money',
          showBalance: true,
          isRoundUp: true,
        ),
      );

      final now = DateTime.now();
      final demoTransactions = <Transaction>[
        Transaction(
          walletId: mainWallet.id,
          amount: 4250,
          category: FinanceCategories.salary,
          createdAt: DateTime(now.year, now.month, now.day, 10, 15),
          description: 'Monthly Salary',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -950,
          category: FinanceCategories.housing,
          createdAt: DateTime(now.year, now.month, now.day, 9, 40),
          description: 'Apartment Rent',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -128,
          category: FinanceCategories.foodAndDrinks,
          createdAt: DateTime(now.year, now.month, now.day, 13, 20),
          description: 'Whole Foods Market',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: 850,
          category: FinanceCategories.freelance,
          createdAt: now.subtract(const Duration(days: 1)),
          description: 'UI Design Sprint',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -64,
          category: FinanceCategories.health,
          createdAt: now.subtract(const Duration(days: 1, hours: 3)),
          description: 'Pharmacy & Vitamins',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -78,
          category: FinanceCategories.entertainment,
          createdAt: now.subtract(const Duration(days: 2)),
          description: 'Cinema & Dinner',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -65,
          category: FinanceCategories.sportsAndFitness,
          createdAt: now.subtract(const Duration(days: 2, hours: 5)),
          description: 'Gym Membership',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -48,
          category: FinanceCategories.transport,
          createdAt: now.subtract(const Duration(days: 3)),
          description: 'Uber & Metro',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: -35,
          category: FinanceCategories.internetAndCommunication,
          createdAt: now.subtract(const Duration(days: 4)),
          description: 'Fiber Internet',
        ),
        Transaction(
          walletId: mainWallet.id,
          amount: 42,
          category: FinanceCategories.cashback,
          createdAt: now.subtract(const Duration(days: 4, hours: 2)),
          description: 'Card Cashback',
        ),
      ];

      for (final tx in demoTransactions) {
        await sqlProvider.transactions.add(value: tx);
      }

      // Seed Shopping Lists
      groceriesId = await sqlProvider.shoppingLists.insertList(
        ShoppingList(
          title: 'Weekend Groceries',
          walletId: mainWallet.id,
          budgetLimit: 120.0,
          style: 0,
          tint: 1,
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now,
        ),
      );
      await sqlProvider.shoppingLists.insertItemsBatch([
        ShoppingListItem(
          listId: groceriesId,
          name: 'Salmon Fillet',
          price: 24.50,
          actualPrice: 22.90,
          quantity: 1,
          unit: ShoppingItemUnit.kg,
          department: 'Seafood',
          isChecked: true,
          sort: 0,
        ),
        ShoppingListItem(
          listId: groceriesId,
          name: 'Hass Avocados',
          price: 2.20,
          actualPrice: 2.00,
          quantity: 4,
          department: 'Produce',
          isChecked: true,
          sort: 1,
        ),
        ShoppingListItem(
          listId: groceriesId,
          name: 'Espresso Beans',
          price: 18.00,
          actualPrice: 18.00,
          quantity: 1,
          department: 'Coffee & Tea',
          isChecked: true,
          sort: 2,
        ),
        ShoppingListItem(
          listId: groceriesId,
          name: 'Sourdough Bread',
          price: 6.50,
          quantity: 2,
          department: 'Bakery',
          isChecked: false,
          sort: 3,
        ),
        ShoppingListItem(
          listId: groceriesId,
          name: 'Extra Virgin Olive Oil',
          price: 16.00,
          quantity: 1,
          unit: ShoppingItemUnit.l,
          department: 'Pantry',
          isChecked: false,
          sort: 4,
        ),
        ShoppingListItem(
          listId: groceriesId,
          name: 'Greek Yogurt',
          price: 5.40,
          quantity: 2,
          department: 'Dairy',
          isChecked: false,
          sort: 5,
        ),
      ]);

      // Seed Loans & Credits
      await sqlProvider.loans.insertLoan(
        Loan(
          name: 'Car Loan',
          lender: 'Chase Auto',
          type: LoanType.annuity,
          currency: usd,
          principalAmount: 18000,
          remainingPrincipal: 11450,
          interestRate: 5.9,
          termMonths: 48,
          startDate: now.subtract(const Duration(days: 540)),
          paymentDay: 15,
          walletId: mainWallet.id,
          createdAt: now.subtract(const Duration(days: 540)),
          updatedAt: now,
        ),
      );
      await sqlProvider.loans.insertLoan(
        Loan(
          name: 'Rewards Credit Card',
          lender: 'Bank of America',
          type: LoanType.creditCard,
          currency: usd,
          principalAmount: 5000,
          remainingPrincipal: 1240,
          interestRate: 19.9,
          startDate: now.subtract(const Duration(days: 120)),
          paymentDay: 25,
          walletId: mainWallet.id,
          creditLimit: 5000,
          gracePeriodDays: 50,
          graceEndDate: now.add(const Duration(days: 12)),
          createdAt: now.subtract(const Duration(days: 120)),
          updatedAt: now,
        ),
      );
      await sqlProvider.loans.insertLoan(
        Loan(
          name: 'Camera Gear',
          lender: 'Alex Mercer',
          type: LoanType.personalDebt,
          currency: usd,
          principalAmount: 600,
          remainingPrincipal: 250,
          startDate: now.subtract(const Duration(days: 30)),
          paymentDay: 28,
          isOwedToMe: true,
          createdAt: now.subtract(const Duration(days: 30)),
          updatedAt: now,
        ),
      );

      SharedPreferences.setMockInitialValues({
        'theme_mode': 'dark',
        'locale': 'en',
      });
      prefs = await SharedPreferences.getInstance();
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.0;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final captureKey = GlobalKey();
    final router = GoRouter(
      initialLocation: AppRoute.home.path,
      routes: [
        ShellRoute(
          builder: (context, state, child) => MainShellScreen(
            location: state.uri.path,
          ),
          routes: [
            GoRoute(
              path: AppRoute.home.path,
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: AppRoute.lists.path,
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: AppRoute.loans.path,
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: AppRoute.profile.path,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoute.analytics.path,
          builder: (_, _) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: AppRoute.transactionForm.path,
          builder: (_, _) => const TransactionFormScreen(
            args: TransactionFormArguments(type: TransactionType.expense),
          ),
        ),
        GoRoute(
          path: AppRoute.shoppingListDetail.path,
          builder: (_, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ShoppingListDetailScreen(listId: id);
          },
        ),
      ],
    );

    for (final entry in [
      (
        dir: 'phone',
        size: const Size(390, 844),
        pixelRatio: 3.0,
      ),
      (
        dir: 'tablet',
        size: const Size(800, 1280),
        pixelRatio: 2.0,
      ),
    ]) {
      await tester.binding.setSurfaceSize(entry.size);
      await tester.runAsync(() async {
        await prefs.setString('theme_mode', 'light');
      });

      final captureKey = GlobalKey();
      final formFactorRouter = GoRouter(
        initialLocation: AppRoute.home.path,
        routes: [
          ShellRoute(
            builder: (context, state, child) => MainShellScreen(
              location: state.uri.path,
            ),
            routes: [
              GoRoute(
                path: AppRoute.home.path,
                builder: (_, _) => const SizedBox.shrink(),
              ),
              GoRoute(
                path: AppRoute.lists.path,
                builder: (_, _) => const SizedBox.shrink(),
              ),
              GoRoute(
                path: AppRoute.loans.path,
                builder: (_, _) => const SizedBox.shrink(),
              ),
              GoRoute(
                path: AppRoute.profile.path,
                builder: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoute.analytics.path,
            builder: (_, _) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: AppRoute.transactionForm.path,
            builder: (_, _) => const TransactionFormScreen(
              args: TransactionFormArguments(type: TransactionType.expense),
            ),
          ),
          GoRoute(
            path: AppRoute.shoppingListDetail.path,
            builder: (_, state) {
              final id = int.parse(state.pathParameters['id']!);
              return ShoppingListDetailScreen(listId: id);
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('scope_${entry.dir}'),
          overrides: [
            sqlProviderProvider.overrideWithValue(sqlProvider),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: RepaintBoundary(
            key: captureKey,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: formFactorRouter,
              theme: AppThemes.theme,
              darkTheme: AppThemes.darkTheme,
              themeMode: ThemeMode.light,
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
            ),
          ),
        ),
      );

      // 1. Overview (HomeScreen)
      await _captureBoundary(
        tester,
        captureKey,
        entry.dir,
        'screen_1_home.png',
        pixelRatio: entry.pixelRatio,
      );

      // 2. Quick Transaction Entry
      formFactorRouter.go(AppRoute.transactionForm.path);
      await _captureBoundary(
        tester,
        captureKey,
        entry.dir,
        'screen_2_transactions.png',
        pixelRatio: entry.pixelRatio,
      );

      // 3. Smart Shopping Lists
      formFactorRouter.go('/lists/$groceriesId');
      await _captureBoundary(
        tester,
        captureKey,
        entry.dir,
        'screen_3_lists.png',
        pixelRatio: entry.pixelRatio,
      );

      // 4. Loans & Credit Cards
      formFactorRouter.go(AppRoute.loans.path);
      await _captureBoundary(
        tester,
        captureKey,
        entry.dir,
        'screen_4_loans.png',
        pixelRatio: entry.pixelRatio,
      );

      // 5. Visual Analytics
      formFactorRouter.go(AppRoute.analytics.path);
      await _captureBoundary(
        tester,
        captureKey,
        entry.dir,
        'screen_5_analytics.png',
        pixelRatio: entry.pixelRatio,
      );
    }
  });
}
