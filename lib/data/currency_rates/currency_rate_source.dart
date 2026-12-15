/// Supported exchange rate data sources.
enum CurrencyRateSource {
  fawazAhmed,
  exchangeRateApi,
  manual;

  static CurrencyRateSource fromName(String? name) {
    if (name == null || name.isEmpty) return CurrencyRateSource.fawazAhmed;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return CurrencyRateSource.fawazAhmed;
  }

  bool get isOnline => this != CurrencyRateSource.manual;

  /// Secondary online source used if the primary source fails.
  CurrencyRateSource? get fallbackSource => switch (this) {
    CurrencyRateSource.fawazAhmed => CurrencyRateSource.exchangeRateApi,
    CurrencyRateSource.exchangeRateApi => CurrencyRateSource.fawazAhmed,
    CurrencyRateSource.manual => null,
  };
}
