import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  var _busy = false;
  var _biometricAutoPrompted = false;
  Timer? _lockoutTimer;
  late final AppLifecycleListener _lifecycleListener;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _lifecycleListener = AppLifecycleListener(onResume: _autoPromptBiometric);
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPromptBiometric());
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _lifecycleListener.dispose();
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _syncLockoutTimer(DateTime? lockoutUntil) {
    if (lockoutUntil == null || !DateTime.now().isBefore(lockoutUntil)) {
      _lockoutTimer?.cancel();
      _lockoutTimer = null;
      return;
    }
    _lockoutTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _lockoutTimer?.cancel();
        _lockoutTimer = null;
        return;
      }
      setState(() {});
      final until = ref.read(appLockNotifierProvider).lockoutUntil;
      if (until == null || !DateTime.now().isBefore(until)) {
        _lockoutTimer?.cancel();
        _lockoutTimer = null;
      }
    });
  }

  void _autoPromptBiometric() {
    if (_biometricAutoPrompted || !mounted) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    final lock = ref.read(appLockNotifierProvider);
    if (!lock.canUseBiometrics) return;
    _biometricAutoPrompted = true;
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final lock = ref.read(appLockNotifierProvider);
    if (!lock.canUseBiometrics || _busy) return;
    setState(() => _busy = true);
    try {
      final l10n = AppLocalizations.of(context);
      await ref
          .read(appLockNotifierProvider.notifier)
          .unlockWithBiometrics(reason: l10n.appLockBiometricReason);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _onDigit(String digit) {
    if (_busy) return;
    AppHaptics.selection();
    setState(() => _pin += digit);
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    AppHaptics.selection();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submitPin() async {
    if (_busy || _pin.isEmpty) return;
    setState(() => _busy = true);
    try {
      final ok = await ref
          .read(appLockNotifierProvider.notifier)
          .unlockWithPin(_pin);
      if (!ok && mounted) {
        AppHaptics.error();
        _shakeController.forward(from: 0);
        setState(() => _pin = '');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _errorText(AppLockState lock, AppLocalizations l10n) =>
      switch (lock.error) {
        AppLockError.badPin => l10n.appLockPinError,
        AppLockError.biometricFailed => l10n.appLockBiometricError,
        AppLockError.pinRequired => l10n.appLockSetPinContent,
        AppLockError.lockedOut => () {
          final until = lock.lockoutUntil;
          if (until == null) return l10n.appLockPinError;
          final secs = until.difference(DateTime.now()).inSeconds;
          return secs > 0
              ? '${l10n.appLockPinError} (${secs}s)'
              : l10n.appLockPinError;
        }(),
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      appLockNotifierProvider.select((s) => s.canUseBiometrics),
      (prev, next) {
        if (next && prev != true) {
          _autoPromptBiometric();
        }
      },
    );

    final l10n = AppLocalizations.of(context);
    final lock = ref.watch(appLockNotifierProvider);
    _syncLockoutTimer(lock.lockoutUntil);
    final isLockedOut = lock.isLockedOutAt(ref.read(appLockClockProvider)());
    final controlsDisabled = _busy || isLockedOut;
    final errorMessage = _errorText(lock, l10n);
    final primary = AppColors.primary(context);
    final secondary = AppColors.secondary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.surface(context),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: (constraints.maxWidth - 32).clamp(
                    0,
                    double.infinity,
                  ),
                  minHeight: (constraints.maxHeight - 40).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Top Lock Header
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.expenseContainerColor(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              size: 28,
                              color: primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.appLockTitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.headlineMd(color: onSurface),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            errorMessage ?? l10n.appLockSubtitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.bodyMd(
                              color: errorMessage != null
                                  ? AppColors.errorOnSurface(context)
                                  : onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AnimatedBuilder(
                            animation: _shakeController,
                            builder: (context, child) {
                              final dx =
                                  math.sin(
                                    _shakeController.value * math.pi * 6,
                                  ) *
                                  (1 - _shakeController.value) *
                                  10;
                              return Transform.translate(
                                offset: Offset(dx, 0),
                                child: child,
                              );
                            },
                            child: SizedBox(
                              width: double.infinity,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 20,
                                ),
                                child: _pin.isEmpty
                                    ? Center(
                                        child: Container(
                                          width: 32,
                                          height: 2,
                                          decoration: BoxDecoration(
                                            color: outlineVariant,
                                            borderRadius: AppRadius.fullAll,
                                          ),
                                        ),
                                      )
                                    : Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 12,
                                        runSpacing: 8,
                                        children: List.generate(
                                          _pin.length,
                                          (_) => Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: primary,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Numeric Keypad + Confirm Button
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 264,
                          child: Column(
                            children: [
                              for (final row in const [
                                ['1', '2', '3'],
                                ['4', '5', '6'],
                                ['7', '8', '9'],
                              ]) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (final digit in row)
                                      _KeypadDigitButton(
                                        digit: digit,
                                        onTap: controlsDisabled
                                            ? null
                                            : () => _onDigit(digit),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                              ],
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: lock.canUseBiometrics
                                        ? Material(
                                            color:
                                                AppColors.incomeContainerColor(
                                                  context,
                                                ),
                                            shape: const CircleBorder(),
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              onTap: _busy
                                                  ? null
                                                  : _tryBiometric,
                                              child: Icon(
                                                Icons.fingerprint_rounded,
                                                size: 26,
                                                color:
                                                    AppColors.onIncomeContainerColor(
                                                      context,
                                                    ),
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                  _KeypadDigitButton(
                                    digit: '0',
                                    onTap: controlsDisabled
                                        ? null
                                        : () => _onDigit('0'),
                                  ),
                                  SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: Material(
                                      color: Colors.transparent,
                                      shape: const CircleBorder(),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: controlsDisabled
                                            ? null
                                            : _onBackspace,
                                        child: Icon(
                                          Icons.backspace_outlined,
                                          size: 24,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: (controlsDisabled || _pin.isEmpty)
                                      ? null
                                      : _submitPin,
                                  child: Text(l10n.appLockUnlock),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (lock.canUseBiometrics) ...[
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: _busy ? null : _tryBiometric,
                            icon: Icon(
                              Icons.face_rounded,
                              size: 18,
                              color: secondary,
                            ),
                            label: Text(
                              l10n.appLockUseBiometric,
                              style: AppTextStyle.labelMd(color: secondary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadDigitButton extends StatelessWidget {
  const _KeypadDigitButton({required this.digit, required this.onTap});

  final String digit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Material(
        color: AppColors.surfaceContainerLowest(context),
        shape: CircleBorder(
          side: BorderSide(color: AppColors.outlineVariant(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              digit,
              style: AppTextStyle.headlineMd(
                color: AppColors.onSurface(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
