import 'package:material_ui/material_ui.dart';

/// Corner radius tokens — pecunia_design_system.md (Shapes).
class AppRadius {
  AppRadius._();

  /// Micro elements outside the spec scale (progress segments, sheet handle).
  static const double xs = 2;
  static const double sm = 6;
  static const double base = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;

  static final BorderRadius xsAll = BorderRadius.circular(xs);
  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius baseAll = BorderRadius.circular(base);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static final BorderRadius xlAll = BorderRadius.circular(xl);
  static final BorderRadius fullAll = BorderRadius.circular(full);
}
