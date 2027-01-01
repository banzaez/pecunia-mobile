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
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pecunia_wallet_form_test_',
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

  Widget buildApp({
    required ProviderContainer container,
    required WalletFormArguments args,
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
                    context.push(AppRoute.walletForm.path, extra: args),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoute.walletForm.path,
          builder: (_, state) =>
              WalletFormScreen(args: state.extra! as WalletFormArguments),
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

  testWidgets('validates empty name and saves new wallet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sqlProviderProvider.overrideWithValue(sqlProvider),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    final usd = CurrencyService().findByCode('USD');
    await tester.pumpWidget(
      buildApp(
        container: container,
        args: WalletFormArguments(defaultCurrency: usd),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletFormScreen), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletFormScreen), findsOneWidget);
    expect(find.text('Enter the name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Savings');
    await tester.pumpAndSettle();
    expect(find.text('Enter the name'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WalletFormScreen), findsNothing);
    final wallets = await tester.runAsync(
      () => sqlProvider.wallets.selectAll(),
    );
    expect(wallets, isNotNull);
    expect(wallets!.any((w) => w.name == 'Savings'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pre-fills fields when editing existing wallet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sqlProviderProvider.overrideWithValue(sqlProvider),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    final existing = Wallet(
      id: 1,
      name: 'Main Card',
      currency: CurrencyService().findByCode('EUR'),
      description: 'Daily expenses',
      showBalance: true,
      isRoundUp: false,
    );

    await tester.pumpWidget(
      buildApp(
        container: container,
        args: WalletFormArguments(wallet: existing),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.runAsync(() => sqlProvider.wallets.selectAll());
    await tester.pumpAndSettle();
    expect(find.text('Main Card'), findsOneWidget);
    expect(find.text('Daily expenses'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
