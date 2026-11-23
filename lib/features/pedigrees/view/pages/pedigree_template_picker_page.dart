import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscriptions/view/pages/my_subscription_page.dart';
import '../../model/pedigree_report_payload.dart';
import '../../model/pedigree_report_template.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import '../widgets/pedigree_certificate.dart' show CertificateOwner;
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Lets the user pick which real pedigree PDF template (from the external
/// FastReport catalog) to generate. Templates outside the profile's active
/// subscription entitlement show as locked with an upgrade prompt — the
/// backend still enforces this for real on generate.
///
/// Every row loads collapsed, showing only its title/generations/lock
/// status. Tapping the row itself proceeds immediately (same as before —
/// entitled selects the template, locked opens the subscription page);
/// tapping the small chevron button instead expands the row in place and
/// lazily fetches its layout preview (only then, not for the whole catalog
/// upfront) — entitled templates preview with the real bird tree at
/// [generationDepth] (`POST /pedigrees/generate/`); locked templates fall
/// back to the free blank/sample-data preview
/// (`POST /pedigrees/templates/preview/`) so they can still be browsed
/// before subscribing.
class PedigreeTemplatePickerPage extends StatelessWidget {
  final int subjectBirdId;
  final int generationDepth;
  final CertificateOwner? owner;
  final String? birdImageUrl;
  final ValueChanged<PedigreeReportTemplate> onTemplateSelected;

  const PedigreeTemplatePickerPage({
    super.key,
    required this.subjectBirdId,
    required this.generationDepth,
    required this.owner,
    required this.birdImageUrl,
    required this.onTemplateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PedigreeCertificateCubit>()
        ..loadTemplates(
          subjectBirdId: subjectBirdId,
          generationDepth: generationDepth,
          owner: pedigreeOwnerPayload(owner),
          customization: pedigreeCustomizationPayload(birdImageUrl),
        ),
      child: _PedigreeTemplatePickerView(
        subjectBirdId: subjectBirdId,
        generationDepth: generationDepth,
        owner: owner,
        birdImageUrl: birdImageUrl,
        onTemplateSelected: onTemplateSelected,
      ),
    );
  }
}

class _PedigreeTemplatePickerView extends StatefulWidget {
  final int subjectBirdId;
  final int generationDepth;
  final CertificateOwner? owner;
  final String? birdImageUrl;
  final ValueChanged<PedigreeReportTemplate> onTemplateSelected;

  const _PedigreeTemplatePickerView({
    required this.subjectBirdId,
    required this.generationDepth,
    required this.owner,
    required this.birdImageUrl,
    required this.onTemplateSelected,
  });

  @override
  State<_PedigreeTemplatePickerView> createState() =>
      _PedigreeTemplatePickerViewState();
}

class _PedigreeTemplatePickerViewState
    extends State<_PedigreeTemplatePickerView> {
  /// The highlighted card (green border + filled select button). Defaults
  /// to the first template until the user previews another one.
  int? _focusedPdfId;

  int get subjectBirdId => widget.subjectBirdId;
  int get generationDepth => widget.generationDepth;
  CertificateOwner? get owner => widget.owner;
  String? get birdImageUrl => widget.birdImageUrl;
  ValueChanged<PedigreeReportTemplate> get onTemplateSelected =>
      widget.onTemplateSelected;

  void _openSubscription(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
    );
  }

  void _retryPreview(BuildContext context, PedigreeReportTemplate template) {
    context.read<PedigreeCertificateCubit>().retryPreview(
      template: template,
      subjectBirdId: subjectBirdId,
      generationDepth: generationDepth,
      owner: pedigreeOwnerPayload(owner),
      customization: pedigreeCustomizationPayload(birdImageUrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.pedigreeChooseTemplateTitle,
        showCartAction: false,
      ),
      body: BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
        builder: (context, state) {
          if (state.status == PedigreeCertificateStatus.initial ||
              state.status == PedigreeCertificateStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.templates.isEmpty) {
            return _EmptyView(
              message:
                  state.loadError ??
                  localizedText(
                    ar: 'تعذر تحميل قائمة القوالب من مزود الخدمة حالياً.',
                    en: 'Unable to load the template catalog from the provider right now.',
                  ),
              onRetry: () =>
                  context.read<PedigreeCertificateCubit>().loadTemplates(
                    subjectBirdId: subjectBirdId,
                    generationDepth: generationDepth,
                    owner: pedigreeOwnerPayload(owner),
                    customization: pedigreeCustomizationPayload(birdImageUrl),
                  ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _PreviewHintBanner(
                  message: l.pedigreeChooseTemplateHint,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _GenerationsInfoBanner(
                  message: l.pedigreeTemplatesMaxGenerationsNotice,
                ),
              ),
              if (state.subscription == null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _NoSubscriptionBanner(
                    onSubscribe: () => _openSubscription(context),
                  ),
                ),
              ],
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.templates.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final template = state.templates[index];
                    final allowed = state.allowsTemplate(template.pdfId);
                    final preview = state.previews[template.pdfId];
                    final focusedId =
                        _focusedPdfId ?? state.templates.first.pdfId;
                    return _TemplateListTile(
                      template: template,
                      requestedGenerationDepth: generationDepth,
                      allowed: allowed,
                      highlighted: template.pdfId == focusedId,
                      preview: preview,
                      onAction: allowed
                          ? () => onTemplateSelected(template)
                          : () => _openSubscription(context),
                      onFocus: () =>
                          setState(() => _focusedPdfId = template.pdfId),
                      onExpand: () => context
                          .read<PedigreeCertificateCubit>()
                          .ensurePreviewLoaded(
                            template: template,
                            subjectBirdId: subjectBirdId,
                            generationDepth: generationDepth,
                            owner: pedigreeOwnerPayload(owner),
                            customization: pedigreeCustomizationPayload(
                              birdImageUrl,
                            ),
                          ),
                      onRetryPreview: () => _retryPreview(context, template),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Header hint explaining the two tap targets on each card: the eye
/// previews, the "tap to select" pill selects.
class _PreviewHintBanner extends StatelessWidget {
  final String message;

  const _PreviewHintBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.touch_app_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.visibility_rounded,
              color: AppColors.primaryDark,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

/// Static, non-dismissible notice — not derived from any single template's
/// `generations` list, just a general expectation-setter shown above the
/// list regardless of catalog contents.
class _GenerationsInfoBanner extends StatelessWidget {
  final String message;

  const _GenerationsInfoBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoSubscriptionBanner extends StatelessWidget {
  final VoidCallback onSubscribe;

  const _NoSubscriptionBanner({required this.onSubscribe});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              localizedText(
                ar: 'اشترك لتتمكن من توليد شهادات النسب.',
                en: 'Subscribe to generate pedigree certificates.',
              ),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onSubscribe,
            child: Text(
              localizedText(ar: 'اشترك', en: 'Subscribe'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

/// One card = title, supported generations, allowed/locked status. Layout
/// (RTL): "tap to select" pill on the start side, text in the middle, round
/// eye preview button on the end side. Collapsed by default. Two separate
/// tap targets: the pill fires [onAction] (select/subscribe), while the eye
/// toggles the inline preview and lazily fetches it the first time (real
/// bird data when entitled, sample data otherwise). [highlighted] paints the
/// green border + filled pill.
class _TemplateListTile extends StatefulWidget {
  final PedigreeReportTemplate template;
  final int requestedGenerationDepth;
  final bool allowed;
  final bool highlighted;
  final TemplatePreview? preview;
  final VoidCallback onAction;
  final VoidCallback onFocus;
  final VoidCallback onExpand;
  final VoidCallback onRetryPreview;

  const _TemplateListTile({
    required this.template,
    required this.requestedGenerationDepth,
    required this.allowed,
    required this.highlighted,
    required this.preview,
    required this.onAction,
    required this.onFocus,
    required this.onExpand,
    required this.onRetryPreview,
  });

  @override
  State<_TemplateListTile> createState() => _TemplateListTileState();
}

class _TemplateListTileState extends State<_TemplateListTile> {
  bool _expanded = false;

  String _generationsLabel() {
    final template = widget.template;
    if (template.generations.isEmpty) return '';
    final sorted = [...template.generations]..sort();
    if (sorted.length == 1) {
      return localizedText(
        ar: 'يدعم ${sorted.first} أجيال فقط',
        en: 'Supports ${sorted.first} generations only',
      );
    }
    final isContiguous = sorted.last - sorted.first == sorted.length - 1;
    if (isContiguous) {
      return localizedText(
        ar: 'يدعم من ${sorted.first} إلى ${sorted.last} أجيال',
        en: 'Supports ${sorted.first}–${sorted.last} generations',
      );
    }
    // Non-contiguous support (e.g. [2, 4, 6]) — a min–max range would
    // falsely imply every depth in between is available.
    return localizedText(
      ar: 'يدعم الأجيال: ${sorted.join('، ')}',
      en: 'Supports generations: ${sorted.join(', ')}',
    );
  }

  /// Informational only (never blocks selection): if this template's own
  /// range can't fit the depth chosen on the previous screen, the actual
  /// export will silently use the nearest depth this template supports —
  /// this just tells the user that upfront instead of them being surprised
  /// by a different-looking certificate (extra blank ancestor boxes if
  /// clamped up, or a shallower tree than expected if clamped down).
  String? _effectiveDepthNote() {
    final requested = widget.requestedGenerationDepth;
    // clampGeneration works in the provider's wire convention (subject at
    // depth 1), one higher than this screen's tree convention (subject at
    // generation 0) — convert requested up to wire terms, clamp, then back
    // down to tree terms so the note speaks the same numbers as the picker.
    final wireDepth = widget.template.clampGeneration(requested + 1);
    final effective = wireDepth - 1;
    if (effective == requested) return null;
    return localizedText(
      ar: 'سيتم التوليد بـ $effective أجيال بدلاً من $requested لتوافق هذا القالب',
      en: 'Will generate at $effective generations instead of $requested to fit this template',
    );
  }

  void _toggleExpanded() {
    final expanding = !_expanded;
    setState(() => _expanded = expanding);
    widget.onFocus();
    if (expanding) widget.onExpand();
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.template;
    final allowed = widget.allowed;
    final highlighted = widget.highlighted;
    final title = template.displayTitle;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: highlighted ? _kHighlightBg : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted ? AppColors.primaryDark : _kCardBorder,
          width: highlighted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (highlighted ? AppColors.primaryDark : Colors.black)
                .withValues(alpha: highlighted ? 0.10 : 0.03),
            blurRadius: highlighted ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            InkWell(
              // Tapping the card body only highlights it; the pill selects
              // (or opens subscription when locked) and the eye previews —
              // deliberately separate tap targets.
              onTap: widget.onFocus,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 18, 18, 18),
                child: Row(
                  children: [
                    _SelectPill(
                      allowed: allowed,
                      filled: highlighted,
                      onTap: widget.onAction,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: allowed
                                  ? _kTitleColor
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _generationsLabel(),
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (_effectiveDepthNote() case final note?) ...[
                            const SizedBox(height: 3),
                            Text(
                              note,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (!allowed) ...[
                            const SizedBox(height: 3),
                            Text(
                              localizedText(
                                ar: 'يتطلب اشتراكاً',
                                en: 'Requires subscription',
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PreviewEyeButton(
                      expanded: _expanded,
                      onTap: _toggleExpanded,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded)
              _InlineTemplatePreview(
                preview: widget.preview,
                onRetry: widget.onRetryPreview,
              ),
          ],
        ),
      ),
    );
  }
}

// Card palette for the template picker design (no matching app-wide token).
const Color _kTitleColor = Color(0xFF1B2B3A);
const Color _kCardBorder = Color(0xFFE6EBEF);
const Color _kHighlightBg = Color(0xFFF6FBF7);
const Color _kEyeCircleBg = Color(0xFFE4F4E7);

/// "Tap to select" pill on the start side of each card. Filled dark green
/// on the highlighted card, light green otherwise; locked templates show a
/// subscribe variant instead.
class _SelectPill extends StatelessWidget {
  final bool allowed;
  final bool filled;
  final VoidCallback onTap;

  const _SelectPill({
    required this.allowed,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    if (!allowed) {
      bg = filled ? AppColors.orange : AppColors.orangeLight;
      fg = filled ? Colors.white : AppColors.orange;
    } else {
      bg = filled ? AppColors.primaryDark : AppColors.primaryLight;
      fg = filled ? Colors.white : AppColors.primaryDark;
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!allowed) ...[
                Icon(Icons.lock_outline_rounded, color: fg, size: 14),
                const SizedBox(width: 4),
              ],
              Text(
                allowed
                    ? localizedText(ar: 'اضغط للاختيار', en: 'Tap to select')
                    : localizedText(ar: 'اشترك للاختيار', en: 'Subscribe'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              const SizedBox(width: 6),
              // chevron_right flips to "<" in RTL — points "forward".
              Icon(Icons.chevron_right_rounded, color: fg, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large round eye button on the end side — toggles the inline preview.
class _PreviewEyeButton extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _PreviewEyeButton({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _kEyeCircleBg,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(
            expanded
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            color: AppColors.primaryDark,
            size: 32,
          ),
        ),
      ),
    );
  }
}

class _InlineTemplatePreview extends StatelessWidget {
  final TemplatePreview? preview;
  final VoidCallback onRetry;

  const _InlineTemplatePreview({required this.preview, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isSample = preview?.isSample ?? true;
    return Container(
      height: 440,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: isSample ? AppColors.blueLight : AppColors.primaryLight,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              isSample
                  ? localizedText(
                      ar: 'معاينة ببيانات تجريبية — ليست الشهادة النهائية',
                      en: 'Preview with sample data — not the final certificate',
                    )
                  : localizedText(
                      ar: 'معاينة ببياناتك الحقيقية حسب الأجيال المختارة',
                      en: 'Preview with your real data at the chosen generations',
                    ),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(child: Builder(builder: _buildBody)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = preview;
    if (state == null || state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.error,
              ),
              const SizedBox(height: 10),
              Text(
                state.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppLocalizations.of(context).retry),
              ),
            ],
          ),
        ),
      );
    }
    final bytes = state.bytes;
    if (bytes == null) return const SizedBox.shrink();
    return _StaticPdfPreview(bytes: bytes);
  }
}

/// A non-interactive [PdfPreview] — no built-in print/share/zoom chrome —
/// used purely as a layout thumbnail inside the picker row.
class _StaticPdfPreview extends StatelessWidget {
  final Uint8List bytes;

  const _StaticPdfPreview({required this.bytes});

  @override
  Widget build(BuildContext context) {
    return PdfPreview(
      build: (format) async => bytes,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      allowSharing: false,
      allowPrinting: false,
      useActions: false,
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _EmptyView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: AppColors.textHint,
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
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(AppLocalizations.of(context).retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
