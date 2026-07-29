import '../locale/locale_service.dart';

class AppCountry {
  final String name;
  final String nameEn;
  final String dialCode;
  final String flag;

  const AppCountry({
    required this.name,
    required this.nameEn,
    required this.dialCode,
    required this.flag,
  });

  String get displayName => LocaleService.isArabic ? name : nameEn;
}

class AppCountries {
  AppCountries._();

  static const List<AppCountry> all = [
    AppCountry(name: 'مصر', nameEn: 'Egypt', dialCode: '+20', flag: '🇪🇬'),
    AppCountry(name: 'السعودية', nameEn: 'Saudi Arabia', dialCode: '+966', flag: '🇸🇦'),
    AppCountry(name: 'الإمارات', nameEn: 'United Arab Emirates', dialCode: '+971', flag: '🇦🇪'),
    AppCountry(name: 'الكويت', nameEn: 'Kuwait', dialCode: '+965', flag: '🇰🇼'),
    AppCountry(name: 'قطر', nameEn: 'Qatar', dialCode: '+974', flag: '🇶🇦'),
    AppCountry(name: 'البحرين', nameEn: 'Bahrain', dialCode: '+973', flag: '🇧🇭'),
    AppCountry(name: 'عمان', nameEn: 'Oman', dialCode: '+968', flag: '🇴🇲'),
    AppCountry(name: 'الأردن', nameEn: 'Jordan', dialCode: '+962', flag: '🇯🇴'),
    AppCountry(name: 'العراق', nameEn: 'Iraq', dialCode: '+964', flag: '🇮🇶'),
    AppCountry(name: 'لبنان', nameEn: 'Lebanon', dialCode: '+961', flag: '🇱🇧'),
    AppCountry(name: 'سوريا', nameEn: 'Syria', dialCode: '+963', flag: '🇸🇾'),
    AppCountry(name: 'ليبيا', nameEn: 'Libya', dialCode: '+218', flag: '🇱🇾'),
    AppCountry(name: 'تونس', nameEn: 'Tunisia', dialCode: '+216', flag: '🇹🇳'),
    AppCountry(name: 'المغرب', nameEn: 'Morocco', dialCode: '+212', flag: '🇲🇦'),
    AppCountry(name: 'الجزائر', nameEn: 'Algeria', dialCode: '+213', flag: '🇩🇿'),
    AppCountry(name: 'السودان', nameEn: 'Sudan', dialCode: '+249', flag: '🇸🇩'),
    AppCountry(name: 'اليمن', nameEn: 'Yemen', dialCode: '+967', flag: '🇾🇪'),
    AppCountry(name: 'فلسطين', nameEn: 'Palestine', dialCode: '+970', flag: '🇵🇸'),
  ];

  /// Keyed by the Arabic country name (the stable internal key used
  /// throughout the app/backend) — use [citiesFor] to get the list in the
  /// active display language.
  static const Map<String, List<String>> citiesByCountry = {
    'مصر': [
      'القاهرة', 'الجيزة', 'الإسكندرية', 'الدقهلية', 'الشرقية',
      'القليوبية', 'البحيرة', 'المنوفية', 'الغربية', 'كفر الشيخ',
      'دمياط', 'بورسعيد', 'الإسماعيلية', 'السويس', 'شمال سيناء',
      'جنوب سيناء', 'البحر الأحمر', 'أسيوط', 'سوهاج', 'قنا',
      'الأقصر', 'أسوان', 'المنيا', 'بني سويف', 'الفيوم',
      'الوادي الجديد', 'مطروح',
    ],
    'السعودية': [
      'الرياض', 'جدة', 'مكة المكرمة', 'المدينة المنورة', 'الدمام',
      'الخبر', 'تبوك', 'أبها', 'نجران', 'جازان', 'حائل', 'القصيم',
    ],
    'الإمارات': [
      'دبي', 'أبوظبي', 'الشارقة', 'عجمان', 'رأس الخيمة',
      'الفجيرة', 'أم القيوين',
    ],
    'الكويت': ['مدينة الكويت', 'حولي', 'الفروانية', 'مبارك الكبير', 'الأحمدي', 'الجهراء'],
    'قطر': ['الدوحة', 'الريان', 'الوكرة', 'الخور', 'الشمال'],
    'البحرين': ['المنامة', 'المحرق', 'الرفاع', 'مدينة عيسى', 'مدينة حمد'],
    'عمان': ['مسقط', 'صلالة', 'نزوى', 'صحار', 'السيب'],
    'الأردن': ['عمان', 'إربد', 'الزرقاء', 'العقبة', 'السلط'],
    'العراق': ['بغداد', 'البصرة', 'الموصل', 'أربيل', 'النجف', 'كربلاء'],
    'لبنان': ['بيروت', 'طرابلس', 'صيدا', 'صور', 'زحلة'],
    'سوريا': ['دمشق', 'حلب', 'حمص', 'حماة', 'اللاذقية'],
    'ليبيا': ['طرابلس', 'بنغازي', 'مصراتة', 'الزاوية'],
    'تونس': ['تونس', 'صفاقس', 'سوسة', 'القيروان', 'بنزرت'],
    'المغرب': ['الرباط', 'الدار البيضاء', 'فاس', 'مراكش', 'طنجة', 'أكادير'],
    'الجزائر': ['الجزائر', 'وهران', 'قسنطينة', 'عنابة', 'بليدة'],
    'السودان': ['الخرطوم', 'أم درمان', 'بورتسودان', 'كسلا'],
    'اليمن': ['صنعاء', 'عدن', 'تعز', 'الحديدة', 'إب'],
    'فلسطين': ['رام الله', 'غزة', 'الخليل', 'نابلس', 'جنين'],
  };

