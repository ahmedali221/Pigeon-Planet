import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/file_source_sheet.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscriptions/model/add_on_model.dart';
import '../../../subscriptions/services/addon_access.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../../model/datasources/pedigrees_remote_datasource.dart';
import '../../model/pedigree_document_model.dart';
import '../../viewmodel/pedigrees_bloc.dart';
import '../../viewmodel/pedigrees_event.dart';
import '../../viewmodel/pedigrees_state.dart';
import '../widgets/pedigree_status_badge.dart';
import 'my_birds_page.dart';
import 'pedigree_detail_page.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PedigreesPage extends StatelessWidget {
  final int? initialBirdId;
  // true when the current user does NOT own this bird (customer viewing seller's bird)
  final bool isReadOnly;
  // Skip the "no birdId → bottom-nav tab root" special case below and show the
  // certificate list/upload view directly, scoped to no particular bird (the
  // document is created unlinked; OCR + manual review still identify it).
  final bool documentsOnly;

  const PedigreesPage({
    super.key,
    this.initialBirdId,
    this.isReadOnly = false,
    this.documentsOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    // Bottom-nav tab (no birdId) — the profile's pedigree birds list + tree.
    if (initialBirdId == null && !documentsOnly) {
      return const MyBirdsPage();
    }

    // birdId-scoped (or bird-less documentsOnly) view — per-bird API documents
    // + local tree cubit.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<PedigreesBloc>()
                ..add(PedigreesListRequested(birdId: initialBirdId)),
        ),
        BlocProvider.value(value: sl<PedigreeTreeCubit>()),
      ],
      child: _PedigreesView(isReadOnly: isReadOnly, birdId: initialBirdId),
    );
  }
}

// ── Bird-scoped or owner pedigree list view ───────────────────────────────────

class _PedigreesView extends StatefulWidget {
  final bool isReadOnly;
  final int? birdId;
  const _PedigreesView({this.isReadOnly = false, this.birdId});

  @override
  State<_PedigreesView> createState() => _PedigreesViewState();
}

class _PedigreesViewState extends State<_PedigreesView> {
  // Whether the full-screen "Scanning Pedigree…" overlay is currently shown.
  bool _scanningOpen = false;

  // AI-scan is unlocked by EITHER the `ai_scan` subscription add-on OR an
  // active free-scan credit (e.g. a Lucky Wheel/welcome-prize win) — both
  // gates are re-checked live, server-side, every time the upload button is
  // pressed (never cached), so a credit claimed seconds ago is honored
  // immediately. Mirrors PedigreeDocumentService.upload_and_process's/
  // has_ai_scan_access's combined guard; only falls through to the add-on
  // request dialog when neither gate currently passes.
  Future<bool> _hasAiScanAccess(BuildContext context) async {
    try {
      if (await sl<PedigreesRemoteDataSource>().hasAiScanAccess()) return true;
    } catch (_) {
      // Network/parsing hiccup while checking — don't block the flow on it;
      // the backend still enforces the real gate on upload either way.
      return true;
    }
    if (!context.mounted) return false;

    try {
      return await ensureAddonAccess(
        context,
        addOnCode: AddOnCodes.aiScan,
        bodyAr:
            'مسح شهادات النسب بالذكاء الاصطناعي غير مفعّل في اشتراكك الحالي. '
            'يمكنك طلب هذه الإضافة.',
        bodyEn:
            'AI pedigree-scan is not included in your current subscription. '
            'You can request this add-on.',
      );
    } catch (_) {
      return true;
    }
  }

  // Offers three sources (browse files/storage, gallery, take a photo) via the
  // shared sheet; documents may be images or PDF. Uploads the pick as a
  // pedigree document, which the backend scans with AI.
  Future<void> _pickAndUpload(BuildContext context) async {
    final hasAccess = await _hasAiScanAccess(context);
    if (!context.mounted) return;
    if (!hasAccess) return;

    final bloc = context.read<PedigreesBloc>();
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    );
    final path = file?.path;
    if (path == null) return;
    bloc.add(PedigreeUploadRequested(XFile(path), birdId: widget.birdId));
  }

  void _showScanning() {
    if (_scanningOpen) return;
    _scanningOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const _PedigreeScanningOverlay(),
    ).then((_) => _scanningOpen = false);
  }

  void _dismissScanning() {
    if (!_scanningOpen) return;
    _scanningOpen = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PedigreesBloc, PedigreesState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == PedigreesStatus.uploading) {
          _showScanning();
          return;
        }
        _dismissScanning();
        if (state.status == PedigreesStatus.loaded &&
            state.selectedDocument != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<PedigreesBloc>(),
                child: PedigreeDetailPage(document: state.selectedDocument!),
              ),
            ),
          );
        } else if (state.status == PedigreesStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isReadOnly = widget.isReadOnly;
        final isUploading = state.status == PedigreesStatus.uploading;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: AppLocalizations.of(context).shhadatAlnsb),
          floatingActionButton: isReadOnly
              ? null
              : FloatingActionButton.extended(
                  onPressed: isUploading ? null : () => _pickAndUpload(context),
                  backgroundColor: AppColors.primary,
                  icon: isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.upload_file_rounded,
                          color: Colors.white,
                        ),
                  label: Text(
                    isUploading
                        ? AppLocalizations.of(context).uploadingLabel
                        : AppLocalizations.of(context).uploadPedigreeDocument,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
          body: _Body(
            state: state,
            isReadOnly: isReadOnly,
            birdId: widget.birdId,
          ),
        );
      },
    );
  }
}

// Full-screen "Scanning Pedigree…" overlay shown while the upload + AI OCR
// runs. Blocks back-dismissal so the scan can finish.
class _PedigreeScanningOverlay extends StatelessWidget {
  const _PedigreeScanningOverlay();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog.fullscreen(
        backgroundColor: AppColors.pageBackground,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: AppColors.purpleLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.purple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  localizedText(
                    ar: 'جارٍ مسح شهادة النسب…',
                    en: 'Scanning Pedigree…',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  localizedText(
                    ar: 'يقوم الذكاء الاصطناعي باستخراج بيانات النسب…',
                    en: 'AI is extracting pedigree information…',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final PedigreesState state;
  final bool isReadOnly;
  final int? birdId;
  const _Body({
    required this.state,
    required this.isReadOnly,
    required this.birdId,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == PedigreesStatus.loading && state.documents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == PedigreesStatus.error && state.documents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ??
                    AppLocalizations.of(context).errorOccurred,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (state.documents.isEmpty) {
      return _EmptyState(isReadOnly: isReadOnly);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => context.read<PedigreesBloc>().add(
        PedigreesListRequested(birdId: birdId),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: state.documents.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) =>
            _DocumentTile(document: state.documents[i], isReadOnly: isReadOnly),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isReadOnly;
  const _EmptyState({required this.isReadOnly});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.purpleLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.purple,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).migratedText126,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isReadOnly
                  ? AppLocalizations.of(context).lmYtmRfaShhadaNsb
                  : AppLocalizations.of(context).no97,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final PedigreeDocumentModel document;
  final bool isReadOnly;
  const _DocumentTile({required this.document, required this.isReadOnly});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<PedigreesBloc>(),
            child: PedigreeDetailPage(
              document: document,
              isReadOnly: isReadOnly,
            ),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.purpleLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_rounded,
                color: AppColors.purple,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedText(
                      ar: 'شهادة نسب #${document.id}',
                      en: 'Certificate of lineage #${document.id}',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PedigreeStatusBadge(status: document.status),
                  if (document.created != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(document.created!),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
