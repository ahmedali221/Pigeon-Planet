import '../../../core/locale/localized_text.dart';

/// A selectable subscription length (e.g. monthly, yearly, a free trial)
/// offered in the "build-your-own" pedigree subscription builder.
class DurationPlanModel {
  final int id;
  final String code;
  final String name;
  final String nameEn;
  final int durationDays;
  final String price;
  final String currency;
  final bool isTrial;
  final int order;
  final bool isActive;
  final String created;
  final String modified;

  const DurationPlanModel({
    required this.id,
    required this.code,
    required this.name,
    this.nameEn = '',
    required this.durationDays,
    required this.price,
    required this.currency,
    required this.isTrial,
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

  factory DurationPlanModel.fromJson(Map<String, dynamic> j) =>
      DurationPlanModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        code: j['code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        nameEn: (j['name_en'] as String?)?.trim() ?? '',
        durationDays: (j['duration_days'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        currency: j['currency'] as String? ?? 'EGP',
        isTrial: j['is_trial'] as bool? ?? false,
        order: (j['order'] as num?)?.toInt() ?? 0,
        isActive: j['is_active'] as bool? ?? true,
        created: j['created']?.toString() ?? '',
        modified: j['modified']?.toString() ?? '',
      );
}
