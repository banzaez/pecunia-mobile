import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/analytics_filter.dart';

abstract final class AnalyticsPalette {
  static const total = [
    Color(0xFFC2410C),
    Color(0xFF006A63),
    Color(0xFFB45309),
    Color(0xFF0051AF),
    Color(0xFF8D7168),
    Color(0xFF9B2F00),
    Color(0xFF0F766E),
  ];

  static const income = [
    Color(0xFF006A63),
    Color(0xFF0D9488),
    Color(0xFF0051AF),
    Color(0xFF14B8A6),
    Color(0xFF047857),
    Color(0xFF2DD4BF),
  ];

  static const expense = [
    Color(0xFFC2410C),
    Color(0xFF006A63),
    Color(0xFFB45309),
    Color(0xFF0051AF),
    Color(0xFF8D7168),
    Color(0xFF9B2F00),
  ];

  static List<Color> forFilter(AnalyticsFilter filter) {
    return switch (filter) {
      AnalyticsFilter.income => income,
      AnalyticsFilter.expenses => expense,
      AnalyticsFilter.total => total,
    };
  }

  static Color colorAt(List<Color> palette, int index) =>
      palette[index % palette.length];
}
