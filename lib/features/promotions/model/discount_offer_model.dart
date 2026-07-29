import 'package:pigeon_planet/core/locale/localized_text.dart';
class DiscountOfferModel {
  final int id;
  final String title;
  final String description;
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
    required this.title,
    required this.description,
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
  });

  bool get isRedeemableWithPoints =>
      triggerType == 'manager_grant' && (pointCost ?? 0) > 0;

  factory DiscountOfferModel.fromJson(Map<String, dynamic> json) =>
      DiscountOfferModel(
        id: json['id'] as int? ?? 0,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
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
    if (targetType == 'all') return localizedText(ar: 'جميع المنتجات', en: 'All products');
    if (targetType == 'category') return category ?? localizedText(ar: 'فئة', en: 'category');
    return 'منتج #${asset ?? ''}';
  }
}
