import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/data/currency_rates/exchange_rate_sync_meta.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/util/app_logger.dart';

final currencyRateFetcherProvider = Provider<CurrencyRateFetcher>(
  (ref) => HttpCurrencyRateClient(),
);

class CurrencyRateSyncState {
  const CurrencyRateSyncState({
    this.meta = const ExchangeRateSyncMeta(),
    this.apiRates = const {},
    this.isSyncing = false,
    this.errorMessage,
    this.usedFallback = false,
    this.revision = 0,
  });

  final ExchangeRateSyncMeta meta;
  final Map<String, double> apiRates;
  final bool isSyncing;
  final String? errorMessage;
  final bool usedFallback;
  final int revision;

  int get cachedCount => apiRates.length;
  bool get hasCachedRates => apiRates.isNotEmpty;

  CurrencyRateSyncState copyWith({
    ExchangeRateSyncMeta? meta,
    Map<String, double>? apiRates,
    bool? isSyncing,
    String? errorMessage,
    bool clearError = false,
    bool? usedFallback,
    int? revision,
  }) {
    return CurrencyRateSyncState(
      meta: meta ?? this.meta,
      apiRates: apiRates ?? this.apiRates,
      isSyncing: isSyncing ?? this.isSyncing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usedFallback: usedFallback ?? this.usedFallback,
      revision: revision ?? this.revision,
    );
  }
}

class CurrencyRateSyncNotifier extends Notifier<CurrencyRateSyncState> {
  int _syncGeneration = 0;
  bool _hasLoaded = false;

  @override
  CurrencyRateSyncState build() {
    _syncGeneration = 0;
    final initial = ref.read(initialAppDataProvider);
    if (initial != null) {
      _hasLoaded = true;
      return CurrencyRateSyncState(
        meta: initial.rateSyncMeta,
        apiRates: Map<String, double>.unmodifiable(initial.apiCurrencyRates),
      );
    }
    _hasLoaded = false;
    return const CurrencyRateSyncState();
  }

  Future<void> refresh() async {
    final gen = ++_syncGeneration;
    final sql = ref.read(sqlProviderProvider);
    final results = await Future.wait<Object>([
      sql.userData.selectAllApiRates(),
      sql.userData.selectRateSyncMeta(),
    ]);
    if (!ref.mounted || gen != _syncGeneration) return;
    _hasLoaded = true;
    state = state.copyWith(
      apiRates: Map<String, double>.unmodifiable(
        results[0] as Map<String, double>,
      ),
      meta: results[1] as ExchangeRateSyncMeta,
      isSyncing: false,
      clearError: true,
      revision: state.revision + 1,
    );
  }

  /// Fetches fresh exchange rates when [force] is true or the cached rates are
  /// missing / older than 24 hours.
  Future<bool> syncIfNeeded({bool force = false, DateTime? now}) async {
    if (state.isSyncing) return false;
    if (!_hasLoaded) {
      await refresh();
      if (!ref.mounted || state.isSyncing) return false;
    }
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

    _hasLoaded = true;
    state = state.copyWith(
      meta: nextMeta,
      apiRates: persistedRates,
      isSyncing: false,
      clearError: true,
      usedFallback: usedFallback,
      revision: state.revision + 1,
    );
    return true;
  }

  Future<void> selectSource(
    CurrencyRateSource source, {
    bool syncImmediately = true,
  }) async {
    if (!_hasLoaded) {
      await refresh();
      if (!ref.mounted) return;
    }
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
      _hasLoaded = true;
      state = state.copyWith(
        meta: nextMeta,
        apiRates: const {},
        isSyncing: false,
        clearError: true,
        usedFallback: false,
        revision: state.revision + 1,
      );
      return;
    }

    final nextMeta = state.meta.copyWith(selectedSource: source);
    await sql.userData.upsertRateSyncMeta(nextMeta);
    if (!ref.mounted || gen != _syncGeneration) return;

    _hasLoaded = true;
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
