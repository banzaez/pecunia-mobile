import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/analytics_filter.dart';

abstract final class AnalyticsPalette {
  static const total = [
    Color(0xFF22C55E),
    Color(0xFF7C3AED),
    Color(0xFF3B82F6),
    Color(0xFF14B8A6),
    Color(0xFFA855F7),
    Color(0xFFF43F5E),
    Color(0xFFF59E0B),
  ];

  static const income = [
    Color(0xFF22C55E),
    Color(0xFF10B981),
    Color(0xFF14B8A6),
    Color(0xFF34D399),
    Color(0xFF059669),
    Color(0xFF4ADE80),
  ];

  static const expense = [
    Color(0xFF8B5CF6),
    Color(0xFFF43F5E),
    Color(0xFFEC4899),
    Color(0xFFF97316),
    Color(0xFFEF4444),
    Color(0xFFA855F7),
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
