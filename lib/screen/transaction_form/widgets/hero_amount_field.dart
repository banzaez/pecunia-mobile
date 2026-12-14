import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';

class HeroAmountField extends StatelessWidget {
  const HeroAmountField({
    super.key,
    required this.controller,
    required this.autofocus,
    required this.isExpense,
    required this.accentColor,
    required this.onSubmitted,
    this.focusNode,
    this.currencySymbol,
    this.errorText,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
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
    final borderColor =
        hasError ? errorColor : AppColors.outlineVariant(context);
    final fillColor = AppColors.surfaceContainerLowest(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final sign = isExpense ? '−' : '+';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: hasError ? 1.5 : 1.0,
            ),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Text(
                  sign,
                  style: AppTextStyle.displayLgMobile(color: accentColor),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 84),
                    child: Semantics(
                      label: l10n.transferAmount,
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        autofocus: autofocus,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9\.,+\-*/]'),
                          ),
                        ],
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => onSubmitted(),
                        style: AppTextStyle.displayLgMobile(color: onSurface),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: AppTextStyle.displayLgMobile(
                            color: onSurfaceVariant.withValues(alpha: 0.4),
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
        const SizedBox(height: 8),
        _CalculatorBar(
          controller: controller,
          accentColor: accentColor,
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

class _CalculatorBar extends StatelessWidget {
  const _CalculatorBar({
    required this.controller,
    required this.accentColor,
  });

  final TextEditingController controller;
  final Color accentColor;

  void _appendOperator(String op) {
    AppHaptics.selection();
    final text = controller.text;
    if (text.isEmpty) return;
    final last = text[text.length - 1];
    final nextText = (last == '+' || last == '-' || last == '*' || last == '/')
        ? '${text.substring(0, text.length - 1)}$op'
        : '$text$op';
    controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
  }

  void _evaluate() {
    AppHaptics.selection();
    final value = AmountExpressionParser.evaluate(controller.text);
    if (value == null) return;
    final formatted = AmountExpressionParser.formatResult(value);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceElevated(context);
    final border = AppColors.cardBorder(context);
    final textColor = AppColors.neutralSecondary(context);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasOp = AmountExpressionParser.hasOperator(value.text);
        final preview = hasOp ? AmountExpressionParser.evaluate(value.text) : null;

        return Row(
          children: [
            for (final pair in const [
              ('+', '+'),
              ('−', '-'),
              ('×', '*'),
              ('÷', '/'),
            ]) ...[
              _CalcChip(
                label: pair.$1,
                surface: surface,
                border: border,
                textColor: textColor,
                onTap: () => _appendOperator(pair.$2),
              ),
              const SizedBox(width: 6),
            ],
            if (hasOp)
              _CalcChip(
                label: preview != null
                    ? '= ${AmountExpressionParser.formatResult(preview)}'
                    : '=',
                surface: accentColor.withValues(alpha: 0.14),
                border: accentColor.withValues(alpha: 0.45),
                textColor: accentColor,
                onTap: _evaluate,
              ),
          ],
        );
      },
    );
  }
}

class _CalcChip extends StatelessWidget {
  const _CalcChip({
    required this.label,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color surface;
  final Color border;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: AppTextStyle.text14w600(color: textColor),
          ),
        ),
      ),
    );
  }
}
