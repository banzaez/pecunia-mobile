import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/home/widgets/first_steps.dart';
import 'package:pecunia/screen/main_shell/shortcuts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets(
    'first steps configure the existing wallet without recording income',
    (tester) async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dir = await tester.runAsync(
        () => Directory.systemTemp.createTemp('pec_onboard_'),
      );
      final sql = SQLProvider(
        encrypt: false,
        databasePath: '${dir!.path}/new.db',
      );
      await tester.runAsync(sql.init);
      final wallet = await tester.runAsync(
        () async => (await sql.wallets.selectAll()).single,
      );
      final container = ProviderContainer(
        overrides: [
          sqlProviderProvider.overrideWithValue(sql),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await sql.close();
        await dir.delete(recursive: true);
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (ctx) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: ctx,
                    builder: (_) => FirstSteps(wallet!),
                  ),
                  child: const Text('Start'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'Card');
      await tester.enterText(find.byType(EditableText).last, '175.80');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Analytics'));
      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      for (
        var i = 0;
        i < 40 && find.byType(FirstSteps).evaluate().isNotEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Could not save'), findsNothing);
      expect(find.byType(FirstSteps), findsNothing);
      expect(container.read(shortcutsProvider), [
        Shortcut.analytics,
        Shortcut.lists,
      ]);
      final total = await tester.runAsync(
        () => sql.transactions.selectTotalByWallet(wallet!.id),
      );
      expect(total!.income, 0);
      expect(total.total, 175.8);
    },
  );
}
