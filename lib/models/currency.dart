class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
  });

  final String code;
  final String name;
  final String symbol;
  final String flag;

  /// Decode the catalog's two Unicode regional indicators (e.g. 🇪🇺 → EU).
  String? get flagCountryCode {
    final letters = flag.runes.toList();
    if (letters.length != 2 || letters.any((r) => r < 0x1f1e6 || r > 0x1f1ff)) {
      return null;
    }
    return String.fromCharCodes(letters.map((r) => r - 0x1f1e6 + 0x41));
  }

  String localizedName(String languageCode) {
    if (languageCode == 'ru') {
      return _ruNames[code] ?? name;
    }
    return name;
  }

  static const Map<String, String> _ruNames = {
    'USD': 'Доллар США',
    'EUR': 'Евро',
    'GBP': 'Фунт стерлингов',
    'UAH': 'Украинская гривна',
    'RUB': 'Российский рубль',
    'PLN': 'Польский злотый',
    'CHF': 'Швейцарский франк',
    'JPY': 'Японская иена',
    'CNY': 'Китайский юань',
    'CAD': 'Канадский доллар',
    'AUD': 'Австралийский доллар',
    'BYN': 'Белорусский рубль',
    'KZT': 'Казахстанский тенге',
    'TRY': 'Турецкая лира',
    'CZK': 'Чешская крона',
    'SEK': 'Шведская крона',
    'NOK': 'Норвежская крона',
    'DKK': 'Датская крона',
    'HUF': 'Венгерский форинт',
    'RON': 'Румынский лей',
    'BGN': 'Болгарский лев',
    'RSD': 'Сербский динар',
    'MDL': 'Молдавский лей',
    'GEL': 'Грузинский лари',
    'AMD': 'Армянский драм',
    'AZN': 'Азербайджанский манат',
    'UZS': 'Узбекский сум',
    'KGS': 'Киргизский сом',
    'TJS': 'Таджикский сомони',
    'TMT': 'Туркменский манат',
    'ILS': 'Израильский шекель',
    'AED': 'Дирхам ОАЭ',
    'SAR': 'Саудовский риял',
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Currency($code)';
}

class CurrencyService {
  const CurrencyService();

