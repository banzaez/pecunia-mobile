part of '../shopping_list_detail_screen.dart';

class _ListActionPill extends StatelessWidget {
  const _ListActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.onSurfaceVariant(context);
    if (MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(310)) {
      return IconButton(
        tooltip: label,
        onPressed: onTap,
        icon: Icon(icon, color: fg),
      );
    }
    return SizedBox(
      height: 38,
      child: Material(
        color: AppColors.surfaceContainerLowest(context),
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.outlineVariant(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.labelMd(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
