import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/initial_app_data.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

/// Approximate USD-anchored fallback exchange rates (1 USD = X currency)
/// used when the user hasn't set custom rates and no API cache is available.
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
  'BYN': 3.27,
  'CZK': 23.8,
  'SEK': 10.9,
  'NOK': 11.1,
  'DKK': 6.86,
  'HUF': 390.0,
  'RON': 4.58,
  'BGN': 1.80,
  'RSD': 108.0,
  'MDL': 18.2,
  'AMD': 395.0,
  'AZN': 1.70,
  'UZS': 12850.0,
  'KGS': 86.8,
  'ILS': 3.62,
  'SAR': 3.75,
  'SGD': 1.34,
  'HKD': 7.78,
  'THB': 34.2,
  'VND': 25400.0,
  'IDR': 15900.0,
  'MYR': 4.45,
  'PHP': 58.5,
  'NZD': 1.71,
  'MXN': 20.2,
  'ARS': 1015.0,
  'ZAR': 18.0,
  'EGP': 49.5,
  'TWD': 32.5,
  'PKR': 278.0,
  'COP': 4350.0,
  'CLP': 975.0,
  'PEN': 3.75,
};

/// Stores custom exchange rates in SQLite (`FROM_BASE -> rate` or `CODE -> per 1 USD`)
/// and converts multi-currency totals to the user's main currency.
class CurrencyRateNotifier extends Notifier<Map<String, double>> {
  static const CurrencyService _currencyService = CurrencyService();
  int _requestId = 0;

  @override
  Map<String, double> build() {
    _requestId = 0;
    ref.listen(
      currencyRateSyncProvider.select(
        (s) => (
          s.meta.selectedSource,
          s.meta.lastFetchedAt,
          s.cachedCount,
          s.revision,
        ),
      ),
      (_, _) {
        if (ref.mounted) {
          state = Map<String, double>.from(state);
        }
      },
    );
    final initial = ref.read(initialAppDataProvider);
    if (initial != null) {
      return Map<String, double>.from(initial.currencyRates);
    }
    return const {};
  }

  Future<void> refresh() async {
    final reqId = ++_requestId;
    final rates = await ref
        .read(sqlProviderProvider)
        .userData
        .selectAllCurrencyRates();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<String, double>.from(rates);
  }

  Map<String, double> _effectiveApiRates() {
    final sync = ref.read(currencyRateSyncProvider);
    if (!sync.meta.selectedSource.isOnline) return const {};
    return sync.apiRates;
  }

  static double? _validRate(double? value) =>
      (value != null && value.isFinite && value > 0) ? value : null;

