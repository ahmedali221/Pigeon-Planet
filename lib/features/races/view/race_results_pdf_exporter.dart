import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/repaint_boundary_exporter.dart';
import '../model/race_model.dart';
import 'widgets/race_results_export_view.dart';

/// Builds the race results PDF from the same [RaceResultsExportView] the PNG
/// export renders, so the two files always look identical (same layout,
/// sizes, colours and Arabic text). Clients compared the two side by side
/// and found the separately drawn vector PDF worse: divider lines next to
/// names and speeds, and fixed A4 pages with empty green space.
///
/// Results are split into page-sized chunks, each rendered off-screen and
/// placed on its own page. Every page is exactly as tall as its content, so
/// no page has empty space and no row is cut between two pages.
class RaceResultsPdfExporter {
  // At the export view's 480px width, about this many rows fill an
  // A4-shaped page (the first page also carries the title block).
  static const int _firstPageRows = 16;
  static const int _pageRows = 20;

  static const double _renderWidth = 480;

  /// Same arguments as [RaceResultsExportView]; [context] supplies the theme
  /// and text direction for the off-screen render.
  static Future<Uint8List> build({
    required BuildContext context,
    RaceModel? race,
    String? raceType,
    String? title,
    bool includeRaceColumn = false,
    required List<RaceResultModel> results,
    required DateTime generatedAt,
  }) async {
    final chunks = <List<RaceResultModel>>[];
    var start = 0;
    while (start < results.length || chunks.isEmpty) {
      final size = chunks.isEmpty ? _firstPageRows : _pageRows;
      final end = start + size > results.length ? results.length : start + size;
      chunks.add(results.sublist(start, end));
      start = end;
    }

    // Decided once for the whole export, not per page chunk, so every page
    // has the same columns even when one page's rows all share a point.
    final columns = RaceResultsExportView.planColumns(results, race);

    final pages = <Uint8List>[];
    for (var i = 0; i < chunks.length; i++) {
      if (!context.mounted) {
        throw StateError('Export page closed before the PDF was built');
      }
      final png = await RepaintBoundaryExporter.captureWidget(
        RaceResultsExportView(
          race: race,
          raceType: raceType,
          title: title,
          includeRaceColumn: includeRaceColumn,
          columns: columns,
          showHeader: i == 0,
          showFooter: i == chunks.length - 1,
          totalResultsCount: results.length,
          results: chunks[i],
          generatedAt: generatedAt,
        ),
        context: context,
        width: _renderWidth,
      );
      if (png == null) {
        throw StateError('Race results page ${i + 1} failed to render');
      }
      pages.add(png);
    }
    // Decoding every page PNG and compressing it into the PDF is seconds of
    // pure CPU work (about 5s for 200 rows even on a desktop). On the UI
    // isolate that froze the app on large selections until the OS gave up
    // and the saved file came out empty, so it runs in a background isolate.
    final bytes = await compute(assemblePdf, pages);
    if (bytes.isEmpty) {
      throw StateError('Race results PDF came out empty');
    }
    return bytes;
  }

  /// Places each rendered page image on its own page, sized to the image, and
  /// serialises the document. Static so it can run in an isolate.
  @visibleForTesting
  static Future<Uint8List> assemblePdf(List<Uint8List> pngs) async {
    final doc = pw.Document();
    for (final png in pngs) {
      final image = pw.MemoryImage(png);
      final pageWidth = PdfPageFormat.a4.width;
      final pageHeight = pageWidth * image.height! / image.width!;
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pageWidth, pageHeight),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(image, fit: pw.BoxFit.fill),
        ),
      );
    }
    return doc.save();
  }
}
