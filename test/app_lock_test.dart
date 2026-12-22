import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/lock/app_lock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecureStorage extends FlutterSecureStorage {
  final Map<String, String> data = {};
  bool throwOnRead = false;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (throwOnRead) throw Exception('keystore temporarily unavailable');
    return data[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    data.remove(key);
  }
}

class _FakeLocalAuth extends LocalAuthentication {
  bool canCheck = true;
  List<BiometricType> available = const [BiometricType.face];
  bool authResult = true;
  bool shouldThrow = false;

  @override
  Future<bool> get canCheckBiometrics async => canCheck;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => available;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    if (shouldThrow) throw Exception('biometric error');
    return authResult;
  }
}

void main() {
  late _FakeSecureStorage storage;
  late _FakeLocalAuth localAuth;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = _FakeSecureStorage();
    localAuth = _FakeLocalAuth();
  });

  Future<ProviderContainer> createContainer({
    DateTime Function()? clock,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        secureStorageProvider.overrideWithValue(storage),
        localAuthenticationProvider.overrideWithValue(localAuth),
        if (clock != null) appLockClockProvider.overrideWithValue(clock),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('setEnabled(true, pin) keeps app unlocked', () async {
    final container = await createContainer();

    await container
        .read(appLockNotifierProvider.notifier)
        .setEnabled(true, pin: '1234');

    final state = container.read(appLockNotifierProvider);
    expect(state.enabled, isTrue);
    expect(state.unlocked, isTrue);
    expect(state.hasPin, isTrue);
    expect(storage.data[AppLockNotifier.pinStorageKey], startsWith('v1:'));
  });

  test('rejects non-digit PINs, migrates legacy plaintext PIN, locks out after 5 failures, deletes PIN on disable', () async {
    final container = await createContainer();
    final notifier = container.read(appLockNotifierProvider.notifier);

    await notifier.setEnabled(true, pin: '12-34');
    expect(container.read(appLockNotifierProvider).enabled, isFalse);
    expect(
      container.read(appLockNotifierProvider).error,
      AppLockError.pinRequired,
    );

    // Legacy plaintext migration
    storage.data[AppLockNotifier.pinStorageKey] = '5678';
    await notifier.setEnabled(true);
    notifier.lock();
    expect(await notifier.unlockWithPin('5678'), isTrue);
    expect(storage.data[AppLockNotifier.pinStorageKey], startsWith('v1:'));

    // 5 failed attempts trigger lockout
    notifier.lock();
    for (var i = 0; i < 4; i++) {
      expect(await notifier.unlockWithPin('0000'), isFalse);
      expect(
        container.read(appLockNotifierProvider).error,
        AppLockError.badPin,
      );
    }
    expect(await notifier.unlockWithPin('0000'), isFalse);
    expect(
      container.read(appLockNotifierProvider).error,
      AppLockError.lockedOut,
    );
    expect(container.read(appLockNotifierProvider).isLockedOut, isTrue);
    // Even correct PIN is blocked while locked out
    expect(await notifier.unlockWithPin('5678'), isFalse);

    // Disabling deletes stored PIN
    await notifier.setEnabled(false);
    expect(storage.data.containsKey(AppLockNotifier.pinStorageKey), isFalse);
  });

  test('disables lock cleanly if enabled in prefs without stored PIN or biometrics', () async {
    localAuth.canCheck = false;
    localAuth.available = const [];
    SharedPreferences.setMockInitialValues({AppLockNotifier.prefsKey: true});
    final container = await createContainer();
    container.read(appLockNotifierProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final state = container.read(appLockNotifierProvider);
    expect(state.enabled, isFalse);
    expect(state.unlocked, isTrue);
  });

  test('does not disable lock on transient secure storage read error', () async {
    localAuth.canCheck = false;
    localAuth.available = const [];
    storage.throwOnRead = true;
    SharedPreferences.setMockInitialValues({AppLockNotifier.prefsKey: true});
    final container = await createContainer();
    container.read(appLockNotifierProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final state = container.read(appLockNotifierProvider);
    expect(state.enabled, isTrue);
    expect(state.unlocked, isFalse);
  });

  test('lock(), unlockWithPin(), and changePin() work as expected', () async {
    final container = await createContainer();
    final notifier = container.read(appLockNotifierProvider.notifier);

    await notifier.setEnabled(true, pin: '4321');
    notifier.lock();
    expect(container.read(appLockNotifierProvider).unlocked, isFalse);

    expect(await notifier.unlockWithPin('0000'), isFalse);
    expect(container.read(appLockNotifierProvider).error, AppLockError.badPin);

    expect(await notifier.unlockWithPin('4321'), isTrue);
    expect(container.read(appLockNotifierProvider).unlocked, isTrue);

    expect(await notifier.changePin('9999'), isTrue);
    notifier.lock();
    expect(await notifier.unlockWithPin('9999'), isTrue);
  });

  test(
    'biometric toggle and unlockWithBiometrics handle success/cancel/error',
    () async {
      final container = await createContainer();
      final notifier = container.read(appLockNotifierProvider.notifier);

      await notifier.setEnabled(true, pin: '1234');

      // Disable biometrics
      await notifier.setBiometricEnabled(false);
      expect(container.read(appLockNotifierProvider).biometricEnabled, isFalse);

      // Enabling fails if verification returns false
      localAuth.authResult = false;
      expect(
        await notifier.setBiometricEnabled(true, verifyReason: 'Verify'),
        isFalse,
      );
      expect(container.read(appLockNotifierProvider).biometricEnabled, isFalse);

      // Enabling succeeds if verification returns true
      localAuth.authResult = true;
      expect(
        await notifier.setBiometricEnabled(true, verifyReason: 'Verify'),
        isTrue,
      );
      expect(container.read(appLockNotifierProvider).biometricEnabled, isTrue);

      // Cancel on unlock does not show badPin
      notifier.lock();
      localAuth.authResult = false;
      expect(await notifier.unlockWithBiometrics(reason: 'Unlock'), isFalse);
      expect(container.read(appLockNotifierProvider).error, isNull);

      // Exception on unlock sets biometricFailed
      localAuth.shouldThrow = true;
      expect(await notifier.unlockWithBiometrics(reason: 'Unlock'), isFalse);
      expect(
        container.read(appLockNotifierProvider).error,
        AppLockError.biometricFailed,
      );

      // Success unlocks
      localAuth.shouldThrow = false;
      localAuth.authResult = true;
      expect(await notifier.unlockWithBiometrics(reason: 'Unlock'), isTrue);
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);
    },
  );

  testWidgets('AppLockScreen inside Overlay accepts PIN input and unlocks', (
    tester,
  ) async {
    localAuth.canCheck = false;
    localAuth.available = const [];
    final container = await createContainer();

    await tester.runAsync(() async {
      await container
          .read(appLockNotifierProvider.notifier)
          .setEnabled(true, pin: '1234');
    });
    container.read(appLockNotifierProvider.notifier).lock();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) {
            return Consumer(
              builder: (context, ref, _) {
                final locked = ref.watch(
                  appLockNotifierProvider.select(
                    (s) => s.enabled && !s.unlocked,
                  ),
                );
                if (!locked) return child ?? const SizedBox.shrink();
                return Overlay(
                  initialEntries: [
                    OverlayEntry(builder: (_) => const AppLockScreen()),
                  ],
                );
              },
            );
          },
          home: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    await tester.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        if (container.read(appLockNotifierProvider).unlocked) break;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(container.read(appLockNotifierProvider).unlocked, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'onAppInactive locks after 3 seconds and cancels if resumed early',
    (tester) async {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final container = await createContainer(clock: () => now);
      final notifier = container.read(appLockNotifierProvider.notifier);

      await tester.runAsync(() => notifier.setEnabled(true, pin: '1234'));
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);

      // Resumed within 2 seconds -> stays unlocked.
      notifier.onAppInactive();
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);
      await tester.pump(const Duration(seconds: 2));
      now = now.add(const Duration(seconds: 2));
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);

      notifier.onAppResumed();
      await tester.pump(const Duration(seconds: 5));
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);

      // Inactive for full 3 seconds -> locks via timer.
      notifier.onAppInactive();
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(appLockNotifierProvider).unlocked, isFalse);
    },
  );

  test(
    'onAppResumed locks immediately if 3+ seconds elapsed while suspended',
    () async {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final container = await createContainer(clock: () => now);
      final notifier = container.read(appLockNotifierProvider.notifier);

      await notifier.setEnabled(true, pin: '1234');
      expect(container.read(appLockNotifierProvider).unlocked, isTrue);

      notifier.onAppInactive();
      // Simulate OS suspending timers for 4 seconds before resume.
      now = now.add(const Duration(seconds: 4));
      notifier.onAppResumed();

      expect(container.read(appLockNotifierProvider).unlocked, isFalse);
    },
  );

  test('setLockDelaySeconds(0) locks immediately on onAppInactive', () async {
    final container = await createContainer();
    final notifier = container.read(appLockNotifierProvider.notifier);

    await notifier.setEnabled(true, pin: '1234');
    await notifier.setLockDelaySeconds(0);
    expect(container.read(appLockNotifierProvider).lockDelaySeconds, 0);
    expect(container.read(appLockNotifierProvider).unlocked, isTrue);

    notifier.onAppInactive();
    expect(container.read(appLockNotifierProvider).unlocked, isFalse);
  });

  test('setLockDelaySeconds(15) respects custom delay on resume', () async {
    var now = DateTime(2026, 1, 1, 12, 0, 0);
    final container = await createContainer(clock: () => now);
    final notifier = container.read(appLockNotifierProvider.notifier);

    await notifier.setEnabled(true, pin: '1234');
    await notifier.setLockDelaySeconds(15);

    // 10 seconds elapsed (< 15s) -> stays unlocked.
    notifier.onAppInactive();
    now = now.add(const Duration(seconds: 10));
    notifier.onAppResumed();
    expect(container.read(appLockNotifierProvider).unlocked, isTrue);

    // 16 seconds elapsed (>= 15s) -> locks on resume.
    notifier.onAppInactive();
    now = now.add(const Duration(seconds: 16));
    notifier.onAppResumed();
    expect(container.read(appLockNotifierProvider).unlocked, isFalse);
  });
}
