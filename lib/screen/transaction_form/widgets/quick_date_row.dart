import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';

class QuickDateRow extends StatelessWidget {
  const QuickDateRow({
    super.key,
    required this.datetime,
    required this.isExpanded,
    required this.onSelectToday,
    required this.onSelectYesterday,
    required this.onToggleCustom,
  });

  final DateTime datetime;
  final bool isExpanded;
  final VoidCallback onSelectToday;
  final VoidCallback onSelectYesterday;
  final VoidCallback onToggleCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isToday = datetime.isToday;
    final isYesterday = datetime.isYesterday;
    final isCustomDate = !isToday && !isYesterday;

    final customLabel = isCustomDate
        ? '${datetime.formatDDMMYYYY} · ${datetime.formatHourMin}'
        : datetime.formatHourMin;

    return Row(
      children: [
        _DatePresetChip(
          label: l10n.dateToday,
          isSelected: isToday && !isExpanded,
          onTap: onSelectToday,
        ),
        const SizedBox(width: 8),
        _DatePresetChip(
          label: l10n.dateYesterday,
          isSelected: isYesterday && !isExpanded,
          onTap: onSelectYesterday,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _DatePresetChip(
            label: customLabel,
            icon: isExpanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.calendar_today_rounded,
            isSelected: isExpanded || isCustomDate,
            onTap: onToggleCustom,
          ),
        ),
      ],
    );
  }
}

class _DatePresetChip extends StatelessWidget {
  const _DatePresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final accent = AppColors.accentOnSurface(context);
    final foreground = isSelected
        ? accent
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorderStyle.borderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? accent.withValues(alpha: 0.14)
                    : AppBorderStyle.fillColor(brightness),
                borderRadius: AppBorderStyle.borderRadius,
                border: Border.all(
                  color: isSelected
                      ? accent
                      : AppBorderStyle.borderColor(brightness),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 15, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.text14w400(color: foreground)
                          .copyWith(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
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
