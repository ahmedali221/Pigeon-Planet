import 'dart:convert';

/// Suffix of the provider parameter that carries per-word colour/bold for a
/// text box (`Father_Info_RichText`). The provider has it for the ring, name
/// and description of every card.
const String kPedigreeRichTextSuffix = '_RichText';

/// `Father_Info` -> `Father_Info_RichText`.
String pedigreeRichTextKey(String fieldBase) =>
    '$fieldBase$kPedigreeRichTextSuffix';

/// Identifies one word of a [PedigreeRichText]: (line index, word index).
typedef PedigreeRichWordRef = (int, int);

/// One word of a description with its own colour and weight. A `null`
/// [color] follows the box's text colour; [bold] false follows the template.
class PedigreeRichWord {
  final String text;

  /// `#RRGGBB` or `#AARRGGBB`.
  final String? color;
  final bool bold;

  const PedigreeRichWord(this.text, {this.color, this.bold = false});

  bool get hasStyle => color != null || bold;

  PedigreeRichWord copyWith({
    String? color,
    bool clearColor = false,
    bool? bold,
  }) => PedigreeRichWord(
    text,
    color: clearColor ? null : (color ?? this.color),
    bold: bold ?? this.bold,
  );
}

/// A description split into lines and words, each word carrying its own
/// style. Serialises to the provider's rich-text JSON:
/// `{"lines":[{"runs":[{"text":"...","color":"#AARRGGBB","bold":true}]}]}`.
///
/// The provider draws the rich text *instead of* the plain description, so a
/// document only counts as valid for a description whose words it still
/// spells exactly (see [tryParse]).
class PedigreeRichText {
  final List<List<PedigreeRichWord>> lines;

  const PedigreeRichText(this.lines);

  /// Unstyled words of [plain]: lines split on newlines, words on any
  /// whitespace; blank lines dropped.
  factory PedigreeRichText.fromPlain(String plain) =>
      PedigreeRichText(_plainLines(plain).map(_wordsOf).toList());

  static List<String> _plainLines(String plain) => plain
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  static List<PedigreeRichWord> _wordsOf(String line) => line
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map(PedigreeRichWord.new)
      .toList();

  bool get isEmpty => lines.isEmpty;

  bool get hasStyle => lines.any((line) => line.any((w) => w.hasStyle));

  /// Words as plain lines, for comparing against a description.
  List<List<String>> get _spelling => [
    for (final line in lines) [for (final w in line) w.text],
  ];

  /// The document in [json] when its words still spell [plain] exactly,
  /// otherwise null (no saved rich text, malformed, or the description was
  /// edited after it was saved).
  static PedigreeRichText? tryParse(String? json, String plain) {
    if (json == null || json.trim().isEmpty) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } catch (_) {
      return null;
    }
    if (decoded is! Map || decoded['lines'] is! List) return null;
    final parsed = <List<PedigreeRichWord>>[];
    for (final line in decoded['lines'] as List) {
      if (line is! Map || line['runs'] is! List) return null;
      final words = <PedigreeRichWord>[];
      for (final run in line['runs'] as List) {
        if (run is! Map || run['text'] is! String) return null;
        final color = run['color'];
        final bold = run['bold'] == true;
        for (final word in (run['text'] as String).split(RegExp(r'\s+'))) {
          if (word.isEmpty) continue;
          words.add(
            PedigreeRichWord(
              word,
              color: color is String && color.isNotEmpty ? color : null,
              bold: bold,
            ),
          );
        }
      }
      if (words.isNotEmpty) parsed.add(words);
    }
    final result = PedigreeRichText(parsed);
    final expected = PedigreeRichText.fromPlain(plain)._spelling;
    final actual = result._spelling;
    if (expected.isEmpty || actual.length != expected.length) return null;
    for (var i = 0; i < expected.length; i++) {
      if (expected[i].join(' ') != actual[i].join(' ')) return null;
    }
    return result;
  }

  /// A copy where every word in [targets] gets [color] (or has it cleared
  /// when [clearColor]) and/or [bold].
  PedigreeRichText withStyle(
    Set<PedigreeRichWordRef> targets, {
    String? color,
    bool clearColor = false,
    bool? bold,
  }) => PedigreeRichText([
    for (var l = 0; l < lines.length; l++)
      [
        for (var w = 0; w < lines[l].length; w++)
          targets.contains((l, w))
              ? lines[l][w].copyWith(
                  color: color,
                  clearColor: clearColor,
                  bold: bold,
                )
              : lines[l][w],
      ],
  ]);

  /// The same words with every style removed.
  PedigreeRichText cleared() => PedigreeRichText([
    for (final line in lines) [for (final w in line) PedigreeRichWord(w.text)],
  ]);

  /// Provider JSON. Neighbouring words with the same style share one run; the
  /// space between two differently styled words stays on the first run.
  String toJson() {
    final jsonLines = <Map<String, Object>>[];
    for (final line in lines) {
      final runs = <Map<String, Object>>[];
      var i = 0;
      while (i < line.length) {
        var j = i;
        while (j + 1 < line.length &&
            line[j + 1].color == line[i].color &&
            line[j + 1].bold == line[i].bold) {
          j++;
        }
        final text =
            line.sublist(i, j + 1).map((w) => w.text).join(' ') +
            (j + 1 < line.length ? ' ' : '');
        runs.add({
          'text': text,
          if (line[i].color != null) 'color': line[i].color!,
          if (line[i].bold) 'bold': true,
        });
        i = j + 1;
      }
      jsonLines.add({'runs': runs});
    }
    return jsonEncode({'lines': jsonLines});
  }
}
