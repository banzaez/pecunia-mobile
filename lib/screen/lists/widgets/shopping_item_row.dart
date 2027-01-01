import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_motion.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/shopping_quantity.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/app_card.dart';

class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    super.key,
    required this.item,
    required this.currencySymbol,
    required this.roundUp,
    required this.isReadOnly,
    required this.onToggle,
    required this.onEdit,
    required this.onEditPrice,
    required this.onDelete,
    this.shopping = false,
    this.reorderIndex,
    this.onOptions,
    this.onQuantity,
  });

  final ShoppingListItem item;
  final String? currencySymbol;
  final bool roundUp;
  final bool isReadOnly;
  final bool shopping;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback? onOptions, onQuantity;
  final VoidCallback onEditPrice;
  final VoidCallback onDelete;

  /// Non-null inside a SliverReorderableList: shows the drag handle.
  final int? reorderIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPrice = item.effectivePrice != null && item.effectivePrice! > 0;
    final textColor = item.isChecked
        ? AppColors.onSurfaceVariant(context)
        : AppColors.onSurface(context);
    final qtyLabel =
        '×${ShoppingQuantity.format(item.quantity)}'
        '${item.unit != null ? ' ${item.unit!.localizedName(l10n)}' : ''}';

    final rowCard = AnimatedOpacity(
      opacity: item.isChecked ? 0.72 : 1.0,
      duration: AppMotion.stateChange,
      child: AppCard(
        margin: const EdgeInsets.symmetric(vertical: 4),
        radius: AppRadius.mdAll,
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isReadOnly
                ? null
                : shopping
                ? onToggle
                : onEdit,
            onLongPress: isReadOnly ? null : onOptions ?? onEdit,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                2,
                shopping ? 9 : 3,
                10,
                shopping ? 9 : 3,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth <
                      MediaQuery.textScalerOf(context).scale(246);
                  final description = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (shopping
                                    ? AppTextStyle.titleLg(color: textColor)
                                    : AppTextStyle.titleMd(color: textColor))
                                .copyWith(
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                      ),
                      if (!isReadOnly ||
                          item.quantity != 1 ||
                          item.unit != null) ...[
                        const SizedBox(height: 4),
                        Semantics(
                          button: !isReadOnly,
                          label: l10n.shoppingItemQuantityLabel,
                          child: InkWell(
                            onTap: isReadOnly ? null : onQuantity ?? onEdit,
                            borderRadius: AppRadius.baseAll,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer(context),
                                borderRadius: AppRadius.baseAll,
                              ),
                              child: Text(
                                qtyLabel,
                                style: AppTextStyle.labelSm(
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                  final price = ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * (stacked ? 0.68 : 0.42),
                    ),
                    child: Semantics(
                      button: !isReadOnly,
                      label: l10n.shoppingItemEditPriceHint,
                      child: Tooltip(
                        message: l10n.shoppingItemEditPriceHint,
                        child: InkWell(
                          onTap: isReadOnly ? null : onEditPrice,
                          borderRadius: AppRadius.baseAll,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: hasPrice
                                  ? AppColors.surfaceContainerLow(context)
                                  : Colors.transparent,
                              borderRadius: AppRadius.baseAll,
                              border: Border.all(
                                color: AppColors.outlineVariant(context),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (item.estimated &&
                                    hasPrice &&
                                    (!item.isChecked ||
                                        item.actualPrice == null))
                                  const Text("≈ "),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      hasPrice
                                          ? item.lineTotal.formatCurrency(
                                              currencySymbol,
                                              roundUp: roundUp,
                                            )
                                          : l10n.shoppingItemPriceHint,
                                      style: hasPrice
                                          ? AppTextStyle.monoMd(
                                              color: textColor,
                                            )
                                          : AppTextStyle.labelSm(
                                              color: AppColors.onSurfaceVariant(
                                                context,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                if (hasPrice && !isReadOnly) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 12,
                                    color: AppColors.onSurfaceVariant(context),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                  return Row(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: Checkbox(
                          value: item.isChecked,
                          onChanged: isReadOnly ? null : (_) => onToggle(),
                          activeColor: AppColors.primary(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.smAll,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      if (stacked)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              description,
                              const SizedBox(height: 6),
                              price,
                            ],
                          ),
                        )
                      else ...[
                        Expanded(child: description),
                        const SizedBox(width: 8),
                        price,
                      ],
                      if (reorderIndex != null) ...[
                        const SizedBox(width: 4),
                        ReorderableDragStartListener(
                          index: reorderIndex!,
                          child: Semantics(
                            label: l10n.shoppingItemReorderHint,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Icon(
                                Icons.drag_handle_rounded,
                                size: 20,
                                color: AppColors.onSurfaceVariant(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    final Widget row = isReadOnly || shopping
        ? rowCard
        : Dismissible(
            key: ValueKey('dismiss_${item.id}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDelete(),
            background: const SizedBox.shrink(),
            secondaryBackground: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: AppRadius.mdAll,
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 18),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.white,
              ),
            ),
            child: rowCard,
          );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.sheet,
      curve: AppMotion.ease,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - t)),
          child: child,
        ),
      ),
      child: row,
    );
  }
}
