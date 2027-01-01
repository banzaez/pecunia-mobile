import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_date_picker.dart';

/// A controlled local date and time. Each editor changes only its own part.
class AppDateTimeField extends StatelessWidget {
  const AppDateTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.compact = false,
    this.iconColor,
    this.dateLabel,
    this.firstDate,
    this.lastDate,
  });

  final bool compact;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final Color? iconColor;
  final String? dateLabel;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _editDate(BuildContext context) async {
    final day = await showAppDatePicker(
      context: context,
      initialDate: value,
      firstDate: firstDate,
      lastDate: lastDate,
      preserveTime: true,
    );
    if (context.mounted && day != null && day != value) onChanged(day);
  }

  Future<void> _editTime(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final initialTime = TimeOfDay.fromDateTime(value);
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
        child: child!,
      ),
      initialEntryMode: TimePickerEntryMode.dial,
      confirmText: AppLocalizations.of(context).datePickerApply,
    );
    if (!context.mounted || time == null || time == initialTime) return;
    onChanged(
      DateTime(value.year, value.month, value.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final border = AppColors.outlineVariant(context);

    Widget part(IconData icon, String label, String text, VoidCallback edit) =>
        InkWell(
          onTap: edit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: iconColor ?? AppColors.primary(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyle.bodySm(
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text,
                        style: AppTextStyle.titleMd(
                          color: AppColors.onSurface(context),
                        ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    if (compact &&
        MediaQuery.sizeOf(context).width >=
            MediaQuery.textScalerOf(context).scale(210)) {
      Widget button(IconData icon, String text, VoidCallback edit) => Flexible(
        child: TextButton.icon(
          onPressed: edit,
          icon: Icon(icon, size: 16),
          label: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.onSurfaceVariant(context),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
        ),
      );
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          button(
            Icons.calendar_today_rounded,
            DateUtils.isSameDay(value, DateTime.now())
                ? l10n.dateToday
                : material.formatMediumDate(value),
            () => _editDate(context),
          ),
          button(
            Icons.access_time_rounded,
            TimeOfDay.fromDateTime(value).format(context),
            () => _editTime(context),
          ),
        ],
      );
    }
    final date = part(
      Icons.calendar_today_rounded,
      dateLabel ?? material.dateInputLabel,
      value.toRelativeDateLabel(l10n, locale),
      () => _editDate(context),
    );
    final time = part(
      Icons.access_time_rounded,
      l10n.timeLabel,
      TimeOfDay.fromDateTime(value).format(context),
      () => _editTime(context),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 320 * scale) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              date,
              Divider(height: 1, color: border),
              time,
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: date),
              VerticalDivider(width: 1, color: border),
              SizedBox(width: 60 + 90 * scale, child: time),
            ],
          ),
        );
      },
    );
  }
}
