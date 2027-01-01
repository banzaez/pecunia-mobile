import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';

class TransactionTypeControl extends StatelessWidget {
  const TransactionTypeControl({
    super.key,
    required this.value,
    required this.expenseLabel,
    required this.incomeLabel,
    required this.onChanged,
    this.transferLabel,
    this.onTransferTap,
  });

  final TransactionType value;
  final String expenseLabel;
  final String incomeLabel;
  final ValueChanged<TransactionType> onChanged;
  final String? transferLabel;
  final VoidCallback? onTransferTap;

  @override
  Widget build(BuildContext context) {
    final isExpense = value == TransactionType.expense;
    final isIncome = value == TransactionType.income;
    const expenseColor = AppColors.expense;
    final incomeColor = AppColors.incomeOnSurface(context);
    final transferColor = AppColors.primary(context);

    if (MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(300)) {
      return DropdownButtonFormField<String>(
        key: ValueKey(value),
        initialValue: value.name,
        isExpanded: true,
        items: [
          DropdownMenuItem(
            value: TransactionType.expense.name,
            child: Text(expenseLabel),
          ),
          DropdownMenuItem(
            value: TransactionType.income.name,
            child: Text(incomeLabel),
          ),
          if (transferLabel != null && onTransferTap != null)
            DropdownMenuItem(value: 'transfer', child: Text(transferLabel!)),
        ],
        onChanged: (type) {
          if (type == 'transfer') {
            onTransferTap!();
            return;
          }
          if (type != null) onChanged(TransactionType.values.byName(type));
        },
      );
    }
    return Container(
      height: 10 + MediaQuery.textScalerOf(context).scale(36),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.fullAll,
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: expenseLabel,
              isSelected: isExpense,
              activeColor: expenseColor,
              onTap: () => onChanged(TransactionType.expense),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: incomeLabel,
              isSelected: isIncome,
              activeColor: incomeColor,
              onTap: () => onChanged(TransactionType.income),
            ),
          ),
          if (transferLabel != null && onTransferTap != null)
            Expanded(
              child: _SegmentButton(
                label: transferLabel!,
                isSelected: false,
                activeColor: transferColor,
                onTap: onTransferTap!,
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected
        ? Colors.white
        : AppColors.neutralSecondary(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected ? activeColor : activeColor.withValues(alpha: 0),
        borderRadius: AppRadius.fullAll,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (!isSelected) onTap();
          },
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: fgColor),
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                builder: (context, animatedFg, _) => Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.labelLg(color: animatedFg ?? fgColor)
                      .copyWith(height: 1.1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
