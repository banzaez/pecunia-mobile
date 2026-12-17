import 'package:pecunia/util/app_snackbars.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';

class WalletItem extends ConsumerWidget {
  const WalletItem({
    super.key,
    required this.wallet,
    required this.isEditing,
    this.onTap,
    this.onEdit,
    this.showChevron = false,
    this.isSelected = false,
    this.balanceText,
  });

  final Wallet wallet;
  final bool isEditing;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final bool showChevron;
  final bool isSelected;
  final String? balanceText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final secondary = AppColors.onSurfaceVariant(context);

    final bgColor = AppColors.surfaceContainerLowest(context);
    final borderColor = isSelected
        ? primary
        : AppColors.outlineVariant(context);

    final iconBg = isSelected
        ? AppColors.expenseContainerColor(context)
        : AppColors.surfaceContainerLow(context);
    final iconFg = isSelected
        ? AppColors.onExpenseContainerColor(context)
        : primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: AppRadius.mdAll,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          wallet.currency?.code ?? '',
                          maxLines: 1,
                          style: AppTextStyle.labelMd(color: iconFg),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                wallet.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.titleMd(color: onSurface)
                                    .copyWith(fontFamily: AppTextStyle.onest),
                              ),
                            ),
                          ],
                        ),
                        if (wallet.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            wallet.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.bodySm(color: secondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isEditing)
                    IconButton(
                      tooltip: l10n.dialogDeleteDelete,
                      onPressed: () => _onDelete(context, ref),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.errorOnSurface(context),
                      ),
                    )
                  else if (balanceText != null) ...[
                    Text(
                      balanceText!,
                      style: AppTextStyle.monoTitleMd(color: onSurface),
                    ),
                    if (onEdit != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: l10n.walletEditTooltip,
                        onPressed: onEdit,
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: secondary,
                        ),
                      ),
                    ],
                  ] else if (onEdit != null) ...[
                    if (isSelected)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: primary,
                          size: 22,
                        ),
                      ),
                    IconButton(
                      tooltip: l10n.walletEditTooltip,
                      onPressed: onEdit,
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: secondary,
                      ),
                    ),
                  ] else if (isSelected)
                    Icon(Icons.check_circle_rounded, color: primary, size: 22)
                  else if (showChevron)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: secondary,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !context.mounted) return;
    final l = AppLocalizations.of(context);
    await ref
        .read(walletNotifierProvider.notifier)
        .deleteSQL(
          wallet.id,
          registerUndo: prepareUndoNotice(
            context,
            '${l.undoDeleted} · ${wallet.name}',
            bottomMargin: 100,
          ),
        );
  }
}
