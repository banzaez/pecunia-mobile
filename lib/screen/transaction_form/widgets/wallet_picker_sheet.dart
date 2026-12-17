import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/wallet_item.dart';

/// Bottom-sheet body that pops with the selected [Wallet].
class WalletPickerSheet extends StatelessWidget {
  const WalletPickerSheet({
    super.key,
    required this.wallets,
    required this.selectedWalletId,
  });

  final List<Wallet> wallets;
  final int selectedWalletId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.currentWalletBottomTitle, style: AppTextStyle.titleLg()),
          AppSpaces.v16,
          for (final wallet in wallets)
            WalletItem(
              wallet: wallet,
              isEditing: false,
              isSelected: wallet.id == selectedWalletId,
              onTap: () => Navigator.of(context).pop(wallet),
            ),
          AppSpaces.v24,
        ],
      ),
    );
  }
}
