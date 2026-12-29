/// The three text parts of a pedigree card, in the provider's naming
/// (`<ringBase>_<Part><Property>`, e.g. `Farth_FatherNo_NameFontSize`).
enum PedigreeTextPart {
  ring('Ring'),
  name('Name'),
  info('Info');

  final String suffix;
  const PedigreeTextPart(this.suffix);
}

/// One text property a card part supports.
enum PedigreeTextProperty {
  fontSize('FontSize'),
  fontFamily('FontFamily'),
  bold('Bold'),
  hAlign('HAlign'),
  vAlign('VAlign'),
  offsetX('OffsetX'),
  offsetY('OffsetY'),
  lineGap('LineGap'),
  wordGap('WordGap'),
  paragraphGap('ParagraphGap');

  final String suffix;
  const PedigreeTextProperty(this.suffix);
}

/// The fonts offered for certificate text: exactly the ones the report
/// provider has installed (`GET /api/reports/fastreport/fonts`; any other name
/// silently falls back to one default face). Mada and Cairo suit Arabic; the
/// provider's monospace font is deliberately left out: it spaces Arabic
/// letters apart and breaks joining.
const List<String> kPedigreeFontFamilies = [
  'Mada',
  'Cairo',
  'Arial',
  'Tahoma',
  'DejaVu Sans',
  'DejaVu Serif',
];

const List<String> kPedigreeHAligns = ['Left', 'Center', 'Right'];
const List<String> kPedigreeVAligns = ['Top', 'Center', 'Bottom'];

/// Allowed numeric range per property — the provider's documented limits,
/// mirrored by the backend validation, so a slider can never produce a value
/// the server would reject. (The provider also accepts 3.5 pt for the font
/// size; the slider steps in whole points.)
const Map<PedigreeTextProperty, (double, double)> kPedigreeTextRanges = {
  PedigreeTextProperty.fontSize: (4, 40),
  PedigreeTextProperty.offsetX: (-50, 50),
  PedigreeTextProperty.offsetY: (-50, 50),
  PedigreeTextProperty.lineGap: (-5, 20),
  PedigreeTextProperty.wordGap: (0, 8),
  PedigreeTextProperty.paragraphGap: (0, 20),
};

/// What the Font tab has changed for one text part, read from the style values
/// so the tree card can show it at once. Every field is null while the part
/// keeps the template's own look. The certificate itself is drawn by the
/// provider; this only drives the on-screen preview.
class PedigreeTextPreview {
  /// The slider's size in provider points (see [kPedigreeTextRanges]).
  final double? fontSize;
  final String? fontFamily;

  /// null = template default, true = bold, false = regular.
  final bool? bold;

  /// One of [kPedigreeHAligns], or null.
  final String? hAlign;

  const PedigreeTextPreview({
    this.fontSize,
    this.fontFamily,
    this.bold,
    this.hAlign,
  });

  static const none = PedigreeTextPreview();

  bool get isEmpty =>
      fontSize == null && fontFamily == null && bold == null && hAlign == null;

  factory PedigreeTextPreview.fromValues(
    Map<String, String> values,
    String? ringBase,
    PedigreeTextPart part,
  ) {
    if (ringBase == null) return none;
    String? read(PedigreeTextProperty property) {
      final value = values[PedigreeTextStyleKeys.key(ringBase, part, property)];
      return value == null || value.trim().isEmpty ? null : value.trim();
    }

    final bold = read(PedigreeTextProperty.bold);
    final hAlign = read(PedigreeTextProperty.hAlign);
    return PedigreeTextPreview(
      fontSize: double.tryParse(read(PedigreeTextProperty.fontSize) ?? ''),
      fontFamily: read(PedigreeTextProperty.fontFamily),
      bold: bold == 'true' ? true : (bold == 'false' ? false : null),
      hAlign: kPedigreeHAligns.contains(hAlign) ? hAlign : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PedigreeTextPreview &&
      other.fontSize == fontSize &&
      other.fontFamily == fontFamily &&
      other.bold == bold &&
      other.hAlign == hAlign;

  @override
  int get hashCode => Object.hash(fontSize, fontFamily, bold, hAlign);
}

class PedigreeTextStyleKeys {
  const PedigreeTextStyleKeys._();

  static String key(
    String ringBase,
    PedigreeTextPart part,
    PedigreeTextProperty property,
  ) => '${ringBase}_${part.suffix}${property.suffix}';

  /// [values] with every numeric text property pulled into
  /// [kPedigreeTextRanges]. Styles saved before the provider's limits were
  /// known may hold a value outside them; the server refuses those, which
  /// would make the whole style unsaveable.
  static Map<String, String> clampToRanges(Map<String, String> values) {
    final result = <String, String>{};
    values.forEach((key, value) {
      final range = _rangeOf(key);
      final number = range == null ? null : double.tryParse(value);
      if (range == null || number == null) {
        result[key] = value;
        return;
      }
      final clamped = number.clamp(range.$1, range.$2).toDouble();
      result[key] = clamped == clamped.roundToDouble()
          ? clamped.round().toString()
          : clamped.toString();
    });
    return result;
  }

  static (double, double)? _rangeOf(String key) {
    for (final entry in kPedigreeTextRanges.entries) {
      for (final part in PedigreeTextPart.values) {
        if (key.endsWith('_${part.suffix}${entry.key.suffix}')) {
          return entry.value;
        }
      }
    }
    return null;
  }

  /// Every text-style key of one part — used to reset or restore it.
  static List<String> partKeys(String ringBase, PedigreeTextPart part) => [
    for (final property in PedigreeTextProperty.values)
      key(ringBase, part, property),
  ];

  /// Every text-style key of a whole card.
  static List<String> cardKeys(String ringBase) => [
    for (final part in PedigreeTextPart.values) ...partKeys(ringBase, part),
  ];
}
