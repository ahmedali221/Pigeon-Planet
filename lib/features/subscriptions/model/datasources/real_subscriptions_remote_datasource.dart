import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../add_on_model.dart';
import '../backup_snapshot_model.dart';
import '../duration_plan_model.dart';
import '../other_profile_subscription_status_model.dart';
import '../pedigree_tier_model.dart';
import '../quote_model.dart';
import '../subscription_model.dart';
import 'subscriptions_remote_datasource.dart';

class RealSubscriptionsRemoteDataSource
    implements SubscriptionsRemoteDataSource {
  final DioClient _dio;

  const RealSubscriptionsRemoteDataSource(this._dio);

  List<Map<String, dynamic>> _asMapList(dynamic data) {
    final List<dynamic> raw = data is Map && data['results'] is List
        ? data['results'] as List<dynamic>
        : data is List
        ? data
        : [];
    return raw.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  @override
  Future<List<DurationPlanModel>> fetchDurationPlans() async {
    final response = await _dio.get(ApiConstants.subscriptionDurationPlans);
    return _asMapList(response.data).map(DurationPlanModel.fromJson).toList();
  }

  @override
  Future<List<PedigreeTierModel>> fetchPedigreeTiers() async {
    final response = await _dio.get(ApiConstants.subscriptionPedigreeTiers);
    return _asMapList(response.data).map(PedigreeTierModel.fromJson).toList();
  }

  @override
  Future<List<AddOnModel>> fetchAddOns() async {
    final response = await _dio.get(ApiConstants.subscriptionAddOns);
    return _asMapList(response.data).map(AddOnModel.fromJson).toList();
  }

  @override
  Future<QuoteModel> quote({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
  }) async {
    final response = await _dio.post(
      ApiConstants.subscriptionQuote,
      data: {
        'duration_plan_id': durationPlanId,
        'pedigree_tier_id': pedigreeTierId,
        'addon_ids': addonIds,
        'template_ids': templateIds,
      },
    );
    return QuoteModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<SubscriptionModel?> fetchActiveSubscription() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySubscriptions,
        queryParameters: {'active': 'true'},
      );
      final data = response.data;
      if (data == null || data is! Map || data.isEmpty) return null;
      return SubscriptionModel.fromJson(Map<String, dynamic>.from(data));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<SubscriptionModel>> fetchMySubscriptions() async {
    final response = await _dio.get(ApiConstants.mySubscriptions);
    return _asMapList(response.data).map(SubscriptionModel.fromJson).toList();
  }

  @override
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus() async {
    try {
      final response = await _dio.get(
        ApiConstants.subscriptionOtherProfileStatus,
      );
      final data = response.data;
      if (data == null || data is! Map) return OtherProfileSubscriptionStatusModel.none;
      return OtherProfileSubscriptionStatusModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (_) {
      return OtherProfileSubscriptionStatusModel.none;
    }
  }

  @override
  Future<SubscriptionModel> createSubscription({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
    PlatformFile? proofFile,
    int? promotionGrantId,
    String? paymentMethod,
  }) async {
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
    final response = await _dio.post(
      ApiConstants.mySubscriptions,
      data: {
        'duration_plan_id': durationPlanId,
        'pedigree_tier_id': pedigreeTierId,
        'addon_ids': addonIds,
        'template_ids': templateIds,
        'payment_proof': ?proofUrl,
        'promotion_grant_id': ?promotionGrantId,
        'payment_method': ?paymentMethod,
      },
    );
    return SubscriptionModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<SubscriptionModel> cancelSubscription(
    int id, {
    String? reason,
  }) async {
    final response = await _dio.post(
      ApiConstants.cancelMySubscription(id),
      data: {if (reason?.trim().isNotEmpty ?? false) 'reason': reason},
    );
    return SubscriptionModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<List<BackupSnapshotModel>> fetchBackups() async {
    final response = await _dio.get(ApiConstants.subscriptionBackups);
    return _asMapList(
      response.data,
    ).map(BackupSnapshotModel.fromJson).toList();
  }

  @override
  Future<BackupSnapshotModel> createBackup() async {
    final response = await _dio.post(ApiConstants.subscriptionBackups);
    return BackupSnapshotModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<Uint8List> exportExcel() async {
    // NOTE: responseType.bytes means a 400 error body (Arabic JSON message)
    // isn't auto-decoded by DioClient's error interceptor the way plain JSON
    // error responses are elsewhere — the interceptor still surfaces an
    // ApiException here, just with a generic fallback message in that edge
    // case rather than the exact backend string.
    final response = await _dio.post(
      ApiConstants.subscriptionExportExcel,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List(0);
  }

  @override
  Future<void> requestAddOn({
    required int addOnId,
    required String proofFilePath,
    String? paymentMethod,
  }) async {
    final proofUrl = await CloudinaryService.uploadPaymentProof(proofFilePath);
    if (proofUrl == null) {
      throw Exception(
        localizedText(
          ar: 'فشل رفع إثبات الدفع',
          en: 'Failed to upload payment proof',
        ),
      );
    }
    await _dio.post(
      ApiConstants.subscriptionAddOnRequests,
      data: {
        'add_on_id': addOnId,
        'payment_proof': proofUrl,
        'payment_method': ?paymentMethod,
      },
    );
  }
}
