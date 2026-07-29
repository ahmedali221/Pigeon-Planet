import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../cashback_offer_model.dart';
import '../cashback_transaction_model.dart';
import '../discount_offer_model.dart';
import '../user_promotion_grant_model.dart';
import 'promotions_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealPromotionsRemoteDataSource implements PromotionsRemoteDataSource {
  final DioClient _dio;

  RealPromotionsRemoteDataSource(this._dio);

  List<T> _extractList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final list = data is List
        ? data
        : (data is Map ? (data['results'] as List? ?? []) : []);
    return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  bool _hasMore(dynamic data) {
    if (data is Map) return data['next'] != null;
    return false;
  }

  @override
  Future<List<DiscountOfferModel>> fetchDiscountOffers() async {
    try {
      final response = await _dio.get(ApiConstants.currentDiscountOffers);
      return _extractList(response.data, DiscountOfferModel.fromJson);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(ar: 'فشل تحميل العروض', en: 'Failed to load offers'),
      );
    }
  }

  @override
  Future<List<CashbackOfferModel>> fetchCashbackOffers() async {
    try {
      final response = await _dio.get(ApiConstants.currentCashbackOffers);
      return _extractList(response.data, CashbackOfferModel.fromJson);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل عروض الكاش باك',
          en: 'Failed to load cashback offers',
        ),
      );
    }
  }

  @override
  Future<double> fetchCashbackBalance() async {
    try {
      final response = await _dio.get(ApiConstants.cashbackBalance);
      final data = response.data;
      if (data is Map) {
        return double.tryParse(
              data['cashback_balance']?.toString() ??
                  data['balance']?.toString() ??
                  '0',
            ) ??
            0.0;
      }
      return 0.0;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل رصيد الكاش باك',
          en: 'Failed to load cashback balance',
        ),
      );
    }
  }

  @override
  Future<({List<CashbackTransactionModel> items, bool hasMore})>
  fetchCashbackTransactions({int page = 1}) async {
    try {
      final response = await _dio.get(
        ApiConstants.cashbackTransactions,
        queryParameters: {'page': page},
      );
      final data = response.data;
      return (
        items: _extractList(data, CashbackTransactionModel.fromJson),
        hasMore: _hasMore(data),
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل سجل الكاش باك',
          en: 'Failed to load cashback history',
        ),
      );
    }
  }

  @override
  Future<({List<UserPromotionGrantModel> items, bool hasMore})> fetchMyGrants({
    int page = 1,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.myPromotionGrants,
        queryParameters: {'page': page},
      );
      final data = response.data;
      return (
        items: _extractList(data, UserPromotionGrantModel.fromJson),
        hasMore: _hasMore(data),
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل العروض الخاصة',
          en: 'Failed to load special offers',
        ),
      );
    }
  }

  @override
  Future<List<DiscountOfferModel>> fetchRedeemableDiscountOffers() async {
    try {
      final response = await _dio.get(ApiConstants.redeemableDiscountOffers);
      return _extractList(response.data, DiscountOfferModel.fromJson);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل عروض الخصم القابلة للاستبدال',
          en: 'Failed to load redeemable discount offers',
        ),
      );
    }
  }

  @override
  Future<List<CashbackOfferModel>> fetchRedeemableCashbackOffers() async {
    try {
      final response = await _dio.get(ApiConstants.redeemableCashbackOffers);
      return _extractList(response.data, CashbackOfferModel.fromJson);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل عروض الكاش باك القابلة للاستبدال',
          en: 'Failed to load redeemable cashback offers',
        ),
      );
    }
  }

  @override
  Future<PromotionRedeemResult> redeemDiscountOffer(
    int offerId, {
    required String idempotencyKey,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.redeemDiscountOffer(offerId),
        data: {'idempotency_key': idempotencyKey},
      );
      return PromotionRedeemResult.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل استبدال النقاط بعرض الخصم',
          en: 'Failed to redeem points for discount offer',
        ),
      );
    }
  }

  @override
  Future<PromotionRedeemResult> redeemCashbackOffer(
    int offerId, {
    required String idempotencyKey,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.redeemCashbackOffer(offerId),
        data: {'idempotency_key': idempotencyKey},
      );
      return PromotionRedeemResult.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل استبدال النقاط بعرض الكاش باك',
          en: 'Failed to redeem points for cashback offer',
        ),
      );
    }
  }
}
