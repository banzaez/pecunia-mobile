import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/loans/loan_detail_screen.dart';
import 'package:pecunia/screen/loans/loan_form_screen.dart';
import 'package:pecunia/screen/loans/loans_screen.dart';
import 'package:pecunia/screen/loans/widgets/loan_param_row.dart';
import 'package:pecunia/screen/loans/widgets/loan_payment_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late SQLProvider sqlProvider;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempDir = await Directory.systemTemp.createTemp('pecunia_loans_ui_');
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

  Widget wrapApp(Widget child, {Locale locale = const Locale('en')}) {
    return ProviderScope(
      overrides: [
        sqlProviderProvider.overrideWithValue(sqlProvider),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: child,
      ),
    );
  }

  Future<void> waitUntil(WidgetTester tester, bool Function() ready) async {
    final elapsed = Stopwatch()..start();
    while (!ready() && elapsed.elapsed < const Duration(seconds: 10)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      // The loading spinner keeps scheduling frames while SQLite is busy.
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(ready(), isTrue, reason: 'Timed out waiting for loan data');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'LoanFormScreen does not overflow on small viewport with keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(360, 560);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapApp(const LoanFormScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ElevatedButton), findsOneWidget);
    },
  );

  testWidgets(
    'LoanFormScreen switches loan types and opens date picker via LoanParamRow',
    (tester) async {
      await tester.pumpWidget(wrapApp(const LoanFormScreen()));
      await tester.pumpAndSettle();

      // Default Loan category shows scheme hint
      expect(find.text('Equal monthly payments'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);

      // Switch to Credit card
      await tester.tap(find.text('Credit card'));
      await tester.pumpAndSettle();
      expect(find.text('Credit limit'), findsOneWidget);
      expect(find.text('Grace period end'), findsOneWidget);

      // Switch to Personal debt
      await tester.tap(find.text('Personal debt'));
      await tester.pumpAndSettle();
      expect(find.text('I owe'), findsOneWidget);
      expect(find.text('Owed to me'), findsOneWidget);

      // Tapping Date LoanParamRow opens showAppDatePicker
      final startDateRow = find.ancestor(
        of: find.text('Start date'),
        matching: find.byType(LoanParamRow),
      );
      await tester.ensureVisible(startDateRow);
      await tester.tap(startDateRow);
      await tester.pumpAndSettle();

      expect(find.text('Select date'), findsOneWidget);
    },
  );

  testWidgets(
    'Loan preview uses remaining debt and rejects invalid terms and rates',
    (tester) async {
      await tester.pumpWidget(wrapApp(const LoanFormScreen()));
      await tester.pumpAndSettle();
      final inputs = find.byType(TextField);
      await tester.enterText(inputs.first, '1200');
      await tester.enterText(inputs.at(1), 'Car');
      await tester.enterText(inputs.at(3), '600');
      await tester.pumpAndSettle();
      expect(find.textContaining('50.00'), findsOneWidget);
      await tester.enterText(inputs.at(4), '601');
      await tester.enterText(inputs.at(5), '1,2.3');
      await tester.tap(find.text('Add loan'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a term from 1 to 600 months').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Enter a rate from 0 to 999%'), findsOneWidget);
      expect(find.text('Monthly payment'), findsNothing);
      await tester.enterText(inputs.at(4), '12');
      await tester.enterText(inputs.at(5), '3,5');
      await tester.pumpAndSettle();
      expect(find.text('Monthly payment'), findsOneWidget);
      expect(find.text('Enter a rate from 0 to 999%'), findsNothing);
    },
  );

  testWidgets('Term shortcuts update the editable term and preview', (
    tester,
  ) async {
    await tester.pumpWidget(wrapApp(const LoanFormScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1200');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('24'));
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(4)).controller!.text,
      '24',
    );
    expect(find.textContaining('50.00'), findsOneWidget);
  });

  testWidgets(
    'Personal debt can use just a person and amount with keyboard open',
    (tester) async {
      tester.view.physicalSize = const Size(360, 610);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrapApp(const LoanFormScreen(), locale: const Locale('ru')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Личный долг'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Мне должны'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '125,50');
      await tester.enterText(find.byType(TextField).at(1), 'Мария');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      final action = find.widgetWithText(ElevatedButton, 'Добавить долг');
      expect(tester.getBottomLeft(action).dy, lessThanOrEqualTo(350));
      final container = ProviderScope.containerOf(
        tester.element(action),
        listen: false,
      );
      await tester.tap(action);
      await waitUntil(
        tester,
        () => container.read(loanNotifierProvider).loans.isNotEmpty,
      );
      final rows = await tester.runAsync(() => sqlProvider.loans.selectAll());
      expect(rows!.single.isOwedToMe, isTrue);
      expect(rows.single.name, 'Мария');
      expect(rows.single.lender, 'Мария');
      expect(rows.single.remainingPrincipal, 125.5);
    },
  );

  testWidgets('LoanFormScreen validates and saves a new loan to SQLite', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapApp(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const LoanFormScreen()),
                ),
                child: const Text('New Loan'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('New Loan'));
    await tester.pumpAndSettle();

    // Enter amount in hero field (first TextField) and title
    await tester.enterText(find.byType(TextField).at(0), '15000');
    await tester.enterText(find.byType(TextField).at(1), 'Home Mortgage');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add loan'));
    await waitUntil(tester, () => find.text('New Loan').evaluate().isNotEmpty);

    expect(find.text('New Loan'), findsOneWidget);
    final loans = await tester.runAsync(() => sqlProvider.loans.selectAll());
    expect(loans, hasLength(1));
    expect(loans!.first.name, 'Home Mortgage');
    expect(loans.first.principalAmount, 15000);
  });

  testWidgets(
    'Russian loan card keeps the full payment visible on narrow screens',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 900);
      addTearDown(tester.view.reset);
      final today = DateTime.now();
      final id = await tester.runAsync(
        () => sqlProvider.loans.insertLoan(
          Loan(
            name: 'Car',
            lender: 'Privat',
            type: LoanType.annuity,
            currency: CurrencyService().findByCode('UAH')!,
            principalAmount: 19845,
            remainingPrincipal: 19845,
            interestRate: 5,
            termMonths: 12,
            paymentDay: today.day,
            startDate: today,
            createdAt: today,
            updatedAt: today,
          ),
        ),
      );
      await tester.pumpWidget(
        wrapApp(const LoansScreen(), locale: const Locale('ru')),
      );
      await waitUntil(
        tester,
        () => find.byKey(ValueKey('next_payment_$id')).evaluate().isNotEmpty,
      );
      for (final width in [360.0, 320.0, 412.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpAndSettle();
        final amount = find.byKey(ValueKey('next_payment_$id'));
        expect(amount, findsOneWidget);
        final label = tester.widget<Text>(amount);
        final container = ProviderScope.containerOf(
          tester.element(amount),
          listen: false,
        );
        final payment = container
            .read(loansSummaryProvider)
            .nextPaymentByLoanId[id]!;
        expect(
          label.data,
          payment.formatCurrency(
            '₴',
            roundUp: container.read(settingsNotifierProvider).isRoundUp,
          ),
        );
        expect(label.overflow, isNot(TextOverflow.ellipsis));
        expect(find.text('Платёж сегодня'), findsWidgets);
        final action = find.text('Внести платёж').last;
        expect(
          tester.getRect(amount).overlaps(tester.getRect(action)),
          isFalse,
        );
        if (width == 320) {
          expect(
            tester.getRect(action).top,
            greaterThan(tester.getRect(amount).bottom),
          );
        }
        if (width >= 360) {
          expect(
            tester.getRect(action).left,
            greaterThan(tester.getRect(amount).right),
          );
          expect(
            tester.getRect(amount).left,
            tester.getRect(find.text('Платёж сегодня').last).left,
          );
        }
        expect(tester.getRect(amount).right, lessThan(width));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('LoansScreen hides redundant filters for a single credit', (
    tester,
  ) async {
    final now = DateTime(2026, 5, 1);
    await tester.runAsync(() async {
      await sqlProvider.loans.insertLoan(
        Loan(
          name: 'Car Loan',
          lender: 'Bank A',
          type: LoanType.annuity,
          currency: Loan.defaultCurrency,
          principalAmount: 20000,
          remainingPrincipal: 12000,
          interestRate: 9.5,
          termMonths: 36,
          startDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    await tester.pumpWidget(wrapApp(const LoansScreen()));
    await waitUntil(tester, () => find.text('Car Loan').evaluate().isNotEmpty);

    expect(tester.takeException(), isNull);
    expect(find.text('Total debt'), findsOneWidget);
    expect(find.text('Monthly payment'), findsNothing);
    await tester.tap(find.text('Total debt'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly payment'), findsOneWidget);
    expect(find.text('Car Loan'), findsOneWidget);
    expect(find.text('All · 1'), findsNothing);
    expect(find.text('Credits · 1'), findsNothing);
  });

  testWidgets('Payment breakdown opens on demand', (tester) async {
    final now = DateTime.now();
    final id = await tester.runAsync(
      () => sqlProvider.loans.insertLoan(
        Loan(
          name: 'Car loan',
          type: LoanType.annuity,
          currency: Loan.defaultCurrency,
          principalAmount: 1200,
          remainingPrincipal: 1200,
          interestRate: 5,
          termMonths: 12,
          startDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
    await tester.pumpWidget(wrapApp(LoanDetailScreen(loanId: id!)));
    await waitUntil(
      tester,
      () => find.byType(ExpansionTile).evaluate().isNotEmpty,
    );
    final tile = find.byType(ExpansionTile).first;
    await tester.ensureVisible(tile);
    expect(find.text('Balance after payment'), findsNothing);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Balance after payment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'LoanPaymentSheet does not overflow on small viewport with keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(360, 560);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);

      final now = DateTime(2026, 5, 1);
      final loan = Loan(
        id: 1,
        name: 'Auto Loan',
        type: LoanType.annuity,
        currency: Loan.defaultCurrency,
        principalAmount: 10000,
        remainingPrincipal: 8000,
        interestRate: 12,
        termMonths: 24,
        startDate: now,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        wrapApp(
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showLoanPaymentSheet(
                    context,
                    loan: loan,
                    initialEarly: true,
                  ),
                  child: const Text('Pay'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pay'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Full principal'));
      await tester.tap(find.text('Full principal'));
      await tester.pumpAndSettle();
      expect(find.text('8000.00'), findsOneWidget);
      expect(find.textContaining('Balance after payment'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '8001');
      await tester.pumpAndSettle();
      expect(
        find.text('Principal cannot exceed the remaining debt'),
        findsOneWidget,
      );
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('Regular'));
      await tester.tap(find.text('Regular'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '123');
      await tester.ensureVisible(find.text('Early'));
      await tester.tap(find.text('Early'));
      await tester.pumpAndSettle();
      expect(find.text('8001'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('LoanDetailScreen shows not-found state when loan is missing', (
    tester,
  ) async {
    await tester.pumpWidget(wrapApp(const LoanDetailScreen(loanId: 999)));

    await waitUntil(
      tester,
      () => find.text('Loan not found').evaluate().isNotEmpty,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoanDetailScreen)),
    );
    expect(container.read(loanNotifierProvider).hasLoaded, isTrue);
    expect(find.text('Loan not found'), findsOneWidget);
  });
}
