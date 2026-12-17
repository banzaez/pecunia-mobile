import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/transfer/widgets/transfer_wallet_card.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';

class TransferWalletDirectionSection extends StatelessWidget {
  const TransferWalletDirectionSection({
    super.key,
    required this.controller,
    required this.fromBalance,
    required this.toBalance,
  });

  final TransferController controller;
  final double? fromBalance;
  final double? toBalance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TransferWalletDirectionCard(
              label: l10n.from,
              wallet: controller.from,
              balance: fromBalance,
              emptyLabel: l10n.walletFieldEmpty,
              icon: Icons.credit_card_rounded,
              iconBg: AppColors.expenseContainerColor(context),
              iconColor: AppColors.onExpenseContainerColor(context),
              onChanged: (value) {
                AppHaptics.selection();
                controller.from = value;
              },
            ),
            const SizedBox(height: 10),
            TransferWalletDirectionCard(
              label: l10n.to,
              wallet: controller.to,
              balance: toBalance,
              emptyLabel: l10n.walletFieldEmpty,
              icon: Icons.savings_rounded,
              iconBg: AppColors.incomeContainerColor(context),
              iconColor: AppColors.onIncomeContainerColor(context),
              onChanged: (value) {
                AppHaptics.selection();
                controller.to = value;
              },
            ),
          ],
        ),
        Material(
          color: AppColors.surfaceContainerLowest(context),
          shape: CircleBorder(
            side: BorderSide(color: AppColors.outlineVariant(context)),
          ),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              controller.swapWallets();
            },
            child: Tooltip(
              message: l10n.swapWallets,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 20,
                  color: AppColors.incomeOnSurface(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
