import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/dialogs/dialog_choose_wallet.dart';

class TransferWalletDirectionCard extends StatelessWidget {
  const TransferWalletDirectionCard({
    super.key,
    required this.label,
    required this.wallet,
    required this.balance,
    required this.emptyLabel,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.onChanged,
  });

  final String label;
  final Wallet? wallet;
  final double? balance;
  final String emptyLabel;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final ValueChanged<Wallet?> onChanged;

  @override
  Widget build(BuildContext context) {
    final sym = wallet?.currency?.symbol ?? wallet?.currency?.code;
    final formattedBalance = balance?.formatCurrency(
      sym,
      roundUp: wallet?.isRoundUp ?? false,
    );

    return DialogChooseWallet(
      selectedWalletId: wallet?.id,
      onChanged: onChanged,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant(context)),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyle.bodySm(
                      color: AppColors.onSurfaceVariant(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    wallet?.name ?? emptyLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.titleMd(
                      color: wallet != null
                          ? AppColors.onSurface(context)
                          : AppColors.onSurfaceVariant(context),
                    ),
                  ),
                ],
              ),
            ),
            if (formattedBalance != null) ...[
              const SizedBox(width: 8),
              Text(
                formattedBalance,
                style: AppTextStyle.monoMd(
                  color: AppColors.onSurface(context),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.onSurfaceVariant(context),
            ),
          ],
        ),
      ),
    );
  }
}
