import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/flex_builder.dart';
import 'package:pecunia/widgets/wallet_item.dart';

sealed class _WalletSheetResult {}

class _SelectWalletResult extends _WalletSheetResult {
  _SelectWalletResult(this.wallet);
  final Wallet wallet;
}

class _CreateWalletResult extends _WalletSheetResult {}

class DialogChooseWallet extends ConsumerWidget {
  const DialogChooseWallet({
    super.key,
    required this.onChanged,
    required this.child,
    this.selectedWalletId,
    this.onCreateWallet,
  });

  final ValueChanged<Wallet?> onChanged;
  final Widget child;
  final int? selectedWalletId;
  final VoidCallback? onCreateWallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _handleTap(context, ref),
        child: child,
      ),
    ),
  );

  // --------------------------------------------------------------------------------------------

  Future<void> _handleTap(BuildContext context, WidgetRef ref) async {
    final result = await _showSheet(context, ref);
    if (!context.mounted || result == null) return;

    switch (result) {
      case _SelectWalletResult(:final wallet):
        onChanged(wallet);
      case _CreateWalletResult():
        onCreateWallet?.call();
    }
  }

  Widget _item(Wallet wallet, BuildContext sheetContext) => WalletItem(
    wallet: wallet,
    isEditing: false,
    isSelected: selectedWalletId != null && wallet.id == selectedWalletId,
    onTap: () => Navigator.of(sheetContext).pop(_SelectWalletResult(wallet)),
  );

  Future<_WalletSheetResult?> _showSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final wallets = ref.read(walletNotifierProvider).wallets;
    final l10n = AppLocalizations.of(context);

    return await appBottomSheet<_WalletSheetResult>(
      context,
      SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.currentWalletBottomTitle,
              style: AppTextStyle.text18w700().copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            AppSpaces.v16,
            FlexBuilder(
              mainAxisSize: MainAxisSize.min,
              itemCount: wallets.length,
              itemBuilder: (sheetContext, index) =>
                  _item(wallets[index], sheetContext),
            ),
            if (onCreateWallet != null) ...[
              AppSpaces.v4,
              _CreateWalletTile(
                label: l10n.settingWalletButtonAdd,
                onTap: () =>
                    Navigator.of(context).pop(_CreateWalletResult()),
              ),
            ],
            AppSpaces.v24,
          ],
        ),
      ),
    );
  }
}

class _CreateWalletTile extends StatelessWidget {
  const _CreateWalletTile({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.brandAccent(context);

    return Material(
      color: AppColors.surfaceElevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add_rounded, color: accent, size: 22),
              ),
              AppSpaces.h12,
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyle.text15w600(color: accent),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
