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
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    final lock = ref.read(appLockNotifierProvider);
    if (!lock.biometricAvailable || _busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    await ref
        .read(appLockNotifierProvider.notifier)
        .unlockWithBiometrics(reason: l10n.appLockBiometricReason);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _submitPin() async {
    setState(() => _busy = true);
    await ref
        .read(appLockNotifierProvider.notifier)
        .unlockWithPin(_pinController.text.trim());
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lock = ref.watch(appLockNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                obscureText: true,
                keyboardType: TextInputType.number,
                enabled: !_busy,
                decoration: InputDecoration(labelText: l10n.appLockPinLabel),
                onSubmitted: (_) => _submitPin(),
              ),
              if (lock.error != null) ...[
                AppSpaces.v12,
                Text(
                  l10n.appLockPinError,
                  style: AppTextStyle.text14w400(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              ],
              AppSpaces.v24,
              ElevatedButton(
                onPressed: _busy ? null : _submitPin,
                child: Text(l10n.appLockUnlock),
              ),
              if (lock.biometricAvailable) ...[
                AppSpaces.v12,
                TextButton(
                  onPressed: _busy ? null : _tryBiometric,
                  child: Text(l10n.appLockUseBiometric),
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
