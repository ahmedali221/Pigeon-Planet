import '../../../core/locale/locale_service.dart';

/// One entry from the external FastReport catalog (`GET /pedigrees/templates/`,
/// proxied verbatim by PPW). `pedigreeType` is a numeric string and doubles
/// as the `pdf_id` sent to `/pedigrees/generate/` and checked against a
/// subscription's `selected_template_ids` — this shape is owned by the
/// provider, not PPW, so every field is read defensively.
class PedigreeReportTemplate {
  static final RegExp _arabicText = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _number = RegExp(r'\d+');

  final int pdfId;
  final String reportName;
  final String title;
  final List<int> generations;

  const PedigreeReportTemplate({
    required this.pdfId,
    required this.reportName,
    required this.title,
    required this.generations,
  });

  /// Clamps [requested] to the nearest generation depth this specific
  /// template actually supports (every template's own `generations` list
  /// starts at 2, never 0 or 1 — verified live against the provider), so a
  /// shallower or deeper selection than one template offers still resolves
  /// to a value the provider will accept instead of erroring out.
  int clampGeneration(int requested) =>
      clampToGenerations(generations, requested);

  static int clampToGenerations(List<int> supported, int requested) {
    final atLeastOne = requested < 1 ? 1 : requested;
    if (supported.isEmpty) return atLeastOne;
    final sorted = [...supported]..sort();
    final notExceeding = sorted.where((g) => g <= atLeastOne);
    return notExceeding.isEmpty ? sorted.first : notExceeding.last;
  }

  factory PedigreeReportTemplate.fromJson(Map<String, dynamic> j) {
    return PedigreeReportTemplate(
      pdfId: int.tryParse(j['pedigreeType']?.toString() ?? '') ?? 0,
      reportName: j['reportName']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      generations: ((j['generations'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }

  /// The report catalog currently returns some template titles only in Arabic,
  /// even when its request is made with `Accept-Language: en`. Keep the
  /// provider title for Arabic, but give English users a stable readable label.
  String get displayTitle {
    final providerTitle = title.isNotEmpty ? title : reportName;
    if (providerTitle.isEmpty ||
        LocaleService.isArabic ||
        !_arabicText.hasMatch(providerTitle)) {
      return providerTitle;
    }

    final templateNumber = _number.firstMatch(providerTitle)?.group(0);
    return templateNumber == null
        ? 'Pedigree Template'
        : 'Pedigree Template $templateNumber';
  }

  /// Parses the raw `{"count": N, "reports": [...]}` envelope returned by
  /// the proxy into a flat, usable list (skipping any entry with no valid
  /// [pdfId], defensively, since this is external data).
  static List<PedigreeReportTemplate> listFromJson(dynamic raw) {
    if (raw is! Map) return const [];
    final reports = raw['reports'];
    if (reports is! List) return const [];
    return reports
        .whereType<Map>()
        .map(
          (e) => PedigreeReportTemplate.fromJson(Map<String, dynamic>.from(e)),
        )
        .where((t) => t.pdfId > 0)
        .toList();
  }
}
