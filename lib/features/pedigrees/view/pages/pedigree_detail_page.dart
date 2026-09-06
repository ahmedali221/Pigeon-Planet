import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/di/injection.dart';
import '../../model/pedigree_document_model.dart';
import '../../viewmodel/pedigree_box_mapper.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../../viewmodel/pedigrees_bloc.dart';
import '../../viewmodel/pedigrees_event.dart';
import '../../viewmodel/pedigrees_state.dart';
import '../widgets/pedigree_certificate_viewer.dart';
import '../widgets/pedigree_tree_canvas.dart';
import 'pedigree_review_editor_page.dart';
import 'pedigree_tree_page.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PedigreeDetailPage extends StatefulWidget {
  final PedigreeDocumentModel document;
  final bool isReadOnly;

  const PedigreeDetailPage({
    super.key,
    required this.document,
    this.isReadOnly = false,
  });

  @override
  State<PedigreeDetailPage> createState() => _PedigreeDetailPageState();
}

class _PedigreeDetailPageState extends State<PedigreeDetailPage> {
  late final TextEditingController _ringCtrl;
  late final TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    _ringCtrl = TextEditingController(
      text:
          widget.document.reviewedBirdRingNumber ??
          widget.document.extractedBirdRingNumber ??
          '',
    );
    _descCtrl = TextEditingController(
      text:
          widget.document.reviewedDescription ??
          widget.document.extractedDescription ??
          '',
    );
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // The simple ring+description review form (below) only ever persists the
  // *subject* bird (`path: ''`) — every ancestor box shown in the "extracted
  // OCR data" card above is display-only until it's actually confirmed/mapped
  // through the full box-mapping review editor. So: check the real tree first
  // — if ancestors already exist (a prior full review already ran), skip
  // straight to the tree's own print flow (generation count → template →
  // PDF) instead of re-asking the user to redo gender/box mapping they
  // already finished once. Only fall back to the editor when the tree really
  // is subject-only.
  Future<void> _openTreeOrEditor(
    BuildContext context,
    PedigreeDocumentModel doc,
  ) async {
    final treeKey = (doc.reviewedBirdRingNumber ?? '').trim();
    final treeCubit = sl<PedigreeTreeCubit>();
    await treeCubit.load();
    final hasAncestors = (treeCubit.state.trees[treeKey]?.nodes.length ?? 0) > 1;
    if (!context.mounted) return;

    if (hasAncestors && treeKey.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: treeCubit,
            child: PedigreeTreePage(treeKey: treeKey),
          ),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PedigreesBloc>(),
          child: PedigreeReviewEditorPage(document: doc),
        ),
      ),
    );
  }

  void _submit(BuildContext context, PedigreeDocumentModel doc) {
    final ring = _ringCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (ring.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).enterRingNumber),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    context.read<PedigreesBloc>().add(
      PedigreeReviewSubmitted(
        documentId: doc.id,
        ringNumber: ring,
        description: desc,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PedigreesBloc, PedigreesState>(
      listenWhen: (prev, curr) =>
          curr.status == PedigreesStatus.loaded &&
          prev.status == PedigreesStatus.reviewing,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).reviewSuccess),
            backgroundColor: AppColors.success,
          ),
        );
      },
      builder: (context, state) {
        // Use the live document from state if available, else fall back to initial.
        final doc =
            (state.selectedDocument?.id == widget.document.id
                ? state.selectedDocument
                : null) ??
            widget.document;

        final isReviewing = state.status == PedigreesStatus.reviewing;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: AppLocalizations.of(context).shhadaNsb(doc.id),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusCard(doc: doc),
                SizedBox(height: 16),
                if (doc.isReviewed) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _openTreeOrEditor(context, doc),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(
                        localizedText(
                          ar: 'عرض الشجرة وتوليد شهادة PDF',
                          en: 'View tree & generate PDF certificate',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
                if ((doc.previewUrl ?? doc.fileUrl) != null) ...[
                  _FilePreviewCard(
                    previewUrl: doc.previewUrl,
                    fileUrl: doc.fileUrl,
                  ),
                  SizedBox(height: 16),
                ],
                _ExtractedTreeCard(doc: doc),
                SizedBox(height: 16),
                if (!widget.isReadOnly && !doc.isReviewed) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<PedigreesBloc>(),
                            child: PedigreeReviewEditorPage(document: doc),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.account_tree_rounded, size: 18),
                      label: Text(
                        localizedText(ar: 'مراجعة وتعديل', en: 'Review & Edit'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ] else if (!widget.isReadOnly && doc.isReviewed) ...[
                  _ReviewForm(
                    ringCtrl: _ringCtrl,
                    descCtrl: _descCtrl,
                    isReviewing: isReviewing,
                    isReviewed: doc.isReviewed,
                    onSubmit: () => _submit(context, doc),
                  ),
                ],
                if (state.status == PedigreesStatus.error &&
                    state.errorMessage != null) ...[
                  SizedBox(height: 12),
                  _ErrorBanner(message: state.errorMessage!),
                ],
                SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Status card ───────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final PedigreeDocumentModel doc;
  const _StatusCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    final (icon, label, color, desc) = switch (doc.status) {
      'reviewed' => (
        Icons.check_circle_rounded,
        AppLocalizations.of(context).tmtAlmrajaa,
        AppColors.success,
        AppLocalizations.of(context).save2,
      ),
      'processed' => (
        Icons.auto_awesome_rounded,
        AppLocalizations.of(context).tmtAlmaalja,
        AppColors.blue,
        AppLocalizations.of(context).tmAstkhrajAlbyanatRajahaAdnah,
      ),
      'failed' => (
        Icons.warning_amber_rounded,
        AppLocalizations.of(context).fshlAltarfAltlqayy,
        AppColors.orange,
        AppLocalizations.of(context).lmYtmAltarfTlqayyaYmknk,
      ),
      _ => (
        Icons.upload_rounded,
        AppLocalizations.of(context).mrfwa,
        AppColors.textSecondary,
        AppLocalizations.of(context).jaryMaaljaAlmlf,
      ),
    };

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── File preview ──────────────────────────────────────────────────────────────

class _FilePreviewCard extends StatelessWidget {
  final String? previewUrl;
  final String? fileUrl;
  const _FilePreviewCard({required this.previewUrl, required this.fileUrl});

  bool get _isPdf => (fileUrl ?? '').toLowerCase().endsWith('.pdf');

  @override
  Widget build(BuildContext context) {
    // A PDF only gets a renderable preview once the backend rasterizes it
    // into previewUrl; without that there's nothing to display or zoom into.
    final imageUrl = previewUrl ?? (_isPdf ? null : fileUrl);

    return Container(
      width: double.infinity,
      height: 320,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: imageUrl == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.error,
                    size: 48,
                  ),
                  SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context).pdfFile,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          // Same zoomable viewer (pinch, double-tap, +/- controls) as the
          // review editor's certificate panel, for a consistent zoom feel.
          : PedigreeCertificateViewer(imageUrl: imageUrl, isPdf: _isPdf),
    );
  }
}

// ── Extracted tree preview ─────────────────────────────────────────────────────

/// Read-only tree preview of what OCR extracted, laid out exactly like the
/// editable tree canvas on the Review & Edit page (and the final saved
/// pedigree tree) — generation columns left→right, father-branch above
/// mother-branch — instead of a flat list of detected entries.
class _ExtractedTreeCard extends StatelessWidget {
  final PedigreeDocumentModel doc;
  const _ExtractedTreeCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final boxes = PedigreeBox.parseAll(doc.extractedBoxes);
    final mapping = PedigreeBoxMapper.mapToPositions(boxes);
    final maxGen = boxes.isEmpty
        ? 0
        : PedigreeBoxMapper.maxAssignedGeneration(mapping);
    final nodes = {
      for (final entry in mapping.entries)
        entry.key: PedigreeTreeCanvasNode(
          ringNumber: entry.value.ringGuess,
          name: entry.value.nameGuess.trim().isEmpty
              ? null
              : entry.value.nameGuess.trim(),
          description: entry.value.descriptionGuess.trim().isEmpty
              ? null
              : entry.value.descriptionGuess.trim(),
          isLinked: true,
          hasError: entry.value.ocrError != null,
        ),
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l.migratedText127,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (boxes.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                l.migratedText128,
                style: TextStyle(fontSize: 12, color: AppColors.textHint),
              ),
            )
          else
            SizedBox(
              height: 400,
              child: PedigreeTreeCanvas(
                nodes: nodes,
                maxGen: maxGen,
                showEmptyPlaceholders: false,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Review form ───────────────────────────────────────────────────────────────

class _ReviewForm extends StatelessWidget {
  final TextEditingController ringCtrl;
  final TextEditingController descCtrl;
  final bool isReviewing;
  final bool isReviewed;
  final VoidCallback onSubmit;

  const _ReviewForm({
    required this.ringCtrl,
    required this.descCtrl,
    required this.isReviewing,
    required this.isReviewed,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: AppColors.purple, size: 20),
              SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).migratedText129,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              if (isReviewed) ...[
                SizedBox(width: 8),
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 16,
                ),
              ],
            ],
          ),
          SizedBox(height: 16),
          TextField(
            controller: ringCtrl,
            textAlign: TextAlign.start,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).pedigreeRingLabel,
              hintText: AppLocalizations.of(context).pedigreeRingHint,
              filled: true,
              fillColor: AppColors.inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.tag_rounded, color: AppColors.purple),
            ),
          ),
          SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            textAlign: TextAlign.start,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).description,
              hintText: AppLocalizations.of(context).pedigreeDescHint,
              filled: true,
              fillColor: AppColors.inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(Icons.notes_rounded, color: AppColors.purple),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isReviewing ? null : onSubmit,
              icon: isReviewing
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.save_rounded, size: 18),
              label: Text(
                isReviewing
                    ? AppLocalizations.of(context).save3
                    : AppLocalizations.of(context).save4,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
