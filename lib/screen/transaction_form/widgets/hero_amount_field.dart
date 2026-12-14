import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';

class HeroAmountField extends StatelessWidget {
  const HeroAmountField({
    super.key,
    required this.controller,
    required this.autofocus,
    required this.isExpense,
    required this.accentColor,
    required this.onSubmitted,
    this.currencySymbol,
    this.errorText,
  });

  final TextEditingController controller;
  final bool autofocus;
  final bool isExpense;
  final Color accentColor;
  final VoidCallback onSubmitted;
  final String? currencySymbol;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasError = errorText != null;
    final errorColor = AppColors.errorOnSurface(context);
    final borderColor = hasError ? errorColor : AppColors.cardBorder(context);
    final fillColor = AppColors.surfaceElevated(context);
    final sign = isExpense ? '−' : '+';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: hasError ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Text(
                  sign,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 84),
                    child: Semantics(
                      label: l10n.transferAmount,
                      child: TextField(
                        controller: controller,
                        autofocus: autofocus,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'(^\d*[\.,]?\d{0,2})'),
                          ),
                        ],
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => onSubmitted(),
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: (isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A))
                                .withValues(alpha: 0.35),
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
              if (currencySymbol != null && currencySymbol!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  currencySymbol!,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutralSecondary(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Text(
                errorText!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: errorColor),
              ),
            ),
          ),
      ],
    );
  }
}
