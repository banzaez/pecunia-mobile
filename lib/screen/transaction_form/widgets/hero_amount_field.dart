import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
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
    this.useKeypad = false,
    this.focusNode,
    this.currencySymbol,
    this.errorText,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useKeypad;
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
    final borderColor = hasError
        ? errorColor
        : AppColors.outlineVariant(context);
    final fillColor = AppColors.surfaceContainerLowest(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final sign = isExpense ? '−' : '+';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () => focusNode?.requestFocus(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: AppRadius.lgAll,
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
                          textAlign: TextAlign.start,
                          keyboardType: useKeypad
                              ? TextInputType.none
                              : const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,+\-*/×÷−]'),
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
        ),
        if (useKeypad)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final result = AmountExpressionParser.evaluateComplete(
                value.text,
              );
              if (result == null ||
                  !AmountExpressionParser.hasOperator(value.text)) {
                return const SizedBox.shrink();
              }
              final formatted = AmountExpressionParser.formatResult(result);
              return Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => controller.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(
                      offset: formatted.length,
                    ),
                  ),
                  child: Text('= $formatted'),
                ),
              );
            },
          )
        else ...[
          const SizedBox(height: 8),
          _CalculatorBar(
            controller: controller,
            focusNode: focusNode,
            accentColor: accentColor,
          ),
        ],
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Text(
                errorText!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: errorColor),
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
    this.focusNode,
  });
  final FocusNode? focusNode;

  final TextEditingController controller;
  final Color accentColor;

  void _insertOperator(String op) {
    focusNode?.requestFocus();
    final text = controller.text;
    final selection = controller.selection;
    var start = selection.isValid ? selection.start : text.length;
    var end = selection.isValid ? selection.end : text.length;
    if (start == 0) return;
    if (AmountExpressionParser.hasOperator(text[start - 1])) start--;
    if (end < text.length && AmountExpressionParser.hasOperator(text[end])) {
      end++;
    }
    if (start == 0) return;
    AppHaptics.selection();
    controller.value = TextEditingValue(
      text: text.replaceRange(start, end, op),
      selection: TextSelection.collapsed(offset: start + 1),
    );
  }

  void _evaluate() {
    AppHaptics.selection();
    final value = AmountExpressionParser.evaluateComplete(controller.text);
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
        final preview = hasOp
            ? AmountExpressionParser.evaluateComplete(value.text)
            : null;

        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final pair in const [
              ('+', '+'),
              ('−', '-'),
              ('×', '*'),
              ('÷', '/'),
            ])
              _CalcChip(
                label: pair.$1,
                surface: surface,
                border: border,
                textColor: textColor,
                onTap: () => _insertOperator(pair.$2),
              ),
            if (preview != null)
              _CalcChip(
                label: '= ${AmountExpressionParser.formatResult(preview)}',
                surface: accentColor.withValues(alpha: 0.14),
                border: accentColor.withValues(alpha: 0.45),
                textColor: accentColor,
                onTap: _evaluate,
              ),
            if (value.text.isNotEmpty)
              Tooltip(
                message: AppLocalizations.of(context).clearAmount,
                child: _CalcChip(
                  label: 'C',
                  surface: surface,
                  border: border,
                  textColor: textColor,
                  onTap: () {
                    controller.clear();
                    focusNode?.requestFocus();
                  },
                ),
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
      borderRadius: AppRadius.baseAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.baseAll,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.baseAll,
            border: Border.all(color: border),
          ),
          child: Text(label, style: AppTextStyle.labelLg(color: textColor)),
        ),
      ),
    );
  }
}
