import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/currency_rates/widgets/edit_rate_dialog.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:pecunia/widgets/transaction_item.dart';
import 'package:pecunia/widgets/fields/app_search_field.dart';
import 'package:pecunia/widgets/fields/quantity_stepper.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    );
  }

  testWidgets(
    'Calculator uses the caret, replaces operators and clears the amount',
    (tester) async {
      final controller = TextEditingController(text: '1234');
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        wrap(
          HeroAmountField(
            controller: controller,
            autofocus: true,
            focusNode: focus,
            isExpense: true,
            accentColor: Colors.red,
            onSubmitted: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.tap(find.text('×'));
      await tester.pump();
      expect(controller.text, '12*34');
      await tester.tap(find.text('+'));
      await tester.pump();
      expect(controller.text, '12+34');
      await tester.tap(find.text('= 46'));
      await tester.pump();
      expect(controller.text, '46');
      await tester.tap(find.byTooltip('Clear amount'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(focus.hasFocus, isTrue);
    },
  );

  testWidgets(
    'Transaction row fits a large amount and delete action at 320px',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 320,
            child: TransactionItem(
              transaction: Transaction.empty().copyWith(
                amount: -123456789.25,
                description: 'Rent',
              ),
              currencySymbol: 'USD',
              isRoundUp: false,
              showDeleteButton: true,
              onDelete: () async => true,
            ),
          ),
        ),
      );
      expect(find.text('Rent'), findsOneWidget);
      expect(find.textContaining('123 456 789.25'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  group('QuantityStepper', () {
    testWidgets('increments, formats and clamps to 1', (tester) async {
      final controller = TextEditingController(text: '2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        wrap(Center(child: QuantityStepper(controller: controller))),
      );

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(controller.text, '3');

      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pump();
      expect(controller.text, '2');

      controller.text = '1';
      await tester.pump();
      final minus = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.remove_rounded),
          matching: find.byType(IconButton),
        ),
      );
      expect(minus.onPressed, isNull);

      controller.text = '0.5';
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(controller.text, '1.5');
      controller.text = '0,125';
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(controller.text, '1.125');
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pump();
      expect(controller.text, '0.125');
    });

    testWidgets('notifies onChanged after button press', (tester) async {
      final controller = TextEditingController(text: '1');
      addTearDown(controller.dispose);
      var calls = 0;
      await tester.pumpWidget(
        wrap(
          Center(
            child: QuantityStepper(
              controller: controller,
              onChanged: () => calls++,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(calls, 1);
      expect(controller.text, '2');
    });
  });

  group('AppSearchField', () {
    testWidgets('renders hint and reports changes', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;
      await tester.pumpWidget(
        wrap(
          AppSearchField(
            controller: controller,
            hint: 'Search lists...',
            onChanged: (v) => changed = v,
          ),
        ),
      );

      expect(find.text('Search lists...'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'milk');
      expect(changed, 'milk');
    });
  });

  group('app snackbars', () {
    testWidgets(
      'six second countdowns expire independently, even with accessible navigation',
      (tester) async {
        var shown = 0;
        final restored = <int>[];
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (c) => TextButton(
                onPressed: () {
                  final id = ++shown;
                  showAppUndoSnackBar(
                    c,
                    message: 'Delete $id',
                    onUndo: () => restored.add(id),
                  );
                },
                child: const Text('show'),
              ),
            ),
          ),
        );
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(accessibleNavigation: true);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.tap(find.text('show'));
        await tester.pump();
        expect(find.text('5'), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('3'), findsOneWidget);
        await tester.tap(find.text('show'));
        await tester.pump();
        expect(find.text('Undo'), findsNWidgets(2));
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('1'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Delete 1'), findsNothing);
        expect(find.text('Delete 2'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pump();
        expect(restored, [2]);
        expect(find.text('Undo'), findsNothing);
        await tester.tap(find.text('show'));
        await tester.pump();
        await tester.pump(undoDuration);
        expect(find.text('Undo'), findsNothing);
        expect(restored, [2]);
      },
    );

    testWidgets('undo snackbar shows message and invokes callback', (
      tester,
    ) async {
      var undone = false;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppUndoSnackBar(
                context,
                message: 'Item deleted',
                onUndo: () => undone = true,
              ),
              child: const Text('show'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();
      expect(find.text('Item deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(undone, isTrue);
    });
  });

  group('EditRateDialog result', () {
    testWidgets('reset pops EditRateReset, cancel null, save EditRateValue', (
      tester,
    ) async {
      EditRateResult? captured;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                captured = await showDialog<EditRateResult?>(
                  context: context,
                  builder: (_) => const EditRateDialog(
                    code: 'EUR',
                    baseCode: 'USD',
                    initialText: '0.9',
                    hintText: null,
                    hasCustom: true,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use default'));
      await tester.pumpAndSettle();
      expect(captured, isA<EditRateReset>());

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(captured, isNull);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '1.25');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(captured, isA<EditRateValue>());
      expect((captured as EditRateValue).rate, 1.25);
    });
  });
}
