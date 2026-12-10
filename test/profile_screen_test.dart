import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/profile/profile_screen.dart';
import 'package:pecunia/screen/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildTestApp({
    required ProviderContainer container,
    required GoRouter router,
  }) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
        ),
      );

  testWidgets('ProfileScreen renders without overflow on compact viewport', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const ProfileScreen(),
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(360, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(container: container, router: router));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigates from ProfileScreen to SettingsScreen and updates theme', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: AppRoute.profile.path,
      routes: [
        GoRoute(
          path: AppRoute.profile.path,
          builder: (_, _) => const ProfileScreen(),
        ),
        GoRoute(
          path: AppRoute.settings.path,
          builder: (_, _) => const SettingsScreen(),
        ),
      ],
    );

    await tester.pumpWidget(buildTestApp(container: container, router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(container.read(settingsNotifierProvider).themeMode, ThemeMode.dark);

    await tester.tap(find.text('light'));
    await tester.pumpAndSettle();

    expect(container.read(settingsNotifierProvider).themeMode, ThemeMode.light);
    expect(tester.takeException(), isNull);
  });
}
