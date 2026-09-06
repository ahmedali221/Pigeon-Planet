import 'category_model.dart';
import 'product_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class MarketMockData {
  static List<CategoryModel> get categories => [
    CategoryModel(
      id: 'supplies',
      name: localizedText(ar: 'مستلزمات الحمام', en: 'Pigeon supplies'),
      emoji: '🔧',
    ),
    CategoryModel(
      id: 'accessories',
      name: localizedText(ar: 'إكسسوارات', en: 'accessories'),
      emoji: '💊',
    ),
    CategoryModel(
      id: 'supplements',
      name: localizedText(
        ar: 'المكملات الغذائية',
        en: 'Nutritional supplements',
      ),
      emoji: '⚡',
    ),
    CategoryModel(
      id: 'feeds',
      name: localizedText(ar: 'الأعلاف والحبوب', en: 'Feed and grains'),
      emoji: '🌾',
    ),
    CategoryModel(
      id: 'birds',
      name: localizedText(ar: 'حمام للبيع', en: 'Pigeons for sale'),
      emoji: '🐦',
    ),
  ];

  static List<ProductModel> products(String currency) => [
    ProductModel(
      id: 'p1',
      categoryId: 'supplies',
      name: localizedText(
        ar: 'قفص حمام زاجل احترافي',
        en: 'Professional carrier pigeon cage',
      ),
      description: localizedText(
        ar: 'قفص مصنوع من الفولاذ المقاوم للصدأ بتصميم مريح للطيور ويسمح بتهوية ممتازة.',
        en: 'The cage is made of stainless steel with a comfortable design for the birds and allows excellent ventilation.',
      ),
      price: 850,
      currency: currency,
      benefits: [
        localizedText(
          ar: 'مقاوم للصدأ والعوامل الجوية',
          en: 'Resistant to rust and weather factors',
        ),
        localizedText(
          ar: 'تهوية ممتازة من جميع الجهات',
          en: 'Excellent ventilation from all sides',
        ),
        localizedText(
          ar: 'باب واسع سهل التنظيف',
          en: 'Wide door, easy to clean',
        ),
      ],
      rating: 4.8,
      reviewCount: 145,
      isBestSeller: true,
      seed: 80,
    ),
    ProductModel(
      id: 'p2',
      categoryId: 'supplies',
      name: localizedText(
        ar: 'مسقاة أوتوماتيكية',
        en: 'Automatic watering can',
      ),
      description: localizedText(
        ar: 'مسقاة ذكية بنظام تعبئة تلقائي بالجاذبية.',
        en: 'Smart watering can with automatic filling system by gravity.',
      ),
      price: 180,
      currency: currency,
      rating: 4.6,
      reviewCount: 89,
      seed: 81,
    ),
    ProductModel(
      id: 'p3',
      categoryId: 'supplements',
      name: localizedText(
        ar: 'فيتامينات متكاملة للزاجل',
        en: 'Integrated vitamins for homing',
      ),
      description: localizedText(
        ar: 'مزيج متوازن من الفيتامينات والمعادن الضرورية لدعم صحة الحمام.',
        en: 'A balanced blend of essential vitamins and minerals to support pigeon health.',
      ),
      price: 160,
      currency: currency,
      benefits: [
        localizedText(
          ar: 'يحتوي على 12 فيتاميناً أساسياً',
          en: 'Contains 12 essential vitamins',
        ),
        localizedText(
          ar: 'يعزز مقاومة الأمراض',
          en: 'Enhances disease resistance',
        ),
        localizedText(
          ar: 'يحسن جودة الريش واللمعان',
          en: 'Improves feather quality and luster',
        ),
      ],
      rating: 4.8,
      reviewCount: 318,
      isBestSeller: true,
      seed: 89,
    ),
    ProductModel(
      id: 'p4',
      categoryId: 'feeds',
      name: localizedText(
        ar: 'خليط حبوب متكامل للحمام الزاجل',
        en: 'A complete grain mixture for carrier pigeons',
      ),
      description: localizedText(
        ar: 'خليط متوازن من أفضل أنواع الحبوب المختارة بعناية للحمام الزاجل.',
        en: 'A balanced mixture of the best types of grains carefully selected for homing pigeons.',
      ),
      price: 280,
      currency: currency,
      benefits: [
        localizedText(
          ar: 'طاقة عالية للطيران لمسافات طويلة',
          en: 'High power for long distance flight',
        ),
        localizedText(
          ar: 'تحسين الأداء الرياضي',
          en: 'Improving athletic performance',
        ),
      ],
      rating: 4.8,
      reviewCount: 234,
      isBestSeller: true,
      seed: 91,
    ),
  ];
}
