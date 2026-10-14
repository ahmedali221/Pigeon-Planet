import '../../../core/locale/localized_text.dart';
import 'duration_plan_model.dart';
import 'pedigree_tier_model.dart';

/// A priced add-on line as it appears embedded inside a [SubscriptionModel]
/// or a [QuoteModel] (no `description`/`order`/etc — just the billed line).
class AddOnLineModel {
  final int id;
  final String code;
  final String name;
  final String nameEn;
  final String price;

  const AddOnLineModel({
    required this.id,
    required this.code,
    required this.name,
    this.nameEn = '',
    required this.price,
  });

  double get priceValue => double.tryParse(price) ?? 0;

  /// `name` is the canonical Arabic value; `nameEn` is an optional English
  /// override set from the dashboard.
  String get localizedName =>
      localizedText(ar: name, en: nameEn.isNotEmpty ? nameEn : name);

  factory AddOnLineModel.fromJson(Map<String, dynamic> j) => AddOnLineModel(
    id: (j['id'] as num?)?.toInt() ?? 0,
    code: j['code'] as String? ?? '',
    name: j['name'] as String? ?? '',
    nameEn: (j['name_en'] as String?)?.trim() ?? '',
    price: j['price']?.toString() ?? '0',
  );
}

/// A profile's build-your-own pedigree subscription — pending request,
/// active entitlement, or a past (expired/cancelled) record.
class SubscriptionModel {
  final int id;
  final int ownerId;
  final String ownerNickname;
  final DurationPlanModel durationPlan;
  final PedigreeTierModel pedigreeTier;
  final List<AddOnLineModel> addOns;
  final String durationPrice;
  final String tierPrice;
  final String addonsPrice;
  final String totalPrice;
  final String currency;
  final bool isTrial;
  final bool pedigreeUnlimited;
  final List<int> selectedTemplateIds;
  final int? birdQuotaTotal;
  final int? remainingBirdQuota;
  final int? smartDrawQuotaTotal;
  final int? remainingSmartDrawQuota;
  final String status;
  final bool activated;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final DateTime? invalidatedAt;
  final String? paymentProof;
  final String? cancelledReason;
  final String created;
  final String modified;

  const SubscriptionModel({
    required this.id,
    required this.ownerId,
    required this.ownerNickname,
    required this.durationPlan,
    required this.pedigreeTier,
    required this.addOns,
    required this.durationPrice,
    required this.tierPrice,
    required this.addonsPrice,
    required this.totalPrice,
    required this.currency,
    required this.isTrial,
    required this.pedigreeUnlimited,
    required this.selectedTemplateIds,
    required this.birdQuotaTotal,
    required this.remainingBirdQuota,
    required this.smartDrawQuotaTotal,
    required this.remainingSmartDrawQuota,
    required this.status,
    required this.activated,
    required this.activatedAt,
    required this.expiresAt,
    required this.invalidatedAt,
    required this.paymentProof,
    required this.cancelledReason,
    required this.created,
    required this.modified,
  });

  double get totalPriceValue => double.tryParse(totalPrice) ?? 0;

  bool get isPending => status == 'pending';
  bool get isActiveStatus => status == 'active';
  bool get isExpired => status == 'expired';
  bool get isCancelled => status == 'cancelled';

  bool hasAddon(String code) => addOns.any((a) => a.code == code);

  /// Whether adding another pedigree bird — manual entry or smart-scan
  /// alike — is still within this subscription's bird quota. Mirrors the
  /// backend's `PedigreeEntitlementService.validate_can_add_birds` check,
  /// client-side only for UI locking/upgrade prompts.
  bool get hasUnlimitedBirdQuota =>
      pedigreeUnlimited || remainingBirdQuota == null;

  /// Whether generating another smart-draw certificate is still within this
  /// subscription's quota. `smart_draw_quota` is always a fixed admin-set
  /// number (never null/unlimited, by design — see backend
  /// `PedigreeTierPlan.smart_draw_quota`), so this only reflects a credit
  /// bypass or remaining count, not an unlimited tier.
  bool get hasSmartDrawQuotaLeft => (remainingSmartDrawQuota ?? 0) > 0;

  /// Whether this subscription allows generating a certificate for
  /// [pdfId] — mirrors the backend's `require_pedigree_template` check, used
  /// client-side only for UI locking/upgrade prompts (the backend still
  /// enforces this for real on every generate call).
  bool allowsTemplate(int pdfId) =>
      pedigreeUnlimited || selectedTemplateIds.contains(pdfId);

  factory SubscriptionModel.fromJson(Map<String, dynamic> j) {
    return SubscriptionModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      ownerId: (j['owner_id'] as num?)?.toInt() ?? 0,
      ownerNickname: j['owner_nickname'] as String? ?? '',
      durationPlan: DurationPlanModel.fromJson(
        Map<String, dynamic>.from(j['duration_plan'] as Map? ?? {}),
      ),
      pedigreeTier: PedigreeTierModel.fromJson(
        Map<String, dynamic>.from(j['pedigree_tier'] as Map? ?? {}),
      ),
      addOns: ((j['add_ons'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => AddOnLineModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      durationPrice: j['duration_price']?.toString() ?? '0',
      tierPrice: j['tier_price']?.toString() ?? '0',
      addonsPrice: j['addons_price']?.toString() ?? '0',
      totalPrice: j['total_price']?.toString() ?? '0',
      currency: j['currency'] as String? ?? 'EGP',
      isTrial: j['is_trial'] as bool? ?? false,
      pedigreeUnlimited: j['pedigree_unlimited'] as bool? ?? false,
      selectedTemplateIds: ((j['selected_template_ids'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      birdQuotaTotal: (j['bird_quota_total'] as num?)?.toInt(),
      remainingBirdQuota: (j['remaining_bird_quota'] as num?)?.toInt(),
      smartDrawQuotaTotal: (j['smart_draw_quota_total'] as num?)?.toInt(),
      remainingSmartDrawQuota: (j['remaining_smart_draw_quota'] as num?)
          ?.toInt(),
      status: j['status'] as String? ?? '',
      activated: j['activated'] as bool? ?? false,
      activatedAt: j['activated_at'] != null
          ? DateTime.tryParse(j['activated_at'].toString())
          : null,
      expiresAt: j['expires_at'] != null
          ? DateTime.tryParse(j['expires_at'].toString())
          : null,
      invalidatedAt: j['invalidated_at'] != null
          ? DateTime.tryParse(j['invalidated_at'].toString())
          : null,
      paymentProof: j['payment_proof'] as String?,
      cancelledReason: j['cancelled_reason'] as String?,
      created: j['created']?.toString() ?? '',
      modified: j['modified']?.toString() ?? '',
    );
  }
}
