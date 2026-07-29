/// DTO for the backend `PedigreeMedication` — a treatment/medication record
/// for the owner's loft as a whole, independent of any single pedigree bird.
/// Mirrors `apps/pedigrees/serializers.py:PedigreeMedicationSerializer`.
class PedigreeMedicationModel {
  final int id;
  final int? owner;
  final String? treatmentDate; // ISO date (yyyy-MM-dd)
  final String treatmentType;
  final String dosage;
  final String? notes; // optional
  final DateTime? created;

  const PedigreeMedicationModel({
    required this.id,
    this.owner,
    this.treatmentDate,
    this.treatmentType = '',
    this.dosage = '',
    this.notes,
    this.created,
  });

  factory PedigreeMedicationModel.fromJson(Map<String, dynamic> json) {
    return PedigreeMedicationModel(
      id: json['id'] as int,
      owner: json['owner'] as int?,
      treatmentDate: json['treatment_date'] as String?,
      treatmentType: json['treatment_type'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      notes: json['notes'] as String?,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'] as String)
          : null,
    );
  }

  Map<String, dynamic> toWriteJson() => {
    'treatment_date': treatmentDate,
    'treatment_type': treatmentType,
    'dosage': dosage,
    'notes': notes,
  };
}
