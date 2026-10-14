import '../../../core/locale/localized_text.dart';

/// A selectable pedigree PDF-template access tier (capped or unlimited)
/// offered in the "build-your-own" pedigree subscription builder.
class PedigreeTierModel {
  final int id;
  final String code;
  final String name;
  final String nameEn;
  final int? templateLimit;
  final int? birdQuota;
  final int smartDrawQuota;
  final bool isUnlimited;
  final String price;
  final String currency;
  final int order;
  final bool isActive;
  final String created;
  final String modified;

  const PedigreeTierModel({
    required this.id,
    required this.code,
    required this.name,
    this.nameEn = '',
    required this.templateLimit,
    required this.birdQuota,
    required this.smartDrawQuota,
    required this.isUnlimited,
    required this.price,
    required this.currency,
    required this.order,
    required this.isActive,
    required this.created,
    required this.modified,
  });

  double get priceValue => double.tryParse(price) ?? 0;

  /// `name` is the canonical Arabic value; `nameEn` is an optional English
  /// override set from the dashboard.
  String get localizedName =>
      localizedText(ar: name, en: nameEn.isNotEmpty ? nameEn : name);

  factory PedigreeTierModel.fromJson(Map<String, dynamic> j) =>
      PedigreeTierModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        code: j['code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        nameEn: (j['name_en'] as String?)?.trim() ?? '',
        templateLimit: (j['template_limit'] as num?)?.toInt(),
        birdQuota: (j['bird_quota'] as num?)?.toInt(),
        smartDrawQuota: (j['smart_draw_quota'] as num?)?.toInt() ?? 0,
        isUnlimited: j['is_unlimited'] as bool? ?? false,
        price: j['price']?.toString() ?? '0',
        currency: j['currency'] as String? ?? 'EGP',
        order: (j['order'] as num?)?.toInt() ?? 0,
        isActive: j['is_active'] as bool? ?? true,
        created: j['created']?.toString() ?? '',
        modified: j['modified']?.toString() ?? '',
      );
}
