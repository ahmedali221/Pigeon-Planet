import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscriptions/view/pages/my_subscription_page.dart';
import '../../model/pedigree_export_file_name.dart';
import '../../model/pedigree_report_background.dart';
import '../../model/pedigree_report_payload.dart';
import '../../model/pedigree_report_template.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import '../widgets/pedigree_background_sheet.dart';
import '../widgets/pedigree_certificate.dart' show CertificateOwner;
import '../widgets/pedigree_download_sheet.dart';
import 'pedigree_generated_certificates_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Requests the backend-rendered PDF for [template] (a real external
/// FastReport `pdf_id`, subscription-gated server-side) and displays the
/// returned bytes — no client-side rendering happens here anymore.
class PedigreeCertificatePreviewPage extends StatelessWidget {
  final PedigreeReportTemplate template;
  final int subjectBirdId;
  final int generationDepth;
  final CertificateOwner? owner;
  final String? birdImageUrl;
  final String exportKey;
  final Map<String, String> styleValues;

  /// Closes this page and reopens the colour / font / bold editing view of
  /// the tree page. Without it the editing controls would only be reachable
  /// on a bird's very first print (later prints skip the review step).
  final VoidCallback? onEditStyle;

  const PedigreeCertificatePreviewPage({
    super.key,
    required this.template,
    required this.subjectBirdId,
    required this.generationDepth,
    required this.owner,
    required this.birdImageUrl,
    required this.exportKey,
    this.styleValues = const {},
    this.onEditStyle,
  });

  void _runGenerate(PedigreeCertificateCubit cubit) {
    // The preview cubit starts without a style state of its own; once the
    // background sheet has been used it carries the current opacity, which
    // must win over the (older) value the tree page handed in.
    final opacity = cubit.state.styleValues[kPedigreeBackgroundOpacityKey];
    final effectiveStyle = {...styleValues};
    if (opacity == null) {
      effectiveStyle.remove(kPedigreeBackgroundOpacityKey);
    } else {
      effectiveStyle[kPedigreeBackgroundOpacityKey] = opacity;
    }
    cubit.generate(
      pdfId: template.pdfId,
      subjectBirdId: subjectBirdId,
      generationDepth: generationDepth,
      supportedGenerations: template.generations,
      owner: pedigreeOwnerPayload(owner),
      customization: pedigreeCustomizationPayload(birdImageUrl),
      templateName: template.displayTitle,
      styleValues: effectiveStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<PedigreeCertificateCubit>();
        // Seeds the opacity from what the tree page already loaded, then
        // loads the saved background image; the first render doesn't wait.
        cubit.bindSubject(birdId: subjectBirdId, initialValues: styleValues);
        _runGenerate(cubit);
        return cubit;
      },
      child: _PreviewView(
        template: template,
        subjectBirdId: subjectBirdId,
        exportKey: exportKey,
        onRetry: _runGenerate,
        onEditStyle: onEditStyle,
      ),
    );
  }
}

class _PreviewView extends StatelessWidget {
  final PedigreeReportTemplate template;
  final int subjectBirdId;
  final String exportKey;
  final ValueChanged<PedigreeCertificateCubit> onRetry;
  final VoidCallback? onEditStyle;

  const _PreviewView({
    required this.template,
    required this.subjectBirdId,
    required this.exportKey,
    required this.onRetry,
    this.onEditStyle,
  });

  void _openSubscription(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
    );
  }

  Future<void> _editBackground(BuildContext context) async {
    final cubit = context.read<PedigreeCertificateCubit>();
    final changed = await showPedigreeBackgroundSheet(context, cubit: cubit);
    if (changed) onRetry(cubit);
  }

  Future<void> _save(
    BuildContext context,
    Uint8List bytes,
    String fileName,
  ) async {
    final outcome = await PedigreeDownloadSheet.showSave(
      context,
      bytes: bytes,
      fileName: 'pedigree_$fileName',
    );
    if (outcome == null || !context.mounted) return;
    await _showSavedConfirmation(context);
  }

  Future<void> _share(BuildContext context, Uint8List bytes, String fileName) {
    return PedigreeDownloadSheet.showShare(
      context,
      bytes: bytes,
      fileName: 'pedigree_$fileName',
    );
  }

  Future<void> _showSavedConfirmation(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 40,
        ),
        title: Text(
          localizedText(ar: 'تم الحفظ بنجاح', en: 'Saved successfully'),
          textAlign: TextAlign.center,
        ),
        content: Text(
          localizedText(
            ar: 'تم حفظ شهادة النسب على جهازك.',
            en: 'The pedigree certificate has been saved to your device.',
          ),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(localizedText(ar: 'إغلاق', en: 'Close')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              if (!context.mounted) return;
              // Swap this preview page out for the certificate history list
              // (rather than pushing on top of it) so a back tap from there
              // lands on the bird's pedigree tree page, not back here.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PedigreeGeneratedCertificatesPage(birdId: subjectBirdId),
                ),
              );
            },
            child: Text(
              localizedText(
                ar: 'عرض الشهادات التي تم إنشاؤها',
                en: 'View generated certificates',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
      builder: (context, state) {
        final bytes = state.generatedBytes;
        final fileName = sanitizePedigreeExportFileName(
          exportKey,
          fallback: 'bird',
        );
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: template.displayTitle,
            showCartAction: false,
            actions: [
              if (onEditStyle != null)
                IconButton(
                  icon: const Icon(Icons.text_fields_rounded),
                  tooltip: localizedText(
                    ar: 'تنسيق الخط والألوان',
                    en: 'Font and colors',
                  ),
                  onPressed: state.generating
                      ? null
                      : () {
                          Navigator.pop(context);
                          onEditStyle!();
                        },
                ),
              IconButton(
                icon: const Icon(Icons.wallpaper_rounded),
                tooltip: localizedText(
                  ar: 'خلفية الشهادة',
                  en: 'Certificate background',
                ),
                onPressed: state.generating
                    ? null
                    : () => _editBackground(context),
              ),
            ],
          ),
          body: _buildBody(context, state, bytes, fileName),
          bottomNavigationBar: bytes == null
              ? null
              : _ActionBar(
                  onSave: () => _save(context, bytes, fileName),
                  onShare: () => _share(context, bytes, fileName),
                ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PedigreeCertificateState state,
    Uint8List? bytes,
    String fileName,
  ) {
    if (state.generating) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.generateError != null) {
      return _ErrorView(
        message: state.generateError!,
        onRetry: () => onRetry(context.read<PedigreeCertificateCubit>()),
        onSubscribe: () => _openSubscription(context),
      );
    }
    if (bytes == null) return const SizedBox.shrink();
    return PdfPreview(
      build: (format) async => bytes,
      pdfFileName: 'pedigree_$fileName.pdf',
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      allowPrinting: false,
      allowSharing: false,
      useActions: false,
      initialPageFormat: null,
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSubscribe;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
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
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(AppLocalizations.of(context).retry),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: onSubscribe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: Size.zero,
                  ),
                  child: Text(
                    localizedText(
                      ar: 'إدارة الاشتراك',
                      en: 'Manage subscription',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Save/share action row shown under the PDF preview. Each button opens its
/// own PDF-or-image format picker via [PedigreeDownloadSheet] — save writes
/// to disk/gallery, share hands the file to the native share sheet.
class _ActionBar extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onShare;

  const _ActionBar({required this.onSave, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.download_rounded, size: 20),
                label: Text(localizedText(ar: 'حفظ', en: 'Save')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onShare,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.share_rounded, size: 20),
                label: Text(localizedText(ar: 'مشاركة', en: 'Share')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
