import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/locale/localized_text.dart';
import '../subscription_package_model.dart';

abstract class SubscriptionPackagesRemoteDataSource {
  Future<List<PackageModel>> fetchPackages();
  Future<List<ActiveSellerPackageModel>> fetchActivePackages();
  Future<void> requestPackage(
    int packageId, {
    PlatformFile? proofFile,
    bool usePoints = false,
    int? promotionGrantId,
    String? paymentMethod,
  });
  Future<PendingSellerPackageModel?> fetchPendingPackage();
  Future<void> cancelPackage(int id);
}

class RealSubscriptionPackagesRemoteDataSource
    implements SubscriptionPackagesRemoteDataSource {
  final DioClient _dio;

  const RealSubscriptionPackagesRemoteDataSource(this._dio);

  @override
  Future<List<PackageModel>> fetchPackages() async {
    final response = await _dio.get(ApiConstants.packages);
    final data = response.data;
    final List<dynamic> raw = data is Map && data['results'] is List
        ? data['results'] as List<dynamic>
        : data is List
        ? data
        : [];
    return raw
        .whereType<Map>()
        .map((e) => PackageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<List<ActiveSellerPackageModel>> fetchActivePackages() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySellerPackages,
        queryParameters: {'status': 'active'},
      );
      final data = response.data;
      final List<dynamic> raw = data is Map && data['results'] is List
          ? data['results'] as List<dynamic>
          : data is List
          ? data
          : [];
      return raw
          .whereType<Map>()
          .map(
            (e) =>
                ActiveSellerPackageModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> requestPackage(
    int packageId, {
    PlatformFile? proofFile,
    bool usePoints = false,
    int? promotionGrantId,
    String? paymentMethod,
  }) async {
    if (usePoints) {
      await _dio.post(
        ApiConstants.mySellerPackages,
        data: {'package_id': packageId, 'use_points': true},
      );
      return;
    }

    String? proofUrl;
    if (proofFile != null && proofFile.path != null) {
      proofUrl = await CloudinaryService.uploadPaymentProof(proofFile.path!);
      if (proofUrl == null) {
        throw Exception(
          localizedText(
            ar: 'فشل رفع إثبات الدفع',
            en: 'Failed to upload payment proof',
          ),
        );
      }
    }
    await _dio.post(
      ApiConstants.mySellerPackages,
      data: {
        'package_id': packageId,
        'payment_proof': proofUrl,
        'promotion_grant_id': ?promotionGrantId,
        'payment_method': ?paymentMethod,
      },
    );
  }

  @override
  Future<PendingSellerPackageModel?> fetchPendingPackage() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySellerPackages,
        queryParameters: {'status': 'pending'},
      );
      final data = response.data;
      final List<dynamic> raw = data is Map && data['results'] is List
          ? data['results'] as List<dynamic>
          : data is List
          ? data
          : [];
      if (raw.isEmpty) return null;
      return PendingSellerPackageModel.fromJson(
        Map<String, dynamic>.from(raw.first as Map),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cancelPackage(int id) async {
    await _dio.post(ApiConstants.cancelSellerPackage(id));
  }
}
