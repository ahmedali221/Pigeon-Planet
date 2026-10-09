import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../ad_request_model.dart';
import 'advertise_remote_datasource.dart';

class RealAdvertiseRemoteDataSource implements AdvertiseRemoteDataSource {
  final DioClient _dio;

  const RealAdvertiseRemoteDataSource(this._dio);

  @override
  Future<void> submitInquiry({required String description}) async {
    try {
      await _dio.post(
        ApiConstants.adRequests,
        data: {'message': description},
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(ar: 'فشل إرسال الرسالة', en: 'Failed to send message'),
      );
    }
  }

  @override
  Future<AdRequestModel> fetchAdRequest(int adRequestId) async {
    try {
      final response = await _dio.get(
        ApiConstants.adRequestDetail(adRequestId),
      );
      return AdRequestModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل تفاصيل طلب الإعلان',
          en: 'Failed to load ad request details',
        ),
      );
    }
  }

  @override
  Future<AdRequestModel> sendAdRequestMessage({
    required int adRequestId,
    required String body,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.adRequestMessages(adRequestId),
        data: {'body': body},
      );
      return AdRequestModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(ar: 'فشل إرسال الرسالة', en: 'Failed to send message'),
      );
    }
  }
}
