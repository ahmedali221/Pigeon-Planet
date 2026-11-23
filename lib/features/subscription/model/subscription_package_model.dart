import '../../../core/locale/localized_text.dart';

class PackageModel {
  final int id;
  final String name;
  final String nameEn;
  final String description;
  final String descriptionEn;
  final int points;
  final String price;
  final int activationPeriodDays;
  final int auctionCost;
  final int productCost;
  final bool isAvailable;
  final int? pointCost;

  const PackageModel({
    required this.id,
    required this.name,
    this.nameEn = '',
    required this.description,
    this.descriptionEn = '',
    required this.points,
    required this.price,
    required this.activationPeriodDays,
    required this.auctionCost,
    required this.productCost,
    required this.isAvailable,
    this.pointCost,
  });

  bool get isRedeemableWithPoints => (pointCost ?? 0) > 0;

  /// `name`/`description` are the canonical Arabic values; `nameEn`/
  /// `descriptionEn` are optional English overrides set from the dashboard.
  String get localizedName => localizedText(ar: name, en: nameEn.isNotEmpty ? nameEn : name);

  String get localizedDescription =>
      localizedText(ar: description, en: descriptionEn.isNotEmpty ? descriptionEn : description);

  factory PackageModel.fromJson(Map<String, dynamic> j) => PackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: j['name'] as String? ?? '',
        nameEn: (j['name_en'] as String?)?.trim() ?? '',
        description: (j['description'] as String?)?.trim() ?? '',
        descriptionEn: (j['description_en'] as String?)?.trim() ?? '',
        points: (j['points'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        activationPeriodDays: (j['activation_period_days'] as num?)?.toInt() ?? 0,
        auctionCost: (j['auction_cost'] as num?)?.toInt() ?? 0,
        productCost: (j['product_cost'] as num?)?.toInt() ?? 0,
        isAvailable: j['is_available'] as bool? ?? true,
        pointCost: (j['point_cost'] as num?)?.toInt(),
      );
}

class ActiveSellerPackageModel {
  final int id;
  final PackageModel package;
  final int remainingPoints;
  final DateTime? expiresAt;
  final int auctionCost;
  final int productCost;

  const ActiveSellerPackageModel({
    required this.id,
    required this.package,
    required this.remainingPoints,
    this.expiresAt,
    required this.auctionCost,
    required this.productCost,
  });

  factory ActiveSellerPackageModel.fromJson(Map<String, dynamic> j) =>
      ActiveSellerPackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        package: PackageModel.fromJson(
          Map<String, dynamic>.from(j['package'] as Map? ?? {}),
        ),
        remainingPoints: (j['remaining_points'] as num?)?.toInt() ?? 0,
        expiresAt: j['expires_at'] != null
            ? DateTime.tryParse(j['expires_at'] as String)
            : null,
        auctionCost: (j['auction_cost'] as num?)?.toInt() ??
            ((j['package'] as Map?)?['auction_cost'] as num?)?.toInt() ??
            0,
        productCost: (j['product_cost'] as num?)?.toInt() ??
            ((j['package'] as Map?)?['product_cost'] as num?)?.toInt() ??
            0,
      );

  bool get hasEnoughForAuction => remainingPoints >= auctionCost;
  bool get hasEnoughForProduct => remainingPoints >= productCost;
}

class PendingSellerPackageModel {
  final int id;
  // Raw bilingual pair, kept unresolved so [packageName] can pick the
  // current locale at access time instead of baking in whatever locale was
  // active when this model was parsed.
  final String packageNameAr;
  final String packageNameEn;
  final String status;
  final String createdAt;
  final String? paymentProofUrl;
  final bool paidWithPoints;
  // Package list price (EGP base) and the discount the seller's grant took
  // off it at request time, so the banner can show what is actually due.
  final double price;
  final double discountAmount;

  const PendingSellerPackageModel({
    required this.id,
    required this.packageNameAr,
    this.packageNameEn = '',
    required this.status,
    required this.createdAt,
    this.paymentProofUrl,
    this.paidWithPoints = false,
    this.price = 0,
    this.discountAmount = 0,
  });

  bool get hasDiscount => discountAmount > 0;

  double get priceAfterDiscount {
    final after = price - discountAmount;
    return after < 0 ? 0 : after;
  }

  String get packageName => localizedText(
    ar: packageNameAr,
    en: packageNameEn.isNotEmpty ? packageNameEn : packageNameAr,
  );

  factory PendingSellerPackageModel.fromJson(Map<String, dynamic> j) {
    final package = j['package'] as Map?;
    return PendingSellerPackageModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      packageNameAr: package?['name'] as String? ?? '',
      packageNameEn: (package?['name_en'] as String?)?.trim() ?? '',
      status: j['status'] as String? ?? '',
      createdAt: j['created'] as String? ?? j['created_at'] as String? ?? '',
      paymentProofUrl: j['payment_proof'] as String?,
      paidWithPoints: j['paid_with_points'] as bool? ?? false,
      price: double.tryParse(package?['price']?.toString() ?? '') ?? 0,
      discountAmount:
          double.tryParse(j['discount_amount']?.toString() ?? '') ?? 0,
    );
  }
}
