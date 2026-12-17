import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/data/currency_rates/currency_rate_api_client.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';

String _fawazPayload({String date = '2026-12-15'}) => jsonEncode({
  'date': date,
  'usd': {
    'usd': 1,
    'eur': 0.91,
    'gbp': 0.78,
    'uah': 41.2,
    'rub': 92.5,
    'pln': 3.95,
    'chf': 0.87,
    'jpy': 151.3,
    'cny': 7.21,
    'cad': 1.38,
    'aud': 1.52,
    'btc': 0.00001, // unsupported currency should be filtered out
    'invalid_neg': -1.0,
    'invalid_zero': 0,
  },
});

String _exchangeRatePayload({int unixSeconds = 1797292800}) => jsonEncode({
  'result': 'success',
  'time_last_update_unix': unixSeconds,
  'base_code': 'USD',
  'rates': {
    'USD': 1,
    'EUR': 0.93,
    'GBP': 0.80,
    'UAH': 41.8,
    'RUB': 94.0,
    'PLN': 4.02,
    'CHF': 0.89,
    'JPY': 153.0,
    'CNY': 7.28,
    'CAD': 1.40,
    'AUD': 1.54,
    'FAKE': 12.3, // unsupported currency should be filtered out
  },
});

void main() {
  test(
    'parses Fawaz Ahmed primary CDN response and filters unsupported codes',
    () async {
      final requested = <Uri>[];
      final client = HttpCurrencyRateClient(
        getBody: (uri) async {
          requested.add(uri);
          return _fawazPayload();
        },
      );

      final result = await client.fetch(CurrencyRateSource.fawazAhmed);

      expect(requested, [HttpCurrencyRateClient.fawazPrimaryUri]);
      expect(result.source, CurrencyRateSource.fawazAhmed);
      expect(result.ratesDate, '2026-12-15');
      expect(result.usdRates['USD'], 1.0);
      expect(result.usdRates['EUR'], 0.91);
      expect(result.usdRates['UAH'], 41.2);
      expect(result.usdRates.containsKey('BTC'), isFalse);
    },
  );

  test(
    'falls back to Fawaz Ahmed pages.dev mirror when jsDelivr fails',
    () async {
      final requested = <Uri>[];
      final client = HttpCurrencyRateClient(
        getBody: (uri) async {
          requested.add(uri);
          if (uri == HttpCurrencyRateClient.fawazPrimaryUri) {
            throw const CurrencyRateFetchException('CDN unreachable');
          }
          return _fawazPayload(date: '2026-12-14');
        },
      );

      final result = await client.fetch(CurrencyRateSource.fawazAhmed);

      expect(requested, [
        HttpCurrencyRateClient.fawazPrimaryUri,
        HttpCurrencyRateClient.fawazMirrorUri,
      ]);
      expect(result.ratesDate, '2026-12-14');
      expect(result.usdRates['EUR'], 0.91);
    },
  );

  test('parses ExchangeRate-API response and formats UTC date', () async {
    final requested = <Uri>[];
    final client = HttpCurrencyRateClient(
      getBody: (uri) async {
        requested.add(uri);
        return _exchangeRatePayload(
          unixSeconds: 1765756800,
        ); // 2025-12-15T00:00:00Z
      },
    );

    final result = await client.fetch(CurrencyRateSource.exchangeRateApi);

    expect(requested, [HttpCurrencyRateClient.exchangeRateApiUri]);
    expect(result.source, CurrencyRateSource.exchangeRateApi);
    expect(result.ratesDate, '2025-12-15');
    expect(result.usdRates['EUR'], 0.93);
    expect(result.usdRates.containsKey('FAKE'), isFalse);
  });

  test(
    'throws CurrencyRateFetchException on error result or manual source',
    () async {
      final errorClient = HttpCurrencyRateClient(
        getBody: (_) async =>
            jsonEncode({'result': 'error', 'error-type': 'quota'}),
      );
      await expectLater(
        errorClient.fetch(CurrencyRateSource.exchangeRateApi),
        throwsA(isA<CurrencyRateFetchException>()),
      );
      await expectLater(
        errorClient.fetch(CurrencyRateSource.manual),
        throwsA(isA<CurrencyRateFetchException>()),
      );
    },
  );
}
