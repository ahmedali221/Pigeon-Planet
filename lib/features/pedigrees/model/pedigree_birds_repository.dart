import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'pedigree_bird_counts_model.dart';
import 'pedigree_bird_model.dart';

abstract class PedigreeBirdsRepository {
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  });

  Future<Either<Failure, PedigreeBirdCountsModel>> getBirdCounts();

  Future<Either<Failure, PedigreeBirdModel>> getBird(int id);

  Future<Either<Failure, PedigreeBirdModel>> createBird(
    Map<String, dynamic> payload,
  );

  Future<Either<Failure, PedigreeBirdModel>> updateBird(
    int id,
    Map<String, dynamic> payload,
  );

  Future<Either<Failure, Unit>> deleteBird(int id);
}
