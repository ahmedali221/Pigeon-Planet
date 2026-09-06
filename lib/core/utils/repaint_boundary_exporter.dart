import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Captures a [RepaintBoundary]'s current frame as PNG bytes, then either
/// writes it to app storage or hands it to the native share sheet.
class RepaintBoundaryExporter {
  static Future<Uint8List?> capture(GlobalKey key, {double pixelRatio = 3.0}) async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  static Future<File> saveToAppDir(
    Uint8List bytes, {
    required String subDir,
    required String fileName,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final targetDir = Directory('${dir.path}/$subDir');
    if (!targetDir.existsSync()) targetDir.createSync(recursive: true);
    final file = File('${targetDir.path}/$fileName.png');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> share(Uint8List bytes, {required String fileName}) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.png');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png', name: '$fileName.png')],
      ),
    );
  }
}
