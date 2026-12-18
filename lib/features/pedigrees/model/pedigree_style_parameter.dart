/// One customizable color/shape role a style parameter can carry, matching
/// the suffix convention the external FastReport provider documents for
/// every stylable field (`<field>_TextColor`, `<field>_BackColor`, ...).
enum PedigreeStyleRole {
  textColor,
  backColor,
  boxBackColor,
  borderColor,
  boxShape,
}

// Longest suffix first so `_BoxBackColor` is never mistaken for `_BackColor`.
const Map<String, PedigreeStyleRole> _kStyleSuffixes = {
  '_BoxBackColor': PedigreeStyleRole.boxBackColor,
  '_BorderColor': PedigreeStyleRole.borderColor,
  '_TextColor': PedigreeStyleRole.textColor,
  '_BackColor': PedigreeStyleRole.backColor,
  '_BoxShape': PedigreeStyleRole.boxShape,
};

/// One certificate field (e.g. the subject's ring number, or one ancestor's
/// name) with whichever style roles the provider exposes for it. PPW proxies
/// the provider's raw parameter-name list verbatim, so this is derived
/// client-side by suffix, not from any PPW-owned schema.
class PedigreeStyleField {
  final String baseKey;
  final Map<PedigreeStyleRole, String> roleKeys;

  const PedigreeStyleField({required this.baseKey, required this.roleKeys});

  /// A readable-enough fallback label — the provider doesn't send display
  /// names, only raw parameter keys, so this just de-snakes the key rather
  /// than claiming to know what field it semantically represents.
  String get label => baseKey.replaceAll('_', ' ').trim();

  String? keyFor(PedigreeStyleRole role) => roleKeys[role];

  bool get hasAnyColorRole =>
      roleKeys.keys.any((r) => r != PedigreeStyleRole.boxShape);
}

/// Groups the flat parameter-name list returned by
/// `GET /pedigrees/templates/<shape>/style-parameters/` into one
/// [PedigreeStyleField] per base field.
class PedigreeStyleCatalog {
  final List<PedigreeStyleField> fields;

  /// Every raw parameter name the provider listed (colors, shapes and text
  /// styling alike) — lets the UI offer a text option only when the
  /// provider's template really has it.
  final Set<String> names;

  const PedigreeStyleCatalog(this.fields, {this.names = const {}});

  bool hasParameter(String name) => names.contains(name);

  static const empty = PedigreeStyleCatalog([]);

  factory PedigreeStyleCatalog.fromParameterNames(List<String> names) {
    final byBase = <String, Map<PedigreeStyleRole, String>>{};
    for (final name in names) {
      for (final entry in _kStyleSuffixes.entries) {
        if (name.endsWith(entry.key)) {
          final base = name.substring(0, name.length - entry.key.length);
          if (base.isEmpty) break;
          (byBase[base] ??= {})[entry.value] = name;
          break;
        }
      }
    }
    final fields =
        byBase.entries
            .map((e) => PedigreeStyleField(baseKey: e.key, roleKeys: e.value))
            .toList()
          ..sort((a, b) => a.baseKey.compareTo(b.baseKey));
    return PedigreeStyleCatalog(fields, names: names.toSet());
  }

  /// Parses the raw provider response defensively — it's an external proxy
  /// payload, not a PPW-owned contract, so this tries the documented
  /// `styleParameters` key first and falls back to any top-level list.
  factory PedigreeStyleCatalog.fromJson(dynamic raw) {
    List<dynamic>? list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final candidate =
          raw['styleParameters'] ?? raw['parameters'] ?? raw['data'];
      if (candidate is List) list = candidate;
    }
    if (list == null) return empty;
    final names = list.whereType<String>().toList();
    return PedigreeStyleCatalog.fromParameterNames(names);
  }

  bool get isEmpty => fields.isEmpty;

  /// Every raw parameter key carrying [role] across all fields — used by
  /// "apply to all" simple-mode actions.
  List<String> keysForRole(PedigreeStyleRole role) => fields
      .map((f) => f.keyFor(role))
      .whereType<String>()
      .toList(growable: false);
}
