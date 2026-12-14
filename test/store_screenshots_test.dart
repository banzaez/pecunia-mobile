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
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_screen.dart';
import 'package:pecunia/screen/home/home_screen.dart';
import 'package:pecunia/screen/profile/profile_screen.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_screen.dart';
import 'package:pecunia/screen/wallets/wallets_screen.dart';
import 'package:pecunia/styles/app_themes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

const _fontsDir =
    '/Users/pavelfedorov/Documents/sdk/flutter_last/bin/cache/artifacts/material_fonts';
const _outDir =
    '/Users/pavelfedorov/.gemini/antigravity/brain/3777a7f4-fb0f-4355-bf2d-fa3fe1556a36/scratch/raw_screens';

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto');
  for (final file in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Light.ttf',
    'Roboto-Black.ttf',
  ]) {
    final bytes = await File('$_fontsDir/$file').readAsBytes();
    roboto.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await roboto.load();

  final icons = FontLoader('MaterialIcons');
  final iconBytes = await File('$_fontsDir/MaterialIcons-Regular.otf').readAsBytes();
  icons.addFont(Future.value(ByteData.view(iconBytes.buffer)));
  await icons.load();
}

Future<void> _captureBoundary(
  WidgetTester tester,
  GlobalKey key,
  String filename,
) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle(const Duration(milliseconds: 300));

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 3.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();
  await File('$_outDir/$filename').writeAsBytes(pngBytes);
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('ru');
    Intl.defaultLocale = 'ru';
    await Directory(_outDir).create(recursive: true);
    await _loadFonts();
  });

  testWidgets('Capture 5 store screenshots', (tester) async {
    final tempDir = await Directory.systemTemp.createTemp('pecunia_ss_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia_demo.db',
    );
    await sqlProvider.init();
    addTearDown(() async => sqlProvider.close());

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

    final wallets = await sqlProvider.wallets.selectAll();
    final mainWallet = wallets.first;
    await sqlProvider.wallets.update(
      value: mainWallet.copyWith(
        name: 'Основная карта',
        currency: usd,
        description: 'Ежедневные расходы',
      ),
    );
    await sqlProvider.wallets.add(
      value: Wallet(
        name: 'Накопления',
        currency: eur,
        description: 'Резервный фонд',
        showBalance: true,
        isRoundUp: true,
      ),
    );
    await sqlProvider.wallets.add(
      value: Wallet(
        name: 'Наличные',
        currency: usd,
        description: 'Кошелёк',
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
        description: 'Зарплата',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 950,
        category: FinanceCategories.housing,
        createdAt: DateTime(now.year, now.month, now.day, 9, 40),
        description: 'Аренда квартиры',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 128,
        category: FinanceCategories.foodAndDrinks,
        createdAt: DateTime(now.year, now.month, now.day, 13, 20),
        description: 'Продукты и супермаркет',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 850,
        category: FinanceCategories.freelance,
        createdAt: now.subtract(const Duration(days: 1)),
        description: 'Дизайн-проект',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 110,
        category: FinanceCategories.health,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        description: 'Аптека и витамины',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 75,
        category: FinanceCategories.entertainment,
        createdAt: now.subtract(const Duration(days: 2)),
        description: 'Кино и ужин',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 65,
        category: FinanceCategories.sportsAndFitness,
        createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        description: 'Абонемент в зал',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 48,
        category: FinanceCategories.transport,
        createdAt: now.subtract(const Duration(days: 3)),
        description: 'Такси и метро',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 35,
        category: FinanceCategories.internetAndCommunication,
        createdAt: now.subtract(const Duration(days: 4)),
        description: 'Интернет и связь',
      ),
      Transaction(
        walletId: mainWallet.id,
        amount: 64,
        category: FinanceCategories.cashback,
        createdAt: now.subtract(const Duration(days: 4, hours: 2)),
        description: 'Кэшбэк за месяц',
      ),
    ];

    for (final tx in demoTransactions) {
      await sqlProvider.transactions.add(value: tx);
    }

    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'locale': 'ru',
    });
    final prefs = await SharedPreferences.getInstance();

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
        GoRoute(
          path: AppRoute.home.path,
          builder: (_, _) => const HomeScreen(),
        ),
        GoRoute(
          path: AppRoute.analytics.path,
          builder: (_, _) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: AppRoute.wallets.path,
          builder: (_, _) => const WalletsScreen(),
        ),
        GoRoute(
          path: AppRoute.transactionForm.path,
          builder: (_, _) => const TransactionFormScreen(
            args: TransactionFormArguments(type: TransactionType.expense),
          ),
        ),
        GoRoute(
          path: AppRoute.profile.path,
          builder: (_, _) => const ProfileScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sqlProviderProvider.overrideWithValue(sqlProvider),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: RepaintBoundary(
          key: captureKey,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: AppThemes.theme,
            darkTheme: AppThemes.darkTheme,
            themeMode: ThemeMode.dark,
            locale: const Locale('ru'),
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

    await _captureBoundary(tester, captureKey, 'screen_1_home.png');

    router.go(AppRoute.analytics.path);
    await _captureBoundary(tester, captureKey, 'screen_2_analytics.png');

    router.go(AppRoute.wallets.path);
    await _captureBoundary(tester, captureKey, 'screen_3_wallets.png');

    router.go(AppRoute.transactionForm.path);
    await _captureBoundary(tester, captureKey, 'screen_4_add_tx.png');

    router.go(AppRoute.profile.path);
    await _captureBoundary(tester, captureKey, 'screen_5_profile.png');
  });
}
