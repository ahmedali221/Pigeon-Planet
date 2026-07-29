import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/locale/localized_text.dart';
import '../pedigree_package_model.dart';

/// Talks only to the `package_type=pedigree` slice of the packages API —
/// this datasource can never surface asset (auction/product) packages.
abstract class PedigreePackagesRemoteDataSource {
  Future<List<PedigreePackageModel>> fetchPackages();
  Future<ActivePedigreePackageModel?> fetchActivePackage();
  Future<void> requestPackage(
    int packageId, {
    PlatformFile? proofFile,
    bool usePoints = false,
  });
  Future<PendingPedigreePackageModel?> fetchPendingPackage();
}

class RealPedigreePackagesRemoteDataSource
    implements PedigreePackagesRemoteDataSource {
  final DioClient _dio;

  const RealPedigreePackagesRemoteDataSource(this._dio);

  static const String _pedigreeType = 'pedigree';

  List<Map<String, dynamic>> _asMapList(dynamic data) {
    final List<dynamic> raw = data is Map && data['results'] is List
        ? data['results'] as List<dynamic>
        : data is List
        ? data
        : [];
    return raw.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  @override
  Future<List<PedigreePackageModel>> fetchPackages() async {
    final response = await _dio.get(
      ApiConstants.packages,
      queryParameters: {'package_type': _pedigreeType},
    );
    return _asMapList(
      response.data,
    ).map(PedigreePackageModel.fromJson).toList();
  }

  @override
  Future<ActivePedigreePackageModel?> fetchActivePackage() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySellerPackages,
        queryParameters: {
          'active': 'true',
          'package__package_type': _pedigreeType,
        },
      );
      final data = response.data;
      if (data == null || data is! Map || data.isEmpty) return null;
      return ActivePedigreePackageModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> requestPackage(
    int packageId, {
    PlatformFile? proofFile,
    bool usePoints = false,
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
      data: {'package_id': packageId, 'payment_proof': proofUrl},
    );
  }

  @override
  Future<PendingPedigreePackageModel?> fetchPendingPackage() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySellerPackages,
        queryParameters: {
          'status': 'pending',
          'package__package_type': _pedigreeType,
        },
      );
      final results = _asMapList(response.data);
      if (results.isEmpty) return null;
      return PendingPedigreePackageModel.fromJson(results.first);
    } catch (_) {
      return null;
    }
  }
}
