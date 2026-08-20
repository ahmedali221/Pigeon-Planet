import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_report_template.dart';
import '../../model/pedigrees_repository.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Ungated, blank-data preview of one template (`POST
/// /pedigrees/templates/preview/`) — lets a customer see what a template
/// looks like before picking or subscribing to it. Not the real certificate:
/// no bird data (there's no bird context yet while building a subscription),
/// no subscription requirement. Self-contained rather than routed through
/// [PedigreeCertificateCubit] since that cubit's preview map needs a
/// subject bird and generation depth that don't exist at this call site.
class PedigreeTemplatePreviewPage extends StatefulWidget {
  final PedigreeReportTemplate template;

  const PedigreeTemplatePreviewPage({super.key, required this.template});

  @override
  State<PedigreeTemplatePreviewPage> createState() =>
      _PedigreeTemplatePreviewPageState();
}

class _PedigreeTemplatePreviewPageState
    extends State<PedigreeTemplatePreviewPage> {
  bool _loading = true;
  Uint8List? _bytes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final defaultGeneration = widget.template.generations.isNotEmpty
        ? widget.template.generations.first
        : 2;
    final result = await sl<PedigreesRepository>().previewReportTemplate(
      pdfId: widget.template.pdfId,
      generationDepth: defaultGeneration,
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _loading = false;
        _error = failure.message;
      }),
      (bytes) => setState(() {
        _loading = false;
        _bytes = bytes;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.template.title.isNotEmpty
        ? widget.template.title
        : widget.template.reportName;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: title, showCartAction: false),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppLocalizations.of(context).retry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final bytes = _bytes;
    if (bytes == null) return const SizedBox.shrink();
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.blueLight,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            localizedText(
              ar: 'معاينة ببيانات تجريبية — ليست الشهادة النهائية',
              en: 'Preview with sample data — not the final certificate',
            ),
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ),
        Expanded(
          child: PdfPreview(
            build: (format) async => bytes,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            allowSharing: false,
            useActions: false,
          ),
        ),
      ],
    );
  }
}
