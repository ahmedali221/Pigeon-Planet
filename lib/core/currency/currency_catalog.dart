/// Static metadata for every currency the backend allows a profile to select
/// (mirrors `CurrencyOptions` in `PPW/apps/users/constants.py`). All prices
/// coming from the backend (products, auctions, orders, packages, ...) are
/// stored and returned in [CurrencyCatalog.baseCurrency] — conversion always
/// goes from that base into the profile's chosen currency.
class CurrencyInfo {
  final String code;
  final String symbolAr;
  final String symbolEn;
  final String nameAr;
  final String nameEn;
  final String flag;
  final int decimalDigits;

  const CurrencyInfo({
    required this.code,
    required this.symbolAr,
    required this.symbolEn,
    required this.nameAr,
    required this.nameEn,
    required this.flag,
    this.decimalDigits = 2,
  });
}

class CurrencyCatalog {
  CurrencyCatalog._();

  /// All prices are entered and stored in this currency on the backend.
  static const String baseCurrency = 'EGP';

  /// Every currency supported on the platform, in display order.
  static const Map<String, CurrencyInfo> all = {
    'EGP': CurrencyInfo(
      code: 'EGP',
      symbolAr: 'ج.م',
      symbolEn: 'EGP',
      nameAr: 'الجنيه المصري',
      nameEn: 'Egyptian Pound',
      flag: '🇪🇬',
    ),
    'AED': CurrencyInfo(
      code: 'AED',
      symbolAr: 'د.إ',
      symbolEn: 'AED',
      nameAr: 'الدرهم الإماراتي',
      nameEn: 'UAE Dirham',
      flag: '🇦🇪',
    ),
    'SAR': CurrencyInfo(
      code: 'SAR',
      symbolAr: 'ر.س',
      symbolEn: 'SAR',
      nameAr: 'الريال السعودي',
      nameEn: 'Saudi Riyal',
      flag: '🇸🇦',
    ),
    'KWD': CurrencyInfo(
      code: 'KWD',
      symbolAr: 'د.ك',
      symbolEn: 'KWD',
      nameAr: 'الدينار الكويتي',
      nameEn: 'Kuwaiti Dinar',
      flag: '🇰🇼',
      decimalDigits: 3,
    ),
    'QAR': CurrencyInfo(
      code: 'QAR',
      symbolAr: 'ر.ق',
      symbolEn: 'QAR',
      nameAr: 'الريال القطري',
      nameEn: 'Qatari Riyal',
      flag: '🇶🇦',
    ),
    'BHD': CurrencyInfo(
      code: 'BHD',
      symbolAr: 'د.ب',
      symbolEn: 'BHD',
      nameAr: 'الدينار البحريني',
      nameEn: 'Bahraini Dinar',
      flag: '🇧🇭',
      decimalDigits: 3,
    ),
    'OMR': CurrencyInfo(
      code: 'OMR',
      symbolAr: 'ر.ع',
      symbolEn: 'OMR',
      nameAr: 'الريال العُماني',
      nameEn: 'Omani Rial',
      flag: '🇴🇲',
      decimalDigits: 3,
    ),
    'JOD': CurrencyInfo(
      code: 'JOD',
      symbolAr: 'د.أ',
      symbolEn: 'JOD',
      nameAr: 'الدينار الأردني',
      nameEn: 'Jordanian Dinar',
      flag: '🇯🇴',
      decimalDigits: 3,
    ),
    'LBP': CurrencyInfo(
      code: 'LBP',
      symbolAr: 'ل.ل',
      symbolEn: 'LBP',
      nameAr: 'الليرة اللبنانية',
      nameEn: 'Lebanese Pound',
      flag: '🇱🇧',
      decimalDigits: 0,
    ),
    'MAD': CurrencyInfo(
      code: 'MAD',
      symbolAr: 'د.م',
      symbolEn: 'MAD',
      nameAr: 'الدرهم المغربي',
      nameEn: 'Moroccan Dirham',
      flag: '🇲🇦',
    ),
    'TND': CurrencyInfo(
      code: 'TND',
      symbolAr: 'د.ت',
      symbolEn: 'TND',
      nameAr: 'الدينار التونسي',
      nameEn: 'Tunisian Dinar',
      flag: '🇹🇳',
      decimalDigits: 3,
    ),
    'DZD': CurrencyInfo(
      code: 'DZD',
      symbolAr: 'د.ج',
      symbolEn: 'DZD',
      nameAr: 'الدينار الجزائري',
      nameEn: 'Algerian Dinar',
      flag: '🇩🇿',
    ),
    'LYD': CurrencyInfo(
      code: 'LYD',
      symbolAr: 'د.ل',
      symbolEn: 'LYD',
      nameAr: 'الدينار الليبي',
      nameEn: 'Libyan Dinar',
      flag: '🇱🇾',
      decimalDigits: 3,
    ),
    'SDG': CurrencyInfo(
      code: 'SDG',
      symbolAr: 'ج.س',
      symbolEn: 'SDG',
      nameAr: 'الجنيه السوداني',
      nameEn: 'Sudanese Pound',
      flag: '🇸🇩',
    ),
    'YER': CurrencyInfo(
      code: 'YER',
      symbolAr: 'ر.ي',
      symbolEn: 'YER',
      nameAr: 'الريال اليمني',
      nameEn: 'Yemeni Rial',
      flag: '🇾🇪',
    ),
    'USD': CurrencyInfo(
      code: 'USD',
      symbolAr: r'$',
      symbolEn: r'$',
      nameAr: 'الدولار الأمريكي',
      nameEn: 'US Dollar',
      flag: '🇺🇸',
    ),
    'EUR': CurrencyInfo(
      code: 'EUR',
      symbolAr: '€',
      symbolEn: '€',
      nameAr: 'اليورو',
      nameEn: 'Euro',
      flag: '🇪🇺',
    ),
    'CNY': CurrencyInfo(
      code: 'CNY',
      symbolAr: 'ي.ص',
      symbolEn: 'CN¥',
      nameAr: 'اليوان الصيني',
      nameEn: 'Chinese Yuan',
      flag: '🇨🇳',
    ),
    'JPY': CurrencyInfo(
      code: 'JPY',
      symbolAr: 'ي.ي',
      symbolEn: 'JP¥',
      nameAr: 'الين الياباني',
      nameEn: 'Japanese Yen',
      flag: '🇯🇵',
      decimalDigits: 0,
    ),
    'GBP': CurrencyInfo(
      code: 'GBP',
      symbolAr: '£',
      symbolEn: '£',
      nameAr: 'الجنيه الإسترليني',
      nameEn: 'British Pound',
      flag: '🇬🇧',
    ),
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
    'MAD': 0.21,
    'TND': 0.065,
    'DZD': 2.8,
    'LYD': 0.103,
    'SDG': 12.6,
    'YER': 5.2,
    'CNY': 0.15,
    'JPY': 3.2,
    'GBP': 0.017,
  };
}
