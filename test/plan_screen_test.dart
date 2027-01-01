import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/screen/plan/plan_screen.dart';
import 'package:pecunia/widgets/total_header.dart';

void main() {
  testWidgets(
    'narrow wallet card with large text retains goal and forecast controls',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final wallet = Wallet.empty().copyWith(id: 1);
      final plan = MonthPlan(
        123456789,
        [Goal(1, 'Holiday in the mountains', 60000, null, [])],
        [],
        DateTime(2026, 12),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            planProvider((id: 1, currency: null))
                .overrideWith((ref) async => plan),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.6),
              ),
              child: Scaffold(
                body: ListView(
                  children: [
                    TotalHeader(
                      total: const AnalyticsTotal(1234567.89, 1234567.89, 0),
                      previousLabel: 'November',
                      periodLabel: 'December 2026',
                      onAnalytics: () {},
                      isRoundUp: false,
                      showBalance: true,
                      onToggleBalance: () {},
                      footer: PlanButton(wallet),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Monthly plan'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Savings goals'), findsOneWidget);
      expect(find.textContaining('Available this month'), findsOneWidget);
    },
  );

  testWidgets(
    'hidden wallet still offers goals without exposing amounts or names',
    (tester) async {
      final wallet = Wallet.empty().copyWith(id: 1);
      final plan = MonthPlan(
        12345,
        [Goal(1, 'Secret', 999, null, [])],
        [],
        DateTime(2026, 2),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            planProvider((id: 1, currency: null))
                .overrideWith((ref) async => plan),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(body: PlanButton(wallet, visible: false)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Secret'), findsNothing);
      expect(find.textContaining('123.45'), findsNothing);
      expect(find.text('Savings goals'), findsOneWidget);
    },
  );
  testWidgets('wallet plan shows reserves and validates contribution amount', (
    tester,
  ) async {
    final wallet = Wallet.empty().copyWith(id: 1, name: 'Card');
    final date = DateTime(2026, 12, 30);
    final goal = Goal(1, 'Trip', 10000, DateTime(2027, 1), [
      (date: date, cents: 2500),
    ]);
    final plan = MonthPlan(20000, [goal], [], date);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planProvider((id: 1, currency: null))
              .overrideWith((ref) async => plan),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: PlanButton(wallet)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('175.00'));
    await tester.pumpAndSettle();
    expect(find.textContaining('87.50'), findsOneWidget);
    await tester.ensureVisible(find.text('Set aside'));
    await tester.tap(find.text('Set aside'));
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    await tester.enterText(field, '76');
    await tester.pump();
    final save = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(field, '75');
    await tester.pump();
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });
}
