import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import 'advertise_remote_datasource.dart';

class RealAdvertiseRemoteDataSource implements AdvertiseRemoteDataSource {
  final DioClient _dio;

  const RealAdvertiseRemoteDataSource(this._dio);

  @override
  Future<void> submitInquiry({
    required String title,
    required String description,
  }) async {
    // Routed into the Complaints queue (complaint_type=other) — same
    // manager-reviewed dashboard queue the Support page posts into, since
    // there is no dedicated advertising-inquiry backend endpoint.
    try {
      await _dio.post(
        ApiConstants.complaints,
        data: {
          'complaint_type': 'other',
          'title': title,
          'description': description,
        },
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(ar: 'فشل إرسال الرسالة', en: 'Failed to send message'),
      );
    }
  }
}
