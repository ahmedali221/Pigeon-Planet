import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../support_contact_model.dart';
import 'support_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealSupportRemoteDataSource implements SupportRemoteDataSource {
  final DioClient _dio;

  const RealSupportRemoteDataSource(this._dio);

  @override
  Future<SupportContactModel> fetchContact() async {
    try {
      final response = await _dio.get(ApiConstants.supportContact);
      return SupportContactModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(localizedText(ar: 'فشل تحميل بيانات التواصل', en: 'Failed to load contact information'));
    }
  }

  @override
  Future<void> sendMessage(String body) async {
    // Routed into the Complaints queue (complaint_type=technical_support)
    // instead of the old /support/messages/ inbox — that inbox wasn't being
    // monitored, so messages appeared to vanish even though "sent" showed
    // success. Complaints already has a manager-reviewed dashboard queue.
    try {
      await _dio.post(
        ApiConstants.complaints,
        data: {
          'complaint_type': 'technical_support',
          'title': localizedText(ar: 'رسالة دعم فني', en: 'Support message'),
          'description': body,
        },
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(localizedText(ar: 'فشل إرسال الرسالة', en: 'Failed to send message'));
    }
  }
}
