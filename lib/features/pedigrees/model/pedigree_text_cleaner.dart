// Built from char codes on purpose: invisible characters written literally in
// source are easy to lose or mangle in editors.
final String _zeroWidthSpace = String.fromCharCode(0x200B);
final RegExp _spaceRun = RegExp('[ \\t${String.fromCharCode(0xA0)}]+');

/// Tidies free text typed or pasted into a bird description: trims every line,
/// collapses repeated spaces, tabs and non-breaking spaces into one space, and
/// drops empty lines. Zero-width joiners used by Arabic and Persian shaping
/// are left untouched.
String cleanPedigreeText(String input) {
  final lines = input
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(_zeroWidthSpace, '')
      .split('\n')
      .map((line) => line.replaceAll(_spaceRun, ' ').trim())
      .where((line) => line.isNotEmpty);
  return lines.join('\n');
}
