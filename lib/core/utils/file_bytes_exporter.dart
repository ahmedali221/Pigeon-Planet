import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves or shares arbitrary file bytes on-device — same save/share plumbing
/// as [RepaintBoundaryExporter], generalized to any extension/mime type
/// (that one is PNG-only) so features like PDF export can reuse it too.
class FileBytesExporter {
  /// Lets the user pick the destination folder AND the file name via the
  /// OS's own native "Save As" dialog (Android SAF, Windows/macOS/Linux file
  /// dialog) — one call covers both asks instead of building a custom
  /// folder-picker + text-field UI ourselves.
  ///
  /// On Android/iOS/web, `file_picker` writes [bytes] to the chosen
  /// destination itself. On desktop, the native dialog only returns the
  /// chosen path, so this writes [bytes] there directly.
  ///
  /// Returns `true` if saved, `false` if the user cancelled the dialog.
  static Future<bool> saveAs(
    Uint8List bytes, {
    required String suggestedFileName,
    required String extension,
  }) async {
    // A zero-byte "success" used to reach the user as an unreadable file
    // (clients saw a PDF their viewer called a format error) — fail loudly.
    if (bytes.isEmpty) {
      throw StateError('Refusing to save an empty $extension file');
    }
    final path = await FilePicker.platform.saveFile(
      fileName: '$suggestedFileName.$extension',
      bytes: bytes,
    );
    if (path == null) return false;
    final isDesktop = !kIsWeb &&
        (Platform.isWindows || Platform.isMacOS || Platform.isLinux);
    if (isDesktop) {
      await File(path).writeAsBytes(bytes, flush: true);
    }
    return true;
  }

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
