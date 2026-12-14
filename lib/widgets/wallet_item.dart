import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';

class WalletItem extends ConsumerWidget {
  const WalletItem({
    super.key,
    required this.wallet,
    required this.isEditing,
    this.onTap,
    this.showChevron = false,
    this.isSelected = false,
  });

  final Wallet wallet;
  final bool isEditing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accent = AppColors.brandAccent(context);
    final secondary = AppColors.neutralSecondary(context);

    final bgColor = isSelected
        ? AppColors.activePillFill(context)
        : AppColors.surfaceElevated(context);
    final borderColor = isSelected ? accent : AppColors.cardBorder(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            onTap: onTap,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    wallet.currency?.code ?? '',
                    maxLines: 1,
                    style: AppTextStyle.text12w600(color: accent),
                  ),
                ),
              ),
            ),
            title: Text(
              wallet.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.text15w600(),
            ),
            subtitle: wallet.description.isNotEmpty
                ? Text(
                    wallet.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.text12w400(color: secondary),
                  )
                : null,
            trailing: isEditing
                ? IconButton(
                    tooltip: l10n.dialogDeleteDelete,
                    onPressed: () => _onDelete(context, ref),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorOnSurface(context),
                    ),
                  )
                : isSelected
                ? Icon(Icons.check_circle_rounded, color: accent, size: 22)
                : showChevron
                ? Icon(Icons.chevron_right_rounded, color: secondary, size: 20)
                : null,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------------------------

  Future<bool> _onDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed) return false;
    await ref.read(walletNotifierProvider.notifier).deleteSQL(wallet.id);
    return true;
  }
}