  /// English city names, keyed by the same Arabic country key as
  /// [citiesByCountry] so the two lists stay index-aligned.
  static const Map<String, List<String>> citiesByCountryEn = {
    'مصر': [
      'Cairo', 'Giza', 'Alexandria', 'Dakahlia', 'Sharqia',
      'Qalyubia', 'Beheira', 'Monufia', 'Gharbia', 'Kafr El Sheikh',
      'Damietta', 'Port Said', 'Ismailia', 'Suez', 'North Sinai',
      'South Sinai', 'Red Sea', 'Assiut', 'Sohag', 'Qena',
      'Luxor', 'Aswan', 'Minya', 'Beni Suef', 'Faiyum',
      'New Valley', 'Matrouh',
    ],
    'السعودية': [
      'Riyadh', 'Jeddah', 'Makkah', 'Madinah', 'Dammam',
      'Khobar', 'Tabuk', 'Abha', 'Najran', 'Jazan', 'Hail', 'Qassim',
    ],
    'الإمارات': [
      'Dubai', 'Abu Dhabi', 'Sharjah', 'Ajman', 'Ras Al Khaimah',
      'Fujairah', 'Umm Al Quwain',
    ],
    'الكويت': ['Kuwait City', 'Hawalli', 'Farwaniya', 'Mubarak Al-Kabeer', 'Ahmadi', 'Jahra'],
    'قطر': ['Doha', 'Al Rayyan', 'Al Wakrah', 'Al Khor', 'Al Shamal'],
    'البحرين': ['Manama', 'Muharraq', 'Riffa', 'Isa Town', 'Hamad Town'],
    'عمان': ['Muscat', 'Salalah', 'Nizwa', 'Sohar', 'Seeb'],
    'الأردن': ['Amman', 'Irbid', 'Zarqa', 'Aqaba', 'Salt'],
    'العراق': ['Baghdad', 'Basra', 'Mosul', 'Erbil', 'Najaf', 'Karbala'],
    'لبنان': ['Beirut', 'Tripoli', 'Sidon', 'Tyre', 'Zahle'],
    'سوريا': ['Damascus', 'Aleppo', 'Homs', 'Hama', 'Latakia'],
    'ليبيا': ['Tripoli', 'Benghazi', 'Misrata', 'Zawiya'],
    'تونس': ['Tunis', 'Sfax', 'Sousse', 'Kairouan', 'Bizerte'],
    'المغرب': ['Rabat', 'Casablanca', 'Fes', 'Marrakech', 'Tangier', 'Agadir'],
    'الجزائر': ['Algiers', 'Oran', 'Constantine', 'Annaba', 'Blida'],
    'السودان': ['Khartoum', 'Omdurman', 'Port Sudan', 'Kassala'],
    'اليمن': ['Sanaa', 'Aden', 'Taiz', 'Al Hudaydah', 'Ibb'],
    'فلسطين': ['Ramallah', 'Gaza', 'Hebron', 'Nablus', 'Jenin'],
  };

  /// Cities for [countryArabicName] in the currently active display
  /// language, falling back to the Arabic list if no translation exists.
  static List<String> citiesFor(String countryArabicName) {
    if (!LocaleService.isArabic) {
      final en = citiesByCountryEn[countryArabicName];
      if (en != null) return en;
    }
    return citiesByCountry[countryArabicName] ?? const [];
  }
}
