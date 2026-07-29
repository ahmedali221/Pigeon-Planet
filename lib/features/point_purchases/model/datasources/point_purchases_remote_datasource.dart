import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../point_package_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

abstract class PointPurchasesRemoteDataSource {
  Future<List<PointPackageModel>> fetchPackages();
  Future<List<PointPurchaseRequestModel>> fetchMyRequests();
  Future<void> requestPurchase(
    int packageId, {
    required PlatformFile proofFile,
    String? buyerNote,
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
        if (buyerNote != null && buyerNote.isNotEmpty) 'buyer_note': buyerNote,
      },
    );
  }
}
