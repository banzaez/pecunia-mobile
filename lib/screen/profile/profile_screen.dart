import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_constants.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: CustomAppBar(title: l10n.profileTitle),
      body: _body(context, l10n),
    );
  }

  // --------------------------------------------------------------------------------------------

  Widget _body(BuildContext context, AppLocalizations l10n) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buttons(context, l10n),
            AppSpaces.v16,
            _support(context, l10n),
          ],
        ),
      ),
    ),
  );

  // --------------------------------------------------------------------------------------------

  Widget _buttons(BuildContext context, AppLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.max,
    children: [
      SizedBox(
        width: 256,
        child: ElevatedButton(
          onPressed: () => context.push(AppRoute.settings.path),
          child: Text(l10n.settingsTitle),
        ),
      ),
      AppSpaces.v16,
      SizedBox(
        width: 256,
        child: ElevatedButton(
          onPressed: () => context.push(AppRoute.wallets.path),
          child: Text(l10n.walletsButton),
        ),
      ),
      AppSpaces.v16,
      SizedBox(
        width: 256,
        child: ElevatedButton(
          onPressed: () => context.push(AppRoute.backup.path),
          child: Text(l10n.backupButton),
        ),
      ),
      AppSpaces.v16,
      SizedBox(
        width: 256,
        child: ElevatedButton(
          onPressed: () => context.push(AppRoute.donate.path),
          child: Text(l10n.profileDonate),
        ),
      ),
    ],
  );

  Widget _support(BuildContext context, AppLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextButton(
        onPressed: () => _launchUrl(context),
        child: const Text(AppConstants.supportEmail),
      ),
      Text(
        l10n.profileSupport,
        style: AppTextStyle.text12w400(color: AppColors.disable),
      ),
      AppSpaces.v16,
      Text(
        '${AppConstants.appName} ${AppConstants.appVersion}',
        style: AppTextStyle.text12w400(color: AppColors.disable),
      ),
    ],
  );

  Future<void> _launchUrl(BuildContext context) async {
    final Uri url = Uri.parse("mailto:${AppConstants.supportEmail}");
    if (!await launchUrl(url) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).error)),
      );
    }
  }
}
