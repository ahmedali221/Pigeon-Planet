import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../ad_request_model.dart';

abstract class AdvertiseRepository {
  Future<Either<Failure, void>> submitInquiry({required String description});

  Future<Either<Failure, AdRequestModel>> fetchAdRequest(int adRequestId);

  Future<Either<Failure, AdRequestModel>> sendAdRequestMessage({
    required int adRequestId,
    required String body,
  });
}
