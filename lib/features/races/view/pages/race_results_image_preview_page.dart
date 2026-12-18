import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/utils/file_bytes_exporter.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';

/// Shows the already-captured race-results image for review before the user
/// commits to saving or sharing it — capture happened before this page
/// opened (bytes are final here), this is purely a preview + confirm step,
/// mirroring [RaceResultsPdfPreviewPage]'s flow.
class RaceResultsImagePreviewPage extends StatefulWidget {
  const RaceResultsImagePreviewPage({
    super.key,
    required this.bytes,
    required this.fileName,
  });

  final Uint8List bytes;
  final String fileName;

  @override
  State<RaceResultsImagePreviewPage> createState() =>
      _RaceResultsImagePreviewPageState();
}

class _RaceResultsImagePreviewPageState
    extends State<RaceResultsImagePreviewPage> {
  bool _busy = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final saved = await FileBytesExporter.saveAs(
        widget.bytes,
        suggestedFileName: widget.fileName,
        extension: 'png',
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.saveSuccess : l10n.saveCancelled),
          backgroundColor: saved ? Colors.green : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await FileBytesExporter.share(
        widget.bytes,
        fileName: widget.fileName,
        extension: 'png',
        mimeType: 'image/png',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: localizedText(
          ar: 'معاينة قبل الحفظ',
          en: 'Preview before saving',
        ),
      ),
      body: InteractiveViewer(
        maxScale: 4,
        child: Center(child: Image.memory(widget.bytes)),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(AppLocalizations.of(context).tnzylKswra),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _share,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 20),
                  label: Text(AppLocalizations.of(context).share),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
