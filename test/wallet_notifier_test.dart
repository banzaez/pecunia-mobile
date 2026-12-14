import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pecunia_wallet_notifier_');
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

  test('deleteSQL refuses to delete the last wallet', () async {
    final notifier = container.read(walletNotifierProvider.notifier);
    await notifier.refreshWallets();
    expect(container.read(walletNotifierProvider).wallets, hasLength(1));

    final id = container.read(walletNotifierProvider).wallets.single.id;
    await notifier.deleteSQL(id);

    final state = container.read(walletNotifierProvider);
    expect(state.error, walletErrorLastWallet);
    expect(state.wallets, hasLength(1));
  });

  test('addSQL inserts another wallet', () async {
    final notifier = container.read(walletNotifierProvider.notifier);
    await notifier.refreshWallets();

    await notifier.addSQL(
      Wallet(
        name: 'Cash',
        currency: CurrencyService().findByCode('USD'),
        description: '',
        showBalance: true,
        isRoundUp: true,
      ),
    );

    expect(container.read(walletNotifierProvider).wallets, hasLength(2));
  });
}
