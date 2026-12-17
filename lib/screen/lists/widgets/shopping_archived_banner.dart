import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';

class ShoppingArchivedBanner extends StatelessWidget {
  const ShoppingArchivedBanner({super.key, required this.onRestoreTap});

  final VoidCallback onRestoreTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer(context),
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: AppColors.onSurfaceVariant(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.shoppingListArchivedBanner,
              style: AppTextStyle.labelMd(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            onPressed: onRestoreTap,
            child: Text(l10n.shoppingListRestoreAction),
          ),
        ],
      ),
    );
  }
}
