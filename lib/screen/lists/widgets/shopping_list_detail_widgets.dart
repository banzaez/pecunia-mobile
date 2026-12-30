import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';

List<String> shoppingSortLabels(AppLocalizations l10n) => [
  l10n.shopManual,
  l10n.categoriesTitle,
  l10n.shoppingItemNameLabel,
  l10n.shoppingItemPriceHint,
  l10n.shopMissing,
];

Future<int?> showShoppingSortSheet(
  BuildContext context, {
  required AppLocalizations l10n,
  required int currentOrder,
}) {
  final labels = shoppingSortLabels(l10n);
  return appBottomSheet<int>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, label) in labels.indexed)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              label,
              style: AppTextStyle.bodyLg(
                color: i == currentOrder
                    ? AppColors.primary(context)
                    : AppColors.onSurface(context),
              ),
            ),
            trailing: i == currentOrder
                ? Icon(Icons.check_rounded, color: AppColors.primary(context))
                : null,
            onTap: () => Navigator.of(context).pop(i),
          ),
      ],
    ),
  );
}

class ShoppingFinishBar extends StatelessWidget {
  const ShoppingFinishBar({
    super.key,
    required this.isFinishing,
    required this.label,
    required this.onPressed,
  });

  final bool isFinishing;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: isFinishing ? null : onPressed,
          icon: const Icon(Icons.done_all),
          label: Text(label),
        ),
      ),
    );
  }
}
