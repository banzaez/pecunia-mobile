import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/models/currency.dart';

/// Result of fetching USD-anchored exchange rates from an online provider.
class CurrencyRatesFetchResult {
  const CurrencyRatesFetchResult({
    required this.source,
    required this.usdRates,
    this.ratesDate,
  });

  final CurrencyRateSource source;
  final Map<String, double> usdRates;
  final String? ratesDate;
}

/// Thrown when fetching or parsing exchange rates fails.
class CurrencyRateFetchException implements Exception {
  const CurrencyRateFetchException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null
      ? 'CurrencyRateFetchException: $message'
      : 'CurrencyRateFetchException: $message ($cause)';
}

/// Abstraction for fetching exchange rates, allowing deterministic tests.
abstract interface class CurrencyRateFetcher {
  Future<CurrencyRatesFetchResult> fetch(CurrencyRateSource source);
}

/// HTTP client supporting Fawaz Ahmed's Currency API (jsDelivr + Pages mirror)
/// and ExchangeRate-API (Open Access).
class HttpCurrencyRateClient implements CurrencyRateFetcher {
  HttpCurrencyRateClient({
    Future<String> Function(Uri uri)? getBody,
    this.currencyService = const CurrencyService(),
  }) : _getBody = getBody ?? _defaultGetBody;

  static final Uri fawazPrimaryUri = Uri.parse(
    'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.json',
  );
  static final Uri fawazMirrorUri = Uri.parse(
    'https://latest.currency-api.pages.dev/v1/currencies/usd.json',
  );
  static final Uri exchangeRateApiUri = Uri.parse(
    'https://open.er-api.com/v6/latest/USD',
  );

  static const int _minValidCurrencies = 10;
  static const int _maxResponseBytes = 2 * 1024 * 1024; // 2 MiB

  final Future<String> Function(Uri uri) _getBody;
  final CurrencyService currencyService;

  static Future<String> _defaultGetBody(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 10));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(
        const Duration(seconds: 12),
      );
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        throw CurrencyRateFetchException(
          'HTTP ${response.statusCode} from ${uri.host}',
        );
      }
      if (response.contentLength > _maxResponseBytes) {
        await response.drain<void>();
        throw CurrencyRateFetchException(
          'Response from ${uri.host} exceeds $_maxResponseBytes bytes',
        );
      }
      final chunks = <int>[];
      await for (final chunk in response.timeout(const Duration(seconds: 12))) {
        if (chunks.length + chunk.length > _maxResponseBytes) {
          throw CurrencyRateFetchException(
            'Response from ${uri.host} exceeds $_maxResponseBytes bytes',
          );
        }
        chunks.addAll(chunk);
      }
      return utf8.decode(chunks);
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<CurrencyRatesFetchResult> fetch(CurrencyRateSource source) async {
    return switch (source) {
      CurrencyRateSource.fawazAhmed => await _fetchFawazAhmed(),
      CurrencyRateSource.exchangeRateApi => await _fetchExchangeRateApi(),
      CurrencyRateSource.manual => throw const CurrencyRateFetchException(
        'Cannot fetch rates in manual mode',
      ),
    };
  }

  Future<CurrencyRatesFetchResult> _fetchFawazAhmed() async {
    Object? primaryError;
    try {
      final body = await _getBody(fawazPrimaryUri);
      return _parseFawazResponse(body);
    } catch (e) {
      primaryError = e;
    }

    try {
      final body = await _getBody(fawazMirrorUri);
      return _parseFawazResponse(body);
    } catch (mirrorError) {
      throw CurrencyRateFetchException(
        'Failed to fetch Fawaz Ahmed Currency API (primary: $primaryError)',
        mirrorError,
      );
    }
  }

  CurrencyRatesFetchResult _parseFawazResponse(String body) {
    final decoded = _decodeJsonMap(body, 'Fawaz Ahmed API');
    final rawRates = decoded['usd'];
    if (rawRates is! Map<String, dynamic>) {
      throw const CurrencyRateFetchException(
        'Missing "usd" map in Fawaz Ahmed API response',
      );
    }
    final ratesDate = decoded['date'] is String
        ? decoded['date'] as String
        : null;
    final parsed = _extractSupportedUsdRates(rawRates);
    return CurrencyRatesFetchResult(
      source: CurrencyRateSource.fawazAhmed,
      usdRates: parsed,
      ratesDate: ratesDate,
    );
  }

  Future<CurrencyRatesFetchResult> _fetchExchangeRateApi() async {
    try {
      final body = await _getBody(exchangeRateApiUri);
      final decoded = _decodeJsonMap(body, 'ExchangeRate-API');
      if (decoded['result'] != 'success') {
        throw CurrencyRateFetchException(
          'ExchangeRate-API returned result=${decoded['result']}',
        );
      }
      final rawRates = decoded['rates'];
      if (rawRates is! Map<String, dynamic>) {
        throw const CurrencyRateFetchException(
          'Missing "rates" map in ExchangeRate-API response',
        );
      }

      String? ratesDate;
      final unixSeconds = decoded['time_last_update_unix'];
      if (unixSeconds is num && unixSeconds > 0) {
        final dt = DateTime.fromMillisecondsSinceEpoch(
          unixSeconds.toInt() * 1000,
          isUtc: true,
        );
        ratesDate = _formatUtcDate(dt);
      }

      final parsed = _extractSupportedUsdRates(rawRates);
      return CurrencyRatesFetchResult(
        source: CurrencyRateSource.exchangeRateApi,
        usdRates: parsed,
        ratesDate: ratesDate,
      );
    } on CurrencyRateFetchException {
      rethrow;
    } catch (e) {
      throw CurrencyRateFetchException('Failed to fetch ExchangeRate-API', e);
    }
  }

  Map<String, dynamic> _decodeJsonMap(String body, String sourceLabel) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (e) {
      throw CurrencyRateFetchException('Invalid JSON from $sourceLabel', e);
    }
    if (decoded is! Map<String, dynamic>) {
      throw CurrencyRateFetchException(
        'Expected JSON object from $sourceLabel',
      );
    }
    return decoded;
  }

  Map<String, double> _extractSupportedUsdRates(Map<String, dynamic> rawRates) {
    final result = <String, double>{'USD': 1.0};
    for (final entry in rawRates.entries) {
      final code = entry.key.trim().toUpperCase();
      if (currencyService.findByCode(code) == null) continue;
      final value = entry.value;
      if (value is num) {
        final rate = value.toDouble();
        if (rate.isFinite && rate > 0) {
          result[code] = rate;
        }
      }
    }
    result['USD'] = 1.0;

    if (result.length < _minValidCurrencies) {
      throw CurrencyRateFetchException(
        'Too few valid currencies parsed (${result.length})',
      );
    }
    return result;
  }

  static String _formatUtcDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
