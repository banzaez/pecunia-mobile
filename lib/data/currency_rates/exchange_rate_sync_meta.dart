import 'package:pecunia/data/currency_rates/currency_rate_source.dart';

/// Persisted metadata for cached online exchange rates.
class ExchangeRateSyncMeta {
  const ExchangeRateSyncMeta({
    this.selectedSource = CurrencyRateSource.fawazAhmed,
    this.lastFetchedSource,
    this.lastFetchedAt,
    this.ratesDate,
  });

  final CurrencyRateSource selectedSource;
  final CurrencyRateSource? lastFetchedSource;
  final DateTime? lastFetchedAt;
  final String? ratesDate;

  ExchangeRateSyncMeta copyWith({
    CurrencyRateSource? selectedSource,
    CurrencyRateSource? lastFetchedSource,
    DateTime? lastFetchedAt,
    String? ratesDate,
    bool clearLastFetched = false,
  }) {
    return ExchangeRateSyncMeta(
      selectedSource: selectedSource ?? this.selectedSource,
      lastFetchedSource: clearLastFetched
          ? null
          : (lastFetchedSource ?? this.lastFetchedSource),
      lastFetchedAt: clearLastFetched
          ? null
          : (lastFetchedAt ?? this.lastFetchedAt),
      ratesDate: clearLastFetched ? null : (ratesDate ?? this.ratesDate),
    );
  }

  /// Returns `true` when no rates were ever fetched or [ttl] has elapsed.
  bool isStale({
    DateTime? now,
    Duration ttl = const Duration(hours: 24),
  }) {
    final fetchedAt = lastFetchedAt;
    if (fetchedAt == null) return true;
    final current = (now ?? DateTime.now()).toUtc();
    return current.difference(fetchedAt.toUtc()) >= ttl;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExchangeRateSyncMeta &&
          runtimeType == other.runtimeType &&
          selectedSource == other.selectedSource &&
          lastFetchedSource == other.lastFetchedSource &&
          lastFetchedAt == other.lastFetchedAt &&
          ratesDate == other.ratesDate;

  @override
  int get hashCode => Object.hash(
    selectedSource,
    lastFetchedSource,
    lastFetchedAt,
    ratesDate,
  );
}
