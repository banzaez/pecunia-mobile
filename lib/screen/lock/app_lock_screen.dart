import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  final _pinController = TextEditingController();
  final _pinFocusNode = FocusNode();
  var _busy = false;
  var _biometricAutoPrompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPromptBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  void _autoPromptBiometric() {
    if (_biometricAutoPrompted || !mounted) return;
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
        if (!ref.read(appLockNotifierProvider).unlocked) {
          _pinFocusNode.requestFocus();
        }
      }
    }
  }

  Future<void> _submitPin() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(appLockNotifierProvider.notifier)
          .unlockWithPin(_pinController.text.trim());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _errorText(AppLockError? error, AppLocalizations l10n) => switch (error) {
    AppLockError.badPin => l10n.appLockPinError,
    AppLockError.biometricFailed => l10n.appLockBiometricError,
    AppLockError.pinRequired => l10n.appLockSetPinContent,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final errorMessage = _errorText(lock.error, l10n);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.lock_rounded,
                size: 64,
                color: AppColors.accentIndigo,
              ),
              AppSpaces.v24,
              Text(
                l10n.appLockTitle,
                textAlign: TextAlign.center,
                style: AppTextStyle.text18w700(
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              AppSpaces.v12,
              Text(
                l10n.appLockSubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyle.text14w400(
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              AppSpaces.v32,
              TextField(
                controller: _pinController,
                focusNode: _pinFocusNode,
                autofocus: true,
                obscureText: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                enabled: !_busy,
                decoration: InputDecoration(
                  labelText: l10n.appLockPinLabel,
                  floatingLabelAlignment: FloatingLabelAlignment.center,
                ),
                onSubmitted: (_) => _submitPin(),
              ),
              if (errorMessage != null) ...[
                AppSpaces.v12,
                Text(
                  errorMessage,
                  style: AppTextStyle.text14w400(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              ],
              AppSpaces.v24,
              ElevatedButton(
                onPressed: _busy ? null : _submitPin,
                child: Text(l10n.appLockUnlock),
              ),
              if (lock.canUseBiometrics) ...[
                AppSpaces.v12,
                TextButton.icon(
                  onPressed: _busy ? null : _tryBiometric,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: Text(l10n.appLockUseBiometric),
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
