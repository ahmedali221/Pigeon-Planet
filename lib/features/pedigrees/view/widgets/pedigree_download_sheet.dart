import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_export_file_name.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

enum _ShareFormat { pdf, png }

/// Which action succeeded and closed the flow.
enum PedigreeDownloadOutcome { pdf, image, share }

/// Save/share flow for a generated pedigree certificate: pick a format
/// (PDF or image), name the file, then either write it to disk / the
/// gallery or hand it to the native share sheet.
class PedigreeDownloadSheet {
  /// Resolves to [PedigreeDownloadOutcome.pdf] or `.image` once the file is
  /// written to disk (PDF) or the gallery (image), or `null` if the user
  /// cancelled or the action failed.
  static Future<PedigreeDownloadOutcome?> showSave(
    BuildContext context, {
    required Uint8List bytes,
    required String fileName,
  }) {
    return _run(context, bytes: bytes, fileName: fileName, isShare: false);
  }

  /// Resolves to [PedigreeDownloadOutcome.share] once the native share
  /// sheet has been handed the file, or `null` if cancelled/failed.
  static Future<PedigreeDownloadOutcome?> showShare(
    BuildContext context, {
    required Uint8List bytes,
    required String fileName,
  }) {
    return _run(context, bytes: bytes, fileName: fileName, isShare: true);
  }

  static Future<PedigreeDownloadOutcome?> _run(
    BuildContext context, {
    required Uint8List bytes,
    required String fileName,
    required bool isShare,
  }) async {
    final format = await showModalBottomSheet<_ShareFormat>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _FormatChoiceSheet(isShare: isShare),
    );
    if (format == null || !context.mounted) return null;

    final chosenName = await showDialog<String>(
      context: context,
      builder: (_) => _FileNameDialog(initialValue: fileName),
    );
    if (chosenName == null || !context.mounted) return null;
    final safeName = sanitizePedigreeExportFileName(
      chosenName,
      fallback: fileName,
    );

    _showBusyDialog(context);
    final error = isShare
        ? await _share(bytes: bytes, fileName: safeName, format: format)
        : await _save(bytes: bytes, fileName: safeName, format: format);
    if (!context.mounted) return null;
    Navigator.of(context, rootNavigator: true).pop();

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
      return null;
    }

    if (isShare) return PedigreeDownloadOutcome.share;
    return format == _ShareFormat.pdf
        ? PedigreeDownloadOutcome.pdf
        : PedigreeDownloadOutcome.image;
  }

  static void _showBusyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  static Future<String?> _save({
    required Uint8List bytes,
    required String fileName,
    required _ShareFormat format,
  }) async {
    try {
      if (format == _ShareFormat.pdf) {
        final dir = await getApplicationDocumentsDirectory();
        final certificatesDir = Directory('${dir.path}/pedigree_certificates');
        if (!certificatesDir.existsSync()) {
          certificatesDir.createSync(recursive: true);
        }
        final file = File('${certificatesDir.path}/$fileName.pdf');
        await file.writeAsBytes(bytes, flush: true);
        return null;
      }

      final granted = await Gal.requestAccess(toAlbum: true);
      if (!granted) {
        return localizedText(
          ar: 'يرجى منح صلاحية الوصول إلى المعرض لحفظ الصورة.',
          en: 'Please grant gallery access to save the image.',
        );
      }
      final pages = await Printing.raster(bytes, dpi: 200).toList();
      for (var i = 0; i < pages.length; i++) {
        final name = pages.length > 1 ? '${fileName}_${i + 1}' : fileName;
        final png = await pages[i].toPng();
        await Gal.putImageBytes(png, name: name, album: 'Pigeon Planet');
      }
      return null;
    } catch (_) {
      return format == _ShareFormat.pdf
          ? localizedText(
              ar: 'تعذر حفظ ملف PDF، حاول مرة أخرى',
              en: 'Could not save the PDF, please try again',
            )
          : localizedText(
              ar: 'تعذر حفظ الصورة، حاول مرة أخرى',
              en: 'Could not save the image, please try again',
            );
    }
  }

  static Future<String?> _share({
    required Uint8List bytes,
    required String fileName,
    required _ShareFormat format,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (format == _ShareFormat.pdf) {
        final file = File('${tempDir.path}/$fileName.pdf');
        await file.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile(file.path, mimeType: 'application/pdf', name: '$fileName.pdf'),
            ],
          ),
        );
      } else {
        final pages = await Printing.raster(bytes, dpi: 200).toList();
        final files = <XFile>[];
        for (var i = 0; i < pages.length; i++) {
          final name = pages.length > 1 ? '${fileName}_${i + 1}' : fileName;
          final png = await pages[i].toPng();
          final file = File('${tempDir.path}/$name.png');
          await file.writeAsBytes(png, flush: true);
          files.add(XFile(file.path, mimeType: 'image/png', name: '$name.png'));
        }
        await SharePlus.instance.share(ShareParams(files: files));
      }
      return null;
    } catch (_) {
      return localizedText(
        ar: 'تعذر مشاركة الشهادة، حاول مرة أخرى',
        en: 'Could not share the certificate, please try again',
      );
    }
  }
}

/// Asks which file format to save/share before the rename dialog + actual
/// action run — laid out the same way as `FileSourceSheet` (the pedigree
/// scan upload source picker): drag handle, title, then icon-tile rows.
class _FormatChoiceSheet extends StatelessWidget {
  final bool isShare;

  const _FormatChoiceSheet({required this.isShare});

  @override
  Widget build(BuildContext context) {
    final title = isShare
        ? localizedText(ar: 'مشاركة كـ...', en: 'Share as...')
        : localizedText(ar: 'حفظ كـ...', en: 'Save as...');
    final pdfLabel = isShare
        ? localizedText(ar: 'مشاركة كملف PDF', en: 'Share as PDF')
        : localizedText(ar: 'حفظ كملف PDF', en: 'Save as PDF');
    final imageLabel = isShare
        ? localizedText(ar: 'مشاركة كصورة PNG', en: 'Share as PNG')
        : localizedText(ar: 'حفظ كصورة', en: 'Save as image');
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _FormatOptionTile(
            icon: Icons.picture_as_pdf_rounded,
            label: pdfLabel,
            onTap: () => Navigator.pop(context, _ShareFormat.pdf),
          ),
          const Divider(height: 1, indent: 56),
          _FormatOptionTile(
            icon: Icons.image_outlined,
            label: imageLabel,
            onTap: () => Navigator.pop(context, _ShareFormat.png),
          ),
        ],
      ),
    );
  }
}

class _FormatOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FormatOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

/// Its own [StatefulWidget] so the [TextEditingController] is created in
/// `initState` and disposed in `dispose` — i.e. only once this dialog is
/// actually unmounted, after its exit transition finishes. Disposing it
/// manually right after `showDialog` resolves (the pop happens before the
/// closing animation completes) crashes with "TextEditingController used
/// after being disposed" because the still-animating-out dialog tree
/// rebuilds one more time with a reference to the now-dead controller.
class _FileNameDialog extends StatefulWidget {
  final String initialValue;

  const _FileNameDialog({required this.initialValue});

  @override
  State<_FileNameDialog> createState() => _FileNameDialogState();
}

class _FileNameDialogState extends State<_FileNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(ar: 'اسم الملف', en: 'File name')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textAlign: TextAlign.start,
        decoration: InputDecoration(
          hintText: localizedText(ar: 'أدخل اسم الملف', en: 'Enter a file name'),
        ),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(localizedText(ar: 'متابعة', en: 'Continue')),
        ),
      ],
    );
  }
}
