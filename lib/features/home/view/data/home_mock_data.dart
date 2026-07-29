import 'package:pigeon_planet/core/locale/localized_text.dart';

class HomeMockData {
  static List<Map<String, dynamic>> get banners => [
    {
      'label': localizedText(ar: 'مزاد خاص', en: 'Private auction'),
      'sub': localizedText(
        ar: 'طيور أصيلة بأفضل الأسعار',
        en: 'Purebred birds at the best prices',
      ),
      'color': 0xFF2B5876,
    },
    {
      'label': localizedText(ar: 'عروض حصرية', en: 'Exclusive offers'),
      'sub': localizedText(
        ar: 'خصومات تصل إلى 40% هذا الأسبوع',
        en: 'Discounts up to 40% this week',
      ),
      'color': 0xFF4E342E,
    },
    {
      'label': localizedText(ar: 'مزاد جديد', en: 'New auction'),
      'sub': localizedText(
        ar: 'بطل العالم 2024 - سعر مبدئي 5,000 ج.م',
        en: 'World Champion 2024 - starting price 5,000 EGP',
      ),
      'color': 0xFF1A3A2A,
    },
  ];

  static List<Map<String, dynamic>> get breeders => [
    {
      'name': localizedText(ar: 'خالد', en: 'Khaled'),
      'followers': '1.2k',
      'auctions': '1',
      'note': localizedText(
        ar: '6 سلالات إندونيسية',
        en: '6 Indonesian breeds',
      ),
      'isFollowing': false,
      'hasNew': false,
    },
    {
      'name': localizedText(ar: 'أحمد السالم', en: 'Ahmed Al-Salem'),
      'followers': '1.9k',
      'auctions': '2',
      'note': localizedText(
        ar: 'خبرة 15 عام - مسافات طويلة',
        en: '15 years experience - long distance',
      ),
      'isFollowing': true,
      'hasNew': true,
    },
    {
      'name': localizedText(ar: 'محمد العتيبي', en: 'Muhammad Al-Otaibi'),
      'followers': '2.8k',
      'auctions': '3',
      'note': localizedText(ar: 'بلجيكية أصيلة', en: 'Authentic Belgian'),
      'isFollowing': false,
      'hasNew': false,
    },
    {
      'name': localizedText(ar: 'سعد الحربي', en: 'Saad Al-Harbi'),
      'followers': '900',
      'auctions': '1',
      'note': localizedText(ar: 'هولندي بلجيكي', en: 'Belgian Dutch'),
      'isFollowing': false,
      'hasNew': false,
    },
  ];

  static List<Map<String, dynamic>> get birds => [
    {
      'name': localizedText(
        ar: 'حمام بني Egy-22-...',
        en: 'Brown pigeon Egy-22-...',
      ),
      'price': '2,800',
      'oldPrice': null,
      'views': '189',
      'rating': '4.5',
      'origin': localizedText(ar: 'بلجيكي', en: 'Belgian'),
      'discount': null,
      'color': 0xFF8D6E63,
    },
    {
      'name': localizedText(
        ar: 'حمام أبيض Egy-22-...',
        en: 'White pigeon Egy-22-...',
      ),
      'price': '3,500',
      'oldPrice': '5,000',
      'views': '245',
      'rating': '4.8',
      'origin': localizedText(ar: 'هولندي', en: 'Dutch'),
      'discount': '30%',
      'color': 0xFF90A4AE,
    },
    {
      'name': localizedText(
        ar: 'حمام رمادي NL23-...',
        en: 'Gray pigeon NL23-...',
      ),
      'price': '1,847',
      'oldPrice': null,
      'views': '132',
      'rating': '4.3',
      'origin': localizedText(ar: 'بلجيكي', en: 'Belgian'),
      'discount': null,
      'color': 0xFF78909C,
    },
  ];

  static List<Map<String, dynamic>> get auctions => [
    {
      'name': localizedText(
        ar: 'NL23-1925764 ملكة السباقات',
        en: 'NL23-1925764 Racing Queen',
      ),
      'seller': localizedText(
        ar: 'عزيزة النسور الذهبية',
        en: 'Dear Golden Eagles',
      ),
      'price': '8,500',
      'views': '1,823',
      'rating': '4.8',
      'days': '1',
      'hours': '07',
      'minutes': '58',
      'seconds': '35',
      'origin': localizedText(
        ar: 'هولندي • NL23-1925764',
        en: 'Dutch • NL23-1925764',
      ),
      'note': localizedText(
        ar: 'بطلة وطنية - سرعة قياسية 110 كم/ساعة',
        en: 'National champion - record speed of 110 km/h',
      ),
      'color': 0xFF3E7B52,
    },
    {
      'name': localizedText(
        ar: 'Egy-20-9377 حمام بلجيكي',
        en: 'Egy-20-9377 Belgian pigeon',
      ),
      'seller': localizedText(
        ar: 'مزرعة الأبطال الأوروبية',
        en: 'European Champion Farm',
      ),
      'price': '2,000',
      'views': '1,567',
      'rating': '4.7',
      'days': '0',
      'hours': '17',
      'minutes': '58',
      'seconds': '35',
      'origin': localizedText(
        ar: 'بلجيكي • Egy-20-9377',
        en: 'Belgian • Egy-20-9377',
      ),
      'note': localizedText(
        ar: '5 مزادات • 300 مزايدة',
        en: '5 auctions • 300 bids',
      ),
      'color': 0xFF4A6B8A,
    },
  ];

