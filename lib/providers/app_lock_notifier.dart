import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLockError { badPin, biometricFailed, pinRequired, lockedOut }

final localAuthenticationProvider = Provider<LocalAuthentication>(
  (_) => LocalAuthentication(),
);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final appLockClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

class AppLockState {
  final bool enabled;
  final bool unlocked;
  final bool biometricAvailable;
  final bool biometricEnabled;
  final bool hasPin;
  final AppLockError? error;
  final DateTime? lockoutUntil;
  final int lockDelaySeconds;

  const AppLockState({
    this.enabled = false,
    this.unlocked = true,
    this.biometricAvailable = false,
    this.biometricEnabled = true,
    this.hasPin = false,
    this.error,
    this.lockoutUntil,
    this.lockDelaySeconds = 3,
  });

  bool get canUseBiometrics => biometricAvailable && biometricEnabled;

  bool isLockedOutAt(DateTime now) =>
      lockoutUntil != null && now.isBefore(lockoutUntil!);

  bool get isLockedOut => isLockedOutAt(DateTime.now());

  AppLockState copyWith({
    bool? enabled,
    bool? unlocked,
    bool? biometricAvailable,
    bool? biometricEnabled,
    bool? hasPin,
    AppLockError? error,
    bool clearError = false,
    DateTime? lockoutUntil,
    bool clearLockout = false,
    int? lockDelaySeconds,
  }) => AppLockState(
    enabled: enabled ?? this.enabled,
    unlocked: unlocked ?? this.unlocked,
    biometricAvailable: biometricAvailable ?? this.biometricAvailable,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    hasPin: hasPin ?? this.hasPin,
    error: clearError ? null : (error ?? this.error),
    lockoutUntil: clearLockout ? null : (lockoutUntil ?? this.lockoutUntil),
    lockDelaySeconds: lockDelaySeconds ?? this.lockDelaySeconds,
  );
}

class AppLockNotifier extends Notifier<AppLockState> {
  static const prefsKey = 'app_lock_enabled';
  static const biometricPrefsKey = 'app_lock_biometric_enabled';
  static const pinStorageKey = 'pecunia_app_lock_pin';
  static const failedAttemptsPrefsKey = 'app_lock_failed_attempts';
  static const lockoutUntilPrefsKey = 'app_lock_lockout_until_ms';
  static const lockDelayPrefsKey = 'app_lock_delay_seconds';
  static const availableLockDelays = [0, 3, 15, 60, 300];
  static const _hashPrefix = 'v1:';
  static const _pbkdf2Iterations = 50000;
  static const _maxAttemptsBeforeLockout = 5;

  static final RegExp pinPattern = RegExp(r'^\d{4,12}$');
  static const lockDelay = Duration(seconds: 3);

  var _isAuthenticating = false;
  var _isUnlockBiometricInFlight = false;
  Timer? _lockTimer;
  DateTime? _backgroundedAt;

  LocalAuthentication get _localAuth => ref.read(localAuthenticationProvider);
  FlutterSecureStorage get _secureStorage => ref.read(secureStorageProvider);
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  DateTime Function() get _now => ref.read(appLockClockProvider);

