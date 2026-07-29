import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_tree_model.dart';
import '../widgets/pedigree_certificate.dart';
import '../widgets/pedigree_title_color_picker.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

enum _ExportKind { image, pdf }

/// Shows the printable certificate exactly as it will be exported, and lets
/// the user recolor each card's title (independently, not per generation)
/// before sharing it as an image or PDF.
class PedigreeCertificatePreviewPage extends StatefulWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final int maxGeneration;
  final Map<String, Color>? initialTitleColors;

  const PedigreeCertificatePreviewPage({
    super.key,
    required this.tree,
    required this.treeKey,
    required this.owner,
    required this.birdImage,
    required this.maxGeneration,
    this.initialTitleColors,
  });

  @override
  State<PedigreeCertificatePreviewPage> createState() =>
      _PedigreeCertificatePreviewPageState();
}

class _PedigreeCertificatePreviewPageState
    extends State<PedigreeCertificatePreviewPage> {
  final _repaintKey = GlobalKey();
  late Map<String, Color> _titleColors;
  bool _exporting = false;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _titleColors = {
      for (final entry in widget.tree.nodes.entries)
        entry.key:
            widget.initialTitleColors?[entry.key] ??
            AppColors.pedigreeGenerationColor(entry.value.generation),
    };
  }

  Future<void> _pickColorForCard(String position) async {
    final generation = widget.tree.nodes[position]?.generation ?? 0;
    final current =
        _titleColors[position] ?? AppColors.pedigreeGenerationColor(generation);
    final chosen = await pickPedigreeTitleColor(context, current);
    if (chosen != null) setState(() => _titleColors[position] = chosen);
  }

  Future<void> _export(_ExportKind kind) async {
    if (_exporting) return;
    setState(() => _exporting = true);

    try {
      final imageBytes = await _captureImageBytes();
      if (imageBytes == null) throw Exception('capture failed');

      final exportKey = widget.tree.nodes['']?.ringNumber ?? widget.treeKey;
      final safeKey = exportKey.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_');
      final baseName =
          'pedigree_${safeKey}_${DateTime.now().millisecondsSinceEpoch}';

      if (kind == _ExportKind.image) {
        await _exportImage(imageBytes, baseName, exportKey);
      } else {
        await _exportPdf(imageBytes, baseName);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              kind == _ExportKind.image
                  ? AppLocalizations.of(context).fshlTsdyrAlswra
                  : AppLocalizations.of(context).fshlTsdyrMlf,
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
          _capturing = false;
        });
      }
    }
  }

  // Hides the on-card edit hint icon for the snapshot — it's a preview
  // affordance only and must never end up baked into the exported file.
  Future<Uint8List?> _captureImageBytes() async {
    setState(() => _capturing = true);
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _repaintKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final longestSide = math.max(boundary.size.width, boundary.size.height);
    final pixelRatio = math.min(2.0, 8000 / longestSide).clamp(1.0, 2.0);
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (mounted) setState(() => _capturing = false);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _exportImage(
    Uint8List imageBytes,
    String baseName,
    String exportKey,
  ) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$baseName.png');
    await file.writeAsBytes(imageBytes);
    final shareFile = XFile(file.path, mimeType: 'image/png');

    // Persist the export to the device's own gallery — the share sheet
    // below only hands the file to another app, it doesn't keep a copy on
    // the device itself.
    var savedToGallery = false;
    try {
      final hasAccess =
          await Gal.hasAccess(toAlbum: true) ||
          await Gal.requestAccess(toAlbum: true);
      if (hasAccess) {
        await Gal.putImageBytes(
          imageBytes,
          name: baseName,
          album: 'Pigeon Planet',
        );
        savedToGallery = true;
      }
    } catch (_) {
      savedToGallery = false;
    }

    if (!mounted) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [shareFile],
        text: AppLocalizations.of(context).shhadaNsb2(exportKey),
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            savedToGallery
                ? AppLocalizations.of(context).pedigreeImageSaved
                : AppLocalizations.of(context).pedigreeImageSaveFailed,
          ),
          backgroundColor: savedToGallery
              ? AppColors.success
              : AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _exportPdf(Uint8List imageBytes, String baseName) async {
    final pdfDoc = pw.Document();
    final pdfImage = pw.MemoryImage(imageBytes);
    // Always a single standard A4 page — the certificate image is scaled
    // down to fit inside it (never cropped or spread across more pages),
    // whatever the tree's actual aspect ratio.
    final pageFormat = PdfPageFormat(
      PdfPageFormat.a4.width,
      PdfPageFormat.a4.height,
      marginAll: 0,
    );
    pdfDoc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (_) => pw.Center(
          child: pw.Image(
            pdfImage,
            width: pageFormat.availableWidth,
            height: pageFormat.availableHeight,
            fit: pw.BoxFit.contain,
          ),
        ),
      ),
    );
    final pdfBytes = await pdfDoc.save();

    // Opens the OS "Save As" picker so the file lands wherever the user
    // chooses (Downloads, Files, a cloud provider) — unlike a silent save,
    // which on Android would land in an app-private folder the device's own
    // file manager can't even browse, this is guaranteed to be visible.
    final savedPath = await FileSaver.instance.saveAs(
      name: baseName,
      bytes: pdfBytes,
      ext: 'pdf',
      mimeType: MimeType.pdf,
    );

    if (mounted && savedPath != null && savedPath.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).pedigreePdfSaved),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: localizedText(ar: 'معاينة الشهادة', en: 'Certificate Preview'),
        showCartAction: false,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              localizedText(
                ar: 'اضغط على عنوان أي بطاقة (✏️) لتغيير لونها',
                en: 'Tap a card\'s title (✏️) to change its color',
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: InteractiveViewer(
              constrained: false,
              alignment: Alignment.topLeft,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              minScale: 0.3,
              maxScale: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: RepaintBoundary(
                  key: _repaintKey,
                  child: PedigreeCertificate(
                    tree: widget.tree,
                    treeKey: widget.treeKey,
                    owner: widget.owner,
                    birdImage: widget.birdImage,
                    maxGeneration: widget.maxGeneration,
                    titleColors: _titleColors,
                    onTitleTap: _pickColorForCard,
                    showEditHint: !_capturing,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _exporting ? null : () => _export(_ExportKind.image),
                icon: const Icon(Icons.image_rounded),
                label: Text(AppLocalizations.of(context).migratedText134),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _exporting ? null : () => _export(_ExportKind.pdf),
                icon: _exporting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_rounded),
                label: Text(AppLocalizations.of(context).migratedText135),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

