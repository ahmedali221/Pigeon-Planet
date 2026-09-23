import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../point_package_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

abstract class PointPurchasesRemoteDataSource {
  Future<List<PointPackageModel>> fetchPackages();
  Future<Map<String, String>> fetchPaymentMethods();
  Future<List<PointPurchaseRequestModel>> fetchMyRequests();
  Future<void> requestPurchase(
    int packageId, {
    required PlatformFile proofFile,
    String? buyerNote,
    String? paymentMethod,
    int? promotionGrantId,
  });
}

class RealPointPurchasesRemoteDataSource
    implements PointPurchasesRemoteDataSource {
  final DioClient _dio;

  const RealPointPurchasesRemoteDataSource(this._dio);

  List<dynamic> _asList(dynamic data) {
    if (data is Map && data['results'] is List) {
      return data['results'] as List<dynamic>;
    }
    return data is List ? data : [];
  }

  @override
  Future<List<PointPackageModel>> fetchPackages() async {
    final response = await _dio.get(ApiConstants.pointPackages);
    return _asList(response.data)
        .whereType<Map>()
        .map((e) => PointPackageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<Map<String, String>> fetchPaymentMethods() async {
    final response = await _dio.get(ApiConstants.pointPurchasePaymentMethods);
    final data = response.data;
    final methods = data is Map ? data['payment_methods'] : null;
    if (methods is Map) {
      return methods.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return const {};
  }

  @override
  Future<List<PointPurchaseRequestModel>> fetchMyRequests() async {
    final response = await _dio.get(ApiConstants.pointPurchaseRequests);
    return _asList(response.data)
        .whereType<Map>()
        .map(
          (e) =>
              PointPurchaseRequestModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  @override
  Future<void> requestPurchase(
    int packageId, {
    required PlatformFile proofFile,
    String? buyerNote,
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

    await _dio.post(
      ApiConstants.pointPurchaseRequests,
      data: {
        'package_id': packageId,
        'payment_proof': proofUrl,
        if (paymentMethod != null && paymentMethod.isNotEmpty)
          'payment_method': paymentMethod,
        if (buyerNote != null && buyerNote.isNotEmpty) 'buyer_note': buyerNote,
        'promotion_grant_id': ?promotionGrantId,
      },
    );
  }
}
