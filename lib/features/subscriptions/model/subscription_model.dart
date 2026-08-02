import 'duration_plan_model.dart';
import 'pedigree_tier_model.dart';

/// A priced add-on line as it appears embedded inside a [SubscriptionModel]
/// or a [QuoteModel] (no `description`/`order`/etc — just the billed line).
class AddOnLineModel {
  final int id;
  final String code;
  final String name;
  final String price;

  const AddOnLineModel({
    required this.id,
    required this.code,
    required this.name,
    required this.price,
  });

  double get priceValue => double.tryParse(price) ?? 0;

  factory AddOnLineModel.fromJson(Map<String, dynamic> j) => AddOnLineModel(
    id: (j['id'] as num?)?.toInt() ?? 0,
    code: j['code'] as String? ?? '',
    name: j['name'] as String? ?? '',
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
  final bool isTrial;
  final bool isUnlimitedTier;
  final int? birdQuotaTotal;
  final int? remainingBirdQuota;
  final String status;
  final bool activated;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final DateTime? invalidatedAt;
  final String? paymentProof;
  final String? cancelledReason;
  final String created;
  final String modified;

  /// Only present on the `?active=true` entitlement response —
  /// `"legacy"` = old flat pedigree-package system, `"new"` = this system.
  final String? source;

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
    required this.isTrial,
    required this.isUnlimitedTier,
    required this.birdQuotaTotal,
    required this.remainingBirdQuota,
    required this.status,
    required this.activated,
    required this.activatedAt,
    required this.expiresAt,
    required this.invalidatedAt,
    required this.paymentProof,
    required this.cancelledReason,
    required this.created,
    required this.modified,
    this.source,
  });

  double get totalPriceValue => double.tryParse(totalPrice) ?? 0;

  bool get isPending => status == 'pending';
  bool get isActiveStatus => status == 'active';
  bool get isExpired => status == 'expired';
  bool get isCancelled => status == 'cancelled';
  bool get isLegacySource => source == 'legacy';

  bool hasAddon(String code) => addOns.any((a) => a.code == code);

  /// A capped tier is exhausted once its remaining quota hits zero. An
  /// unlimited tier is never exhausted, regardless of [remainingBirdQuota]
  /// (which is legitimately `null` for unlimited tiers, not "no data").
  bool get isQuotaExhausted =>
      !isUnlimitedTier && (remainingBirdQuota ?? 0) <= 0;

  /// [j] is whatever the `?active=true` entitlement endpoint returns — either
  /// the "new" build-your-own `Subscription` shape, or (when `source` is
  /// `"legacy"`) the flat old-system `SellerPackageActiveSerializer` shape
  /// (`remaining_points`, `package: {name, monthly_pigeon_limit, ...}`, no
  /// `pedigree_tier`/`remaining_bird_quota`/`status` keys at all). Both are
  /// normalized into the same [SubscriptionModel] shape so the UI never has
  /// to branch on `source` except for the "Legacy" badge.
  factory SubscriptionModel.fromJson(Map<String, dynamic> j) {
    if (j['source'] == 'legacy') return SubscriptionModel._fromLegacyJson(j);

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
      isTrial: j['is_trial'] as bool? ?? false,
      isUnlimitedTier: j['is_unlimited_tier'] as bool? ?? false,
      birdQuotaTotal: (j['bird_quota_total'] as num?)?.toInt(),
      remainingBirdQuota: (j['remaining_bird_quota'] as num?)?.toInt(),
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
      source: j['source'] as String?,
    );
  }

  factory SubscriptionModel._fromLegacyJson(Map<String, dynamic> j) {
    final package = Map<String, dynamic>.from(j['package'] as Map? ?? {});
    final monthlyLimit = (package['monthly_pigeon_limit'] as num?)?.toInt();

    return SubscriptionModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      ownerId: 0,
      ownerNickname: '',
      durationPlan: DurationPlanModel.fromJson(const {}),
      // Legacy has no separate "tier" catalog — the flat package itself
      // (name + bird-add limit) stands in for the tier the UI displays.
      pedigreeTier: PedigreeTierModel.fromJson({
        'id': package['id'],
        'name': (j['display_name'] as String?)?.isNotEmpty == true
            ? j['display_name']
            : package['name'],
        'bird_quota': monthlyLimit,
        'is_unlimited': false,
      }),
      addOns: const [],
      durationPrice: '0',
      tierPrice: package['price']?.toString() ?? '0',
      addonsPrice: '0',
      totalPrice: package['price']?.toString() ?? '0',
      isTrial: false,
      isUnlimitedTier: false,
      birdQuotaTotal: monthlyLimit,
      remainingBirdQuota: (j['remaining_points'] as num?)?.toInt(),
      // get_active_entitlement() only ever returns an already-active,
      // non-expired legacy package, so this response existing at all means
      // "active" — the legacy shape has no status field of its own.
      status: 'active',
      activated: true,
      activatedAt: null,
      expiresAt: j['expires_at'] != null
          ? DateTime.tryParse(j['expires_at'].toString())
          : null,
      invalidatedAt: null,
      paymentProof: null,
      cancelledReason: null,
      created: '',
      modified: '',
      source: 'legacy',
    );
  }
}