  // ── Active Auctions (grid, 2 columns) ──────────────────────────────────────
  static List<Map<String, dynamic>> get activeAuctions => [
    {
      'ring': 'EG-2024-005678',
      'type': localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      'typeColor': 0xFF3E7B52,
      'breed': localizedText(ar: 'زاجل بلجيكي', en: 'Belgian carrier'),
      'desc': localizedText(ar: 'هولندي - خط', en: 'Dutch - line'),
      'price': '45,000',
      'timeLabel': localizedText(
        ar: '6 أيام وساعتين',
        en: '6 days and 2 hours',
      ),
      'isFavorite': false,
      'color': 0xFF5D4037,
      'seed': 41,
    },
    {
      'ring': 'EG-2024-001234',
      'type': localizedText(ar: 'مزاد متعدد', en: 'Multiple auction'),
      'typeColor': 0xFF6A1B9A,
      'breed': localizedText(ar: 'زاجل هولندي', en: 'Dutch homing'),
      'desc': localizedText(ar: 'بدني رئس', en: 'My body is a head'),
      'price': '35,000',
      'timeLabel': localizedText(ar: '3 ساعات', en: '3 hours'),
      'isFavorite': false,
      'color': 0xFF37474F,
      'seed': 42,
    },
    {
      'ring': 'NL-2023-887744',
      'type': localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      'typeColor': 0xFF3E7B52,
      'breed': localizedText(ar: 'زاجل هولندي', en: 'Dutch homing'),
      'desc': localizedText(
        ar: 'خط Gaby - مسافات طويلة',
        en: 'Gaby Line - long distances',
      ),
      'price': '28,000',
      'timeLabel': localizedText(
        ar: 'ساعة و35 دقيقة',
        en: 'One hour and 35 minutes',
      ),
      'isFavorite': true,
      'color': 0xFF1A3A2A,
      'seed': 43,
    },
    {
      'ring': 'BE-2024-112233',
      'type': localizedText(ar: 'زوج تربية', en: 'Breeding pair'),
      'typeColor': 0xFF1565C0,
      'breed': localizedText(ar: 'زاجل بلجيكي', en: 'Belgian carrier'),
      'desc': localizedText(
        ar: 'بلجيكي أصيل - خط Vandenabeele',
        en: 'Purebred Belgian - Vandenabeele line',
      ),
      'price': '60,000',
      'timeLabel': localizedText(ar: '2 يوم', en: '2 days'),
      'isFavorite': false,
      'color': 0xFF2B5876,
      'seed': 44,
    },
  ];

  // ── Coming Soon Birds ──────────────────────────────────────────────────────
  static List<Map<String, dynamic>> get comingSoon => [
    {
      'ring': 'BE22-5048321',
      'name': localizedText(ar: 'الصاعقة الزرقاء', en: 'Blue Thunderbolt'),
      'gender': 'male',
      'breed': localizedText(
        ar: 'BE22-5048321 خط • بلجيكي - خط Gaby Vandenabeele',
        en: 'BE22-5048321 font • Belgian - Gaby Vandenabeele font',
      ),
      'pedigree': localizedText(
        ar: 'من بيت بطل أولمبي - خط Vandenabeele الأصلي - مزرعة الأبطال الأوروبية',
        en: 'From the home of an Olympic Champion - the original Vandenabeele line - European Champion Farm',
      ),
      'seller': localizedText(
        ar: 'مزرعة الأبطال الأوروبية',
        en: 'European Champion Farm',
      ),
      'expectedPrice': '12,000',
      'views': '2,456',
      'rating': '4.9',
      'days': '2',
      'hours': '48',
      'minutes': '53',
      'seconds': '04',
      'color': 0xFF3E7B52,
      'seed': 51,
    },
    {
      'ring': 'NL23-7712345',
      'name': localizedText(ar: 'نجم الشمال', en: 'North Star'),
      'gender': 'female',
      'breed': localizedText(
        ar: 'NL23-7712345 خط • هولندي - خط Van Loon',
        en: 'NL23-7712345 Line • Dutch - Van Loon Line',
      ),
      'pedigree': localizedText(
        ar: 'سلالة بطولية - تسع سباقات دولية - خط محفوظ 100%',
        en: 'A Heroic Dynasty - Nine International Races - 100% Preserved Line',
      ),
      'seller': localizedText(
        ar: 'مزرعة النجوم الهولندية',
        en: 'Dutch Star Farm',
      ),
      'expectedPrice': '9,500',
      'views': '1,890',
      'rating': '4.7',
      'days': '0',
      'hours': '22',
      'minutes': '10',
      'seconds': '44',
      'color': 0xFF4A6B8A,
      'seed': 52,
    },
  ];
}
