import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/app_date_picker.dart';

class HomePeriodFilter extends ConsumerWidget {
  const HomePeriodFilter({super.key});

  Future<void> _pickCustomRange(BuildContext context, WidgetRef ref) async {
    final current = ref.read(homeNotifierProvider).activeRange;
    final picked = await showAppDateRangePicker(
      context: context,
      initialDateRange: current,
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.fullAll,
        border: Border.all(
          color: isSelected ? bgColor : AppColors.outlineVariant(context),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fgColor),
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              builder: (context, animatedFg, _) => Text(
                label,
                maxLines: 1,
                style: AppTextStyle.labelMd(color: animatedFg ?? fgColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
