import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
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
    tempDir = await Directory.systemTemp.createTemp('pecunia_analytics_ctrl_');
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

  test('shiftPeriod clamps month-end dates without overflowing', () {
    final notifier = container.read(analyticsNotifierProvider.notifier);

    // Jan 31 + 1 month -> Feb 28 (2025 is non-leap)
    notifier.setDate(DateTime(2025, 1, 31), DateType.month);
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2025, 2, 28),
    );

    // Mar 31 - 1 month -> Feb 29 (2024 is leap)
    notifier.setDate(DateTime(2024, 3, 31), DateType.month);
    notifier.shiftPeriod(-1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2024, 2, 29),
    );

    // Feb 29 2024 + 1 year -> Feb 28 2025
    notifier.setDate(DateTime(2024, 2, 29), DateType.year);
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).date,
      DateTime(2025, 2, 28),
    );
  });

  test('shiftPeriod shifts customRange by its duration', () {
    final notifier = container.read(analyticsNotifierProvider.notifier);

    notifier.setCustomRange(
      DateTimeRange(start: DateTime(2025, 3, 10), end: DateTime(2025, 3, 14)),
    );
    notifier.shiftPeriod(1);
    expect(
      container.read(analyticsNotifierProvider).customRange,
      DateTimeRange(start: DateTime(2025, 3, 15), end: DateTime(2025, 3, 19)),
    );

    notifier.shiftPeriod(-1);
    expect(
      container.read(analyticsNotifierProvider).customRange,
      DateTimeRange(start: DateTime(2025, 3, 10), end: DateTime(2025, 3, 14)),
    );
  });
}
