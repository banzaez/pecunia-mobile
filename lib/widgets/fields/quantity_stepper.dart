import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';

/// −/+ stepper for a quantity text controller. Clamps to 1..9999 and
/// formats the value without trailing zeros.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.controller,
    this.focusNode,
    this.height = 44,
    this.width,
    this.borderColor,
    this.onChanged,
    this.onTextChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final double height;

  /// Fixed width for unbounded contexts (e.g. the quick-add row). When null,
  /// the stepper fills the bounded parent width.
  final double? width;

  /// When set, draws a 1px border (e.g. error state in form sheets).
  final Color? borderColor;

  /// Called after a ± button changes the value.
  final VoidCallback? onChanged;

  /// Called when the user types in the field.
  final VoidCallback? onTextChanged;
  final ValueChanged<String>? onSubmitted;

  void _change(double delta) {
    AppHaptics.selection();
    final current =
        double.tryParse(controller.text.trim().replaceAll(',', '.')) ?? 1.0;
    final next = (current + delta).clamp(1.0, 9999.0);
    controller.text = AmountExpressionParser.formatResult(next);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final parsed = double.tryParse(value.text.trim().replaceAll(',', '.'));
        final canDecrement = parsed != null && parsed > 1;
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow(context),
            borderRadius: AppRadius.mdAll,
            border: borderColor != null
                ? Border.all(color: borderColor!)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: canDecrement ? () => _change(-1) : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 32, minHeight: height),
              ),
              Flexible(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  textInputAction: TextInputAction.done,
                  onSubmitted: onSubmitted,
                  onChanged: (_) => onTextChanged?.call(),
                  style: AppTextStyle.monoMd(
                    color: AppColors.onSurface(context),
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _change(1),
                icon: const Icon(Icons.add_rounded, size: 18),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 32, minHeight: height),
              ),
            ],
          ),
        );
      },
    );
  }
}
