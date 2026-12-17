import 'package:material_ui/material_ui.dart';

/// Отступы выдвигающихся bottom sheet.
abstract final class AppBottomSheetLayout {
  static const horizontalInset = 16.0;
  static const extraBottomInset = 12.0;
  static const headerHeight = 26.0;

  /// Горизонтальные отступы и зазор над системной навигацией (при открытой клавиатуре — 0).
  static EdgeInsets safePadding(
    BuildContext context, {
    double horizontal = horizontalInset,
  }) {
    final media = MediaQuery.of(context);
    final isKeyboardOpen = media.viewInsets.bottom > 0;
    final bottomInset = isKeyboardOpen
        ? media.padding.bottom
        : horizontalInset + media.viewPadding.bottom + extraBottomInset;
    return EdgeInsets.fromLTRB(
      horizontal,
      0,
      horizontal,
      bottomInset,
    );
  }

  /// Подъём всей панели при открытой клавиатуре.
  static EdgeInsets keyboardPadding(BuildContext context) =>
      EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom);
}
