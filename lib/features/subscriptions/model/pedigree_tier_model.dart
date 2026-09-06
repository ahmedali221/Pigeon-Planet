/// A selectable pedigree PDF-template access tier (capped or unlimited)
/// offered in the "build-your-own" pedigree subscription builder.
class PedigreeTierModel {
  final int id;
  final String code;
  final String name;
  final int? templateLimit;
  final int? birdQuota;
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
    required this.templateLimit,
    required this.birdQuota,
    required this.isUnlimited,
    required this.price,
    required this.currency,
    required this.order,
    required this.isActive,
    required this.created,
    required this.modified,
  });

  double get priceValue => double.tryParse(price) ?? 0;

  factory PedigreeTierModel.fromJson(Map<String, dynamic> j) =>
      PedigreeTierModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        code: j['code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        templateLimit: (j['template_limit'] as num?)?.toInt(),
        birdQuota: (j['bird_quota'] as num?)?.toInt(),
        isUnlimited: j['is_unlimited'] as bool? ?? false,
        price: j['price']?.toString() ?? '0',
        currency: j['currency'] as String? ?? 'EGP',
        order: (j['order'] as num?)?.toInt() ?? 0,
        isActive: j['is_active'] as bool? ?? true,
        created: j['created']?.toString() ?? '',
        modified: j['modified']?.toString() ?? '',
      );
}
