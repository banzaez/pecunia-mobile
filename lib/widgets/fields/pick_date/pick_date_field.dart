import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_value.dart';

export 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

class PickDateField extends StatelessWidget {
  const PickDateField({
    super.key,
    required this.onChanged,
    required this.type,
    required this.initDate,
    required this.format,
    required this.values,
    required this.isSelected,
    this.textStyle,
  });

  final ValueChanged<DateTime> onChanged;
  final DateType type;
  final DateTime? initDate;
  final String format;
  final List<int> values;
  final bool isSelected;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final accent = AppColors.brandAccent(context);
    final label = initDate == null
        ? ' ' * format.length
        : _capitalize(initDate!.toFormat(format, locale: locale));

    final effectiveStyle = (textStyle ?? const TextStyle(fontSize: 14))
        .copyWith(
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        );

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: isSelected ? accent : AppColors.surfaceElevated(context),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(
            color: isSelected ? accent : AppColors.cardBorder(context),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: values.isEmpty
              ? null
              : () => appBottomSheet(
                  context,
                  SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: _getValues(values: values),
                      ),
                    ),
                  ),
                ),
          onLongPress: initDate != null ? () => onChanged(initDate!) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Center(
                widthFactor: 1,
                child: Text(label, style: effectiveStyle),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  // ----------GENERATE-VALUES-------------------------------------------------------------------

  List<Widget> _getValues({required List<int> values}) =>
      List.generate(values.length, (index) {
        final date = changeDate(values[index]);
        return PickDateValue(
          onTap: onChanged,
          date: date,
          format: format,
          isSelected: getCurrentValue() == values[index],
        );
      });

  // ----------CHANGE-DATE-----------------------------------------------------------------------

  DateTime changeDate(int value) {
    final currentDate = initDate ?? DateTime.now();

    final int targetYear = type == DateType.year ? value : currentDate.year;
    final int targetMonth = type == DateType.month ? value : currentDate.month;
    final int maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final int targetDay = type == DateType.day
        ? value
        : currentDate.day.clamp(1, maxDay);

    return DateTime(
      targetYear,
      targetMonth,
      targetDay,
      type == DateType.hour ? value : currentDate.hour,
      type == DateType.minute ? value : currentDate.minute,
    );
  }

  int getCurrentValue() => switch (type) {
    DateType.year => initDate?.year ?? 0,
    DateType.month => initDate?.month ?? 0,
    DateType.day => initDate?.day ?? 0,
    DateType.hour => initDate?.hour ?? 0,
    DateType.minute => initDate?.minute ?? 0,
  };
}
