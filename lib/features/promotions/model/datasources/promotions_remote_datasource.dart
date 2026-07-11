import '../cashback_offer_model.dart';
import '../cashback_transaction_model.dart';
import '../discount_offer_model.dart';
import '../user_promotion_grant_model.dart';

class PromotionRedeemResult {
  final int pointBalance;
  final int pointsSpent;
  final UserPromotionGrantModel grant;

  const PromotionRedeemResult({
    required this.pointBalance,
    required this.pointsSpent,
    required this.grant,
  });

  factory PromotionRedeemResult.fromJson(Map<String, dynamic> json) =>
      PromotionRedeemResult(
        pointBalance: (json['point_balance'] as num?)?.toInt() ?? 0,
        pointsSpent: (json['points_spent'] as num?)?.toInt() ?? 0,
        grant: UserPromotionGrantModel.fromJson(
          json['grant'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

abstract class PromotionsRemoteDataSource {
  Future<List<DiscountOfferModel>> fetchDiscountOffers();
  Future<List<CashbackOfferModel>> fetchCashbackOffers();
  Future<double> fetchCashbackBalance();
  Future<({List<CashbackTransactionModel> items, bool hasMore})>
      fetchCashbackTransactions({int page = 1});
  Future<({List<UserPromotionGrantModel> items, bool hasMore})> fetchMyGrants(
      {int page = 1});

  /// Manager-granted discount/cashback offers a customer can buy with points.
  Future<List<DiscountOfferModel>> fetchRedeemableDiscountOffers();
  Future<List<CashbackOfferModel>> fetchRedeemableCashbackOffers();

  Future<PromotionRedeemResult> redeemDiscountOffer(
    int offerId, {
    required String idempotencyKey,
  });
  Future<PromotionRedeemResult> redeemCashbackOffer(
    int offerId, {
    required String idempotencyKey,
  });
}
