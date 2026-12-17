import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/app_constants.dart';
import 'package:pecunia/widgets/settings_section.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pecunia/util/app_snackbars.dart';

class AboutSettingsCard extends StatelessWidget {
  const AboutSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SettingsCard(
      child: Column(
        children: [
          SettingsNavTile(
            icon: Icons.favorite_rounded,
            iconColor: AppColors.expenseAccent(context),
            title: l10n.profileDonate,
            onTap: () => context.push(AppRoute.donate.path),
          ),
          const SettingsDivider(),
          SettingsNavTile(
            icon: Icons.mail_outline_rounded,
            iconColor: AppColors.onSurfaceVariant(context),
            title: l10n.profileSupport,
            subtitle: AppConstants.supportEmail,
            trailingIcon: Icons.open_in_new_rounded,
            onTap: () => _launchUrl(context),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context) async {
    final Uri url = Uri.parse('mailto:${AppConstants.supportEmail}');
    if (!await launchUrl(url) && context.mounted) {
      showAppErrorSnackBar(context, AppLocalizations.of(context).error);
    }
  }
}
