import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class TransferQuickAmountChip extends StatelessWidget {
  const TransferQuickAmountChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final bg = isAccent
        ? AppColors.surfaceContainerLow(context)
        : AppColors.surfaceContainerLowest(context);
    final fg = isAccent
        ? AppColors.incomeOnSurface(context)
        : AppColors.onSurface(context);

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Center(
            child: Text(label, style: AppTextStyle.labelMd(color: fg)),
          ),
        ),
      ),
    );
  }
}
