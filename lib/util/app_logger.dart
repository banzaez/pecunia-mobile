import 'package:flutter/foundation.dart';

/// Lightweight centralized logger with an in-memory ring buffer for
/// diagnostics without pulling in external logging dependencies.
abstract final class AppLogger {
  static const int _maxEntries = 50;
  static final List<String> _entries = [];

  static List<String> get recentEntries => List.unmodifiable(_entries);

  static void error(
    String source,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    final timestamp = DateTime.now().toIso8601String();
    final line = '[$timestamp] [$source] $error';
    if (_entries.length >= _maxEntries) {
      _entries.removeAt(0);
    }
    _entries.add(line);
    if (kDebugMode) {
      debugPrint(line);
      if (stackTrace != null) {
        debugPrintStack(stackTrace: stackTrace, maxFrames: 6);
      }
    }
  }

  static void clear() => _entries.clear();
}
