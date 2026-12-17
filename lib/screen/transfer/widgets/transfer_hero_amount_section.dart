import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/transfer/widgets/transfer_exchange_rate_row.dart';
import 'package:pecunia/screen/transfer/widgets/transfer_quick_amount_chip.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';

class TransferHeroAmountSection extends StatelessWidget {
  const TransferHeroAmountSection({
    super.key,
    required this.controller,
    required this.fromBalance,
    required this.onDone,
  });

  final TransferController controller;
  final double? fromBalance;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final singleCurrencySymbol =
        controller.to?.currency?.symbol ?? controller.from?.currency?.symbol;
    final activeController = controller.differentCurrencies
        ? controller.amount
        : controller.total;

    final quickAmounts = <double>[500, 1000, 5000, 10000];
    final sym = controller.from?.currency?.symbol ?? singleCurrencySymbol ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.outlineVariant(context)),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: controller.differentCurrencies
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NumberField(
                        autofocus: true,
                        controller: controller.amount,
                        labelText:
                            '${l10n.from}: ${controller.from?.currency?.code ?? l10n.transferAmount}',
                        suffixText: controller.from?.currency?.symbol,
                        textInputAction: TextInputAction.next,
                      ),
                      AppSpaces.v12,
                      TransferExchangeRateRow(controller: controller),
                      AppSpaces.v12,
                      NumberField(
                        controller: controller.total,
                        labelText:
                            '${l10n.to}: ${controller.to?.currency?.code ?? l10n.transferTotal}',
                        suffixText: controller.to?.currency?.symbol,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (controller.enableDone) onDone();
                        },
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Text(
                        l10n.transferAmount,
                        style: AppTextStyle.bodySm(color: onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: IntrinsicWidth(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minWidth: 84),
                                child: Semantics(
                                  label: l10n.transferAmount,
                                  child: TextField(
                                    controller: controller.total,
                                    autofocus: true,
                                    textAlign: TextAlign.center,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9.,]'),
                                      ),
                                    ],
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) {
                                      if (controller.enableDone) onDone();
                                    },
                                    style: AppTextStyle.displayLgMobile(
                                      color: onSurface,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      hintStyle: AppTextStyle.displayLgMobile(
                                        color: onSurfaceVariant.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (singleCurrencySymbol != null &&
                              singleCurrencySymbol.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              singleCurrencySymbol,
                              style: AppTextStyle.headlineMd(
                                color: onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (fromBalance != null && fromBalance! > 0) ...[
                TransferQuickAmountChip(
                  label:
                      '${l10n.transferFullBalance} · ${fromBalance!.formatCurrency(sym)}',
                  isAccent: true,
                  onTap: () {
                    AppHaptics.selection();
                    activeController.number = fromBalance!;
                  },
                ),
                const SizedBox(width: 8),
              ],
              for (final amt in quickAmounts.where(
                (amt) => amt != fromBalance,
              )) ...[
                TransferQuickAmountChip(
                  label: sym.isEmpty
                      ? amt.formatSumCustom(roundUp: true)
                      : '${amt.formatSumCustom(roundUp: true)} $sym',
                  onTap: () {
                    AppHaptics.selection();
                    activeController.number = amt;
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
