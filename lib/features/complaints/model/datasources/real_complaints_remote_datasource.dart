import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../complaint_model.dart';
import 'complaints_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealComplaintsRemoteDataSource implements ComplaintsRemoteDataSource {
  final DioClient _dio;

  const RealComplaintsRemoteDataSource(this._dio);

  @override
  Future<List<ComplaintModel>> listMyComplaints() async {
    try {
      final response = await _dio.get(ApiConstants.myComplaints);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map((e) => ComplaintModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(ar: 'فشل تحميل الشكاوى', en: 'Failed to load complaints'),
      );
    }
  }

  @override
  Future<ComplaintModel> createComplaint({
    int? paymentRequestId,
    required String title,
    required String description,
    required String complaintType,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.complaints,
        data: {
          'payment_request_id': ?paymentRequestId,
          'title': title,
          'description': description,
          'complaint_type': complaintType,
        },
      );
      return ComplaintModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في تقديم الشكوى',
          en: 'Failed to file a complaint',
        ),
      );
    }
  }

  @override
  Future<ComplaintModel> getComplaint(int complaintId) async {
    try {
      final response = await _dio.get(
        ApiConstants.complaintDetail(complaintId),
      );
      return ComplaintModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل تفاصيل الشكوى',
          en: 'Failed to load complaint details',
        ),
      );
    }
  }

  @override
  Future<void> cancelComplaint(int complaintId) async {
    try {
      await _dio.post(ApiConstants.cancelComplaint(complaintId));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في إلغاء الشكوى',
          en: 'Failed to cancel the complaint',
        ),
      );
    }
  }

  @override
  Future<ComplaintModel> reopenComplaint(int complaintId) async {
    try {
      final response = await _dio.post(
        ApiConstants.reopenComplaint(complaintId),
      );
      return ComplaintModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في إعادة فتح الشكوى',
          en: 'Failed to reopen complaint',
        ),
      );
    }
  }
}
