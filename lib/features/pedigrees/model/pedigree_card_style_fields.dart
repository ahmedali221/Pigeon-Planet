import 'pedigree_rich_text.dart';
import 'pedigree_style_parameter.dart';
import 'pedigree_text_style.dart';

/// One tree card's three stylable parts — ring number, name, and
/// description — each optionally mapped to a base style-parameter key
/// (`null` when this position has no such field at all, e.g. a card with no
/// description text on the provider side).
class PedigreeCardStyleBaseKeys {
  final String? ringBase;
  final String? nameBase;
  final String? descriptionBase;

  const PedigreeCardStyleBaseKeys({
    this.ringBase,
    this.nameBase,
    this.descriptionBase,
  });

  bool get isEmpty =>
      ringBase == null && nameBase == null && descriptionBase == null;
}

// Mirrors `ANCESTOR_FIELD_MAPPING` in PPW's `apps/pedigrees/services.py`
// exactly — this is the provider's fixed naming convention for generations
// 2-6 (path length >= 2; 'F'/'M' themselves are the direct parents, handled
// separately below since they use different, non-generic field names).
// (ringField, descriptionField) — name style lives at "{descriptionField}_Name".
const Map<String, (String, String)> _kAncestorFieldMapping = {
  'FF': ('Father1_NO', 'Father1'),
  'FM': ('Mother1_NO', 'Mother1'),
  'MF': ('Father2_1_NO', 'Father2_1'),
  'MM': ('Mother2_1_NO', 'Mother2_1'),
  'FFF': ('Father2_NO', 'Father2'),
  'FFM': ('Mother2_NO', 'Mother2'),
  'FMF': ('Father3_NO', 'Father3'),
  'FMM': ('Mother3_NO', 'Mother3'),
  'MFF': ('Father2_2_NO', 'Father2_2'),
  'MFM': ('Mother2_2_NO', 'Mother2_2'),
  'MMF': ('Father2_3_NO', 'Father2_3'),
  'MMM': ('Mother2_3_NO', 'Mother2_3'),
  'FFFF': ('Father4_NO', 'Father4'),
  'FFFM': ('Mother4_NO', 'Mother4'),
  'FFMF': ('Father5_NO', 'Father5'),
  'FFMM': ('Mother5_NO', 'Mother5'),
  'FMFF': ('Father6_NO', 'Father6'),
  'FMFM': ('Mother6_NO', 'Mother6'),
  'FMMF': ('Father7_NO', 'Father7'),
  'FMMM': ('Mother7_NO', 'Mother7'),
  'MFFF': ('Father2_4_NO', 'Father2_4'),
  'MFFM': ('Mother2_4_NO', 'Mother2_4'),
  'MFMF': ('Father2_5_NO', 'Father2_5'),
  'MFMM': ('Mother2_5_NO', 'Mother2_5'),
  'MMFF': ('Father2_6_NO', 'Father2_6'),
  'MMFM': ('Mother2_6_NO', 'Mother2_6'),
  'MMMF': ('Father2_7_NO', 'Father2_7'),
  'MMMM': ('Mother2_7_NO', 'Mother2_7'),
  'FFFFF': ('Father6_01_NO', 'Father6_01'),
  'FFFFM': ('Mother6_01_NO', 'Mother6_01'),
  'FFFMF': ('Father6_02_NO', 'Father6_02'),
  'FFFMM': ('Mother6_02_NO', 'Mother6_02'),
  'FFMFF': ('Father6_03_NO', 'Father6_03'),
  'FFMFM': ('Mother6_03_NO', 'Mother6_03'),
  'FFMMF': ('Father6_04_NO', 'Father6_04'),
  'FFMMM': ('Mother6_04_NO', 'Mother6_04'),
  'FMFFF': ('Father6_05_NO', 'Father6_05'),
  'FMFFM': ('Mother6_05_NO', 'Mother6_05'),
  'FMFMF': ('Father6_06_NO', 'Father6_06'),
  'FMFMM': ('Mother6_06_NO', 'Mother6_06'),
  'FMMFF': ('Father6_07_NO', 'Father6_07'),
  'FMMFM': ('Mother6_07_NO', 'Mother6_07'),
  'FMMMF': ('Father6_08_NO', 'Father6_08'),
  'FMMMM': ('Mother6_08_NO', 'Mother6_08'),
  'MFFFF': ('Father6_09_NO', 'Father6_09'),
  'MFFFM': ('Mother6_09_NO', 'Mother6_09'),
  'MFFMF': ('Father6_10_NO', 'Father6_10'),
  'MFFMM': ('Mother6_10_NO', 'Mother6_10'),
  'MFMFF': ('Father6_11_NO', 'Father6_11'),
  'MFMFM': ('Mother6_11_NO', 'Mother6_11'),
  'MFMMF': ('Father6_12_NO', 'Father6_12'),
  'MFMMM': ('Mother6_12_NO', 'Mother6_12'),
  'MMFFF': ('Father6_13_NO', 'Father6_13'),
  'MMFFM': ('Mother6_13_NO', 'Mother6_13'),
  'MMFMF': ('Father6_14_NO', 'Father6_14'),
  'MMFMM': ('Mother6_14_NO', 'Mother6_14'),
  'MMMFF': ('Father6_15_NO', 'Father6_15'),
  'MMMFM': ('Mother6_15_NO', 'Mother6_15'),
  'MMMMF': ('Father6_16_NO', 'Father6_16'),
  'MMMMM': ('Mother6_16_NO', 'Mother6_16'),
};

