import 'package:pigeon_planet/core/locale/locale_service.dart';

class BoostPlanModel {
  final int id;
  final String labelAr;
  final String? labelEn;
  final String price;
  final int durationDays;
  final bool isActive;

  const BoostPlanModel({
    required this.id,
    required this.labelAr,
    this.labelEn,
    required this.price,
    required this.durationDays,
    required this.isActive,
  });

  String get label => LocaleService.isArabic
      ? labelAr
      : ((labelEn?.isNotEmpty ?? false) ? labelEn! : labelAr);

  factory BoostPlanModel.fromJson(Map<String, dynamic> j) => BoostPlanModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        labelAr: j['label'] as String? ?? '',
        labelEn: j['label_en'] as String?,
        price: j['price']?.toString() ?? '0',
        durationDays: (j['duration_days'] as num?)?.toInt() ?? 0,
        isActive: j['is_active'] as bool? ?? true,
      );
}

class AuctionBoostPurchaseModel {
  final int id;
  final int auctionId;
  final String status;
  final String finalPrice;
  final String discountAmount;
  final String? boostedUntil;
  final String created;

  const AuctionBoostPurchaseModel({
    required this.id,
    required this.auctionId,
    required this.status,
    required this.finalPrice,
    required this.discountAmount,
    this.boostedUntil,
    required this.created,
  });

  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';

  factory AuctionBoostPurchaseModel.fromJson(Map<String, dynamic> j) =>
      AuctionBoostPurchaseModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        auctionId: (j['auction_id'] as num?)?.toInt() ?? 0,
        status: j['status'] as String? ?? '',
        finalPrice: j['final_price']?.toString() ?? '0',
        discountAmount: j['discount_amount']?.toString() ?? '0',
        boostedUntil: j['boosted_until'] as String?,
        created: j['created'] as String? ?? '',
      );
}
