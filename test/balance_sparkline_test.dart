import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/util/balance_sparkline.dart';

Transaction _tx(int id, double amount, DateTime createdAt) => Transaction(
  id: id,
  walletId: 1,
  amount: amount,
  createdAt: createdAt,
  description: '',
);

void main() {
  test('builds daily balance points from start balance to end balance', () {
    final points = buildBalanceSparklinePoints(
      startBalance: 1000,
      periodTransactions: [
        // Intentionally out of order to verify chronological sorting
        _tx(2, -150, DateTime(2026, 11, 3, 18, 0)),
        _tx(1, 200, DateTime(2026, 11, 1, 10, 0)),
        _tx(3, -50, DateTime(2026, 11, 3, 9, 0)),
      ],
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 4, 23, 59, 59),
      now: DateTime(2026, 12, 14),
    );

    // [start, end of Nov 1, end of Nov 2, end of Nov 3, end of Nov 4]
    expect(points, [1000.0, 1200.0, 1200.0, 1000.0, 1000.0]);
  });

  test('clamps active current-month range to today instead of flatlining', () {
    final points = buildBalanceSparklinePoints(
      startBalance: 500,
      periodTransactions: [
        _tx(1, -100, DateTime(2026, 12, 2, 12, 0)),
        _tx(2, 300, DateTime(2026, 12, 3, 15, 0)),
      ],
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 31, 23, 59, 59),
      now: DateTime(2026, 12, 3, 20, 0),
    );

    // [start, Dec 1, Dec 2, Dec 3]
    expect(points, [500.0, 500.0, 400.0, 700.0]);
  });

  test('emits per-transaction points for single-day ranges', () {
    final points = buildBalanceSparklinePoints(
      startBalance: 200,
      periodTransactions: [
        _tx(2, -40, DateTime(2026, 12, 14, 14, 0)),
        _tx(1, 100, DateTime(2026, 12, 14, 9, 0)),
      ],
      startDate: DateTime(2026, 12, 14),
      endDate: DateTime(2026, 12, 14, 23, 59, 59),
      now: DateTime(2026, 12, 14, 20, 0),
    );

    expect(points, [200.0, 300.0, 260.0]);
  });

  test('returns flat two-point line for empty single-day range', () {
    final points = buildBalanceSparklinePoints(
      startBalance: 420,
      periodTransactions: const [],
      startDate: DateTime(2026, 12, 14),
      endDate: DateTime(2026, 12, 14, 23, 59, 59),
      now: DateTime(2026, 12, 14, 20, 0),
    );

    expect(points, [420.0, 420.0]);
  });

  test('downsamples long ranges while preserving endpoints and extrema', () {
    final start = DateTime(2025, 1, 1);
    final end = DateTime(2025, 12, 31, 23, 59, 59);
    final points = buildBalanceSparklinePoints(
      startBalance: 1000,
      periodTransactions: [
        _tx(1, 5000, DateTime(2025, 4, 10, 12, 0)), // peak: 6000
        _tx(2, -5500, DateTime(2025, 8, 20, 12, 0)), // valley: 500
        _tx(3, 1500, DateTime(2025, 12, 30, 12, 0)), // end: 2000
      ],
      startDate: start,
      endDate: end,
      now: DateTime(2026, 12, 14),
      maxPoints: 90,
    );

    expect(points.length, lessThanOrEqualTo(90));
    expect(points.first, 1000.0);
    expect(points.last, 2000.0);
    expect(points.contains(6000.0), isTrue);
    expect(points.contains(500.0), isTrue);
  });
}
