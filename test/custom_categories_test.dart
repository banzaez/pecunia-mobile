import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/data/sql/sql_table_transactions.dart';
import 'package:pecunia/data/sql/sql_table_wallets.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/sql_fun.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;

  setUp(() async {
    FinanceCategories.clearCustomCategories();
    tempDir = await Directory.systemTemp.createTemp('pecunia_custom_cat_test_');
    sqlProvider = SQLProvider(
      encrypt: false,
      databasePath: '${tempDir.path}/pecunia.db',
    );
    await sqlProvider.init();
  });

  tearDown(() async {
    await sqlProvider.close();
    FinanceCategories.clearCustomCategories();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'custom category IDs start at 10000 and resolve via toCategory',
    () async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(categoryNotifierProvider.notifier);
      await notifier.refresh();

      final created = await notifier.createCategory(
        name: 'Coffee Shops',
        type: TransactionType.expense,
        iconKey: 'coffee',
      );

      expect(created, isNotNull);
      expect(
        created!.id,
        greaterThanOrEqualTo(FinanceCategories.customIdStart),
      );
      expect(created.isCustom, isTrue);
      expect(created.iconKey, 'coffee');
      expect(
        CategoryIconHelper.getCategoryIcon(created),
        CategoryIconHelper.iconCatalog['coffee'],
      );
      expect(toCategory(created.id), equals(created));
      expect(
        container
            .read(categoryNotifierProvider)
            .activeCategories(TransactionType.expense)
            .any((c) => c.id == created.id),
        isTrue,
      );
    },
  );

  test(
    'custom subcategories work under both built-in and custom parents',
    () async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(categoryNotifierProvider.notifier);
      await notifier.refresh();

      final builtInSub = await notifier.createCategory(
        name: 'Specialty Coffee',
        type: TransactionType.expense,
        iconKey: 'coffee',
        parentId: FinanceCategories.foodAndDrinks.id,
      );
      expect(builtInSub, isNotNull);
      expect(builtInSub!.parentId, FinanceCategories.foodAndDrinks.id);

      final customRoot = await notifier.createCategory(
        name: 'Side Hustle',
        type: TransactionType.income,
        iconKey: 'laptop',
      );
      final customSub = await notifier.createCategory(
        name: 'Consulting',
        type: TransactionType.income,
        iconKey: 'work',
        parentId: customRoot!.id,
      );
      expect(customSub, isNotNull);

      final state = container.read(categoryNotifierProvider);
      final mergedFood = state
          .activeCategories(TransactionType.expense)
          .firstWhere((c) => c.id == FinanceCategories.foodAndDrinks.id);
      expect(
        mergedFood.subcategories.any((s) => s.id == builtInSub.id),
        isTrue,
      );

      final mergedRoot = state
          .activeCategories(TransactionType.income)
          .firstWhere((c) => c.id == customRoot.id);
      expect(
        mergedRoot.subcategories.any((s) => s.id == customSub!.id),
        isTrue,
      );
    },
  );

  test(
    'undo archive restores only subcategories active before the action',
    () async {
      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
      );
      addTearDown(container.dispose);
      final notifier = container.read(categoryNotifierProvider.notifier);
      final root = (await notifier.createCategory(
        name: 'Root',
        type: TransactionType.expense,
        iconKey: 'coffee',
      ))!;
      final active = (await notifier.createCategory(
        name: 'A',
        type: TransactionType.expense,
        iconKey: 'coffee',
        parentId: root.id,
      ))!;
      final inactive = (await notifier.createCategory(
        name: 'B',
        type: TransactionType.expense,
        iconKey: 'coffee',
        parentId: root.id,
      ))!;
      await notifier.setArchived(inactive.id, archived: true);
      final before = container
          .read(categoryNotifierProvider)
          .customSubcategoriesOf(root.id);
      await notifier.setArchived(root.id, archived: true);
      expect(
        container.read(categoryNotifierProvider).customSubcategoriesOf(root.id),
        isEmpty,
      );
      await notifier.restoreArchiveStatus(root, before);
      expect(
        container
            .read(categoryNotifierProvider)
            .customSubcategoriesOf(root.id)
            .map((c) => c.id),
        [active.id],
      );
      expect(
        container.read(categoryNotifierProvider).findById(root.id)?.isArchived,
        isFalse,
      );
    },
  );

  test('archiving hides category from picker but preserves past transactions and analytics', () async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(categoryNotifierProvider.notifier);
    await notifier.refresh();

    final customCat = await notifier.createCategory(
      name: 'Streaming',
      type: TransactionType.expense,
      iconKey: 'subscriptions',
    );
    final walletId = (await sqlProvider.wallets.selectAll()).first.id;
    final now = DateTime(2026, 6, 15, 12, 0);

    await sqlProvider.transactions.add(
      value: Transaction(
        walletId: walletId,
        amount: -19.99,
        category: customCat,
        createdAt: now,
        description: 'Netflix',
      ),
    );

    await notifier.setArchived(customCat!.id, archived: true);

    expect(
      container
          .read(categoryNotifierProvider)
          .activeCategories(TransactionType.expense)
          .any((c) => c.id == customCat.id),
      isFalse,
    );

    final savedTx = await sqlProvider.transactions.selectByWalletId(walletId);
    expect(savedTx, hasLength(1));
    expect(savedTx.first.category?.id, customCat.id);
    expect(savedTx.first.category?.name, 'Streaming');
    expect(savedTx.first.category?.isArchived, isTrue);

    final analytics = await sqlProvider.analytics.selectByWalletId(
      walletId: walletId,
      filter: AnalyticsFilter.expenses,
      startDate: DateTime(2026, 6, 1),
      endDate: DateTime(2026, 6, 30, 23, 59, 59),
    );
    expect(analytics, hasLength(1));
    expect(analytics.first.category?.id, customCat.id);
    expect(analytics.first.category?.name, 'Streaming');

    // Unarchiving brings it back to active categories
    await notifier.setArchived(customCat.id, archived: false);
    expect(
      container
          .read(categoryNotifierProvider)
          .activeCategories(TransactionType.expense)
          .any((c) => c.id == customCat.id),
      isTrue,
    );
  });

  test('built-in categories can be hidden/unhidden except transfer', () async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(categoryNotifierProvider.notifier);
    await notifier.refresh();

    final hiddenTransfer = await notifier.toggleBuiltInVisibility(
      FinanceCategories.transfer.id,
    );
    expect(hiddenTransfer, isFalse);

    final hiddenPets = await notifier.toggleBuiltInVisibility(
      FinanceCategories.pets.id,
    );
    expect(hiddenPets, isTrue);
    expect(
      container
          .read(categoryNotifierProvider)
          .activeCategories(TransactionType.expense)
          .any((c) => c.id == FinanceCategories.pets.id),
      isFalse,
    );

    await notifier.toggleBuiltInVisibility(FinanceCategories.pets.id);
    expect(
      container
          .read(categoryNotifierProvider)
          .activeCategories(TransactionType.expense)
          .any((c) => c.id == FinanceCategories.pets.id),
      isTrue,
    );
  });

  test('migrating v2 database to v3 preserves data and enables custom categories', () async {
    final v2Path = '${tempDir.path}/legacy_v2.db';
    final rawDb = await openDatabase(
      v2Path,
      version: 2,
      onCreate: (db, _) async {
        await db.execute(
          "CREATE TABLE ${SQLTableWallets.tableName} ("
          "${SQLTableWallets.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
          "${SQLTableWallets.columnName} TEXT(100) DEFAULT 'New' NOT NULL,"
          "${SQLTableWallets.columnCategoryId} INTEGER,"
          "${SQLTableWallets.columnCurrency} TEXT(10) DEFAULT 'USD' NOT NULL,"
          "${SQLTableWallets.columnDescription} TEXT(250) DEFAULT '' NOT NULL,"
          "${SQLTableWallets.columnShowBalance} BOOLEAN DEFAULT '1' NOT NULL,"
          "${SQLTableWallets.columnRound} BOOLEAN DEFAULT '1' NOT NULL,"
          "${SQLTableWallets.columnSort} INTEGER DEFAULT '0' NOT NULL)",
        );
        await db.execute(
          "CREATE TABLE ${SQLTableTransactions.tableName} ("
          "${SQLTableTransactions.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,"
          "${SQLTableTransactions.columnWalletId} INTEGER NOT NULL,"
          "${SQLTableTransactions.columnAmount} DOUBLE NOT NULL,"
          "${SQLTableTransactions.columnCategoryId} INTEGER NOT NULL,"
          "${SQLTableTransactions.columnSubCategoryId} INTEGER,"
          "${SQLTableTransactions.columnCreatedAt} TEXT DEFAULT CURRENT_TIMESTAMP,"
          "${SQLTableTransactions.columnDescription} TEXT(250) NOT NULL)",
        );
        await db.execute(
          "INSERT INTO ${SQLTableWallets.tableName} DEFAULT VALUES",
        );
        await db.insert(SQLTableTransactions.tableName, {
          SQLTableTransactions.columnWalletId: 1,
          SQLTableTransactions.columnAmount: 500.0,
          SQLTableTransactions.columnCategoryId: FinanceCategories.salary.id,
          SQLTableTransactions.columnCreatedAt: '2025-05-01T10:00:00',
          SQLTableTransactions.columnDescription: 'May salary',
        });
      },
    );
    await rawDb.close();

    final upgradedProvider = SQLProvider(encrypt: false, databasePath: v2Path);
    await upgradedProvider.init();
    addTearDown(upgradedProvider.close);

    final txs = await upgradedProvider.transactions.selectByWalletId(1);
    expect(txs, hasLength(1));
    expect(txs.first.category, equals(FinanceCategories.salary));

    final created = await upgradedProvider.categories.insert(
      name: 'Crypto',
      type: TransactionType.income,
      iconKey: 'trending',
    );
    expect(created.id, FinanceCategories.customIdStart);
  });

  test('backup snapshot and restore preserve custom categories and hidden built-ins', () async {
    final container = ProviderContainer(
      overrides: [sqlProviderProvider.overrideWithValue(sqlProvider)],
    );
    addTearDown(container.dispose);

    final catNotifier = container.read(categoryNotifierProvider.notifier);
    await catNotifier.refresh();

    final created = await catNotifier.createCategory(
      name: 'Travel Gear',
      type: TransactionType.expense,
      iconKey: 'flight',
    );
    await catNotifier.toggleBuiltInVisibility(FinanceCategories.pets.id);

    final snapshotPath = await sqlProvider.createBackupSnapshot();
    addTearDown(() async {
      final dir = File(snapshotPath).parent;
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    // Mutate current DB (archive custom category & unhide pets)
    await catNotifier.setArchived(created!.id, archived: true);
    await catNotifier.toggleBuiltInVisibility(FinanceCategories.pets.id);
    expect(
      container
          .read(categoryNotifierProvider)
          .isHidden(FinanceCategories.pets.id),
      isFalse,
    );

    // Restore from backup snapshot
    final restored = await container
        .read(backupNotifierProvider.notifier)
        .restoreFromPath(snapshotPath);
    expect(restored, isTrue);

    final restoredState = container.read(categoryNotifierProvider);
    expect(
      restoredState
          .activeCategories(TransactionType.expense)
          .any((c) => c.id == created.id && c.name == 'Travel Gear'),
      isTrue,
    );
    expect(restoredState.isHidden(FinanceCategories.pets.id), isTrue);
  });
}
