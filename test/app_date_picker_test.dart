import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/fields/app_date_time_field.dart';

Widget _wrapApp(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting());

  test('range labels distinguish years and collapse a single calendar day', () {
    final start = DateTime(2025, 12, 31);
    expect(formatDateRange(start, start.endOfDay, 'en'), 'Dec 31, 2025');
    expect(
      formatDateRange(start, DateTime(2026), 'en'),
      'Dec 31, 2025 – Jan 1, 2026',
    );
  });

  testWidgets('showAppDatePicker selects Yesterday quick chip in one tap', (
    tester,
  ) async {
    DateTime? result;
    final now = DateTime.now();
    final expectedYesterday = DateTime(now.year, now.month, now.day - 1);

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showAppDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(now.year + 5, 12, 31),
                );
              },
              child: const Text('Pick Date'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick Date'));
    await tester.pumpAndSettle();

    expect(find.text('Select date'), findsOneWidget);
    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();

    expect(result, expectedYesterday);
  });

  testWidgets(
    'showAppDatePicker selects a calendar day and confirms with Apply',
    (tester) async {
      DateTime? result;
      final initial = DateTime(2026, 6, 15);

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showAppDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2030, 12, 31),
                  );
                },
                child: const Text('Pick Date'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick Date'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(result, DateTime(2026, 6, 20));
    },
  );

  testWidgets('showAppDateRangePicker applies Last 7 days preset', (
    tester,
  ) async {
    DateTimeRange? result;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedStart = DateTime(now.year, now.month, now.day - 6);

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showAppDateRangePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(now.year + 5, 12, 31),
                );
              },
              child: const Text('Pick Range'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick Range'));
    await tester.pumpAndSettle();

    expect(find.text('Select period'), findsOneWidget);
    await tester.tap(find.text('Last 7 days'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result, DateTimeRange(start: expectedStart, end: today));
  });
  testWidgets('date shortcuts keep time, cancellation leaves value intact', (
    tester,
  ) async {
    final initial = DateTime(2024, 2, 29, 17, 42, 36, 45, 20);
    final changes = <DateTime>[];
    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: AppDateTimeField(value: initial, onChanged: changes.add),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(changes, [
      DateTime(now.year, now.month, now.day + 1, 17, 42, 36, 45, 20),
    ]);
  });

  testWidgets('time opens on the dial and accepts hour and minute taps', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: AppDateTimeField(
            value: DateTime(2024, 2, 29, 9, 12),
            onChanged: (value) => result = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNothing);
    final dial = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_Dial',
    );
    final center = tester.getCenter(dial);
    await tester.tapAt(center + const Offset(0, 50)); // 6
    await tester.pumpAndSettle();
    await tester.tapAt(center - const Offset(50, 0)); // 45
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNothing);
    expect(result, isNull);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2024, 2, 29, 6, 45));
  });

  testWidgets('numeric time editor keeps leap day and accepts midnight', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(alwaysUse24HourFormat: true),
            child: SizedBox(
              width: 280,
              child: AppDateTimeField(
                value: DateTime(2024, 2, 29, 17, 45),
                onChanged: (v) => result = v,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('17:45'), findsOneWidget);
    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final inputs = find.byType(EditableText);
    await tester.enterText(inputs.first, '00');
    await tester.enterText(inputs.last, '00');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2024, 2, 29));
  });

  testWidgets('year navigation respects bounds on short screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_wrapApp(const Scaffold()));
    final result = showAppDatePicker(
      context: tester.element(find.byType(Scaffold)),
      initialDate: DateTime(2025, 6, 15),
      firstDate: DateTime(2024, 2, 29, 18),
      lastDate: DateTime(2026, 2, 12),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('June 2025'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    expect(find.text('February 2026'), findsOneWidget);
    await tester.ensureVisible(find.text('12'));
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Apply'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(await result, DateTime(2026, 2, 12));
  });

  testWidgets(
    'range normalizes reverse selection and excludes unavailable presets',
    (tester) async {
      await tester.pumpWidget(_wrapApp(const Scaffold()));
      final result = showAppDateRangePicker(
        context: tester.element(find.byType(Scaffold)),
        firstDate: DateTime(2024, 2, 20, 9),
        lastDate: DateTime(2024, 2, 29, 19),
      );
      await tester.pumpAndSettle();
      expect(find.text('Last 30 days'), findsNothing);
      await tester.tap(find.text('29'));
      await tester.pump();
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(
        await result,
        DateTimeRange(start: DateTime(2024, 2, 20), end: DateTime(2024, 2, 29)),
      );
    },
  );
}
