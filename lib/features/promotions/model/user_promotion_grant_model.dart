import 'package:equatable/equatable.dart';

import '../../../core/locale/backend_content_localizer.dart';

class UserPromotionGrantModel extends Equatable {
  final int id;
  final int userId;
  final int? profileId;
  final String grantType;
  final int? discountOffer;
  final String? discountOfferTitle;
  final int? cashbackOffer;
  final String? cashbackOfferTitle;
  final String sourceType;
  final String? sourceId;
  final String status;
  final String? expiresAt;
  final String? redeemedAt;
  final int? orderItem;
  final String created;
  // Parsed from `discount_offer_detail` — lets a picker show the actual
  // value ("10% off") and pre-filter obviously-ineligible grants
  // client-side; final eligibility is always re-checked server-side.
  final String? discountValueType;
  final double? discountValue;
  final double? discountMinimumOrderPrice;
  final String? discountCurrency;
  final String? discountTargetType;
  final int? discountTargetAssetId;
  final String? discountTargetCategory;

  const UserPromotionGrantModel({
    required this.id,
    required this.userId,
    this.profileId,
    required this.grantType,
    this.discountOffer,
    this.discountOfferTitle,
    this.cashbackOffer,
    this.cashbackOfferTitle,
    required this.sourceType,
    this.sourceId,
    required this.status,
    this.expiresAt,
    this.redeemedAt,
    this.orderItem,
    required this.created,
    this.discountValueType,
    this.discountValue,
    this.discountMinimumOrderPrice,
    this.discountCurrency,
    this.discountTargetType,
    this.discountTargetAssetId,
    this.discountTargetCategory,
  });

  factory UserPromotionGrantModel.fromJson(Map<String, dynamic> json) {
    final detail = json['discount_offer_detail'] as Map<String, dynamic>?;
    return UserPromotionGrantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      profileId: (json['profile_id'] as num?)?.toInt(),
      grantType: json['grant_type'] as String? ?? '',
      discountOffer: (json['discount_offer'] as num?)?.toInt(),
      discountOfferTitle: json['discount_offer_title'] as String?,
      cashbackOffer: (json['cashback_offer'] as num?)?.toInt(),
      cashbackOfferTitle: json['cashback_offer_title'] as String?,
      sourceType: json['source_type'] as String? ?? '',
      sourceId: json['source_id'] as String?,
      status: json['status'] as String? ?? '',
      expiresAt: json['expires_at'] as String?,
      redeemedAt: json['redeemed_at'] as String?,
      orderItem: (json['order_item'] as num?)?.toInt(),
      created: json['created'] as String? ?? '',
      discountValueType: detail?['value_type'] as String?,
      discountValue: double.tryParse(detail?['value']?.toString() ?? ''),
      discountMinimumOrderPrice: double.tryParse(
        detail?['minimum_order_price']?.toString() ?? '',
      ),
      discountCurrency: detail?['currency'] as String?,
      discountTargetType: detail?['target_type'] as String?,
      discountTargetAssetId: (detail?['asset'] as num?)?.toInt(),
      discountTargetCategory: detail?['category'] as String?,
    );
  }

  bool get isActive => status == 'active';
  bool get isRedeemed => status == 'redeemed';
  bool get isDiscount => grantType == 'discount';

  String? get discountValueLabel {
    if (discountValue == null) return null;
    if (discountValueType == 'percentage') {
      return '${discountValue!.toStringAsFixed(0)}%';
    }
    return '${discountValue!.toStringAsFixed(2)} ${discountCurrency ?? ''}'
        .trim();
  }

  String get displayTitle {
    if (discountOfferTitle != null && discountOfferTitle!.isNotEmpty) {
      return BackendContentLocalizer.promotionGrantTitle(
        backendValue: discountOfferTitle!,
        isCashback: false,
      );
    }
    if (cashbackOfferTitle != null && cashbackOfferTitle!.isNotEmpty) {
      return BackendContentLocalizer.promotionGrantTitle(
        backendValue: cashbackOfferTitle!,
        isCashback: true,
      );
    }
    return BackendContentLocalizer.promotionGrantTitle(
      backendValue: '',
      isCashback: grantType == 'cashback',
    );
  }

  @override
  List<Object?> get props => [id, userId, grantType, status, sourceType];
}
