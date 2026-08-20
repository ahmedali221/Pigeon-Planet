/// One row from the certificate-generation history log
/// (`GET /pedigrees/generated/`). Metadata only — the backend never stores
/// the rendered PDF, so this is a record of *that a certificate was
/// generated*, not a copy of it.
class PedigreeGeneratedCertificateModel {
  final int id;
  final int birdId;
  final int pdfId;
  final String templateName;
  final int generationDepth;
  final DateTime? createdAt;

  const PedigreeGeneratedCertificateModel({
    required this.id,
    required this.birdId,
    required this.pdfId,
    required this.templateName,
    required this.generationDepth,
    this.createdAt,
  });

  factory PedigreeGeneratedCertificateModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PedigreeGeneratedCertificateModel(
      id: json['id'] as int,
      birdId: json['bird_id'] as int,
      pdfId: json['pdf_id'] as int,
      templateName: json['template_name'] as String? ?? '',
      generationDepth: json['generation_depth'] as int? ?? 1,
      createdAt: DateTime.tryParse(json['created']?.toString() ?? ''),
    );
  }

  static List<PedigreeGeneratedCertificateModel> listFromJson(dynamic raw) {
    final items = raw is Map ? raw['results'] : raw;
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map(
          (e) => PedigreeGeneratedCertificateModel.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }
}
