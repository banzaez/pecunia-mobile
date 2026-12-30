import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/lock/app_lock_screen.dart';
import 'package:pecunia/screen/startup/startup_error_screen.dart';
import 'package:pecunia/styles/app_system_ui.dart';
import 'package:pecunia/styles/app_themes.dart';
import 'package:pecunia/util/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSystemUi.configure();

  final bootstrap = await _bootstrap();

  runApp(
    ProviderScope(
      overrides: [
        if (bootstrap.sqlProvider != null)
          sqlProviderProvider.overrideWithValue(bootstrap.sqlProvider!),
        if (bootstrap.sharedPreferences != null)
          sharedPreferencesProvider.overrideWithValue(
            bootstrap.sharedPreferences!,
          ),
        if (bootstrap.initialData != null)
          initialAppDataProvider.overrideWithValue(bootstrap.initialData!),
      ],
      child: bootstrap.error != null
          ? StartupErrorScreen(message: bootstrap.error!, onRetry: startApp)
          : const MyApp(),
    ),
  );
}

Future<void> main() async => startApp();

class _BootstrapResult {
  const _BootstrapResult({
    this.sqlProvider,
    this.sharedPreferences,
    this.initialData,
    this.error,
  });

  final SQLProvider? sqlProvider;
  final SharedPreferences? sharedPreferences;
  final InitialAppData? initialData;
  final String? error;
}

Future<_BootstrapResult> _bootstrap() async {
  try {
    final sqlProvider = SQLProvider();
    await sqlProvider.init();

    final sharedPreferences = await SharedPreferences.getInstance();
    await sqlProvider.migrateLegacyPrefsIfNeeded(sharedPreferences);
    final initialData = await InitialAppData.load(sqlProvider);

    return _BootstrapResult(
      sqlProvider: sqlProvider,
      sharedPreferences: sharedPreferences,
      initialData: initialData,
    );
  } catch (e, stackTrace) {
    AppLogger.error('Startup', e, stackTrace);
    return _BootstrapResult(error: e.toString());
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onInactive: () =>
          ref.read(appLockNotifierProvider.notifier).onAppInactive(),
      onPause: () => ref.read(appLockNotifierProvider.notifier).onAppInactive(),
      onResume: () {
        ref.read(appLockNotifierProvider.notifier).onAppResumed();
        _triggerRateSyncIfUnlocked();
      },
    );
    _applyIntlLocale(ref.read(settingsNotifierProvider).locale);
    Future.microtask(() {
      if (!mounted) return;
      _triggerRateSyncIfUnlocked();
      ref.read(shoppingListNotifierProvider.notifier).refreshLists();
    });
  }

  void _applyIntlLocale(Locale? locale) {
    final resolved = _resolveSupportedLocale(
      locale ?? PlatformDispatcher.instance.locale,
    );
    Intl.defaultLocale = resolved.toString();
  }

  void _triggerRateSyncIfUnlocked() {
    if (!mounted) return;
    final lock = ref.read(appLockNotifierProvider);
    if (!lock.enabled || lock.unlocked) {
      ref.read(currencyRateSyncProvider.notifier).syncIfNeeded();
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      appLockNotifierProvider.select((s) => !s.enabled || s.unlocked),
      (prev, next) {
        if (next && prev != true) {
          _triggerRateSyncIfUnlocked();
        }
      },
    );

    ref.listen<Locale?>(
      settingsNotifierProvider.select((s) => s.locale),
      (prev, next) => _applyIntlLocale(next),
    );

    final locale = ref.watch(settingsNotifierProvider.select((s) => s.locale));
    final themeMode = ref.watch(
      settingsNotifierProvider.select((s) => s.themeMode),
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: AppThemes.theme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeMode,
      builder: (context, child) {
        final locked = ref.watch(
          appLockNotifierProvider.select((s) => s.enabled && !s.unlocked),
        );
        return AppSystemUi.wrap(
          context,
          Stack(
            children: [
              if (child != null)
                ExcludeSemantics(
                  excluding: locked,
                  child: Visibility(
                    visible: !locked,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: IgnorePointer(
                      ignoring: locked,
                      // Keep undo notices above route changes, inside the lock.
                      child: ExcludeFocus(
                        excluding: locked,
                        child: Overlay.wrap(child: child),
                      ),
                    ),
                  ),
                ),
              if (locked)
                Overlay(
                  initialEntries: [
                    OverlayEntry(
                      opaque: true,
                      builder: (_) => const AppLockScreen(),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        final settingsLocale = ref.read(settingsNotifierProvider).locale;
        if (settingsLocale != null) return settingsLocale;
        return _resolveSupportedLocale(locale, supportedLocales);
      },
    );
  }

  Locale _resolveSupportedLocale(
    Locale? locale, [
    Iterable<Locale> supportedLocales = AppLocalizations.supportedLocales,
  ]) {
    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale?.languageCode) {
        return supportedLocale;
      }
    }
    return supportedLocales.first;
  }
}
