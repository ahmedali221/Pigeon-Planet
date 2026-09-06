/// Stable backend codes for the sellable add-ons — all four are gated
/// server-side now: [cloudBackup]/[export] via `SubscriptionAddOnService`
/// (backup/export requests), [aiScan] via the pedigree document upload
/// endpoint, and [medicationLog] via the medication log create endpoint.
class AddOnCodes {
  AddOnCodes._();

  static const String aiScan = 'ai_scan';
  static const String cloudBackup = 'cloud_backup';
  static const String export = 'export';
  static const String medicationLog = 'medication_log';
}

/// A sellable add-on offered in the subscription builder's add-ons step.
class AddOnModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String price;
  final String currency;
  final int order;
  final bool isActive;
  final String created;
  final String modified;

  const AddOnModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.order,
    required this.isActive,
    required this.created,
    required this.modified,
  });

  double get priceValue => double.tryParse(price) ?? 0;

  factory AddOnModel.fromJson(Map<String, dynamic> j) => AddOnModel(
    id: (j['id'] as num?)?.toInt() ?? 0,
    code: j['code'] as String? ?? '',
    name: j['name'] as String? ?? '',
    description: (j['description'] as String?)?.trim() ?? '',
    price: j['price']?.toString() ?? '0',
    currency: j['currency'] as String? ?? 'EGP',
    order: (j['order'] as num?)?.toInt() ?? 0,
    isActive: j['is_active'] as bool? ?? true,
    created: j['created']?.toString() ?? '',
    modified: j['modified']?.toString() ?? '',
  );
}
