import 'package:pecunia/styles/category_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_double.dart';

/// Up to 4 distinct recent transactions of [type] as quick-fill chips.
class TransactionRecentPresets extends ConsumerWidget {
  const TransactionRecentPresets({
    super.key,
    required this.type,
    required this.walletId,
    required this.currencySymbol,
    required this.onSelected,
    this.categoriesOnly = false,
  });

  final bool categoriesOnly;
  final TransactionType type;
  final int walletId;
  final String? currencySymbol;
  final ValueChanged<Transaction> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recent = ref.watch(
      transactionNotifierProvider.select((s) => s.transactions),
    );
    final seen = <String>{};
    final presets = <Transaction>[];
    for (final tx in recent) {
      if (tx.walletId != walletId ||
          tx.type != type ||
          tx.category == null ||
          tx.transferGroupId != null ||
          tx.category!.id == FinanceCategories.transfer.id) {
        continue;
      }
      final key = categoriesOnly
          ? '${tx.category?.id}_${tx.subcategory?.id}'
          : '${tx.category?.id}_${tx.subcategory?.id}_${tx.amount.abs().toStringAsFixed(2)}_${tx.description}';
      if (seen.add(key)) {
        presets.add(tx);
        if (presets.length >= 4) break;
      }
    }
    if (presets.isEmpty) return const SizedBox.shrink();

    final surface = AppColors.surfaceElevated(context);
    final border = AppColors.cardBorder(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: presets.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final preset = presets[index];
            final catName = preset.category?.localizedName(l10n) ?? '';
            final labelText = categoriesOnly
                ? preset.subcategory?.localizedName(l10n) ?? catName
                : preset.description.isNotEmpty
                ? preset.description
                : catName;
            final isWhole =
                (preset.amount - preset.amount.roundToDouble()).abs() < 1e-6;
            final fullAmount = preset.amount.abs().formatCurrency(
              currencySymbol,
              roundUp: isWhole,
            );

            return Material(
              color: surface,
              borderRadius: AppRadius.fullAll,
              child: InkWell(
                borderRadius: AppRadius.fullAll,
                onTap: () => onSelected(preset),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.fullAll,
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CategoryIconHelper.getCategoryIcon(preset.category),
                        size: 15,
                        color: CategoryColors.of(context, preset.category),
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.36,
                        ),
                        child: Text(
                          labelText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.labelMd(),
                        ),
                      ),
                      if (!categoriesOnly)
                        Text(
                          ' · $fullAmount',
                          style: AppTextStyle.labelMd(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
