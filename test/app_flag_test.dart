import 'package:country_flags/country_flags.dart' show FlagCode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/widgets/app_flag.dart';

void main() {
  test('every currency has a supported country flag', () {
    for (final currency in const CurrencyService().getAll()) {
      final code = currency.flagCountryCode;
      expect(code, isNotNull, reason: currency.code);
      expect(FlagCode.fromCountryCode(code!), isNotNull, reason: currency.code);
    }
  });

  testWidgets(
    'language and RUB flags follow the system even with fixed app locale',
    (tester) async {
      final dispatcher = tester.platformDispatcher;
      addTearDown(dispatcher.clearLocaleTestValue);
      dispatcher.localeTestValue = const Locale('ru', 'KZ');
      final rub = const CurrencyService().findByCode('RUB')!;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          home: Row(
            children: [const AppFlag('ru'), AppFlag(rub.flagCountryCode)],
          ),
        ),
      );

      List<Color> stripes() => tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(AppFlag),
              matching: find.byType(ColoredBox),
            ),
          )
          .map((box) => box.color)
          .toList();
      const tricolor = [Colors.white, Color(0xff0039a6), Color(0xffd52b1e)];
      const alternative = [Colors.white, Color(0xff0083d6), Colors.white];
      expect(stripes(), [...tricolor, ...tricolor]);
      dispatcher.localeTestValue = const Locale('uk', 'UA');
      await tester.pump();
      expect(stripes(), [...alternative, ...alternative]);
      dispatcher.localeTestValue = const Locale('en', 'RU');
      await tester.pump();
      expect(stripes(), [...alternative, ...alternative]);
      dispatcher.localeTestValue = const Locale('ru');
      await tester.pump();
      expect(stripes(), [...tricolor, ...tricolor]);
    },
  );
}
