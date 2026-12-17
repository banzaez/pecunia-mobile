import 'package:material_ui/material_ui.dart';

/// Typography tokens for Pecunia — Onest (headings/display), Inter (body/UI),
/// IBM Plex Mono (tabular financial numbers).
class AppTextStyle {
  AppTextStyle._();

  static const String onest = 'Onest';
  static const String inter = 'Inter';
  static const String ibmPlexMono = 'IBMPlexMono';

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // ---------------------------------------------------------------------------
  // Canonical Design System Tokens (pecunia_design_system.md)
  // ---------------------------------------------------------------------------

  static TextStyle displayLg({Color? color}) => TextStyle(
    fontFamily: onest,
    color: color,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 46 / 40,
    letterSpacing: -0.75,
    fontFeatures: tabularFigures,
  );

  static TextStyle displayLgMobile({Color? color}) => TextStyle(
    fontFamily: onest,
    color: color,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 38 / 32,
    letterSpacing: -0.5,
    fontFeatures: tabularFigures,
  );

  static TextStyle headlineLg({Color? color}) => TextStyle(
    fontFamily: onest,
    color: color,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 34 / 28,
    letterSpacing: -0.25,
    fontFeatures: tabularFigures,
  );

  static TextStyle headlineMd({Color? color}) => TextStyle(
    fontFamily: onest,
    color: color,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 28 / 22,
    letterSpacing: -0.15,
    fontFeatures: tabularFigures,
  );

  static TextStyle titleLg({Color? color}) => TextStyle(
    fontFamily: onest,
    color: color,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
    letterSpacing: 0,
  );

  static TextStyle titleMd({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 20 / 15,
    letterSpacing: 0,
  );

  static TextStyle bodyLg({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    letterSpacing: 0,
  );

  static TextStyle bodyMd({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
  );

  static TextStyle bodySm({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.1,
  );

  static TextStyle labelLg({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: 0,
  );

  static TextStyle labelMd({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.1,
  );

  static TextStyle labelSm({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 14 / 11,
    letterSpacing: 0.2,
  );

  /// CTA and dialog button labels.
  static TextStyle button({Color? color}) => TextStyle(
    fontFamily: inter,
    color: color,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    letterSpacing: 0,
  );

  static TextStyle monoMd({Color? color}) => TextStyle(
    fontFamily: ibmPlexMono,
    color: color,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 18 / 14,
    letterSpacing: 0,
    fontFeatures: tabularFigures,
  );

  static TextStyle monoSm({Color? color}) => TextStyle(
    fontFamily: ibmPlexMono,
    color: color,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    fontFeatures: tabularFigures,
  );

  static TextStyle monoTitleMd({Color? color}) => TextStyle(
    fontFamily: ibmPlexMono,
    color: color,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 20 / 15,
    letterSpacing: 0,
    fontFeatures: tabularFigures,
  );
}
