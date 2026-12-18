import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/util/app_logger.dart';

final currencyRateFetcherProvider = Provider<CurrencyRateFetcher>(
  (ref) => HttpCurrencyRateClient(),
);

class CurrencyRateSyncState {
  const CurrencyRateSyncState({
    this.meta = const ExchangeRateSyncMeta(),
    this.isSyncing = false,
    this.errorMessage,
    this.usedFallback = false,
    this.cachedCount = 0,
    this.revision = 0,
  });

  final ExchangeRateSyncMeta meta;
  final bool isSyncing;
  final String? errorMessage;
  final bool usedFallback;
  final int cachedCount;
  final int revision;

  bool get hasCachedRates => cachedCount > 0;

  CurrencyRateSyncState copyWith({
    ExchangeRateSyncMeta? meta,
    bool? isSyncing,
    String? errorMessage,
    bool clearError = false,
    bool? usedFallback,
    int? cachedCount,
    int? revision,
  }) {
    return CurrencyRateSyncState(
      meta: meta ?? this.meta,
      isSyncing: isSyncing ?? this.isSyncing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usedFallback: usedFallback ?? this.usedFallback,
      cachedCount: cachedCount ?? this.cachedCount,
      revision: revision ?? this.revision,
    );
  }
}

class CurrencyRateSyncNotifier extends Notifier<CurrencyRateSyncState> {
  int _syncGeneration = 0;

  @override
  CurrencyRateSyncState build() {
    final sql = ref.read(sqlProviderProvider);
    return CurrencyRateSyncState(
      meta: sql.cachedRateSyncMeta,
      cachedCount: sql.cachedApiCurrencyRates.length,
    );
  }

  /// Fetches fresh exchange rates when [force] is true or the cached rates are
  /// missing / older than 24 hours.
  Future<bool> syncIfNeeded({bool force = false, DateTime? now}) async {
    if (state.isSyncing) return false;
    final source = state.meta.selectedSource;
    if (!source.isOnline) return false;
    if (!force && state.hasCachedRates && !state.meta.isStale(now: now)) {
      return false;
    }

    final gen = ++_syncGeneration;
    state = state.copyWith(
      isSyncing: true,
      clearError: true,
      usedFallback: false,
    );

    final fetcher = ref.read(currencyRateFetcherProvider);
    CurrencyRatesFetchResult? result;
    var usedFallback = false;
    Object? lastError;

    try {
      result = await fetcher.fetch(source);
    } catch (e) {
      lastError = e;
      final fallback = source.fallbackSource;
      if (fallback != null) {
        try {
          result = await fetcher.fetch(fallback);
          usedFallback = true;
        } catch (fallbackError) {
          lastError = fallbackError;
        }
      }
    }

    if (!ref.mounted || gen != _syncGeneration) return false;

    if (result == null) {
      AppLogger.error(
        'CurrencyRateSync',
        lastError ?? 'Unknown sync error',
      );
      state = state.copyWith(
        isSyncing: false,
        errorMessage: lastError?.toString() ?? 'Sync failed',
      );
      return false;
    }

    final fetchedAt = (now ?? DateTime.now()).toUtc();
    final nextMeta = state.meta.copyWith(
      lastFetchedSource: result.source,
      lastFetchedAt: fetchedAt,
      ratesDate: result.ratesDate,
    );
    final sql = ref.read(sqlProviderProvider);
    final persistedRates = Map<String, double>.unmodifiable(result.usdRates);
    try {
      await sql.userData.replaceApiRates(persistedRates, nextMeta);
    } catch (e, st) {
      AppLogger.error('CurrencyRateSync.persist', e, st);
      if (ref.mounted && gen == _syncGeneration) {
        state = state.copyWith(isSyncing: false, errorMessage: e.toString());
      }
      return false;
    }
    if (!ref.mounted || gen != _syncGeneration) return false;

    sql.cachedApiCurrencyRates = persistedRates;
    sql.cachedRateSyncMeta = nextMeta;
    state = state.copyWith(
      meta: nextMeta,
      isSyncing: false,
      clearError: true,
      usedFallback: usedFallback,
      cachedCount: persistedRates.length,
      revision: state.revision + 1,
    );
    return true;
  }

  Future<void> selectSource(
    CurrencyRateSource source, {
    bool syncImmediately = true,
  }) async {
    if (state.meta.selectedSource == source) return;
    final gen = ++_syncGeneration;
    final sql = ref.read(sqlProviderProvider);

    if (!source.isOnline) {
      final nextMeta = state.meta.copyWith(
        selectedSource: source,
        clearLastFetched: true,
      );
      await sql.userData.clearApiRates();
      await sql.userData.upsertRateSyncMeta(nextMeta);
      if (!ref.mounted || gen != _syncGeneration) return;
      sql.cachedApiCurrencyRates = const {};
      sql.cachedRateSyncMeta = nextMeta;
      state = state.copyWith(
        meta: nextMeta,
        isSyncing: false,
        clearError: true,
        usedFallback: false,
        cachedCount: 0,
        revision: state.revision + 1,
      );
      return;
    }

    final nextMeta = state.meta.copyWith(selectedSource: source);
    await sql.userData.upsertRateSyncMeta(nextMeta);
    if (!ref.mounted || gen != _syncGeneration) return;

    sql.cachedRateSyncMeta = nextMeta;
    state = state.copyWith(
      meta: nextMeta,
      isSyncing: false,
      clearError: true,
      usedFallback: false,
      revision: state.revision + 1,
    );

    if (syncImmediately) {
      await syncIfNeeded(force: true);
    }
  }
}

final currencyRateSyncProvider =
    NotifierProvider<CurrencyRateSyncNotifier, CurrencyRateSyncState>(
      CurrencyRateSyncNotifier.new,
    );
