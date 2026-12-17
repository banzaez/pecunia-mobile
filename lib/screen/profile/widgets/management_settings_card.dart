import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/widgets/settings_section.dart';

class ManagementSettingsCard extends StatelessWidget {
  const ManagementSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = AppColors.primary(context);

    return SettingsCard(
      child: Column(
        children: [
          SettingsNavTile(
            icon: Icons.account_balance_wallet_outlined,
            iconColor: primary,
            title: l10n.walletsButton,
            onTap: () => context.push(AppRoute.wallets.path),
          ),
          const SettingsDivider(),
          SettingsNavTile(
            icon: Icons.category_outlined,
            iconColor: primary,
            title: l10n.categoriesButton,
            onTap: () => context.push(AppRoute.categories.path),
          ),
          const SettingsDivider(),
          SettingsNavTile(
            icon: Icons.repeat_rounded,
            iconColor: primary,
            title: l10n.recurringTitle,
            onTap: () => context.push(AppRoute.recurring.path),
          ),
          const SettingsDivider(),
          SettingsNavTile(
            icon: Icons.backup_outlined,
            iconColor: primary,
            title: l10n.backupButton,
            onTap: () => context.push(AppRoute.backup.path),
          ),
        ],
      ),
    );
  }
}
