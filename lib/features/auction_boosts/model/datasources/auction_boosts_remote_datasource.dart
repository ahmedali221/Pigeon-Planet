import 'package:file_picker/file_picker.dart';

import 'package:pigeon_planet/core/constants/api_constants.dart';
import 'package:pigeon_planet/core/network/dio_client.dart';
import 'package:pigeon_planet/core/services/cloudinary_service.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../auction_boost_models.dart';

abstract class AuctionBoostsRemoteDataSource {
  Future<List<BoostPlanModel>> fetchPlans();
  Future<List<AuctionBoostPurchaseModel>> fetchMyPurchases({int? auctionId});
  Future<AuctionBoostPurchaseModel> requestBoost({
    required int auctionId,
    required int planId,
    required PlatformFile proofFile,
    String? paymentMethod,
    int? promotionGrantId,
  });
}

class RealAuctionBoostsRemoteDataSource
    implements AuctionBoostsRemoteDataSource {
  final DioClient _dio;

  const RealAuctionBoostsRemoteDataSource(this._dio);

  List<dynamic> _asList(dynamic data) {
    if (data is Map && data['results'] is List) {
      return data['results'] as List<dynamic>;
    }
    return data is List ? data : [];
  }

  @override
  Future<List<BoostPlanModel>> fetchPlans() async {
    final response = await _dio.get(ApiConstants.auctionBoostPlans);
    return _asList(response.data)
        .whereType<Map>()
        .map((e) => BoostPlanModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<List<AuctionBoostPurchaseModel>> fetchMyPurchases({
    int? auctionId,
  }) async {
    final response = await _dio.get(
      ApiConstants.myAuctionBoostPurchases,
      queryParameters: auctionId == null ? null : {'auction': auctionId},
    );
    return _asList(response.data)
        .whereType<Map>()
        .map(
          (e) => AuctionBoostPurchaseModel.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }

  @override
  Future<AuctionBoostPurchaseModel> requestBoost({
    required int auctionId,
    required int planId,
    required PlatformFile proofFile,
    String? paymentMethod,
    int? promotionGrantId,
  }) async {
    if (proofFile.path == null) {
      throw Exception(
        localizedText(
          ar: 'تعذر قراءة ملف إثبات الدفع',
          en: 'The payment proof file could not be read',
        ),
      );
    }
    final proofUrl = await CloudinaryService.uploadPaymentProof(
      proofFile.path!,
    );
    if (proofUrl == null) {
      throw Exception(
        localizedText(
          ar: 'فشل رفع إثبات الدفع',
          en: 'Failed to upload payment proof',
        ),
      );
    }

    final response = await _dio.post(
      ApiConstants.myAuctionBoostPurchases,
      data: {
        'auction_id': auctionId,
        'plan_id': planId,
        'payment_proof': proofUrl,
        'payment_method': ?paymentMethod,
        'promotion_grant_id': ?promotionGrantId,
      },
    );
    return AuctionBoostPurchaseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