  /// Rate of 1 [fromCode] in [baseCode] (i.e. how many [baseCode] per 1 [fromCode]).
  double rateToBase(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return 1.0;

    final directCustom = _validRate(state['${from}_$base']);
    if (directCustom != null) {
      return directCustom;
    }

    final inverseCustom = _validRate(state['${base}_$from']);
    if (inverseCustom != null) {
      return 1.0 / inverseCustom;
    }

    final apiRates = _effectiveApiRates();
    final fromUsd = _validRate(
      state[from] ?? apiRates[from] ?? _defaultUsdRates[from],
    );
    final baseUsd = _validRate(
      state[base] ?? apiRates[base] ?? _defaultUsdRates[base],
    );
    if (fromUsd == null || baseUsd == null) {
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
    final fromUsd = _validRate(apiRates[from] ?? _defaultUsdRates[from]);
    final baseUsd = _validRate(apiRates[base] ?? _defaultUsdRates[base]);
    if (fromUsd == null || baseUsd == null) {
      return 1.0;
    }
    return baseUsd / fromUsd;
  }

  bool hasApiRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base || hasCustomRate(from, base)) return false;
    return hasApiDefaultRate(from, base);
  }

  bool hasApiDefaultRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return false;
    final apiRates = _effectiveApiRates();
    return _validRate(apiRates[from]) != null &&
        _validRate(apiRates[base]) != null;
  }

  bool hasCustomRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return false;
    return _validRate(state['${from}_$base']) != null ||
        _validRate(state['${base}_$from']) != null ||
        _validRate(state[from]) != null ||
        _validRate(state[base]) != null;
  }

  /// Whether a conversion rate from [fromCode] to [baseCode] is known
  /// (either custom, cached API, or built-in fallback).
  bool hasKnownRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from.isEmpty || base.isEmpty) return false;
    if (from == base) return true;
    if (hasCustomRate(from, base)) return true;
    final apiRates = _effectiveApiRates();
    final fromUsd = _validRate(
      state[from] ?? apiRates[from] ?? _defaultUsdRates[from],
    );
    final baseUsd = _validRate(
      state[base] ?? apiRates[base] ?? _defaultUsdRates[base],
    );
    return fromUsd != null && baseUsd != null;
  }

  /// Whether a market/built-in rate (ignoring custom overrides) is known.
  bool hasKnownDefaultRate(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from.isEmpty || base.isEmpty) return false;
    if (from == base) return true;
    final apiRates = _effectiveApiRates();
    final fromUsd = _validRate(apiRates[from] ?? _defaultUsdRates[from]);
    final baseUsd = _validRate(apiRates[base] ?? _defaultUsdRates[base]);
    return fromUsd != null && baseUsd != null;
  }

  /// Returns `true` if any non-zero balance in [totalsBySymbolOrCode] has
  /// an empty currency code or lacks a known rate to [baseCode].
  bool hasMissingRates(
    Map<String, double> totalsBySymbolOrCode,
    String baseCode,
  ) {
    for (final entry in totalsBySymbolOrCode.entries) {
      if (entry.value == 0) continue;
      final code = _symbolToCode(entry.key);
      if (code.isEmpty || !hasKnownRate(code, baseCode)) {
        return true;
      }
    }
    return false;
  }

  Future<void> setDirectRate(
    String fromCode,
    String baseCode,
    double rate,
  ) async {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (!rate.isFinite || rate <= 0 || from == base) return;
    final directKey = '${from}_$base';
    final inverseKey = '${base}_$from';
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.upsertCurrencyRate(directKey, rate);
    if (state.containsKey(inverseKey)) {
      await sql.userData.deleteCurrencyRate(inverseKey);
    }
    final rates = await sql.userData.selectAllCurrencyRates();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<String, double>.from(rates);
  }

  Future<void> removeDirectRate(String fromCode, String baseCode) async {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    final directKey = '${from}_$base';
    final inverseKey = '${base}_$from';
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.deleteCurrencyRate(directKey);
    if (state.containsKey(inverseKey)) {
      await sql.userData.deleteCurrencyRate(inverseKey);
    }
    if (state.containsKey(from)) {
      await sql.userData.deleteCurrencyRate(from);
    }
    final rates = await sql.userData.selectAllCurrencyRates();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<String, double>.from(rates);
  }

  Future<void> restoreRates(Map<String, double> rates) async {
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    for (final entry in rates.entries) {
      final parts = entry.key.split('_');
      if (state.containsKey(entry.key) ||
          parts.length == 2 &&
              state.containsKey('${parts.last}_${parts.first}')) {
        continue;
      }
      await sql.userData.upsertCurrencyRate(entry.key, entry.value);
    }
    final nextRates = await sql.userData.selectAllCurrencyRates();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map.of(nextRates);
  }

  Future<void> resetAllRates() async {
    final reqId = ++_requestId;
    final sql = ref.read(sqlProviderProvider);
    await sql.userData.clearAllCurrencyRates();
    final rates = await sql.userData.selectAllCurrencyRates();
    if (!ref.mounted || reqId != _requestId) return;
    state = Map<String, double>.from(rates);
  }

  double convertTotal(
    Map<String, double> totalsBySymbolOrCode,
    String baseCode,
  ) {
    var sum = 0.0;
    for (final entry in totalsBySymbolOrCode.entries) {
      final code = _symbolToCode(entry.key);
      if (code.isEmpty) continue;
      sum += entry.value * rateToBase(code, baseCode);
    }
    return sum;
  }

  static String _symbolToCode(String symbolOrCode) {
    final s = symbolOrCode.trim();
    if (s.isEmpty) return '';
    if (_currencyService.findByCode(s) != null) {
      return s.toUpperCase();
    }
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
        return s.toUpperCase();
    }
  }
}

final currencyRateNotifierProvider =
    NotifierProvider<CurrencyRateNotifier, Map<String, double>>(
      CurrencyRateNotifier.new,
    );