  @override
  AppLockState build() {
    ref.onDispose(_cancelPendingLock);
    final enabled = _prefs.getBool(prefsKey) ?? false;
    final biometricEnabled = _prefs.getBool(biometricPrefsKey) ?? true;
    final lockDelaySeconds =
        _prefs.getInt(lockDelayPrefsKey) ?? lockDelay.inSeconds;
    final lockoutMs = _prefs.getInt(lockoutUntilPrefsKey);
    final lockoutUntil = lockoutMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lockoutMs)
        : null;
    final activeLockout = lockoutUntil != null && _now().isBefore(lockoutUntil)
        ? lockoutUntil
        : null;
    Future.microtask(_refreshCapability);
    return AppLockState(
      enabled: enabled,
      unlocked: !enabled,
      biometricEnabled: biometricEnabled,
      hasPin: false,
      lockoutUntil: activeLockout,
      error: activeLockout != null ? AppLockError.lockedOut : null,
      lockDelaySeconds: lockDelaySeconds,
    );
  }

  Future<({bool ok, String? value})> _readStoredPinResult() async {
    try {
      return (ok: true, value: await _secureStorage.read(key: pinStorageKey));
    } catch (_) {
      return (ok: false, value: null);
    }
  }

  Future<String?> _readStoredPin() async => (await _readStoredPinResult()).value;

  Future<bool> _writeStoredPin(String value) async {
    try {
      await _secureStorage.write(key: pinStorageKey, value: value);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _deleteStoredPin() async {
    try {
      await _secureStorage.delete(key: pinStorageKey);
    } catch (_) {
      try {
        await _secureStorage.write(key: pinStorageKey, value: null);
      } catch (_) {}
    }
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
    final pinResult = await _readStoredPinResult();
    final hasPin = pinResult.value != null && pinResult.value!.isNotEmpty;
    if (!ref.mounted) return;

    // Only auto-disable app lock when secure storage succeeded and confirmed
    // no PIN exists; transient keystore errors must never unlock the app.
    if (pinResult.ok && state.enabled && !hasPin && !biometricAvailable) {
      await _prefs.setBool(prefsKey, false);
      if (!ref.mounted) return;
      state = state.copyWith(
        enabled: false,
        unlocked: true,
        biometricAvailable: false,
        hasPin: false,
        clearError: true,
        clearLockout: true,
      );
      return;
    }

    state = state.copyWith(
      biometricAvailable: biometricAvailable,
      hasPin: pinResult.ok ? hasPin : state.hasPin,
    );
  }

  Future<void> setEnabled(bool enabled, {String? pin}) async {
    if (enabled) {
      if (pin != null) {
        if (!pinPattern.hasMatch(pin)) {
          state = state.copyWith(error: AppLockError.pinRequired);
          return;
        }
        final hashed = await _hashPin(pin);
        final ok = await _writeStoredPin(hashed);
        if (!ok) {
          state = state.copyWith(error: AppLockError.pinRequired);
          return;
        }
      } else {
        final existing = await _readStoredPin();
        if (existing == null || existing.isEmpty) {
          state = state.copyWith(error: AppLockError.pinRequired);
          return;
        }
      }
    } else {
      await _deleteStoredPin();
      await _resetLockoutCounters();
    }

    await _prefs.setBool(prefsKey, enabled);
    if (!ref.mounted) return;
    _cancelPendingLock();
    state = state.copyWith(
      enabled: enabled,
      unlocked: true,
      hasPin: enabled,
      clearError: true,
      clearLockout: true,
    );
    await _refreshCapability();
  }

  Future<bool> changePin(String newPin) async {
    if (!pinPattern.hasMatch(newPin)) {
      state = state.copyWith(error: AppLockError.pinRequired);
      return false;
    }
    final hashed = await _hashPin(newPin);
    final ok = await _writeStoredPin(hashed);
    if (!ok) {
      state = state.copyWith(error: AppLockError.pinRequired);
      return false;
    }
    if (!ref.mounted) return true;
    state = state.copyWith(hasPin: true, clearError: true);
    return true;
  }

  Future<bool> setBiometricEnabled(bool enabled, {String? verifyReason}) async {
    if (enabled && verifyReason != null) {
      final verified = await _authenticate(reason: verifyReason);
      if (!verified) return false;
    }
    await _prefs.setBool(biometricPrefsKey, enabled);
    if (!ref.mounted) return true;
    state = state.copyWith(biometricEnabled: enabled, clearError: true);
    return true;
  }

  Future<bool> verifyBiometrics({required String reason}) =>
      _authenticate(reason: reason);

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
    _isUnlockBiometricInFlight = true;
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
      if (!ref.mounted) return ok;
      if (ok) {
        _cancelPendingLock();
        await _resetLockoutCounters();
        if (!ref.mounted) return ok;
        state = state.copyWith(
          unlocked: true,
          clearError: true,
          clearLockout: true,
        );
      }
      return ok;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(error: AppLockError.biometricFailed);
      }
      return false;
    } finally {
      _isUnlockBiometricInFlight = false;
      _isAuthenticating = false;
    }
  }

  Future<bool> verifyCurrentPin(String pin) async {
    final stored = await _readStoredPin();
    if (stored == null || stored.isEmpty) return false;
    return _verifyStoredPin(pin, stored);
  }

  Future<bool> unlockWithPin(String pin) async {
    final currentLockout = state.lockoutUntil;
    if (currentLockout != null && _now().isBefore(currentLockout)) {
      state = state.copyWith(error: AppLockError.lockedOut);
      return false;
    }

    final stored = await _readStoredPin();
    if (stored != null && stored.isNotEmpty) {
      final matched = await _verifyStoredPin(pin, stored);
      if (matched) {
        if (!stored.startsWith(_hashPrefix) && pinPattern.hasMatch(pin)) {
          await _writeStoredPin(await _hashPin(pin));
        }
        await _resetLockoutCounters();
        if (!ref.mounted) return true;
        _cancelPendingLock();
        state = state.copyWith(
          unlocked: true,
          clearError: true,
          clearLockout: true,
        );
        return true;
      }
    }

    final attempts = (_prefs.getInt(failedAttemptsPrefsKey) ?? 0) + 1;
    await _prefs.setInt(failedAttemptsPrefsKey, attempts);
    if (attempts >= _maxAttemptsBeforeLockout) {
      final exponent = attempts - _maxAttemptsBeforeLockout;
      final seconds = min(300, 30 * (1 << min(exponent, 4)));
      final until = _now().add(Duration(seconds: seconds));
      await _prefs.setInt(lockoutUntilPrefsKey, until.millisecondsSinceEpoch);
      if (!ref.mounted) return false;
      state = state.copyWith(
        error: AppLockError.lockedOut,
        lockoutUntil: until,
      );
      return false;
    }

    if (!ref.mounted) return false;
    state = state.copyWith(error: AppLockError.badPin, clearLockout: true);
    return false;
  }

  Future<void> _resetLockoutCounters() async {
    await _prefs.remove(failedAttemptsPrefsKey);
    await _prefs.remove(lockoutUntilPrefsKey);
  }

  Future<String> _hashPin(String pin) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _derivePinHash(pin, salt);
    return '$_hashPrefix${base64UrlEncode(salt)}:${base64UrlEncode(hash)}';
  }

  Future<bool> _verifyStoredPin(String inputPin, String stored) async {
    if (!stored.startsWith(_hashPrefix)) {
      return _constantTimeEquals(utf8.encode(stored), utf8.encode(inputPin));
    }
    final payload = stored.substring(_hashPrefix.length);
    final parts = payload.split(':');
    if (parts.length != 2) return false;
    try {
      final salt = base64Url.decode(parts[0]);
      final expectedHash = base64Url.decode(parts[1]);
      final actualHash = await _derivePinHash(inputPin, salt);
      return _constantTimeEquals(expectedHash, actualHash);
    } catch (_) {
      return false;
    }
  }

  Future<List<int>> _derivePinHash(String pin, List<int> salt) {
    final pinBytes = utf8.encode(pin);
    final saltCopy = List<int>.from(salt);
    return Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: _pbkdf2Iterations,
        bits: 256,
      );
      final key = await pbkdf2.deriveKey(
        secretKey: SecretKey(pinBytes),
        nonce: saltCopy,
      );
      return key.extractBytes();
    });
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  void _cancelPendingLock() {
    _lockTimer?.cancel();
    _lockTimer = null;
    _backgroundedAt = null;
  }

  Future<void> setLockDelaySeconds(int seconds) async {
    await _prefs.setInt(lockDelayPrefsKey, seconds);
    if (!ref.mounted) return;
    state = state.copyWith(lockDelaySeconds: seconds);
  }

  /// Schedules locking after the configured delay when the app becomes inactive/paused.
  void onAppInactive() {
    if (!state.enabled ||
        !state.unlocked ||
        _isUnlockBiometricInFlight ||
        _isAuthenticating) {
      return;
    }
    final delay = Duration(seconds: state.lockDelaySeconds);
    if (delay == Duration.zero) {
      lock();
      return;
    }
    _backgroundedAt ??= _now();
    _lockTimer ??= Timer(delay, () {
      _lockTimer = null;
      _backgroundedAt = null;
      lock();
    });
  }

  /// Cancels a pending lock if resumed before the configured delay, or locks immediately
  /// if it has already elapsed (e.g. when OS timers were suspended).
  void onAppResumed() {
    final backgroundedAt = _backgroundedAt;
    _cancelPendingLock();
    final delay = Duration(seconds: state.lockDelaySeconds);
    if (backgroundedAt != null && _now().difference(backgroundedAt) >= delay) {
      lock();
    }
  }

  void lock() {
    _cancelPendingLock();
    if (state.enabled && !_isUnlockBiometricInFlight) {
      state = state.copyWith(unlocked: false, clearError: true);
    }
  }
}

final appLockNotifierProvider = NotifierProvider<AppLockNotifier, AppLockState>(
  AppLockNotifier.new,
);
