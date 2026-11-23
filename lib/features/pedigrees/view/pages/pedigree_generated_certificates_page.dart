import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_export_file_name.dart';
import '../../model/pedigree_generated_certificate_model.dart';
import '../../model/pedigrees_repository.dart';
import '../widgets/pedigree_download_sheet.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// History of certificates previously generated for one bird
/// (`GET /pedigrees/generated/?bird_id=`). Metadata only — no PDF is stored
/// server-side, so each card re-renders its certificate on demand via
/// [PedigreesRepository.replayCertificate] (free — reuses the owner/style it
/// was originally generated with, no quota charge).
class PedigreeGeneratedCertificatesPage extends StatefulWidget {
  final int birdId;

  const PedigreeGeneratedCertificatesPage({super.key, required this.birdId});

  @override
  State<PedigreeGeneratedCertificatesPage> createState() =>
      _PedigreeGeneratedCertificatesPageState();
}

class _PedigreeGeneratedCertificatesPageState
    extends State<PedigreeGeneratedCertificatesPage> {
  late Future<List<PedigreeGeneratedCertificateModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<PedigreeGeneratedCertificateModel>> _load() async {
    final result = await sl<PedigreesRepository>().fetchGeneratedCertificates(
      birdId: widget.birdId,
    );
    return result.fold((failure) => throw failure, (list) => list);
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: localizedText(
          ar: 'الشهادات التي تم إنشاؤها',
          en: 'Generated certificates',
        ),
        showCartAction: false,
      ),
      body: FutureBuilder<List<PedigreeGeneratedCertificateModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorState(onRetry: _retry);
          }
          final certificates = snapshot.data ?? const [];
          if (certificates.isEmpty) {
            return const _EmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: certificates.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CertificateCard(certificate: certificates[index]),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 48,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 12),
            Text(
              localizedText(
                ar: 'لم يتم إنشاء أي شهادة لهذا الطائر بعد',
                en: 'No certificates have been generated for this bird yet',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              l.errorOccurred,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificateCard extends StatefulWidget {
  final PedigreeGeneratedCertificateModel certificate;
  const _CertificateCard({required this.certificate});

  @override
  State<_CertificateCard> createState() => _CertificateCardState();
}

class _CertificateCardState extends State<_CertificateCard> {
  bool _loading = false;

  String _formattedDate(DateTime? date) {
    if (date == null) return '—';
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<Uint8List?> _replay() async {
    setState(() => _loading = true);
    final result = await sl<PedigreesRepository>().replayCertificate(
      birdId: widget.certificate.birdId,
      certificateId: widget.certificate.id,
    );
    if (!mounted) return null;
    setState(() => _loading = false);
    return result.fold((failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppColors.error,
        ),
      );
      return null;
    }, (bytes) => bytes);
  }

  String get _fileName => sanitizePedigreeExportFileName(
    widget.certificate.templateName,
    fallback: 'bird_${widget.certificate.birdId}',
  );

  Future<void> _save() async {
    final bytes = await _replay();
    if (bytes == null || !mounted) return;
    await PedigreeDownloadSheet.showSave(
      context,
      bytes: bytes,
      fileName: 'pedigree_$_fileName',
    );
  }

  Future<void> _share() async {
    final bytes = await _replay();
    if (bytes == null || !mounted) return;
    await PedigreeDownloadSheet.showShare(
      context,
      bytes: bytes,
      fileName: 'pedigree_$_fileName',
    );
  }

  @override
  Widget build(BuildContext context) {
    final certificate = widget.certificate;
    final title = certificate.templateName.isNotEmpty
        ? certificate.templateName
        : localizedText(
            ar: 'قالب رقم ${certificate.pdfId}',
            en: 'Template #${certificate.pdfId}',
          );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formattedDate(certificate.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  localizedText(
                    ar: 'عمق الأجيال: ${certificate.generationDepth}',
                    en: 'Generation depth: ${certificate.generationDepth}',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else ...[
            IconButton(
              onPressed: _save,
              icon: const Icon(Icons.download_rounded),
              color: AppColors.primary,
              tooltip: localizedText(ar: 'حفظ', en: 'Save'),
            ),
            IconButton(
              onPressed: _share,
              icon: const Icon(Icons.share_rounded),
              color: AppColors.primary,
              tooltip: localizedText(ar: 'مشاركة', en: 'Share'),
            ),
          ],
        ],
      ),
    );
  }
}
