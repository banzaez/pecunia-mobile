import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/widgets/app_date_picker.dart';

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
  testWidgets('showAppDatePicker selects Yesterday quick chip in one tap', (
    tester,
  ) async {
    DateTime? result;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedYesterday = today.subtract(const Duration(days: 1));

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showAppDatePicker(
                  context: context,
                  initialDate: today,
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
    final expectedStart = today.subtract(const Duration(days: 6));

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
}
