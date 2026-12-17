import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';

Future<int?> showPaymentDayPickerSheet(
  BuildContext context, {
  required int selectedDay,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: AppColors.sheetBackground(context),
    barrierColor: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.cardBorder(context)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PaymentDayPickerSheet(selectedDay: selectedDay),
  );
}

class _PaymentDayPickerSheet extends StatelessWidget {
  const _PaymentDayPickerSheet({required this.selectedDay});

  final int selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);
    final clamped = selectedDay.clamp(1, 31);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPadding + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BottomSheetHandle()),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.loanFieldPaymentDay,
                      style: AppTextStyle.titleLg(color: onSurface),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.expenseContainerColor(context),
                        borderRadius: AppRadius.fullAll,
                      ),
                      child: Text(
                        l10n.loanPaymentDayValue(clamped),
                        style: AppTextStyle.labelMd(
                          color: AppColors.onExpenseContainerColor(context),
                        ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: AppColors.surfaceContainerLow(context),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: AppRadius.xlAll,
              border: Border.all(color: AppColors.outlineVariant(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var row = 0; row < 5; row++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                            child: _DayCell(
                              day: row * 7 + col + 1,
                              selectedDay: clamped,
                              primary: primary,
                              onPrimary: onPrimary,
                              onSurface: onSurface,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selectedDay,
    required this.primary,
    required this.onPrimary,
    required this.onSurface,
  });

  final int day;
  final int selectedDay;
  final Color primary;
  final Color onPrimary;
  final Color onSurface;

  @override
  Widget build(BuildContext context) {
    if (day > 31) {
      return const SizedBox(height: 40);
    }
    final isSelected = day == selectedDay;
    return Semantics(
      button: true,
      selected: isSelected,
      child: SizedBox(
        height: 44,
        child: Center(
          child: Material(
            color: isSelected ? primary : Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                AppHaptics.selection();
                Navigator.of(context).pop(day);
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Text(
                    '$day',
                    style:
                        AppTextStyle.bodyMd(
                          color: isSelected ? onPrimary : onSurface,
                        ).copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : null,
                          fontFeatures: AppTextStyle.tabularFigures,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
