import 'package:material_ui/material_ui.dart';

/// Wait for inline errors to take up space before scrolling to their field.
void revealField(BuildContext context, GlobalKey key, {FocusNode? focus}) {
  if (focus == null) {
    FocusScope.of(context).unfocus();
  } else {
    focus.requestFocus();
  }
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      alignment: 0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  });
}
