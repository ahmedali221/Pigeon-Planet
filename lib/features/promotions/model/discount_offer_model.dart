import '../../../core/locale/backend_content_localizer.dart';
import '../../../core/locale/localized_text.dart';

class DiscountOfferModel {
  final int id;
  final String _title;
  final String _description;
  final String? titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String valueType;
  final String value;
  final String targetType;
  final String triggerType;
  final int? asset;
  final String? category;
  final String minimumOrderPrice;
  final bool isActive;
  final int priority;
  final int? pointCost;
  final DateTime created;

  const DiscountOfferModel({
    required this.id,
    required String title,
    required String description,
    this.titleAr,
    this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.valueType,
    required this.value,
    required this.targetType,
    required this.triggerType,
    this.asset,
    this.category,
    required this.minimumOrderPrice,
    required this.isActive,
    required this.priority,
    this.pointCost,
    required this.created,
  }) : _title = title,
       _description = description;

  bool get isCashbackOffer => false;

  String get title => BackendContentLocalizer.promotionOfferTitle(
    backendValue: _title,
    isCashback: isCashbackOffer,
    valueType: valueType,
    value: value,
    explicitArabic: titleAr,
    explicitEnglish: titleEn,
  );

  String get description => BackendContentLocalizer.promotionOfferDescription(
    backendValue: _description,
    isCashback: isCashbackOffer,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  bool get isRedeemableWithPoints =>
      triggerType == 'manager_grant' && (pointCost ?? 0) > 0;

  factory DiscountOfferModel.fromJson(Map<String, dynamic> json) =>
      DiscountOfferModel(
        id: json['id'] as int? ?? 0,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        titleAr: BackendContentLocalizer.valueForLanguage(json, 'title', 'ar'),
        titleEn: BackendContentLocalizer.valueForLanguage(json, 'title', 'en'),
        descriptionAr: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'ar',
        ),
        descriptionEn: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'en',
        ),
        valueType: json['value_type'] as String? ?? '',
        value: json['value'] as String? ?? '0',
        targetType: json['target_type'] as String? ?? 'all',
        triggerType: json['trigger_type'] as String? ?? 'global',
        asset: json['asset'] as int?,
        category: json['category'] as String?,
        minimumOrderPrice: json['minimum_order_price'] as String? ?? '0',
        isActive: json['is_active'] as bool? ?? false,
        priority: json['priority'] as int? ?? 0,
        pointCost: (json['point_cost'] as num?)?.toInt(),
        created: json['created'] != null
            ? DateTime.tryParse(json['created'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  bool get isPercentageValue => valueType == 'percentage';

  double get numericValue => double.tryParse(value) ?? 0;

  String get displayTarget {
    if (targetType == 'all') {
      return localizedText(ar: 'جميع المنتجات', en: 'All products');
    }
    if (targetType == 'category') {
      return switch (category) {
        'bird' => localizedText(ar: 'الطيور', en: 'Birds'),
        'supply' => localizedText(ar: 'المستلزمات', en: 'Supplies'),
        'accessory' => localizedText(ar: 'الإكسسوارات', en: 'Accessories'),
        'feed' => localizedText(ar: 'الأعلاف', en: 'Feed'),
        'supplement' => localizedText(ar: 'المكملات', en: 'Supplements'),
        final value when value != null && value.isNotEmpty => value,
        _ => localizedText(ar: 'فئة', en: 'Category'),
      };
    }
    return localizedText(
      ar: 'منتج #${asset ?? ''}',
      en: 'Product #${asset ?? ''}',
    );
  }
}
