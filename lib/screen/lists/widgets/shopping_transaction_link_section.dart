import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_card.dart';

class ShoppingTransactionLinkSection extends StatelessWidget {
  const ShoppingTransactionLinkSection({
    super.key,
    required this.list,
    required this.linkedTx,
    required this.isLoadingLinkedTx,
    required this.listWallet,
    required this.txWallet,
    required this.onTransferTap,
    required this.onOpenLinkedTap,
    required this.onSyncAmountTap,
    required this.onUnlinkTap,
  });

  final ShoppingList list;
  final Transaction? linkedTx;
  final bool isLoadingLinkedTx;
  final Wallet? listWallet;
  final Wallet? txWallet;
  final VoidCallback onTransferTap;
  final VoidCallback? onOpenLinkedTap;
  final VoidCallback? onSyncAmountTap;
  final VoidCallback onUnlinkTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listSymbol = listWallet?.currency?.symbol;
    final listRoundUp = listWallet?.isRoundUp ?? false;

    if (list.linkedTransactionId != null &&
        linkedTx == null &&
        isLoadingLinkedTx) {
      return SizedBox(
        height: 54,
        child: AppCard(
          color: AppColors.surfaceContainerLow(context),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    if (list.linkedTransactionId == null || linkedTx == null) {
      if (list.isArchived) return const SizedBox.shrink();
      final transferAmount = list.effectiveTotal;
      final label = transferAmount > 0
          ? l10n.shoppingListTransferWithAmount(
              transferAmount.formatCurrency(listSymbol, roundUp: listRoundUp),
            )
          : l10n.shoppingListTransferToExpense;

      if (list.totalCount == 0) {
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: AppColors.primary(context),
            side: BorderSide(color: AppColors.outlineVariant(context)),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
          ),
          onPressed: onTransferTap,
          icon: const Icon(Icons.receipt_long_rounded, size: 20),
          label: Text(
            label,
            style: AppTextStyle.titleMd(color: AppColors.primary(context)),
          ),
        );
      }

      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: AppColors.primary(context),
          foregroundColor: AppColors.onPrimary(context),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        ),
        onPressed: onTransferTap,
        icon: const Icon(Icons.receipt_long_rounded, size: 20),
        label: Text(
          label,
          style: AppTextStyle.titleMd(color: AppColors.onPrimary(context)),
        ),
      );
    }

    final tx = linkedTx!;
    final txSymbol = txWallet?.currency?.symbol;
    final txRoundUp = txWallet?.isRoundUp ?? false;
    final catName = tx.category?.localizedName(l10n) ?? l10n.tranItemExpense;
    final sameWallet = listWallet == null || tx.walletId == listWallet!.id;
    final txDiffers =
        list.effectiveTotal > 0 &&
        tx.amount < 0 &&
        sameWallet &&
        (tx.amount.abs() - list.effectiveTotal).abs() > 0.01;
    final txSign = tx.amount < 0 ? '−' : '+';

    return AppCard(
      color: AppColors.incomeContainerColor(context).withValues(alpha: 0.45),
      borderColor: AppColors.incomeOnSurface(context).withValues(alpha: 0.3),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpenLinkedTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                Icon(
                  Icons.link_rounded,
                  size: 20,
                  color: AppColors.incomeOnSurface(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.shoppingListLinkedExpenseTitle,
                        style: AppTextStyle.labelMd(
                          color: AppColors.incomeOnSurface(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tx.amount.abs().formatCurrency(txSymbol, roundUp: txRoundUp, sign: txSign)} · $catName · ${tx.createdAt.formatDDMMYYYY}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.bodySm(
                          color: AppColors.onSurface(context),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant(context),
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case 'sync':
                        onSyncAmountTap?.call();
                      case 'unlink':
                        onUnlinkTap();
                    }
                  },
                  itemBuilder: (context) => [
                    if (!list.isArchived && txDiffers)
                      PopupMenuItem(
                        value: 'sync',
                        child: Text(l10n.shoppingListSyncAmountAction),
                      ),
                    PopupMenuItem(
                      value: 'unlink',
                      child: Text(l10n.shoppingListUnlinkAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
