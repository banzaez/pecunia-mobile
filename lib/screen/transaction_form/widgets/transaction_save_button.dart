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
    this.onAgain,
    this.onHideKeypad,
    required this.hasAmount,
    required this.onEnterAmount,
  });

  final bool isExpense;
  final bool hasAmount;
  final VoidCallback onEnterAmount;
  final double bottomPadding;
  final VoidCallback? onSave, onAgain, onHideKeypad;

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
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Row(
          children: [
            if (onHideKeypad != null)
              IconButton(
                tooltip: l10n.hideKeypad,
                icon: const Icon(Icons.keyboard_hide_outlined),
                onPressed: onHideKeypad,
              ),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  backgroundColor: !hasAmount
                      ? AppColors.surfaceContainer(context)
                      : isExpense
                      ? AppColors.primary(context)
                      : AppColors.incomeOnSurface(context),
                  foregroundColor: !hasAmount
                      ? AppColors.onSurfaceVariant(context)
                      : isExpense
                      ? AppColors.onPrimary(context)
                      : AppColors.onIncome,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                onPressed: hasAmount || onSave == null ? onSave : onEnterAmount,
                icon: onSave == null
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        hasAmount ? Icons.check_rounded : Icons.edit_outlined,
                        size: 20,
                      ),
                label: Text(
                  hasAmount ? l10n.settingTranSave : l10n.tranItemErrorAmount,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.button(
                    color: !hasAmount
                        ? AppColors.onSurfaceVariant(context)
                        : isExpense
                        ? AppColors.onPrimary(context)
                        : AppColors.onIncome,
                  ),
                ),
              ),
            ),
            if (hasAmount && onAgain != null)
              IconButton.filledTonal(
                tooltip: l10n.uxAgain,
                icon: const Icon(Icons.playlist_add_rounded),
                onPressed: onAgain,
              ),
          ],
        ),
      ),
    );
  }
}
