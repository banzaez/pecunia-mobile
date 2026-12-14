import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLockError { badPin, biometricFailed, pinRequired }

final localAuthenticationProvider = Provider<LocalAuthentication>(
  (_) => LocalAuthentication(),
);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

class AppLockState {
  final bool enabled;
  final bool unlocked;
  final bool biometricAvailable;
  final bool biometricEnabled;
  final bool hasPin;
  final AppLockError? error;

  const AppLockState({
    this.enabled = false,
    this.unlocked = true,
    this.biometricAvailable = false,
    this.biometricEnabled = true,
    this.hasPin = false,
    this.error,
  });

  bool get canUseBiometrics => biometricAvailable && biometricEnabled;

  AppLockState copyWith({
    bool? enabled,
    bool? unlocked,
    bool? biometricAvailable,
    bool? biometricEnabled,
    bool? hasPin,
    AppLockError? error,
    bool clearError = false,
  }) => AppLockState(
    enabled: enabled ?? this.enabled,
    unlocked: unlocked ?? this.unlocked,
    biometricAvailable: biometricAvailable ?? this.biometricAvailable,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    hasPin: hasPin ?? this.hasPin,
    error: clearError ? null : (error ?? this.error),
  );
}

class AppLockNotifier extends Notifier<AppLockState> {
  static const prefsKey = 'app_lock_enabled';
  static const biometricPrefsKey = 'app_lock_biometric_enabled';
  static const pinStorageKey = 'pecunia_app_lock_pin';

  var _isAuthenticating = false;

  LocalAuthentication get _localAuth => ref.read(localAuthenticationProvider);
  FlutterSecureStorage get _secureStorage => ref.read(secureStorageProvider);
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppLockState build() {
    final enabled = _prefs.getBool(prefsKey) ?? false;
    final biometricEnabled = _prefs.getBool(biometricPrefsKey) ?? true;
    Future.microtask(_refreshCapability);
    return AppLockState(
      enabled: enabled,
      unlocked: !enabled,
      biometricEnabled: biometricEnabled,
      hasPin: false,
    );
  }

  Future<void> _refreshCapability() async {
    var biometricAvailable = false;
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final available = await _localAuth.getAvailableBiometrics();
      biometricAvailable = canCheck && available.isNotEmpty;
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
          state = state.copyWith(error: AppLockError.pinRequired);
          return;
        }
      }
    }

    await _prefs.setBool(prefsKey, enabled);
    state = state.copyWith(
      enabled: enabled,
      unlocked: true,
      hasPin: enabled,
      clearError: true,
    );
    await _refreshCapability();
  }

  Future<bool> changePin(String newPin) async {
    if (newPin.length < 4) {
      state = state.copyWith(error: AppLockError.pinRequired);
      return false;
    }
    await _secureStorage.write(key: pinStorageKey, value: newPin);
    state = state.copyWith(hasPin: true, clearError: true);
    return true;
  }

  Future<bool> setBiometricEnabled(
    bool enabled, {
    String? verifyReason,
  }) async {
    if (enabled && verifyReason != null) {
      final verified = await _authenticate(reason: verifyReason);
      if (!verified) return false;
    }
    await _prefs.setBool(biometricPrefsKey, enabled);
    state = state.copyWith(biometricEnabled: enabled, clearError: true);
    return true;
  }

  Future<bool> _authenticate({required String reason}) async {
    if (_isAuthenticating) return false;
    _isAuthenticating = true;
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
    } catch (_) {
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<bool> unlockWithBiometrics({required String reason}) async {
    if (!state.canUseBiometrics || _isAuthenticating) return false;
    state = state.copyWith(clearError: true);
    _isAuthenticating = true;
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
      if (!ref.mounted) return ok;
      if (ok) {
        state = state.copyWith(unlocked: true, clearError: true);
      }
      return ok;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(error: AppLockError.biometricFailed);
      }
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final stored = await _secureStorage.read(key: pinStorageKey);
    if (stored != null && stored == pin) {
      state = state.copyWith(unlocked: true, clearError: true);
      return true;
    }
    state = state.copyWith(error: AppLockError.badPin);
    return false;
  }

  void lock() {
    if (state.enabled && !_isAuthenticating) {
      state = state.copyWith(unlocked: false, clearError: true);
    }
  }
}

final appLockNotifierProvider =
    NotifierProvider<AppLockNotifier, AppLockState>(AppLockNotifier.new);
