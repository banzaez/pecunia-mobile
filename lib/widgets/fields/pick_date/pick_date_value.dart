import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/ext_datetime.dart';

class PickDateValue extends StatelessWidget {
  const PickDateValue({
    super.key,
    required this.onTap,
    required this.date,
    required this.format,
    required this.isSelected,
    this.textStyle,
  });

  final ValueChanged<DateTime> onTap;
  final DateTime date;
  final String format;
  final bool isSelected;

  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final raw = date.toFormat(format, locale: locale);
    final label = raw.isEmpty ? raw : raw[0].toUpperCase() + raw.substring(1);
    final effectiveStyle = (textStyle ?? const TextStyle(fontSize: 14))
        .copyWith(
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        );

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Material(
          color: isSelected
              ? AppColors.accentIndigo
              : AppColors.backgroundContent(context),
          borderRadius: AppBorderStyle.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              onTap(date);
              Navigator.of(context).pop();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(label, style: effectiveStyle),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
