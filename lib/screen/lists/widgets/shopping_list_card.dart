import 'shopping_options.dart';

import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';

class ShoppingListCard extends StatelessWidget {
  const ShoppingListCard({
    super.key,
    required this.list,
    required this.wallet,
    required this.onTap,
    required this.onEdit,
    required this.onDuplicate,
    required this.onToggleArchive,
    required this.onDelete,
  });

  final ShoppingList list;
  final Wallet? wallet;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // No wallet bound -> no currency symbol: prices are plain numbers.
    final symbol = wallet?.currency?.symbol;
    final roundUp = wallet?.isRoundUp ?? false;

    final progress = list.limitProgress;
    final checkedProgress = list.checkedLimitProgress;
    final isExceeded = list.isHeroExceeded;
    final isPlannedExceeded =
        !isExceeded &&
        list.budgetLimit != null &&
        list.budgetLimit! > 0 &&
        list.totalAmount > list.budgetLimit! + 0.005;
    final isReached = list.isHeroReached;
    final isWarning = list.isHeroWarning;

    final statusColor = (isExceeded || isPlannedExceeded)
        ? AppColors.errorOnSurface(context)
        : (isWarning || isReached)
        ? AppColors.warningColor(context)
        : AppColors.primary(context);

    final hasChecked = list.hasCheckedAmount;
    final isHeroOver = isExceeded;
    final formattedAmount = list.heroAmount.formatCurrency(
      symbol,
      roundUp: roundUp,
    );
    final formattedTotal = list.totalAmount.formatCurrency(
      symbol,
      roundUp: roundUp,
    );
    final formattedLimit = list.budgetLimit?.formatCurrency(
      symbol,
      roundUp: roundUp,
    );
    final showPlannedSubline =
        hasChecked && (list.totalAmount - list.checkedAmount).abs() > 0.01;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(
          color: isExceeded
              ? AppColors.errorOnSurface(context).withValues(alpha: 0.45)
              : AppColors.outlineVariant(context),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            button: true,
            label: list.title,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: list.isArchived
                              ? AppColors.surfaceContainer(context)
                              : shoppingColors[list.tint %
                                        shoppingColors.length]
                                    .withValues(alpha: 0.15),
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: Icon(
                          list.isArchived
                              ? Icons.inventory_2_outlined
                              : shoppingIcons[list.style %
                                    shoppingIcons.length],
                          size: 20,
                          color: list.isArchived
                              ? AppColors.onSurfaceVariant(context)
                              : shoppingColors[list.tint %
                                    shoppingColors.length],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              list.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.titleMd(
                                color: AppColors.onSurface(context),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.shoppingListBoughtProgress(
                                    list.checkedCount,
                                    list.totalCount,
                                  ),
                                  style: AppTextStyle.bodySm(
                                    color: AppColors.onSurfaceVariant(context),
                                  ),
                                ),
                                if (wallet != null)
                                  Text(
                                    '· ${wallet!.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.bodySm(
                                      color: AppColors.onSurfaceVariant(
                                        context,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(32, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(
                          Icons.more_vert_rounded,
                          size: 20,
                          color: AppColors.onSurfaceVariant(context),
                        ),
                        onSelected: (action) {
                          switch (action) {
                            case 'edit':
                              onEdit();
                            case 'duplicate':
                              onDuplicate();
                            case 'archive':
                              onToggleArchive();
                            case 'delete':
                              onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 18),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(l10n.shoppingListEditAction),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'duplicate',
                            child: Row(
                              children: [
                                const Icon(Icons.copy_outlined, size: 18),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(l10n.shoppingListDuplicateAction),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'archive',
                            child: Row(
                              children: [
                                Icon(
                                  list.isArchived
                                      ? Icons.unarchive_outlined
                                      : Icons.archive_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    list.isArchived
                                        ? l10n.shoppingListRestoreAction
                                        : l10n.shoppingListArchiveAction,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.errorOnSurface(context),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    l10n.dialogDeleteDelete,
                                    style: TextStyle(
                                      color: AppColors.errorOnSurface(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${hasChecked ? l10n.shoppingListCheckedTotalLabel : l10n.shoppingListPlannedTotalLabel} · $formattedAmount',
                        style: AppTextStyle.labelMd(
                          color: isHeroOver
                              ? AppColors.errorOnSurface(context)
                              : AppColors.onSurface(context),
                        ),
                      ),
                      if (showPlannedSubline)
                        Text(
                          l10n.shoppingListTotalPlannedValue(formattedTotal),
                          style: AppTextStyle.bodySm(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      if (formattedLimit != null)
                        Text(
                          '${l10n.shoppingListLimitLabel} · $formattedLimit',
                          style: AppTextStyle.labelMd(color: statusColor),
                        ),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 12),
                    _DualLimitProgressBar(
                      totalProgress: progress,
                      checkedProgress: checkedProgress ?? 0,
                      color: statusColor,
                    ),
                  ],
                  if (list.linkedTransactionId != null ||
                      isExceeded ||
                      isPlannedExceeded ||
                      isReached ||
                      isWarning) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (list.linkedTransactionId != null)
                          _StatusChip(
                            icon: Icons.link_rounded,
                            label: l10n.shoppingListLinkedBadge,
                            color: AppColors.incomeOnSurface(context),
                            backgroundColor: AppColors.incomeContainerColor(
                              context,
                            ),
                          ),
                        if (isExceeded)
                          _StatusChip(
                            icon: Icons.warning_amber_rounded,
                            label: l10n.shoppingListLimitExceededShort(
                              list.heroLimitOverage.formatCurrency(
                                symbol,
                                roundUp: roundUp,
                              ),
                            ),
                            color: AppColors.errorOnSurface(context),
                            backgroundColor: AppColors.errorContainer(context),
                          )
                        else if (isPlannedExceeded)
                          _StatusChip(
                            icon: Icons.warning_amber_rounded,
                            label: l10n.shoppingListLimitExceededShort(
                              (list.totalAmount - list.budgetLimit!)
                                  .formatCurrency(symbol, roundUp: roundUp),
                            ),
                            color: AppColors.errorOnSurface(context),
                            backgroundColor: AppColors.errorContainer(context),
                          )
                        else if (isReached)
                          _StatusChip(
                            icon: Icons.info_outline_rounded,
                            label: l10n.shoppingListLimitReachedText,
                            color: AppColors.warningColor(context),
                            backgroundColor: AppColors.warningColor(context)
                                .withValues(alpha: 0.14),
                          )
                        else if (isWarning)
                          _StatusChip(
                            icon: Icons.info_outline_rounded,
                            label: l10n.shoppingListLimitWarningShort(
                              (list.heroProgress! * 100).round(),
                            ),
                            color: AppColors.warningColor(context),
                            backgroundColor: AppColors.warningColor(context)
                                .withValues(alpha: 0.14),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DualLimitProgressBar extends StatelessWidget {
  const _DualLimitProgressBar({
    required this.totalProgress,
    required this.checkedProgress,
    required this.color,
  });

  final double totalProgress;
  final double checkedProgress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final totalClamped = totalProgress.clamp(0.0, 1.0);
    final checkedClamped = checkedProgress.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: AppRadius.fullAll,
      child: SizedBox(
        height: 6,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: AppColors.surfaceContainer(context)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: totalClamped,
              child: ColoredBox(color: color.withValues(alpha: 0.30)),
            ),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: checkedClamped,
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyle.labelSm(color: color)),
        ],
      ),
    );
  }
}
