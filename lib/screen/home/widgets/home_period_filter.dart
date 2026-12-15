import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class HomePeriodFilter extends ConsumerWidget {
  const HomePeriodFilter({super.key});

  Future<void> _pickCustomRange(BuildContext context, WidgetRef ref) async {
    final current = ref.read(homeNotifierProvider).activeRange;
    final now = DateTime.now();
    final firstDate = DateTime(2000);
    final lastDate = DateTime(now.year + 5, 12, 31);
    var start = DateTime(current.start.year, current.start.month, current.start.day);
    var end = DateTime(current.end.year, current.end.month, current.end.day);
    if (start.isBefore(firstDate)) start = firstDate;
    if (start.isAfter(lastDate)) start = lastDate;
    if (end.isAfter(lastDate)) end = lastDate;
    if (end.isBefore(start)) end = start;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(start: start, end: end),
    );
    if (picked != null && context.mounted) {
      ref
          .read(homeNotifierProvider.notifier)
          .setPeriod(HomePeriodType.custom, customRange: picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(homeNotifierProvider.select((s) => s.period));
    final typeFilter = ref.watch(
      homeNotifierProvider.select((s) => s.typeFilter),
    );

    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final surfaceLowest = AppColors.surfaceContainerLowest(context);
    final outlineVariant = AppColors.outlineVariant(context);

    final filterColor = switch (typeFilter) {
      TransactionType.expense => AppColors.expenseAccent(context),
      TransactionType.income => AppColors.incomeOnSurface(context),
      null => primary,
    };
    final filterIcon = switch (typeFilter) {
      TransactionType.expense => Icons.north_east_rounded,
      TransactionType.income => Icons.south_west_rounded,
      null => Icons.filter_list_rounded,
    };
    final filterLabel = switch (typeFilter) {
      TransactionType.expense => l10n.homeButtonExpense,
      TransactionType.income => l10n.homeButtonIncome,
      null => l10n.analyticsTotal,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _PeriodChip(
                    label: l10n.periodThisMonth,
                    isSelected: period == HomePeriodType.thisMonth,
                    onTap: () => ref
                        .read(homeNotifierProvider.notifier)
                        .setPeriod(HomePeriodType.thisMonth),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: l10n.periodLastMonth,
                    isSelected: period == HomePeriodType.lastMonth,
                    onTap: () => ref
                        .read(homeNotifierProvider.notifier)
                        .setPeriod(HomePeriodType.lastMonth),
                  ),
                  const SizedBox(width: 8),
                  _PeriodChip(
                    label: l10n.periodCustom,
                    isSelected: period == HomePeriodType.custom,
                    onTap: () => _pickCustomRange(context, ref),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: filterLabel,
            child: Material(
              color: surfaceLowest,
              shape: StadiumBorder(
                side: BorderSide(
                  color: typeFilter != null ? filterColor : outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    ref.read(homeNotifierProvider.notifier).cycleTypeFilter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(filterIcon, size: 16, color: filterColor),
                      const SizedBox(width: 4),
                      Text(
                        filterLabel,
                        style: AppTextStyle.labelMd(
                          color: typeFilter != null ? filterColor : onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.inverseSurface(context)
        : AppColors.surfaceContainerLowest(context);
    final fgColor = isSelected
        ? AppColors.inverseOnSurface(context)
        : AppColors.onSurfaceVariant(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999),
        border: isSelected
            ? null
            : Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(9999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyle.labelMd(color: fgColor),
            ),
          ),
        ),
      ),
    );
  }
}
