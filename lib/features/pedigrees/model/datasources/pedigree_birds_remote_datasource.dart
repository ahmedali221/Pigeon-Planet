import '../pedigree_bird_counts_model.dart';
import '../pedigree_bird_model.dart';

/// Backend CRUD for the private pedigree bird graph (`/pedigrees/birds/`).
abstract class PedigreeBirdsRemoteDataSource {
  /// Fetches every pedigree bird for the active profile, following pagination.
  Future<List<PedigreeBirdModel>> listAllBirds({Map<String, dynamic>? filters});

  /// Bird counts per status and sex, without downloading the birds.
  Future<PedigreeBirdCountsModel> getBirdCounts();

  Future<PedigreeBirdModel> getBird(int id);

  Future<PedigreeBirdModel> createBird(Map<String, dynamic> payload);

  Future<PedigreeBirdModel> updateBird(int id, Map<String, dynamic> payload);

  Future<void> deleteBird(int id);
}
