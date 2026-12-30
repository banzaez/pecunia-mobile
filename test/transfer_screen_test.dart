import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transfer/transfer_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_transfer_test_');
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

  Widget buildApp(ProviderContainer container) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.push(AppRoute.transfer.path),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoute.transfer.path,
          builder: (_, _) => const TransferScreen(),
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

  testWidgets('opens TransferScreen, transfers between wallets, and pops', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    final usd = CurrencyService().findByCode('USD');
    final (fromId, toId) = (await tester.runAsync(() async {
      final first = (await sqlProvider.wallets.selectAll()).first;
      await container
          .read(walletNotifierProvider.notifier)
          .addSQL(Wallet.empty().copyWith(name: 'Savings', currency: usd));
      final wallets = await sqlProvider.wallets.selectAll();
      final second = wallets.firstWhere((w) => w.id != first.id);
      await container
          .read(transactionNotifierProvider.notifier)
          .changeWallet(first.id);
      return (first.id, second.id);
    }))!;

    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(TransferScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '150');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await waitForTransferPop(tester);

    expect(find.byType(TransferScreen), findsNothing);

    final (fromTxs, toTxs) = (await tester.runAsync(() async {
      final f = await sqlProvider.transactions.selectByWalletId(fromId);
      final t = await sqlProvider.transactions.selectByWalletId(toId);
      return (f, t);
    }))!;
    expect(fromTxs.length, 1);
    expect(fromTxs.first.amount, -150.0);
    expect(fromTxs.first.description, isNot(contains('exchange rate')));
    expect(toTxs.length, 1);
    expect(toTxs.first.amount, 150.0);
  });

  testWidgets(
    'auto-fills exchange rate from CurrencyRateNotifier for different currencies',
    (tester) async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);

      final eur = CurrencyService().findByCode('EUR');
      final (fromId, toId) = (await tester.runAsync(() async {
        await sqlProvider.userData.replaceApiRates(
          {'USD': 1.0, 'EUR': 0.90},
          const ExchangeRateSyncMeta(
            selectedSource: CurrencyRateSource.fawazAhmed,
          ),
        );
        await container.read(currencyRateSyncProvider.notifier).refresh();

        final first = (await sqlProvider.wallets.selectAll()).first;
        await container
            .read(walletNotifierProvider.notifier)
            .addSQL(
              Wallet.empty().copyWith(name: 'Euro Wallet', currency: eur),
            );
        final wallets = await sqlProvider.wallets.selectAll();
        final second = wallets.firstWhere((w) => w.id != first.id);
        await container
            .read(transactionNotifierProvider.notifier)
            .changeWallet(first.id);
        return (first.id, second.id);
      }))!;

      await tester.pumpWidget(buildApp(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('1 USD = 0.90 EUR'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Done'));
      await waitForTransferPop(tester);

      expect(find.byType(TransferScreen), findsNothing);

      final (fromTxs, toTxs) = (await tester.runAsync(() async {
        final f = await sqlProvider.transactions.selectByWalletId(fromId);
        final t = await sqlProvider.transactions.selectByWalletId(toId);
        return (f, t);
      }))!;
      expect(fromTxs.single.amount, -100.0);
      expect(toTxs.single.amount, 90.0);
      expect(fromTxs.single.description, contains('0.90'));
    },
  );

  testWidgets(
    'displays small rate accurately and saves effective rate in division mode',
    (tester) async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);

      final kzt = CurrencyService().findByCode('KZT');
      final (fromId, toId) = (await tester.runAsync(() async {
        await sqlProvider.userData.replaceApiRates(
          {'USD': 1.0, 'KZT': 500.0},
          const ExchangeRateSyncMeta(
            selectedSource: CurrencyRateSource.fawazAhmed,
          ),
        );
        await container.read(currencyRateSyncProvider.notifier).refresh();

        final usdWallet = (await sqlProvider.wallets.selectAll()).first;
        await container
            .read(walletNotifierProvider.notifier)
            .addSQL(Wallet.empty().copyWith(name: 'Tenge', currency: kzt));
        final wallets = await sqlProvider.wallets.selectAll();
        final kztWallet = wallets.firstWhere((w) => w.id != usdWallet.id);
        await container
            .read(transactionNotifierProvider.notifier)
            .changeWallet(kztWallet.id);
        return (kztWallet.id, usdWallet.id);
      }))!;

      await tester.pumpWidget(buildApp(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // 1 KZT = 0.002 USD (must not truncate to 0.00)
      expect(find.text('1 KZT = 0.002 USD'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '5000');
      await tester.pumpAndSettle();

      // Toggle to division mode (1 USD = 500 KZT)
      await tester.tap(find.byTooltip('Invert exchange rate direction'));
      await tester.pumpAndSettle();
      expect(find.text('1 USD = 500.00 KZT'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await waitForTransferPop(tester);

      final (fromTxs, toTxs) = (await tester.runAsync(() async {
        final f = await sqlProvider.transactions.selectByWalletId(fromId);
        final t = await sqlProvider.transactions.selectByWalletId(toId);
        return (f, t);
      }))!;
      expect(fromTxs.single.amount, -5000.0);
      expect(toTxs.single.amount, 10.0);
      expect(fromTxs.single.description, contains('0.002'));
    },
  );
}
