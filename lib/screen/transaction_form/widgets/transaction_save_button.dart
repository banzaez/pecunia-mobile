import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class TransactionSaveButton extends StatelessWidget {
  const TransactionSaveButton({
    super.key,
    required this.isExpense,
    required this.bottomPadding,
    required this.onSave,
  });

  final bool isExpense;
  final double bottomPadding;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context).withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant(context)),
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: isExpense
                ? AppColors.primary(context)
                : AppColors.incomeOnSurface(context),
            foregroundColor: isExpense
                ? AppColors.onPrimary(context)
                : AppColors.onIncome,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          onPressed: onSave,
          icon: onSave == null
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_rounded, size: 20),
          label: Text(
            l10n.settingTranSave,
            style: AppTextStyle.button(
              color: isExpense
                  ? AppColors.onPrimary(context)
                  : AppColors.onIncome,
            ),
          ),
        ),
      ),
    );
  }
}
