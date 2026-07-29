import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'pedigree_medication_model.dart';

abstract class PedigreeMedicationsRepository {
  Future<Either<Failure, List<PedigreeMedicationModel>>> list();

  Future<Either<Failure, PedigreeMedicationModel>> createMedication(
    Map<String, dynamic> payload,
  );

  Future<Either<Failure, PedigreeMedicationModel>> updateMedication(
    int id,
    Map<String, dynamic> payload,
  );

  Future<Either<Failure, Unit>> deleteMedication(int id);
}
