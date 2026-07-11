import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../support_contact_model.dart';
import 'support_remote_datasource.dart';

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
      throw ApiException('فشل تحميل بيانات التواصل');
    }
  }

  @override
  Future<void> sendMessage(String body) async {
    try {
      await _dio.post(ApiConstants.supportMessages, data: {'body': body});
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('فشل إرسال الرسالة');
    }
  }
}