/// Resolves the tree [position] (`''` = subject, `'F'`/`'M'` = direct
/// parents, `'FF'`/`'FM'`/... = deeper ancestors) to the base style-parameter
/// keys the provider uses for that card's ring/name/description text —
/// matching PPW's `PedigreeReportMapper`/`ANCESTOR_FIELD_MAPPING` field
/// naming convention exactly, since the provider's flat style-parameter list
/// carries no positional metadata of its own.
PedigreeCardStyleBaseKeys styleBaseKeysForPosition(String position) {
  if (position.isEmpty) {
    return const PedigreeCardStyleBaseKeys(
      ringBase: 'Farth_No',
      nameBase: 'Esmah_Name',
      descriptionBase: 'Esmah_FullNo',
    );
  }
  // Tree positions are lower-case ('f'/'m'/'ff'/...), but the mapping below
  // (mirroring the provider's field-naming convention) uses upper-case keys
  // — normalize here rather than case-sensitively duplicating every key.
  final normalized = position.toUpperCase();
  if (normalized == 'F') {
    return const PedigreeCardStyleBaseKeys(
      ringBase: 'Farth_FatherNo',
      nameBase: 'Father_Name',
      descriptionBase: 'Father_Info',
    );
  }
  if (normalized == 'M') {
    return const PedigreeCardStyleBaseKeys(
      ringBase: 'Farth_MotherNo',
      nameBase: 'Mother_Name',
      descriptionBase: 'Mother_Info',
    );
  }
  final mapped = _kAncestorFieldMapping[normalized];
  if (mapped == null) return const PedigreeCardStyleBaseKeys();
  final (ringField, descriptionField) = mapped;
  return PedigreeCardStyleBaseKeys(
    ringBase: ringField,
    nameBase: '${descriptionField}_Name',
    descriptionBase: descriptionField,
  );
}

/// Style key of the per-word colouring of one card [part] at [position]
/// (`Father_Name_RichText`), or null when that card has no such field.
/// The provider offers it for the ring, name and description of every card.
String? richTextKeyForPart(String position, PedigreeTextPart part) {
  final keys = styleBaseKeysForPosition(position);
  final base = switch (part) {
    PedigreeTextPart.ring => keys.ringBase,
    PedigreeTextPart.name => keys.nameBase,
    PedigreeTextPart.info => keys.descriptionBase,
  };
  return base == null ? null : pedigreeRichTextKey(base);
}

/// One card part (ring/name/description), reduced to only the roles the
/// loaded [PedigreeStyleCatalog] actually exposes for its base key — a part
/// with no matching field at all (base key absent from the catalog) yields
/// an empty [PedigreeStyleField] with no role keys, which callers should
/// treat as "not customizable" and skip.
class PedigreeCardStylePart {
  final String label;
  final PedigreeStyleField field;

  const PedigreeCardStylePart({required this.label, required this.field});
}

List<PedigreeCardStylePart> resolveCardStyleParts({
  required String position,
  required PedigreeStyleCatalog catalog,
  required String ringLabel,
  required String nameLabel,
  required String descriptionLabel,
}) {
  final keys = styleBaseKeysForPosition(position);
  PedigreeStyleField? findField(String? base) {
    if (base == null) return null;
    for (final field in catalog.fields) {
      if (field.baseKey == base) return field;
    }
    return null;
  }

  final parts = <PedigreeCardStylePart>[];
  final ring = findField(keys.ringBase);
  if (ring != null && ring.hasAnyColorRole) {
    parts.add(PedigreeCardStylePart(label: ringLabel, field: ring));
  }
  final name = findField(keys.nameBase);
  if (name != null && name.hasAnyColorRole) {
    parts.add(PedigreeCardStylePart(label: nameLabel, field: name));
  }
  final description = findField(keys.descriptionBase);
  if (description != null && description.hasAnyColorRole) {
    parts.add(
      PedigreeCardStylePart(label: descriptionLabel, field: description),
    );
  }
  return parts;
}

/// Converts between a bird's own card colours (backend `card_style`, keyed
/// `<part>_<Role>` like `name_BackColor`) and the position-based report
/// keys the tree and the provider use (`Father_Name_BackColor`). The same
/// bird keeps the same colours in every tree and every position.
class PedigreeBirdCardStyleMapper {
  const PedigreeBirdCardStyleMapper._();

  static const List<String> _roles = [
    'TextColor',
    'BackColor',
    'BoxBackColor',
    'BorderColor',
  ];

  static Map<String, String?> _partBases(String position) {
    final keys = styleBaseKeysForPosition(position);
    return {
      'ring': keys.ringBase,
      'name': keys.nameBase,
      'description': keys.descriptionBase,
    };
  }

  /// Every report key a card at [position] can carry.
  static Set<String> positionKeys(String position) => {
    for (final base in _partBases(position).values)
      if (base != null)
        for (final role in _roles) '${base}_$role',
  };

  /// A bird's [cardStyle] placed at [position].
  static Map<String, String> toPositionKeys(
    String position,
    Map<String, String> cardStyle,
  ) {
    final bases = _partBases(position);
    final result = <String, String>{};
    cardStyle.forEach((key, value) {
      final separator = key.indexOf('_');
      if (separator <= 0) return;
      final base = bases[key.substring(0, separator)];
      final role = key.substring(separator + 1);
      if (base != null && _roles.contains(role))
        result['${base}_$role'] = value;
    });
    return result;
  }

  /// The colours of the card at [position], read back as the bird's own
  /// `card_style`.
  static Map<String, String> fromPositionKeys(
    String position,
    Map<String, String> styleValues,
  ) {
    final result = <String, String>{};
    _partBases(position).forEach((part, base) {
      if (base == null) return;
      for (final role in _roles) {
        final value = styleValues['${base}_$role'];
        if (value != null && value.isNotEmpty) result['${part}_$role'] = value;
      }
    });
    return result;
  }
}
