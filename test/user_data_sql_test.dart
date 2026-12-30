import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_migrations.dart';
import 'package:pecunia/data/sql/sql_open.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'SqlMigrations upgrades v3 database to v4 with user data tables',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('pecunia_mig_v4_');
      final dbPath = '${tempDir.path}/v3.db';
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final db = await openPecuniaDatabase(
        dbPath,
        password: null,
        version: 3,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE wallets (_id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT DEFAULT \'New\' NOT NULL, category_id INTEGER, currency TEXT DEFAULT \'USD\' NOT NULL, description TEXT DEFAULT \'\' NOT NULL, showBalance BOOLEAN DEFAULT 1 NOT NULL, isRoundUp BOOLEAN DEFAULT 1 NOT NULL, sort INTEGER DEFAULT 0 NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE transactions (_id INTEGER PRIMARY KEY AUTOINCREMENT, wallet_id INTEGER NOT NULL, amount DOUBLE NOT NULL, category_id INTEGER NOT NULL, subcategory_id INTEGER, created_at TEXT, description TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE categories (_id INTEGER PRIMARY KEY AUTOINCREMENT, parent_id INTEGER, type TEXT NOT NULL, name TEXT NOT NULL, icon_key TEXT NOT NULL DEFAULT \'category\', is_archived INTEGER NOT NULL DEFAULT 0, sort INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE hidden_categories (category_id INTEGER PRIMARY KEY)',
          );
          await db.execute('INSERT INTO wallets DEFAULT VALUES');
        },
      );
      await db.close();

      final sql = SQLProvider(encrypt: false, databasePath: dbPath);
      await sql.init();
      addTearDown(sql.close);

      final version = await sql.database.rawQuery('PRAGMA user_version');
      expect(version.first.values.first, SqlMigrations.currentVersion);
      expect(await SQLProvider.validateBackupDatabase(dbPath), isTrue);
    },
  );

  test(
    'migrateLegacyPrefsIfNeeded migrates budgets, recurring rules, and rates',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_legacy_prefs_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      addTearDown(() async {
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final walletId = (await sql.wallets.selectAll()).first.id;

      SharedPreferences.setMockInitialValues({
        'category_budgets_v1': jsonEncode({'10': 2500.0}),
        'recurring_rules_v1': jsonEncode([
          RecurringRule(
            id: 'valid-1',
            walletId: walletId,
            amount: -42.0,
            categoryId: FinanceCategories.foodAndDrinks.id,
            frequency: RecurringFrequency.weekly,
            nextRunDate: DateTime(2026, 4, 1),
          ).toJson(),
          RecurringRule(
            id: 'orphan-1',
            walletId: 99999,
            amount: -10.0,
            categoryId: FinanceCategories.foodAndDrinks.id,
            frequency: RecurringFrequency.monthly,
            nextRunDate: DateTime(2026, 4, 1),
          ).toJson(),
        ]),
        'currency_rates_v1': jsonEncode({'EUR_USD': 1.09}),
      });
      final prefs = await SharedPreferences.getInstance();

      await sql.migrateLegacyPrefsIfNeeded(prefs);

      expect((await sql.userData.selectAllBudgets())[10], 2500.0);
      final migratedRules = await sql.userData.selectAllRecurringRules();
      expect(migratedRules, hasLength(1));
      expect(migratedRules.single.id, 'valid-1');
      expect((await sql.userData.selectAllCurrencyRates())['EUR_USD'], 1.09);
      expect(prefs.getBool('prefs_migrated_to_sql_v4'), isTrue);
    },
  );

  test(
    'RecurringNotifier CRUD and processDueRules respects isPaused',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_recurring_test_',
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${tempDir.path}/pecunia.db',
      );
      await sql.init();
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final walletId = (await sql.wallets.selectAll()).first.id;
      final notifier = container.read(recurringNotifierProvider.notifier);

      final activeRule = RecurringRule(
        id: 'r1',
        walletId: walletId,
        amount: -50,
        categoryId: FinanceCategories.housing.id,
        description: 'Internet',
        frequency: RecurringFrequency.monthly,
        nextRunDate: DateTime(2026, 1, 15),
      );
      final pausedRule = RecurringRule(
        id: 'r2',
        walletId: walletId,
        amount: -15,
        categoryId: FinanceCategories.housing.id,
        description: 'Paused sub',
        frequency: RecurringFrequency.weekly,
        nextRunDate: DateTime(2026, 1, 15),
        isPaused: true,
      );

      await notifier.addRule(activeRule);
      await notifier.addRule(pausedRule);

      final created = await notifier.processDueRules(DateTime(2026, 2, 1));
      expect(created, 1);

      final rules = container.read(recurringNotifierProvider);
      final updatedActive = rules.firstWhere((r) => r.id == 'r1');
      final unchangedPaused = rules.firstWhere((r) => r.id == 'r2');
      expect(updatedActive.nextRunDate, DateTime(2026, 2, 15));
      expect(unchangedPaused.nextRunDate, DateTime(2026, 1, 15));

      await notifier.togglePause('r2');
      expect(
        container
            .read(recurringNotifierProvider)
            .firstWhere((r) => r.id == 'r2')
            .isPaused,
        isFalse,
      );

      await notifier.removeRule('r1');
      expect(container.read(recurringNotifierProvider), hasLength(1));
    },
  );

  test('CurrencyRateNotifier set, remove, and resetAllRates', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'pecunia_rates_crud_',
    );
    final sql = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sql.init();
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sql)],
    );
    addTearDown(() async {
      container.dispose();
      await sql.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final notifier = container.read(currencyRateNotifierProvider.notifier);
    await notifier.setDirectRate('EUR', 'USD', 1.15);
    expect(notifier.hasCustomRate('EUR', 'USD'), isTrue);
    expect(notifier.rateToBase('EUR', 'USD'), 1.15);

    await notifier.removeDirectRate('EUR', 'USD');
    expect(notifier.hasCustomRate('EUR', 'USD'), isFalse);

    await notifier.setDirectRate('GBP', 'USD', 1.3);
    await notifier.resetAllRates();
    expect(container.read(currencyRateNotifierProvider), isEmpty);
  });
}
