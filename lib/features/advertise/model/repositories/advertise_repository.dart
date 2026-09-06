import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

abstract class AdvertiseRepository {
  Future<Either<Failure, void>> submitInquiry({
    required String title,
    required String description,
  });
}
