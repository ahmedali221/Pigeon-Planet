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

/// Fonts the report provider really has installed. Any other name silently
/// falls back to a single default face, so only these are offered.
const List<String> kPedigreeFontFamilies = [
  'Tahoma',
  'DejaVu Sans',
  'DejaVu Serif',
  'DejaVu Sans Mono',
];

const List<String> kPedigreeHAligns = ['Left', 'Center', 'Right'];
const List<String> kPedigreeVAligns = ['Top', 'Center', 'Bottom'];

/// Allowed numeric range per property — mirrors the backend validation, so
/// a slider can never produce a value the server would reject.
const Map<PedigreeTextProperty, (double, double)> kPedigreeTextRanges = {
  PedigreeTextProperty.fontSize: (6, 40),
  PedigreeTextProperty.offsetX: (-60, 60),
  PedigreeTextProperty.offsetY: (-60, 60),
  PedigreeTextProperty.lineGap: (-20, 40),
  PedigreeTextProperty.wordGap: (-20, 40),
  PedigreeTextProperty.paragraphGap: (-20, 40),
};

class PedigreeTextStyleKeys {
  const PedigreeTextStyleKeys._();

  static String key(
    String ringBase,
    PedigreeTextPart part,
    PedigreeTextProperty property,
  ) => '${ringBase}_${part.suffix}${property.suffix}';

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
