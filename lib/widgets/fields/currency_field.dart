import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/currency_picker_sheet.dart';

class CurrencyField extends ConsumerWidget {
  const CurrencyField({
    super.key,
    required this.onChange,
    required this.currency,
    this.errorText,
    this.semanticLabel,
  });

  final ValueChanged<Currency> onChange;
  final Currency? currency;
  final String? errorText;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteCode = ref.watch(
      settingsNotifierProvider.select((s) => s.currency?.code),
    );
    final hasError = errorText != null;
    final secondary = AppColors.neutralSecondary(context);

    final lang = Localizations.localeOf(context).languageCode;
    final displayName = currency?.localizedName(lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: semanticLabel ?? displayName,
          value: currency != null ? '$displayName (${currency!.code})' : null,
          child: Material(
            color: AppColors.surfaceElevated(context),
            shape: RoundedRectangleBorder(
              borderRadius: AppBorderStyle.borderRadius,
              side: BorderSide(
                color: hasError
                    ? AppColors.errorOnSurface(context)
                    : AppColors.cardBorder(context),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _showCurrencyPicker(context, favoriteCode),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      if (currency != null && currency!.flag.isNotEmpty) ...[
                        ExcludeSemantics(
                          child: Text(
                            currency!.flag,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          displayName ??
                              AppLocalizations.of(context)
                                  .settingWalletErrorCurrency,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.labelLg(),
                        ),
                      ),
                      if (currency != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${currency!.symbol} ${currency!.code}',
                          style: AppTextStyle.bodyMd(color: secondary),
                        ),
                      ],
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: secondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Text(
                errorText!,
                style: AppTextStyle.bodySm(
                  color: AppColors.errorOnSurface(context),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showCurrencyPicker(
    BuildContext context,
    String? favoriteCode,
  ) async {
    final selected = await appBottomSheet<Currency>(
      context,
      CurrencyPickerSheet(
        selectedCode: currency?.code,
        favoriteCode: favoriteCode,
      ),
    );
    if (selected != null) {
      onChange(selected);
    }
  }
}
