import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_certificate_template.dart';
import '../../model/pedigree_export_file_name.dart';
import '../../model/pedigree_tree_model.dart';
import '../widgets/pedigree_certificate.dart';
import '../widgets/pedigree_title_color_picker.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

enum _ExportKind { image, pdf }

/// Shows the printable certificate exactly as it will be exported, and lets
/// the user recolor each card's title (independently, not per generation)
/// before sharing it as an image or PDF. Recoloring is only offered for
/// templates whose [PedigreeCertificateTemplateX.supportsTitleColorCustomization]
/// is true — the other templates have a fixed color identity by design.
class PedigreeCertificatePreviewPage extends StatefulWidget {
  final PedigreeCertificateTemplate template;
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final int maxGeneration;
  final Map<String, Color>? initialTitleColors;

  const PedigreeCertificatePreviewPage({
    super.key,
    required this.template,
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

    final exportKey = widget.tree.nodes['']?.ringNumber ?? widget.treeKey;
    final safeKey = sanitizePedigreeExportFileName(exportKey, fallback: 'bird');
    final defaultBaseName =
        'pedigree_${safeKey}_${DateTime.now().millisecondsSinceEpoch}';
    final baseName = await showDialog<String>(
      context: context,
      builder: (_) =>
          _PedigreeExportDialog(kind: kind, initialBaseName: defaultBaseName),
    );
    if (baseName == null || !mounted) return;

    setState(() => _exporting = true);

    try {
      final imageBytes = await _captureImageBytes();
      if (imageBytes == null) throw Exception('capture failed');

      if (kind == _ExportKind.image) {
        await _openSystemExportSheet(
          bytes: imageBytes,
          baseName: baseName,
          extension: 'png',
          mimeType: 'image/png',
          exportKey: exportKey,
        );
      } else {
        final pdfBytes = await _buildPdf(imageBytes);
        await _openSystemExportSheet(
          bytes: pdfBytes,
          baseName: baseName,
          extension: 'pdf',
          mimeType: 'application/pdf',
          exportKey: exportKey,
        );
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

  Future<Uint8List> _buildPdf(Uint8List imageBytes) async {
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
    return pdfDoc.save();
  }

  /// Opens one native sheet containing file-saving destinations and all
  /// installed apps that accept the generated file type.
  Future<void> _openSystemExportSheet({
    required Uint8List bytes,
    required String baseName,
    required String extension,
    required String mimeType,
    required String exportKey,
  }) async {
    final fileName = '$baseName.$extension';
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    if (!mounted) return;
    final shareTitle = AppLocalizations.of(context).shhadaNsb2(exportKey);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        text: shareTitle,
        title: shareTitle,
        subject: shareTitle,
        sharePositionOrigin: _sharePositionOrigin(),
      ),
    );
  }

  Rect? _sharePositionOrigin() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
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
          if (widget.template.supportsTitleColorCustomization) ...[
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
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
          ],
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
                    template: widget.template,
                    tree: widget.tree,
                    treeKey: widget.treeKey,
                    owner: widget.owner,
                    birdImage: widget.birdImage,
                    maxGeneration: widget.maxGeneration,
                    titleColors: _titleColors,
                    onTitleTap: widget.template.supportsTitleColorCustomization
                        ? _pickColorForCard
                        : null,
                    showEditHint:
                        !_capturing &&
                        widget.template.supportsTitleColorCustomization,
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

class _PedigreeExportDialog extends StatefulWidget {
  const _PedigreeExportDialog({
    required this.kind,
    required this.initialBaseName,
  });

  final _ExportKind kind;
  final String initialBaseName;

  @override
  State<_PedigreeExportDialog> createState() => _PedigreeExportDialogState();
}

class _PedigreeExportDialogState extends State<_PedigreeExportDialog> {
  late final TextEditingController _fileNameController;
  bool _showFileNameError = false;

  String get _extension => widget.kind == _ExportKind.image ? '.png' : '.pdf';

  @override
  void initState() {
    super.initState();
    _fileNameController = TextEditingController(text: widget.initialBaseName);
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_fileNameController.text.trim().isEmpty) {
      setState(() => _showFileNameError = true);
      return;
    }

    Navigator.of(context).pop(
      sanitizePedigreeExportFileName(
        _fileNameController.text,
        fallback: widget.initialBaseName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.kind == _ExportKind.image
            ? l.pedigreeExportImageTitle
            : l.pedigreeExportPdfTitle,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _fileNameController,
              autofocus: true,
              maxLength: 100,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.deny(
                  RegExp(r'[<>:"/\\|?*\x00-\x1F]'),
                ),
              ],
              decoration: InputDecoration(
                labelText: l.pedigreeExportFileNameLabel,
                suffixText: _extension,
                errorText: _showFileNameError
                    ? l.pedigreeExportFileNameRequiredError
                    : null,
              ),
              onChanged: (_) {
                if (_showFileNameError) {
                  setState(() => _showFileNameError = false);
                }
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            Text(
              l.pedigreeExportShareHint,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.save_alt_rounded),
          label: Text(l.save),
        ),
      ],
    );
  }
}
