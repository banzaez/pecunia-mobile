import 'package:material_ui/material_ui.dart';

/// Motion tokens — pecunia_design_system.md (Motion & Micro-interaction).
class AppMotion {
  AppMotion._();

  /// Filter switches, taps, toggle feedback.
  static const Duration stateChange = Duration(milliseconds: 120);

  /// Sheets and dialogs appearance.
  static const Duration sheet = Duration(milliseconds: 240);

  static const Curve ease = Curves.easeOut;
}
