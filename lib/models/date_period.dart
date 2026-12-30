/// Framework-independent date range used by state controllers.
class DatePeriod {
  const DatePeriod({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DatePeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DatePeriod($start - $end)';
}
