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

  /// Renders [widget] off-screen at a fixed logical [width] and its full
  /// natural height, then returns it as PNG bytes — unlike [capture], the
  /// result never depends on the device screen size or on what's currently
  /// scrolled into view, so long exports (e.g. a whole race's results) come
  /// out complete instead of as a viewport-sized screenshot. [context] only
  /// supplies the inherited theme/direction/media data for the subtree.
  ///
  /// The pixel ratio drops below [pixelRatio] for very tall content so the
  /// image stays under [maxImageHeightPx] (GPU texture limits).
  static Future<Uint8List?> captureWidget(
    Widget widget, {
    required BuildContext context,
    double width = 480,
    double pixelRatio = 3.0,
    double maxImageHeightPx = 16000,
  }) async {
    final view = View.of(context);
    final wrapped = MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: InheritedTheme.captureAll(
        context,
        Directionality(
          textDirection: Directionality.of(context),
          child: widget,
        ),
      ),
    );

    final boundary = RenderRepaintBoundary();
    final logical = BoxConstraints(minWidth: width, maxWidth: width);
    final renderView = RenderView(
      view: view,
      child: boundary,
      configuration: ViewConfiguration(
        logicalConstraints: logical,
        physicalConstraints: logical * pixelRatio,
        devicePixelRatio: 1.0,
      ),
    );
    final pipelineOwner = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();
    final focusManager = FocusManager();
    final buildOwner = BuildOwner(focusManager: focusManager);
    final root = RenderObjectToWidgetAdapter<RenderBox>(
      container: boundary,
      child: wrapped,
    ).attachToRenderTree(buildOwner);

    void pump() {
      buildOwner.buildScope(root);
      buildOwner.finalizeTree();
      pipelineOwner.flushLayout();
      pipelineOwner.flushCompositingBits();
      pipelineOwner.flushPaint();
    }

    try {
      // Asset images/SVGs resolve asynchronously and rebuild once loaded —
      // a few spaced passes let them land before the final paint.
      pump();
      for (var i = 0; i < 4; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        pump();
      }
      final height = boundary.size.height;
      if (height <= 0) return null;
      final ratio = height * pixelRatio > maxImageHeightPx
          ? maxImageHeightPx / height
          : pixelRatio;
      final image = await boundary.toImage(pixelRatio: ratio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return byteData?.buffer.asUint8List();
    } finally {
      focusManager.dispose();
    }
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
