import 'package:pecunia/models/transaction.dart';

/// Builds a chronological list of balance points for `[startDate, endDate]`,
/// starting from [startBalance] (the wallet balance before [startDate]),
/// reflecting every transaction in [periodTransactions], and ending at the
/// closing balance.
///
/// For multi-day ranges, emits one point for the opening balance followed by
/// one end-of-day balance per day up to `min(endDate, today)` (or the last
/// transaction date if later). For single-day ranges, emits the opening balance
/// followed by the running balance after each transaction.
///
/// When the resulting series exceeds [maxPoints], it is downsampled by buckets
/// while preserving the opening balance, closing balance, and local extrema.
List<double> buildBalanceSparklinePoints({
  required double startBalance,
  required List<Transaction> periodTransactions,
  required DateTime startDate,
  required DateTime endDate,
  DateTime? now,
  int maxPoints = 90,
}) {
  final sorted = [...periodTransactions]
    ..sort((a, b) {
      final cmp = a.createdAt.compareTo(b.createdAt);
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

  final referenceNow = now ?? DateTime.now();
  final startDay = DateTime.utc(startDate.year, startDate.month, startDate.day);
  final rawEndDay = DateTime.utc(endDate.year, endDate.month, endDate.day);
  final today = DateTime.utc(
    referenceNow.year,
    referenceNow.month,
    referenceNow.day,
  );

  var effectiveEndDay = rawEndDay;
  if (!startDay.isAfter(today) && rawEndDay.isAfter(today)) {
    effectiveEndDay = today;
    if (sorted.isNotEmpty) {
      final lastTx = sorted.last.createdAt;
      final lastTxDay = DateTime.utc(lastTx.year, lastTx.month, lastTx.day);
      if (lastTxDay.isAfter(effectiveEndDay)) {
        effectiveEndDay = lastTxDay.isAfter(rawEndDay) ? rawEndDay : lastTxDay;
      }
    }
  }

  final totalDays = effectiveEndDay.difference(startDay).inDays + 1;
  final List<double> points;

  if (totalDays <= 1) {
    if (sorted.isEmpty) {
      return [startBalance, startBalance];
    }
    points = <double>[startBalance];
    var running = startBalance;
    for (final tx in sorted) {
      running += tx.amount;
      points.add(running);
    }
  } else {
    final dailyDeltas = List<double>.filled(totalDays, 0.0);
    for (final tx in sorted) {
      final txDay = DateTime.utc(
        tx.createdAt.year,
        tx.createdAt.month,
        tx.createdAt.day,
      );
      final idx = txDay.difference(startDay).inDays;
      if (idx >= 0 && idx < totalDays) {
        dailyDeltas[idx] += tx.amount;
      }
    }

    points = <double>[startBalance];
    var running = startBalance;
    for (final delta in dailyDeltas) {
      running += delta;
      points.add(running);
    }
  }

  return _downsampleExtrema(points, maxPoints);
}

List<double> _downsampleExtrema(List<double> points, int maxPoints) {
  if (maxPoints < 4 || points.length <= maxPoints) return points;

  final bucketCount = (maxPoints - 2) ~/ 2;
  final interiorCount = points.length - 2;
  final bucketSize = interiorCount / bucketCount;

  final result = <double>[points.first];
  for (var b = 0; b < bucketCount; b++) {
    final start = 1 + (b * bucketSize).floor();
    final rawEnd = 1 + ((b + 1) * bucketSize).floor();
    final end = rawEnd > points.length - 1 ? points.length - 1 : rawEnd;
    if (start >= end) continue;

    var minIdx = start;
    var maxIdx = start;
    for (var i = start + 1; i < end; i++) {
      if (points[i] < points[minIdx]) minIdx = i;
      if (points[i] > points[maxIdx]) maxIdx = i;
    }

    if (minIdx == maxIdx) {
      result.add(points[minIdx]);
    } else if (minIdx < maxIdx) {
      result.add(points[minIdx]);
      result.add(points[maxIdx]);
    } else {
      result.add(points[maxIdx]);
      result.add(points[minIdx]);
    }
  }
  result.add(points.last);
  return result;
}
