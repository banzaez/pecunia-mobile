import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/exchange_rate_format.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';

class TransferExchangeRateRow extends StatelessWidget {
  const TransferExchangeRateRow({super.key, required this.controller});

  final TransferController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fromCode = controller.from?.currency?.code ?? '';
    final toCode = controller.to?.currency?.code ?? '';
    final rateValue = controller.exchangeRate.number.toDouble();
    final rateStr = rateValue > 0 ? formatExchangeRate(rateValue) : '?';
    final formula = controller.divisionSign
        ? '1 $toCode = $rateStr $fromCode'
        : '1 $fromCode = $rateStr $toCode';
    final brightness = Theme.of(context).brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                formula,
                style: AppTextStyle.text12w600(
                  color: AppColors.accentOnSurface(context),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.transferRateDirection,
              child: Tooltip(
                message: l10n.transferRateDirection,
                child: Material(
                  color: AppBorderStyle.fillColor(brightness),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderStyle.borderRadius,
                    side: BorderSide(
                      color: AppBorderStyle.borderColor(brightness),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: controller.toggleDivisionSign,
                    child: const SizedBox(
                      width: 44,
                      height: 36,
                      child: Icon(Icons.sync_alt_rounded, size: 18),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        NumberField(
          controller: controller.exchangeRate,
          decimal: 8,
          enabled: controller.differentCurrencies,
          labelText: l10n.transferExchangeRate,
          prefixText: controller.divisionSign ? '÷ ' : '× ',
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
