import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';

class HomeHeaderButton extends StatelessWidget {
  const HomeHeaderButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final fillColor =
        backgroundColor ?? AppColors.surfaceContainerLowest(context);
    final border = borderColor ?? AppColors.outlineVariant(context);
    final fgColor = iconColor ?? AppColors.onSurface(context);

    final button = SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: fillColor,
        shape: CircleBorder(
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: Icon(icon, size: 20, color: fgColor),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;

    return Tooltip(message: tooltip!, child: button);
  }
}
