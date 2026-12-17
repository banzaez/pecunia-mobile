import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';

class LoanSegmentItem<T> {
  const LoanSegmentItem({
    required this.value,
    required this.label,
    this.icon,
    this.activeColor,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Color? activeColor;
}

class LoanSegmentedControl<T> extends StatelessWidget {
  const LoanSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.pillStyle = false,
  });

  final List<LoanSegmentItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool pillStyle;

  @override
  Widget build(BuildContext context) {
    final outerRadius = pillStyle ? AppRadius.fullAll : AppRadius.mdAll;
    final innerRadius = pillStyle ? AppRadius.fullAll : AppRadius.baseAll;

    final stackIcons =
        items.any((item) => item.icon != null) &&
        MediaQuery.sizeOf(context).width < 500;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer(context),
        borderRadius: outerRadius,
        border: pillStyle
            ? Border.all(color: AppColors.outlineVariant(context))
            : null,
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentTile<T>(
                item: item,
                stackIcon: stackIcons,
                isSelected: item.value == selected,
                radius: innerRadius,
                onTap: () {
                  if (item.value == selected) return;
                  AppHaptics.selection();
                  onChanged(item.value);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentTile<T> extends StatelessWidget {
  const _SegmentTile({
    required this.item,
    required this.stackIcon,
    required this.isSelected,
    required this.radius,
    required this.onTap,
  });

  final LoanSegmentItem<T> item;
  final bool stackIcon;
  final bool isSelected;
  final BorderRadius radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasCustomActive = item.activeColor != null;
    final bgColor = !isSelected
        ? Colors.transparent
        : (hasCustomActive
              ? item.activeColor!
              : AppColors.surfaceContainerLowest(context));
    final fgColor = !isSelected
        ? AppColors.onSurfaceVariant(context)
        : (hasCustomActive ? Colors.white : AppColors.onSurface(context));
    final border = isSelected && !hasCustomActive
        ? Border.all(color: AppColors.outlineVariant(context))
        : null;

    return Semantics(
      button: true,
      selected: isSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: border,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isSelected ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
              child: stackIcon
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.icon != null)
                          Icon(item.icon, size: 20, color: fgColor),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label,
                            style: AppTextStyle.labelMd(color: fgColor),
                          ),
                        ),
                      ],
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (item.icon != null) ...[
                            Icon(item.icon, size: 16, color: fgColor),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.labelMd(color: fgColor),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
