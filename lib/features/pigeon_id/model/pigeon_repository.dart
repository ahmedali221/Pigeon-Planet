import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import 'bird_edit_request_model.dart';
import 'pigeon_model.dart';

abstract class PigeonRepository {
  Future<Either<Failure, PigeonModel>> saveBird(PigeonModel pigeon);
  Future<Either<Failure, PigeonModel>> updateBird(int id, PigeonModel pigeon);
  Future<Either<Failure, void>> deleteBird(int id);
  Future<Either<Failure, PigeonModel>> fetchPublicBird(String publicId);
  Future<Either<Failure, PigeonModel>> fetchBird(int id);

  /// Market-listed birds can't be PATCHed by the seller; changes go to an
  /// admin-reviewed edit request and stay off the live listing until approved.
  Future<Either<Failure, BirdEditRequestModel>> submitEditRequest(
      int id, PigeonModel pigeon);
  Future<Either<Failure, BirdEditRequestModel?>> fetchLatestEditRequest(int id);
  Future<Either<Failure, void>> cancelEditRequest(int id);
}
