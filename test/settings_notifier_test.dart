import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> createContainer(
    Map<String, Object> initialValues,
  ) async {
    SharedPreferences.setMockInitialValues(initialValues);
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  }

  test('migrates legacy int themeMode without throwing TypeError', () async {
    final container = await createContainer({
      'themeMode': ThemeMode.light.index,
    });
    addTearDown(container.dispose);

    final state = container.read(settingsNotifierProvider);
    expect(state.themeMode, ThemeMode.light);

    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('themeMode'), ThemeMode.light.name);
  });

  test(
    'reads string themeMode and defaults to light on unknown value',
    () async {
      final container = await createContainer({'themeMode': 'system'});
      addTearDown(container.dispose);

      expect(
        container.read(settingsNotifierProvider).themeMode,
        ThemeMode.system,
      );

      final fallbackContainer = await createContainer({
        'themeMode': 'invalid_value',
      });
      addTearDown(fallbackContainer.dispose);

      expect(
        fallbackContainer.read(settingsNotifierProvider).themeMode,
        ThemeMode.light,
      );
    },
  );

  test('updates and persists themeMode and locale', () async {
    final container = await createContainer({});
    addTearDown(container.dispose);

    final notifier = container.read(settingsNotifierProvider.notifier);
    notifier.setThemeMode(ThemeMode.light);
    notifier.setLocale(const Locale('ru'));

    final state = container.read(settingsNotifierProvider);
    expect(state.themeMode, ThemeMode.light);
    expect(state.locale, const Locale('ru'));

    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('themeMode'), 'light');
    expect(prefs.getString('locale'), 'ru');
  });

  test('persists currency code', () async {
    final container = await createContainer({});
    addTearDown(container.dispose);

    final notifier = container.read(settingsNotifierProvider.notifier);
    final usd = CurrencyService().findByCode('USD');
    notifier.setCurrency(usd);
    expect(container.read(settingsNotifierProvider).currency?.code, 'USD');
    expect(
      container.read(sharedPreferencesProvider).getString('currency'),
      'USD',
    );
  });
}
