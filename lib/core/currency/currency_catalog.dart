/// Static metadata for every currency the backend allows a profile to select
/// (mirrors `CurrencyOptions` in `PPW/apps/users/constants.py`). All prices
/// coming from the backend (products, auctions, orders, packages, ...) are
/// stored and returned in [CurrencyCatalog.baseCurrency] — conversion always
/// goes from that base into the profile's chosen currency.
class CurrencyInfo {
  final String code;
  final String symbolAr;
  final String symbolEn;
  final int decimalDigits;

  const CurrencyInfo({
    required this.code,
    required this.symbolAr,
    required this.symbolEn,
    this.decimalDigits = 2,
  });
}

class CurrencyCatalog {
  CurrencyCatalog._();

  /// All prices are entered and stored in this currency on the backend.
  static const String baseCurrency = 'EGP';

  static const Map<String, CurrencyInfo> all = {
    'EGP': CurrencyInfo(code: 'EGP', symbolAr: 'ج.م', symbolEn: 'EGP'),
    'AED': CurrencyInfo(code: 'AED', symbolAr: 'د.إ', symbolEn: 'AED'),
    'SAR': CurrencyInfo(code: 'SAR', symbolAr: 'ر.س', symbolEn: 'SAR'),
    'KWD': CurrencyInfo(
      code: 'KWD',
      symbolAr: 'د.ك',
      symbolEn: 'KWD',
      decimalDigits: 3,
    ),
    'QAR': CurrencyInfo(code: 'QAR', symbolAr: 'ر.ق', symbolEn: 'QAR'),
    'BHD': CurrencyInfo(
      code: 'BHD',
      symbolAr: 'د.ب',
      symbolEn: 'BHD',
      decimalDigits: 3,
    ),
    'OMR': CurrencyInfo(
      code: 'OMR',
      symbolAr: 'ر.ع',
      symbolEn: 'OMR',
      decimalDigits: 3,
    ),
    'JOD': CurrencyInfo(
      code: 'JOD',
      symbolAr: 'د.أ',
      symbolEn: 'JOD',
      decimalDigits: 3,
    ),
    'LBP': CurrencyInfo(
      code: 'LBP',
      symbolAr: 'ل.ل',
      symbolEn: 'LBP',
      decimalDigits: 0,
    ),
    'IQD': CurrencyInfo(
      code: 'IQD',
      symbolAr: 'د.ع',
      symbolEn: 'IQD',
      decimalDigits: 0,
    ),
    'ILS': CurrencyInfo(code: 'ILS', symbolAr: '₪', symbolEn: 'ILS'),
    'MAD': CurrencyInfo(code: 'MAD', symbolAr: 'د.م', symbolEn: 'MAD'),
    'TND': CurrencyInfo(
      code: 'TND',
      symbolAr: 'د.ت',
      symbolEn: 'TND',
      decimalDigits: 3,
    ),
    'DZD': CurrencyInfo(code: 'DZD', symbolAr: 'د.ج', symbolEn: 'DZD'),
    'LYD': CurrencyInfo(
      code: 'LYD',
      symbolAr: 'د.ل',
      symbolEn: 'LYD',
      decimalDigits: 3,
    ),
    'SDG': CurrencyInfo(code: 'SDG', symbolAr: 'ج.س', symbolEn: 'SDG'),
    'YER': CurrencyInfo(code: 'YER', symbolAr: 'ر.ي', symbolEn: 'YER'),
    'SYP': CurrencyInfo(code: 'SYP', symbolAr: 'ل.س', symbolEn: 'SYP'),
    'USD': CurrencyInfo(code: 'USD', symbolAr: r'$', symbolEn: r'$'),
    'EUR': CurrencyInfo(code: 'EUR', symbolAr: '€', symbolEn: '€'),
  };

  static CurrencyInfo of(String code) => all[code] ?? all[baseCurrency]!;

  /// Approximate units-per-1-EGP, used only when the live rates endpoint is
  /// unreachable and no cached rates exist yet. Rough ballpark figures —
  /// never authoritative, always superseded by the live fetch when online.
  static const Map<String, double> fallbackRatesFromEgp = {
    'EGP': 1.0,
    'USD': 0.021,
    'EUR': 0.019,
    'SAR': 0.078,
    'AED': 0.077,
    'KWD': 0.0064,
    'QAR': 0.076,
    'BHD': 0.0078,
    'OMR': 0.0081,
    'JOD': 0.0149,
    'LBP': 1870,
    'IQD': 27.5,
    'ILS': 0.078,
    'MAD': 0.21,
    'TND': 0.065,
    'DZD': 2.8,
    'LYD': 0.103,
    'SDG': 12.6,
    'YER': 5.2,
    'SYP': 275,
  };
}
