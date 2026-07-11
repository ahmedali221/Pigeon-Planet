import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'sponsor_model.dart';

abstract class SponsorsRepository {
  Future<Either<Failure, List<SponsorModel>>> getSponsors({int? sellerId});
}
