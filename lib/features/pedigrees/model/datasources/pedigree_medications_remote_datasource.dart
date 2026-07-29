import '../pedigree_medication_model.dart';

abstract class PedigreeMedicationsRemoteDataSource {
  Future<List<PedigreeMedicationModel>> list();

  Future<PedigreeMedicationModel> createMedication(
    Map<String, dynamic> payload,
  );

  Future<PedigreeMedicationModel> updateMedication(
    int id,
    Map<String, dynamic> payload,
  );

  Future<void> deleteMedication(int id);
}
