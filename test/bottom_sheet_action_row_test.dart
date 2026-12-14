import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_themes.dart';
import 'package:pecunia/widgets/app_bottom_sheet/bottom_sheet_action_row.dart';

void main() {
  testWidgets(
    'BottomSheetActionRow normalizes button constraints with AppThemes',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemes.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BottomSheetActionRow(
              action: ElevatedButton(
                onPressed: () {},
                child: const Text('Done'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Done'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
