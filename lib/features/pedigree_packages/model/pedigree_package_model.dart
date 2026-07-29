/// Pedigree-only package catalog (`Package.package_type == 'pedigree'`) —
/// grants a flat bird-add quota, fully independent from the asset/subscription
/// package points pool used for auctions and products.
class PedigreePackageModel {
  final int id;
  final String name;
  final String description;
  final String price;
  final int activationPeriodDays;
  final int monthlyPigeonLimit;
  final bool isAvailable;
  final int? pointCost;

  const PedigreePackageModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.activationPeriodDays,
    required this.monthlyPigeonLimit,
    required this.isAvailable,
    this.pointCost,
  });

  bool get isRedeemableWithPoints => (pointCost ?? 0) > 0;

  factory PedigreePackageModel.fromJson(Map<String, dynamic> j) =>
      PedigreePackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: j['name'] as String? ?? '',
        description: (j['description'] as String?)?.trim() ?? '',
        price: j['price']?.toString() ?? '0',
        activationPeriodDays:
            (j['activation_period_days'] as num?)?.toInt() ?? 0,
        monthlyPigeonLimit: (j['monthly_pigeon_limit'] as num?)?.toInt() ?? 0,
        isAvailable: j['is_available'] as bool? ?? true,
        pointCost: (j['point_cost'] as num?)?.toInt(),
      );
}

class ActivePedigreePackageModel {
  final int id;
  final PedigreePackageModel package;
  final int remainingBirdQuota;
  final DateTime? expiresAt;

  const ActivePedigreePackageModel({
    required this.id,
    required this.package,
    required this.remainingBirdQuota,
    this.expiresAt,
  });

  factory ActivePedigreePackageModel.fromJson(Map<String, dynamic> j) =>
      ActivePedigreePackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        package: PedigreePackageModel.fromJson(
          Map<String, dynamic>.from(j['package'] as Map? ?? {}),
        ),
        remainingBirdQuota: (j['remaining_points'] as num?)?.toInt() ?? 0,
        expiresAt: j['expires_at'] != null
            ? DateTime.tryParse(j['expires_at'] as String)
            : null,
      );

  bool get isExhausted => remainingBirdQuota <= 0;
}

class PendingPedigreePackageModel {
  final int id;
  final String packageName;
  final String status;
  final String createdAt;
  final String? paymentProofUrl;
  final bool paidWithPoints;

  const PendingPedigreePackageModel({
    required this.id,
    required this.packageName,
    required this.status,
    required this.createdAt,
    this.paymentProofUrl,
    this.paidWithPoints = false,
  });

  factory PendingPedigreePackageModel.fromJson(Map<String, dynamic> j) =>
      PendingPedigreePackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        packageName: (j['package'] as Map?)?['name'] as String? ?? '',
        status: j['status'] as String? ?? '',
        createdAt: j['created'] as String? ?? j['created_at'] as String? ?? '',
        paymentProofUrl: j['payment_proof'] as String?,
        paidWithPoints: j['paid_with_points'] as bool? ?? false,
      );
}
