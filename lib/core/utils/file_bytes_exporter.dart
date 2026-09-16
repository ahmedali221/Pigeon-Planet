import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves or shares arbitrary file bytes on-device — same save/share plumbing
/// as [RepaintBoundaryExporter], generalized to any extension/mime type
/// (that one is PNG-only) so features like PDF export can reuse it too.
class FileBytesExporter {
  static Future<File> saveToAppDir(
    Uint8List bytes, {
    required String subDir,
    required String fileName,
    required String extension,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final targetDir = Directory('${dir.path}/$subDir');
    if (!targetDir.existsSync()) targetDir.createSync(recursive: true);
    final file = File('${targetDir.path}/$fileName.$extension');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> share(
    Uint8List bytes, {
    required String fileName,
    required String extension,
    required String mimeType,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.$extension');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(file.path, mimeType: mimeType, name: '$fileName.$extension'),
        ],
      ),
    );
  }
}
