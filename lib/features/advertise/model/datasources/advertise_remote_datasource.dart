import '../ad_request_model.dart';

abstract class AdvertiseRemoteDataSource {
  Future<void> submitInquiry({required String description});

  Future<AdRequestModel> fetchAdRequest(int adRequestId);

  Future<AdRequestModel> sendAdRequestMessage({
    required int adRequestId,
    required String body,
  });
}
