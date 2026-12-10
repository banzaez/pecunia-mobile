import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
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
    final hasError = errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : accentColor.withValues(alpha: 0.25);
    final sign = isExpense ? '−' : '+';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                sign,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 80),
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
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.25),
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
              if (currencySymbol != null && currencySymbol!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  currencySymbol!,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutralSecondary(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
