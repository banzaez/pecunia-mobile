/// Prepare once per query. Keep text/category matching separate.
class AmountSearch {
  AmountSearch(String query) : needle = _normalize(query);
  final String? needle;

  static String? _normalize(String query) {
    final raw = query
        .replaceAll(RegExp(r'[\s\u00a0\u202f]'), '')
        .replaceAll(',', '.')
        .replaceAll('−', '-');
    if (!RegExp(r'^-?\d+(\.\d*)?$').hasMatch(raw)) return null;
    if (!raw.contains('.')) return raw;
    return raw
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  bool matches(double amount) {
    final value = needle;
    return value != null && amount.toString().contains(value);
  }
}
