import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';

class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.controller,
    required this.accent,
  });

  final TextEditingController controller;
  final Color accent;

  void _enter(String key) {
    final text = controller.text;
    final range = controller.selection;
    var start = range.isValid ? range.start : text.length;
    var end = range.isValid ? range.end : text.length;
    if (key == '⌫') {
      if (start == end && start > 0) start--;
      key = '';
    } else if (AmountExpressionParser.hasOperator(key)) {
      if (start > 0 && AmountExpressionParser.hasOperator(text[start - 1])) {
        start--;
      }
      if (start == 0) return;
      if (end < text.length && AmountExpressionParser.hasOperator(text[end])) {
        end++;
      }
    } else if (key == ',' || key == '.') {
      final operators = RegExp(r'[+×÷−*/\-]');
      final left = text.substring(0, start).split(operators).last;
      final right = text.substring(end).split(operators).first;
      if ((left + right).contains(RegExp('[.,]'))) return;
      if (left.isEmpty) key = '0$key';
    }
    controller.value = TextEditingValue(
      text: text.replaceRange(start, end, key),
      selection: TextSelection.collapsed(offset: start + key.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decimal =
        NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
                .symbols
                .DECIMAL_SEP ==
            ','
        ? ','
        : '.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in [
            ['1', '2', '3', '÷'],
            ['4', '5', '6', '×'],
            ['7', '8', '9', '−'],
            [decimal, '0', '⌫', '+'],
          ])
            Row(
              textDirection: TextDirection.ltr,
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Material(
                        color: key == row.last
                            ? accent.withValues(alpha: 0.11)
                            : AppColors.surfaceContainerLow(context),
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _enter(key),
                          onLongPress: key != '⌫'
                              ? null
                              : () {
                                  AppHaptics.medium();
                                  controller.clear();
                                },
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: key == '⌫'
                                  ? Icon(
                                      Icons.backspace_outlined,
                                      size: 21,
                                      semanticLabel: MaterialLocalizations.of(
                                        context,
                                      ).deleteButtonTooltip,
                                    )
                                  : Text(
                                      key,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        color: key == row.last
                                            ? accent
                                            : AppColors.onSurface(context),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
