import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class HomePeriodFilter extends ConsumerWidget {
  const HomePeriodFilter({super.key});

  Future<void> _pickCustomRange(BuildContext context, WidgetRef ref) async {
    final current = ref.read(homeNotifierProvider).activeRange;
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: current,
    );
    if (picked != null) {
      ref
          .read(homeNotifierProvider.notifier)
          .setPeriod(HomePeriodType.custom, customRange: picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(homeNotifierProvider.select((s) => s.period));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.brandAccent(context);
    final surface = AppColors.surfaceElevated(context);
    final border = AppColors.cardBorder(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _PeriodPill(
                      label: l10n.periodThisMonth,
                      isSelected: period == HomePeriodType.thisMonth,
                      accent: accent,
                      isDark: isDark,
                      onTap: () => ref
                          .read(homeNotifierProvider.notifier)
                          .setPeriod(HomePeriodType.thisMonth),
                    ),
                  ),
                  Expanded(
                    child: _PeriodPill(
                      label: l10n.periodLastMonth,
                      isSelected: period == HomePeriodType.lastMonth,
                      accent: accent,
                      isDark: isDark,
                      onTap: () => ref
                          .read(homeNotifierProvider.notifier)
                          .setPeriod(HomePeriodType.lastMonth),
                    ),
                  ),
                  Expanded(
                    child: _PeriodPill(
                      label: l10n.periodCustom,
                      isSelected: period == HomePeriodType.custom,
                      accent: accent,
                      isDark: isDark,
                      onTap: () => _pickCustomRange(context, ref),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: surface,
            shape: CircleBorder(
              side: BorderSide(
                color: period == HomePeriodType.custom ? accent : border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pickCustomRange(context, ref),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: period == HomePeriodType.custom
                      ? accent
                      : (isDark ? Colors.white70 : const Color(0xFF334155)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeText = isDark ? Colors.white : accent;
    final inactiveText = AppColors.neutralSecondary(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.activePillFill(context) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? Border.all(color: accent, width: 1.3) : null,
        boxShadow: isSelected && isDark
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.25),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.text12w600(
                  color: isSelected ? activeText : inactiveText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
