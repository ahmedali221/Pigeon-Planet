import 'pedigree_document_model.dart';

/// Response of `PATCH /pedigrees/documents/{id}/review/`. The backend created
/// the whole bird graph and reports the mapping of each F/M path to a bird id
/// plus how many birds were created / reused / updated.
class PedigreeReviewResult {
  final int subjectBirdId;
  final Map<String, int> pathToBirdId;
  final int createdCount;
  final int reusedCount;
  final int updatedCount;
  final PedigreeDocumentModel? document;

  const PedigreeReviewResult({
    required this.subjectBirdId,
    required this.pathToBirdId,
    required this.createdCount,
    required this.reusedCount,
    required this.updatedCount,
    this.document,
  });

  factory PedigreeReviewResult.fromJson(Map<String, dynamic> json) {
    final rawMap = (json['path_to_bird_id'] as Map?) ?? const {};
    return PedigreeReviewResult(
      subjectBirdId: json['subject_bird_id'] as int? ?? 0,
      pathToBirdId: rawMap.map(
        (key, value) => MapEntry(key as String, value as int),
      ),
      createdCount: json['created_count'] as int? ?? 0,
      reusedCount: json['reused_count'] as int? ?? 0,
      updatedCount: json['updated_count'] as int? ?? 0,
      document: json['document'] is Map<String, dynamic>
          ? PedigreeDocumentModel.fromJson(
              json['document'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}
