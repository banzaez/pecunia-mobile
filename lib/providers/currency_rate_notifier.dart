import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

/// Approximate USD-anchored fallback exchange rates (1 USD = X currency)
/// used when the user hasn't set custom rates.
const Map<String, double> _defaultUsdRates = {
  'USD': 1.0,
  'EUR': 0.92,
  'GBP': 0.79,
  'CHF': 0.88,
  'JPY': 152.0,
  'CNY': 7.25,
  'KRW': 1380.0,
  'RUB': 95.0,
  'UAH': 41.5,
  'PLN': 4.0,
  'TRY': 34.5,
  'BRL': 5.7,
  'CAD': 1.39,
  'AUD': 1.53,
  'INR': 84.5,
  'KZT': 495.0,
  'GEL': 2.72,
  'AED': 3.67,
};

/// Stores custom exchange rates in SQLite (`FROM_BASE -> rate` or `CODE -> per 1 USD`)
/// and converts multi-currency totals to the user's main currency.
class CurrencyRateNotifier extends Notifier<Map<String, double>> {
  @override
  Map<String, double> build() {
    ref.watch(
      currencyRateSyncProvider.select(
        (s) => (s.meta.selectedSource, s.meta.lastFetchedAt, s.cachedCount),
      ),
    );
    return Map<String, double>.from(
      ref.read(sqlProviderProvider).cachedCurrencyRates,
    );
  }

  Map<String, double> _effectiveApiRates() {
    final isOnline = ref.read(currencyRateSyncProvider).meta.selectedSource.isOnline;
    if (!isOnline) return const {};
    return ref.read(sqlProviderProvider).cachedApiCurrencyRates;
  }

  /// Rate of 1 [fromCode] in [baseCode] (i.e. how many [baseCode] per 1 [fromCode]).
  double rateToBase(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return 1.0;

    final customKey = '${from}_$base';
    final directCustom = state[customKey];
    if (directCustom != null && directCustom.isFinite && directCustom > 0) {
      return directCustom;
    }

    final inverseKey = '${base}_$from';
    final inverseCustom = state[inverseKey];
    if (inverseCustom != null && inverseCustom.isFinite && inverseCustom > 0) {
      return 1.0 / inverseCustom;
    }

    final apiRates = _effectiveApiRates();
    final fromUsd = state[from] ?? apiRates[from] ?? _defaultUsdRates[from];
    final baseUsd = state[base] ?? apiRates[base] ?? _defaultUsdRates[base];
    if (fromUsd == null ||
        baseUsd == null ||
        !fromUsd.isFinite ||
        !baseUsd.isFinite ||
        fromUsd <= 0 ||
        baseUsd <= 0) {
      return 1.0;
    }
    return baseUsd / fromUsd;
  }

  /// Market/default rate of 1 [fromCode] in [baseCode] ignoring custom overrides.
  double defaultRateToBase(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return 1.0;
    final apiRates = _effectiveApiRates();
    final fromUsd = apiRates[from] ?? _defaultUsdRates[from];
    final baseUsd = apiRates[base] ?? _defaultUsdRates[base];
    if (fromUsd == null ||
        baseUsd == null ||
        !fromUsd.isFinite ||
        !baseUsd.isFinite ||
        fromUsd <= 0 ||
        baseUsd <= 0) {
      return 1.0;
    }
    return baseUsd / fromUsd;
  }

  bool hasApiRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base || hasCustomRate(from, base)) return false;
    final apiRates = _effectiveApiRates();
    return apiRates.containsKey(from) && apiRates.containsKey(base);
  }

  bool hasCustomRate(String fromCode, String baseCode) {
    final key = '${fromCode.toUpperCase()}_${baseCode.toUpperCase()}';
    return state.containsKey(key);
  }

  Future<void> setDirectRate(String fromCode, String baseCode, double rate) async {
    if (!rate.isFinite || rate <= 0) return;
    final key = '${fromCode.toUpperCase()}_${baseCode.toUpperCase()}';
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertCurrencyRate(key, rate);
    if (!ref.mounted) return;
    final next = Map<String, double>.from(state)..[key] = rate;
    sql.cachedCurrencyRates = next;
    state = next;
  }

  Future<void> removeDirectRate(String fromCode, String baseCode) async {
    final key = '${fromCode.toUpperCase()}_${baseCode.toUpperCase()}';
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.deleteCurrencyRate(key);
    if (!ref.mounted) return;
    final next = Map<String, double>.from(state)..remove(key);
    sql.cachedCurrencyRates = next;
    state = next;
  }

  Future<void> resetAllRates() async {
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.clearAllCurrencyRates();
    if (!ref.mounted) return;
    sql.cachedCurrencyRates = const {};
    state = const {};
  }

  double convertTotal(Map<String, double> totalsBySymbolOrCode, String baseCode) {
    var sum = 0.0;
    for (final entry in totalsBySymbolOrCode.entries) {
      final code = _symbolToCode(entry.key);
      sum += entry.value * rateToBase(code, baseCode);
    }
    return sum;
  }

  static String _symbolToCode(String symbolOrCode) {
    final s = symbolOrCode.trim();
    switch (s) {
      case r'$':
        return 'USD';
      case '€':
        return 'EUR';
      case '£':
        return 'GBP';
      case '₽':
        return 'RUB';
      case '₴':
        return 'UAH';
      case 'zł':
        return 'PLN';
      case '¥':
        return 'JPY';
      case '₩':
        return 'KRW';
      case '₺':
        return 'TRY';
      case '₣':
      case 'CHF':
        return 'CHF';
      default:
        return s.isEmpty ? 'USD' : s.toUpperCase();
    }
  }
}

final currencyRateNotifierProvider =
    NotifierProvider<CurrencyRateNotifier, Map<String, double>>(
      CurrencyRateNotifier.new,
    );
