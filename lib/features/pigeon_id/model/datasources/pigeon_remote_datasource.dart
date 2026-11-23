import '../bird_edit_request_model.dart';
import '../pigeon_model.dart';

abstract class PigeonRemoteDataSource {
  Future<PigeonModel> saveBird(PigeonModel pigeon);
  Future<PigeonModel> updateBird(int id, PigeonModel pigeon);
  Future<void> deleteBird(int id);
  Future<PigeonModel> fetchPublicBird(String publicId);
  Future<PigeonModel> fetchBird(int id);
  Future<BirdEditRequestModel> submitEditRequest(int id, PigeonModel pigeon);
  Future<BirdEditRequestModel?> fetchLatestEditRequest(int id);
  Future<void> cancelEditRequest(int id);
}
