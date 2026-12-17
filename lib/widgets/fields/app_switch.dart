import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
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
    final radius = AppRadius.fullAll;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: 44,
        maxWidth: width ?? double.infinity,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow(context),
          borderRadius: radius,
          border: Border.all(color: AppColors.outlineVariant(context)),
        ),
        width: width ?? double.infinity,
        padding: const EdgeInsets.all(4),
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
    final activeBg = item.color ?? AppColors.inverseSurface(context);
    final activeFg = item.color != null
        ? Colors.white
        : AppColors.inverseOnSurface(context);
    final pillRadius = AppRadius.fullAll;

    final Color targetBg;
    final BoxBorder? border;
    final Color fgColor;

    if (outlinedActive) {
      targetBg = AppColors.surfaceContainerLowest(context);
      border = Border.all(
        color: isActive
            ? AppColors.primary(context)
            : targetBg.withValues(alpha: 0),
        width: 1.2,
      );
      fgColor = isActive
          ? AppColors.onSurface(context)
          : AppColors.onSurfaceVariant(context);
    } else {
      targetBg = activeBg;
      border = null;
      fgColor = isActive ? activeFg : AppColors.onSurfaceVariant(context);
    }
    final bgColor = isActive ? targetBg : targetBg.withValues(alpha: 0);

    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: pillRadius,
          border: border,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: pillRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (!isActive) onChange.call(item.value);
            },
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            borderRadius: pillRadius,
            child: Container(
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              alignment: Alignment.center,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: fgColor),
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                builder: (context, animatedFg, _) {
                  final color = animatedFg ?? fgColor;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.icon != null) ...[
                        Icon(item.icon, size: 15, color: color),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          item.label,
                          style: AppTextStyle.labelMd(
                            color: color,
                          ).copyWith(fontSize: 13),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                },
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
