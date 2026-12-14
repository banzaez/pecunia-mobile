import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLockState {
  final bool enabled;
  final bool unlocked;
  final bool biometricAvailable;
  final bool hasPin;
  final String? error;

  const AppLockState({
    this.enabled = false,
    this.unlocked = true,
    this.biometricAvailable = false,
    this.hasPin = false,
    this.error,
  });

  AppLockState copyWith({
    bool? enabled,
    bool? unlocked,
    bool? biometricAvailable,
    bool? hasPin,
    String? error,
    bool clearError = false,
  }) => AppLockState(
    enabled: enabled ?? this.enabled,
    unlocked: unlocked ?? this.unlocked,
    biometricAvailable: biometricAvailable ?? this.biometricAvailable,
    hasPin: hasPin ?? this.hasPin,
    error: clearError ? null : (error ?? this.error),
  );
}

class AppLockNotifier extends Notifier<AppLockState> {
  static const prefsKey = 'app_lock_enabled';
  static const pinStorageKey = 'pecunia_app_lock_pin';

  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppLockState build() {
    final enabled = _prefs.getBool(prefsKey) ?? false;
    Future.microtask(_refreshCapability);
    return AppLockState(
      enabled: enabled,
      unlocked: !enabled,
      hasPin: false,
    );
  }

  Future<void> _refreshCapability() async {
    var biometricAvailable = false;
    try {
      biometricAvailable =
          await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
    } catch (_) {
      biometricAvailable = false;
    }
    final pin = await _secureStorage.read(key: pinStorageKey);
    if (!ref.mounted) return;
    state = state.copyWith(
      biometricAvailable: biometricAvailable,
      hasPin: pin != null && pin.isNotEmpty,
    );
  }

  Future<void> setEnabled(bool enabled, {String? pin}) async {
    if (enabled) {
      if (pin != null && pin.length >= 4) {
        await _secureStorage.write(key: pinStorageKey, value: pin);
      } else {
        final existing = await _secureStorage.read(key: pinStorageKey);
        if (existing == null || existing.isEmpty) {
          state = state.copyWith(error: 'pin_required');
          return;
        }
      }
    }

    await _prefs.setBool(prefsKey, enabled);
    state = state.copyWith(
      enabled: enabled,
      unlocked: !enabled,
      hasPin: enabled,
      clearError: true,
    );
    await _refreshCapability();
  }

  Future<bool> unlockWithBiometrics({required String reason}) async {
    state = state.copyWith(clearError: true);
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
      if (ok) {
        state = state.copyWith(unlocked: true);
      }
      return ok;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final stored = await _secureStorage.read(key: pinStorageKey);
    if (stored != null && stored == pin) {
      state = state.copyWith(unlocked: true, clearError: true);
      return true;
    }
    state = state.copyWith(error: 'bad_pin');
    return false;
  }

  void lock() {
    if (state.enabled) {
      state = state.copyWith(unlocked: false, clearError: true);
    }
  }
}

final appLockNotifierProvider =
    NotifierProvider<AppLockNotifier, AppLockState>(AppLockNotifier.new);