  static const List<Currency> _currencies = [
    Currency(
      code: 'USD',
      name: 'United States Dollar',
      symbol: '\$',
      flag: '🇺🇸',
    ),
    Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£', flag: '🇬🇧'),
    Currency(code: 'UAH', name: 'Ukrainian Hryvnia', symbol: '₴', flag: '🇺🇦'),
    Currency(code: 'RUB', name: 'Russian Ruble', symbol: '₽', flag: '🇷🇺'),
    Currency(code: 'PLN', name: 'Polish Zloty', symbol: 'zł', flag: '🇵🇱'),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF', flag: '🇨🇭'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', flag: '🇯🇵'),
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', flag: '🇨🇳'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: '\$', flag: '🇨🇦'),
    Currency(
      code: 'AUD',
      name: 'Australian Dollar',
      symbol: '\$',
      flag: '🇦🇺',
    ),
    Currency(code: 'BYN', name: 'Belarusian Ruble', symbol: 'Br', flag: '🇧🇾'),
    Currency(code: 'KZT', name: 'Kazakhstani Tenge', symbol: '₸', flag: '🇰🇿'),
    Currency(code: 'TRY', name: 'Turkish Lira', symbol: '₺', flag: '🇹🇷'),
    Currency(code: 'CZK', name: 'Czech Koruna', symbol: 'Kč', flag: '🇨🇿'),
    Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'kr', flag: '🇸🇪'),
    Currency(code: 'NOK', name: 'Norwegian Krone', symbol: 'kr', flag: '🇳🇴'),
    Currency(code: 'DKK', name: 'Danish Krone', symbol: 'kr', flag: '🇩🇰'),
    Currency(code: 'HUF', name: 'Hungarian Forint', symbol: 'Ft', flag: '🇭🇺'),
    Currency(code: 'RON', name: 'Romanian Leu', symbol: 'lei', flag: '🇷🇴'),
    Currency(code: 'BGN', name: 'Bulgarian Lev', symbol: 'лв', flag: '🇧🇬'),
    Currency(code: 'RSD', name: 'Serbian Dinar', symbol: 'din', flag: '🇷🇸'),
    Currency(code: 'MDL', name: 'Moldovan Leu', symbol: 'L', flag: '🇲🇩'),
    Currency(code: 'GEL', name: 'Georgian Lari', symbol: '₾', flag: '🇬🇪'),
    Currency(code: 'AMD', name: 'Armenian Dram', symbol: '֏', flag: '🇦🇲'),
    Currency(code: 'AZN', name: 'Azerbaijani Manat', symbol: '₼', flag: '🇦🇿'),
    Currency(
      code: 'UZS',
      name: 'Uzbekistani Som',
      symbol: "so'm",
      flag: '🇺🇿',
    ),
    Currency(code: 'KGS', name: 'Kyrgyzstani Som', symbol: 'с', flag: '🇰🇬'),
    Currency(
      code: 'TJS',
      name: 'Tajikistani Somoni',
      symbol: 'SM',
      flag: '🇹🇯',
    ),
    Currency(
      code: 'TMT',
      name: 'Turkmenistani Manat',
      symbol: 'm',
      flag: '🇹🇲',
    ),
    Currency(
      code: 'ILS',
      name: 'Israeli New Shekel',
      symbol: '₪',
      flag: '🇮🇱',
    ),
    Currency(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ', flag: '🇦🇪'),
    Currency(code: 'SAR', name: 'Saudi Riyal', symbol: '﷼', flag: '🇸🇦'),
    Currency(code: 'QAR', name: 'Qatari Riyal', symbol: '﷼', flag: '🇶🇦'),
    Currency(code: 'KWD', name: 'Kuwaiti Dinar', symbol: 'د.ك', flag: '🇰🇼'),
    Currency(code: 'BHD', name: 'Bahraini Dinar', symbol: '.د.ب', flag: '🇧🇭'),
    Currency(code: 'OMR', name: 'Omani Rial', symbol: '﷼', flag: '🇴🇲'),
    Currency(code: 'JOD', name: 'Jordanian Dinar', symbol: 'د.ا', flag: '🇯🇴'),
    Currency(code: 'LBP', name: 'Lebanese Pound', symbol: 'ل.ل', flag: '🇱🇧'),
    Currency(code: 'IQD', name: 'Iraqi Dinar', symbol: 'ع.د', flag: '🇮🇶'),
    Currency(code: 'IRR', name: 'Iranian Rial', symbol: '﷼', flag: '🇮🇷'),
    Currency(code: 'YER', name: 'Yemeni Rial', symbol: '﷼', flag: '🇾🇪'),
    Currency(code: 'SYP', name: 'Syrian Pound', symbol: '£', flag: '🇸🇾'),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹', flag: '🇮🇳'),
    Currency(code: 'KRW', name: 'South Korean Won', symbol: '₩', flag: '🇰🇷'),
    Currency(code: 'SGD', name: 'Singapore Dollar', symbol: '\$', flag: '🇸🇬'),
    Currency(code: 'HKD', name: 'Hong Kong Dollar', symbol: '\$', flag: '🇭🇰'),
    Currency(
      code: 'TWD',
      name: 'New Taiwan Dollar',
      symbol: 'NT\$',
      flag: '🇹🇼',
    ),
    Currency(code: 'THB', name: 'Thai Baht', symbol: '฿', flag: '🇹🇭'),
    Currency(code: 'VND', name: 'Vietnamese Dong', symbol: '₫', flag: '🇻🇳'),
    Currency(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      symbol: 'Rp',
      flag: '🇮🇩',
    ),
    Currency(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      symbol: 'RM',
      flag: '🇲🇾',
    ),
    Currency(code: 'PHP', name: 'Philippine Peso', symbol: '₱', flag: '🇵🇭'),
    Currency(
      code: 'NZD',
      name: 'New Zealand Dollar',
      symbol: '\$',
      flag: '🇳🇿',
    ),
    Currency(code: 'PKR', name: 'Pakistani Rupee', symbol: '₨', flag: '🇵🇰'),
    Currency(code: 'BDT', name: 'Bangladeshi Taka', symbol: '৳', flag: '🇧🇩'),
    Currency(code: 'LKR', name: 'Sri Lankan Rupee', symbol: '₨', flag: '🇱🇰'),
    Currency(code: 'NPR', name: 'Nepalese Rupee', symbol: '₨', flag: '🇳🇵'),
    Currency(code: 'MMK', name: 'Myanmar Kyat', symbol: 'Ks', flag: '🇲🇲'),
    Currency(code: 'KHR', name: 'Cambodian Riel', symbol: '៛', flag: '🇰🇭'),
    Currency(code: 'LAK', name: 'Lao Kip', symbol: '₭', flag: '🇱🇦'),
    Currency(code: 'MNT', name: 'Mongolian Tugrik', symbol: '₮', flag: '🇲🇳'),
    Currency(code: 'AFN', name: 'Afghan Afghani', symbol: '؋', flag: '🇦🇫'),
    Currency(code: 'BND', name: 'Brunei Dollar', symbol: '\$', flag: '🇧🇳'),
    Currency(
      code: 'MVR',
      name: 'Maldivian Rufiyaa',
      symbol: 'Rf',
      flag: '🇲🇻',
    ),
    Currency(
      code: 'BTN',
      name: 'Bhutanese Ngultrum',
      symbol: 'Nu.',
      flag: '🇧🇹',
    ),
    Currency(
      code: 'MOP',
      name: 'Macanese Pataca',
      symbol: 'MOP\$',
      flag: '🇲🇴',
    ),
    Currency(code: 'KPW', name: 'North Korean Won', symbol: '₩', flag: '🇰🇵'),
    Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$', flag: '🇧🇷'),
    Currency(code: 'MXN', name: 'Mexican Peso', symbol: '\$', flag: '🇲🇽'),
    Currency(code: 'ARS', name: 'Argentine Peso', symbol: '\$', flag: '🇦🇷'),
    Currency(code: 'CLP', name: 'Chilean Peso', symbol: '\$', flag: '🇨🇱'),
    Currency(code: 'COP', name: 'Colombian Peso', symbol: '\$', flag: '🇨🇴'),
    Currency(code: 'PEN', name: 'Peruvian Sol', symbol: 'S/', flag: '🇵🇪'),
    Currency(code: 'UYU', name: 'Uruguayan Peso', symbol: '\$U', flag: '🇺🇾'),
    Currency(
      code: 'PYG',
      name: 'Paraguayan Guarani',
      symbol: '₲',
      flag: '🇵🇾',
    ),
    Currency(
      code: 'BOB',
      name: 'Bolivian Boliviano',
      symbol: 'Bs.',
      flag: '🇧🇴',
    ),
    Currency(
      code: 'VES',
      name: 'Venezuelan Bolivar',
      symbol: 'Bs.S',
      flag: '🇻🇪',
    ),
    Currency(code: 'CRC', name: 'Costa Rican Colon', symbol: '₡', flag: '🇨🇷'),
    Currency(code: 'DOP', name: 'Dominican Peso', symbol: 'RD\$', flag: '🇩🇴'),
    Currency(
      code: 'GTQ',
      name: 'Guatemalan Quetzal',
      symbol: 'Q',
      flag: '🇬🇹',
    ),
    Currency(code: 'HNL', name: 'Honduran Lempira', symbol: 'L', flag: '🇭🇳'),
    Currency(
      code: 'NIO',
      name: 'Nicaraguan Cordoba',
      symbol: 'C\$',
      flag: '🇳🇮',
    ),
    Currency(
      code: 'PAB',
      name: 'Panamanian Balboa',
      symbol: 'B/.',
      flag: '🇵🇦',
    ),
    Currency(code: 'JMD', name: 'Jamaican Dollar', symbol: 'J\$', flag: '🇯🇲'),
    Currency(
      code: 'TTD',
      name: 'Trinidad and Tobago Dollar',
      symbol: 'TT\$',
      flag: '🇹🇹',
    ),
    Currency(
      code: 'BBD',
      name: 'Barbadian Dollar',
      symbol: 'Bds\$',
      flag: '🇧🇧',
    ),
    Currency(code: 'BSD', name: 'Bahamian Dollar', symbol: 'B\$', flag: '🇧🇸'),
    Currency(code: 'BZD', name: 'Belize Dollar', symbol: 'BZ\$', flag: '🇧🇿'),
    Currency(code: 'HTG', name: 'Haitian Gourde', symbol: 'G', flag: '🇭🇹'),
    Currency(code: 'CUP', name: 'Cuban Peso', symbol: '\$', flag: '🇨🇺'),
    Currency(code: 'GYD', name: 'Guyanese Dollar', symbol: 'G\$', flag: '🇬🇾'),
    Currency(
      code: 'SRD',
      name: 'Surinamese Dollar',
      symbol: '\$',
      flag: '🇸🇷',
    ),
    Currency(code: 'AWG', name: 'Aruban Florin', symbol: 'ƒ', flag: '🇦🇼'),
    Currency(
      code: 'ANG',
      name: 'Netherlands Antillean Guilder',
      symbol: 'ƒ',
      flag: '🇨🇼',
    ),
    Currency(
      code: 'XCD',
      name: 'East Caribbean Dollar',
      symbol: '\$',
      flag: '🇦🇬',
    ),
    Currency(
      code: 'KYD',
      name: 'Cayman Islands Dollar',
      symbol: '\$',
      flag: '🇰🇾',
    ),
    Currency(code: 'BMD', name: 'Bermudian Dollar', symbol: '\$', flag: '🇧🇲'),
    Currency(code: 'ISK', name: 'Icelandic Krona', symbol: 'kr', flag: '🇮🇸'),
    Currency(
      code: 'BAM',
      name: 'Bosnia-Herzegovina Mark',
      symbol: 'KM',
      flag: '🇧🇦',
    ),
    Currency(
      code: 'MKD',
      name: 'Macedonian Denar',
      symbol: 'ден',
      flag: '🇲🇰',
    ),
    Currency(code: 'ALL', name: 'Albanian Lek', symbol: 'L', flag: '🇦🇱'),
    Currency(
      code: 'ZAR',
      name: 'South African Rand',
      symbol: 'R',
      flag: '🇿🇦',
    ),
    Currency(code: 'EGP', name: 'Egyptian Pound', symbol: '£', flag: '🇪🇬'),
    Currency(code: 'NGN', name: 'Nigerian Naira', symbol: '₦', flag: '🇳🇬'),
    Currency(code: 'KES', name: 'Kenyan Shilling', symbol: 'KSh', flag: '🇰🇪'),
    Currency(code: 'MAD', name: 'Moroccan Dirham', symbol: 'DH', flag: '🇲🇦'),
    Currency(code: 'TND', name: 'Tunisian Dinar', symbol: 'DT', flag: '🇹🇳'),
    Currency(code: 'DZD', name: 'Algerian Dinar', symbol: 'د.ج', flag: '🇩🇿'),
    Currency(code: 'LYD', name: 'Libyan Dinar', symbol: 'ل.د', flag: '🇱🇾'),
    Currency(code: 'ETB', name: 'Ethiopian Birr', symbol: 'Br', flag: '🇪🇹'),
    Currency(code: 'GHS', name: 'Ghanaian Cedi', symbol: '₵', flag: '🇬🇭'),
    Currency(
      code: 'TZS',
      name: 'Tanzanian Shilling',
      symbol: 'TSh',
      flag: '🇹🇿',
    ),
    Currency(
      code: 'UGX',
      name: 'Ugandan Shilling',
      symbol: 'USh',
      flag: '🇺🇬',
    ),
    Currency(code: 'RWF', name: 'Rwandan Franc', symbol: 'FRw', flag: '🇷🇼'),
    Currency(code: 'ZMW', name: 'Zambian Kwacha', symbol: 'ZK', flag: '🇿🇲'),
    Currency(code: 'BWP', name: 'Botswanan Pula', symbol: 'P', flag: '🇧🇼'),
    Currency(code: 'NAD', name: 'Namibian Dollar', symbol: 'N\$', flag: '🇳🇦'),
    Currency(code: 'MUR', name: 'Mauritian Rupee', symbol: '₨', flag: '🇲🇺'),
    Currency(code: 'SCR', name: 'Seychellois Rupee', symbol: '₨', flag: '🇸🇨'),
    Currency(
      code: 'MZN',
      name: 'Mozambican Metical',
      symbol: 'MT',
      flag: '🇲🇿',
    ),
    Currency(code: 'AOA', name: 'Angolan Kwanza', symbol: 'Kz', flag: '🇦🇴'),
    Currency(code: 'MGA', name: 'Malagasy Ariary', symbol: 'Ar', flag: '🇲🇬'),
    Currency(code: 'MWK', name: 'Malawian Kwacha', symbol: 'MK', flag: '🇲🇼'),
    Currency(code: 'SDG', name: 'Sudanese Pound', symbol: '£', flag: '🇸🇩'),
    Currency(code: 'SOS', name: 'Somali Shilling', symbol: 'Sh', flag: '🇸🇴'),
    Currency(
      code: 'DJF',
      name: 'Djiboutian Franc',
      symbol: 'Fdj',
      flag: '🇩🇯',
    ),
    Currency(code: 'ERN', name: 'Eritrean Nakfa', symbol: 'Nfk', flag: '🇪🇷'),
    Currency(code: 'GMD', name: 'Gambian Dalasi', symbol: 'D', flag: '🇬🇲'),
    Currency(code: 'GNF', name: 'Guinean Franc', symbol: 'FG', flag: '🇬🇳'),
    Currency(code: 'LRD', name: 'Liberian Dollar', symbol: 'L\$', flag: '🇱🇷'),
    Currency(
      code: 'SLE',
      name: 'Sierra Leonean Leone',
      symbol: 'Le',
      flag: '🇸🇱',
    ),
    Currency(
      code: 'CVE',
      name: 'Cape Verdean Escudo',
      symbol: '\$',
      flag: '🇨🇻',
    ),
    Currency(code: 'STN', name: 'Sao Tome Dobra', symbol: 'Db', flag: '🇸🇹'),
    Currency(code: 'SZL', name: 'Swazi Lilangeni', symbol: 'E', flag: '🇸🇿'),
    Currency(code: 'LSL', name: 'Lesotho Loti', symbol: 'L', flag: '🇱🇸'),
    Currency(code: 'CDF', name: 'Congolese Franc', symbol: 'FC', flag: '🇨🇩'),
    Currency(code: 'BIF', name: 'Burundian Franc', symbol: 'FBu', flag: '🇧🇮'),
    Currency(code: 'KMF', name: 'Comorian Franc', symbol: 'CF', flag: '🇰🇲'),
    Currency(
      code: 'MRU',
      name: 'Mauritanian Ouguiya',
      symbol: 'UM',
      flag: '🇲🇷',
    ),
    Currency(
      code: 'XOF',
      name: 'West African CFA Franc',
      symbol: 'CFA',
      flag: '🇸🇳',
    ),
    Currency(
      code: 'XAF',
      name: 'Central African CFA Franc',
      symbol: 'FCFA',
      flag: '🇨🇲',
    ),
    Currency(code: 'XPF', name: 'CFP Franc', symbol: '₣', flag: '🇵🇫'),
    Currency(code: 'FJD', name: 'Fijian Dollar', symbol: 'FJ\$', flag: '🇫🇯'),
    Currency(
      code: 'PGK',
      name: 'Papua New Guinean Kina',
      symbol: 'K',
      flag: '🇵🇬',
    ),
    Currency(code: 'WST', name: 'Samoan Tala', symbol: 'WS\$', flag: '🇼🇸'),
    Currency(code: 'TOP', name: 'Tongan Paanga', symbol: 'T\$', flag: '🇹🇴'),
    Currency(code: 'VUV', name: 'Vanuatu Vatu', symbol: 'VT', flag: '🇻🇺'),
    Currency(
      code: 'SBD',
      name: 'Solomon Islands Dollar',
      symbol: 'SI\$',
      flag: '🇸🇧',
    ),
  ];

  static final Map<String, Currency> _byCode = {
    for (final c in _currencies) c.code: c,
  };

  List<Currency> getAll() => _currencies;

  Currency? findByCode(String? code) {
    if (code == null || code.isEmpty) return null;
    return _byCode[code.toUpperCase()];
  }
}
