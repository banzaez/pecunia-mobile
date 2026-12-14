import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';

class HomeHeaderButton extends StatelessWidget {
  const HomeHeaderButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = AppColors.surfaceElevated(context);
    final borderColor = AppColors.cardBorder(context);
    final iconColor = isDark ? Colors.white : const Color(0xFF0F172A);

    final button = SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: Material(
          color: fillColor,
          shape: CircleBorder(side: BorderSide(color: borderColor)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(icon, size: 20, color: iconColor),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;

    return Tooltip(message: tooltip!, child: button);
  }
}
