import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/settings_notifier.dart';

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

/// Stores custom exchange rates (`code -> units per 1 USD`) in SharedPreferences
/// and converts multi-currency totals to the user's main currency.
class CurrencyRateNotifier extends Notifier<Map<String, double>> {
  static const _storageKey = 'currency_rates_v1';

  @override
  Map<String, double> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, double>{};
      for (final entry in decoded.entries) {
        final val = (entry.value as num?)?.toDouble();
        if (val != null && val > 0) {
          result[entry.key.toUpperCase()] = val;
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  /// Rate of 1 [targetCode] in [baseCode] (i.e. how many [baseCode] per 1 [targetCode]).
  double rateToBase(String fromCode, String baseCode) {
    final from = fromCode.toUpperCase();
    final base = baseCode.toUpperCase();
    if (from == base) return 1.0;

    final customKey = '${from}_$base';
    if (state.containsKey(customKey)) return state[customKey]!;

    final fromUsd = state[from] ?? _defaultUsdRates[from];
    final baseUsd = state[base] ?? _defaultUsdRates[base];
    if (fromUsd == null || baseUsd == null || fromUsd <= 0) return 1.0;
    return baseUsd / fromUsd;
  }

  Future<void> setDirectRate(String fromCode, String baseCode, double rate) async {
    if (rate <= 0) return;
    final key = '${fromCode.toUpperCase()}_${baseCode.toUpperCase()}';
    final next = Map<String, double>.from(state)..[key] = rate;
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_storageKey, jsonEncode(next));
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
