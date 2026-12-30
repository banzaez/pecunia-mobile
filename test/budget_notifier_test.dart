import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'BudgetNotifier persists and clears category limits in SQLite',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'pecunia_budget_test_',
      );
      final dbPath = '${tempDir.path}/pecunia.db';
      final sql = SQLProvider(encrypt: false, databasePath: dbPath);
      await sql.init();

      final container = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(sql)],
      );

      expect(container.read(budgetNotifierProvider), isEmpty);

      await container.read(budgetNotifierProvider.notifier).setBudget(10, 5000);
      expect(container.read(budgetNotifierProvider)[10], 5000);

      // Reopen DB and verify persistence
      container.dispose();
      await sql.close();

      final reopened = SQLProvider(encrypt: false, databasePath: dbPath);
      await reopened.init();
      final container2 = ProviderContainer(
        overrides: [sqlProviderProvider.overrideWithValue(reopened)],
      );
      await container2.read(budgetNotifierProvider.notifier).refresh();
      expect(container2.read(budgetNotifierProvider)[10], 5000);

      await container2
          .read(budgetNotifierProvider.notifier)
          .setBudget(10, null);
      expect(container2.read(budgetNotifierProvider).containsKey(10), isFalse);

      container2.dispose();
      await reopened.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    },
  );
}
