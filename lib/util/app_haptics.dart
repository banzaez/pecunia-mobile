import 'package:flutter/services.dart';

/// Centralized, lightweight haptic feedback helpers.
abstract final class AppHaptics {
  static void selection() {
    HapticFeedback.selectionClick();
  }

  static void light() {
    HapticFeedback.lightImpact();
  }

  static void medium() {
    HapticFeedback.mediumImpact();
  }

  static void error() {
    HapticFeedback.heavyImpact();
  }
}
