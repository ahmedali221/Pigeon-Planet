const _windowsReservedFileNames = <String>{
  'CON',
  'PRN',
  'AUX',
  'NUL',
  'COM1',
  'COM2',
  'COM3',
  'COM4',
  'COM5',
  'COM6',
  'COM7',
  'COM8',
  'COM9',
  'LPT1',
  'LPT2',
  'LPT3',
  'LPT4',
  'LPT5',
  'LPT6',
  'LPT7',
  'LPT8',
  'LPT9',
};

/// Produces a portable base name for a pedigree export.
///
/// The extension is removed because the export flow appends the correct
/// `.png` or `.pdf` extension after the user chooses the file type.
String sanitizePedigreeExportFileName(
  String value, {
  required String fallback,
}) {
  var name = value.trim().replaceFirst(
    RegExp(r'\.(?:png|pdf)$', caseSensitive: false),
    '',
  );
  name = name
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
      .replaceAll(RegExp(r'[. ]+$'), '')
      .trim();

  if (name.isEmpty || name == '.' || name == '..') {
    name = fallback.trim();
  }

  if (_windowsReservedFileNames.contains(name.toUpperCase())) {
    name = 'pedigree_$name';
  }

  return name;
}
