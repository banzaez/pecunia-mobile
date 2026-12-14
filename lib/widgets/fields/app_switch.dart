import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class AppSwitch<T> extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.onChange,
    required this.values,
    required this.value,
    this.width,
    this.outlinedActive = false,
  });

  final List<AppSwitchValue<T>> values;
  final T value;
  final double? width;
  final ValueChanged<T> onChange;

  /// When true, renders the active pill with a glowing green outline and
  /// tinted fill (matching the Theme toggle in Settings).
  final bool outlinedActive;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: 44,
        maxWidth: width ?? double.infinity,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated(context),
          borderRadius: radius,
          border: Border.all(color: AppColors.cardBorder(context)),
        ),
        width: width ?? double.infinity,
        padding: const EdgeInsets.all(3),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(
              values.length,
              (i) => Expanded(child: _button(context, values[i])),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------------------------

  Widget _button(BuildContext context, AppSwitchValue<T> item) {
    final isActive = item.value == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = item.color ?? AppColors.brandAccent(context);
    final pillRadius = BorderRadius.circular(21);

    final Color bgColor;
    final BoxBorder? border;
    final List<BoxShadow>? shadow;
    final Color fgColor;

    if (!isActive) {
      bgColor = Colors.transparent;
      border = null;
      shadow = null;
      fgColor = AppColors.neutralSecondary(context);
    } else if (outlinedActive) {
      bgColor = AppColors.activePillFill(context);
      border = Border.all(color: activeAccent, width: 1.4);
      shadow = isDark
          ? [BoxShadow(color: activeAccent.withValues(alpha: 0.28), blurRadius: 10)]
          : null;
      fgColor = isDark ? Colors.white : activeAccent;
    } else {
      bgColor = activeAccent;
      border = null;
      shadow = null;
      fgColor = Colors.white;
    }

    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: pillRadius,
          border: border,
          boxShadow: shadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: pillRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isActive ? null : () => onChange.call(item.value),
            borderRadius: pillRadius,
            child: Container(
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icon != null) ...[
                    Icon(item.icon, size: 15, color: fgColor),
                    const SizedBox(width: 5),
                  ],
                  Flexible(
                    child: Text(
                      item.label,
                      style: AppTextStyle.text12w600(color: fgColor).copyWith(
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppSwitchValue<T> {
  AppSwitchValue({
    required this.label,
    required this.value,
    this.color,
    this.icon,
  });

  final String label;
  final T value;
  final Color? color;
  final IconData? icon;
}
