import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/di/injection.dart';
import 'package:pigeon_planet/features/auth/viewmodel/auth_bloc.dart';
import 'package:pigeon_planet/features/profile/model/profile_model.dart';
import 'package:pigeon_planet/features/profile/model/profile_repository.dart';
import 'package:pigeon_planet/features/profile/viewmodel/display_name_cubit.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_card_style_fields.dart';
import '../../model/pedigree_rich_text.dart';
import '../../model/pedigree_text_style.dart';
import '../../model/pedigree_report_template.dart';
import '../../model/pedigree_style_parameter.dart';
import '../../model/pedigree_tree_model.dart';
import '../../model/pedigrees_repository.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../widgets/pedigree_background_sheet.dart';
import '../widgets/pedigree_card_style_sheet.dart';
import '../widgets/pedigree_certificate.dart';
import '../widgets/pedigree_style_color_picker.dart';
import '../widgets/pedigree_style_dock.dart';
import '../widgets/pedigree_tree_canvas.dart';
import '../widgets/pedigree_tree_inline_card.dart';
import '../widgets/pedigree_tree_notes_board.dart';
import 'pedigree_certificate_preview_page.dart';
import 'pedigree_generated_certificates_page.dart';
import 'pedigree_template_picker_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

// ── Page ──────────────────────────────────────────────────────────────────────

class PedigreeTreePage extends StatefulWidget {
  final String treeKey;
  final bool isReadOnly;

  const PedigreeTreePage({
    super.key,
    required this.treeKey,
    this.isReadOnly = false,
  });

  @override
  State<PedigreeTreePage> createState() => _PedigreeTreePageState();
}

class _PedigreeTreePageState extends State<PedigreeTreePage> {
  final _repaintKey = GlobalKey();
  late String _currentTreeKey;
  int? _rootBirdId;
  bool _preparingExport = false;

  // While non-null, the user is reviewing/editing bird data (via the normal
  // tap-to-edit tree canvas) before generating a certificate with this
  // template/generation depth — see `_CertificateReviewBar`. Style choices
  // for that same review live in `_certificateCubit` (per-card palette icon
  // on each tree card, see `pedigree_card_style_sheet.dart`) rather than
  // local state, since the cards need a `BlocProvider` above them anyway.
  PedigreeReportTemplate? _pendingTemplate;
  int? _pendingGeneration;
  final PedigreeCertificateCubit _certificateCubit =
      sl<PedigreeCertificateCubit>();

  // The card the always-visible style dock works on during a review: the last
  // card tapped (the bird itself at first).
  String _styleTarget = '';
  final Map<String, GlobalKey> _cardKeys = {};

  GlobalKey _cardKeyFor(String position) =>
      _cardKeys.putIfAbsent(position, GlobalKey.new);

  void _selectStyleTarget(String position) {
    if (_styleTarget == position || !mounted) return;
    setState(() => _styleTarget = position);
  }

  void _openStyleSheet(
    PedigreeTree tree,
    String position,
    PedigreeStyleTab tab,
  ) {
    final node = tree.nodes[position];
    if (node == null || node.ringNumber.trim().isEmpty) return;
    showPedigreeCardStyleSheet(
      context,
      cardContext: _cardKeys[position]?.currentContext,
      cubit: _certificateCubit,
      position: position,
      cardTitle: node.ringNumber.trim(),
      ring: node.ringNumber,
      name: node.name ?? '',
      description: node.breed ?? '',
      initialTab: tab,
    );
  }

  @override
  void initState() {
    super.initState();
    _currentTreeKey = widget.treeKey;
  }

  @override
  void didUpdateWidget(covariant PedigreeTreePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.treeKey != widget.treeKey) {
      _currentTreeKey = widget.treeKey;
      _rootBirdId = null;
    }
  }

  @override
  void dispose() {
    _certificateCubit.close();
    super.dispose();
  }

  List<int> _filledGenerations(PedigreeTree tree) {
    final result = tree.nodes.keys.map((key) => key.length).toSet().toList()
      ..sort();
    return result.isEmpty ? const [0] : result;
  }

  Future<CertificateOwner?> _loadOwnerDetails() async {
    final authUser = authStateUser(context.read<AuthBloc>().state);
    if (authUser == null) return null;

    final fallbackName = context.read<DisplayNameCubit>().state?.trim() ?? '';
    final repository = sl<ProfileRepository>();
    ProfileModel? profile;

    if (authUser.isSeller && authUser.profileId != null) {
      final roomsResult = await repository.fetchAllSellerProfiles();
      profile = roomsResult.fold<ProfileModel?>((_) => null, (rooms) {
        for (final room in rooms) {
          if (room.id == authUser.profileId) return room;
        }
        return rooms.isEmpty ? null : rooms.first;
      });
    }

    if (profile == null) {
      final result = await repository.getProfile(authUser.profileType);
      profile = result.fold<ProfileModel?>((_) => null, (value) => value);
    }

    String valueOrEmpty(String? value) => value?.trim() ?? '';

    // Same fallback as the pedigree bird form: loft name first, then
    // username, then the previous nickname/display-name based fallback.
    final loftName = valueOrEmpty(profile?.loftName);
    final username = valueOrEmpty(profile?.username);
    final resolvedName = loftName.isNotEmpty
        ? loftName
        : username.isNotEmpty
        ? username
        : (valueOrEmpty(profile?.displayName).isNotEmpty
              ? profile!.displayName.trim()
              : fallbackName);

    final countryName = valueOrEmpty(profile?.country).isEmpty
        ? ''
        : profile!.countryName;
    final city = valueOrEmpty(profile?.city);
    final countryAndCity = city.isEmpty
        ? countryName
        : (countryName.isEmpty ? city : '$countryName - $city');

    final resolvedPhone = valueOrEmpty(profile?.phoneNumber).isNotEmpty
        ? profile!.phoneNumber!.trim()
        : authUser.phoneNumber.trim();

    return CertificateOwner(
      name: resolvedName,
      phone: resolvedPhone,
      country: countryAndCity,
      address: valueOrEmpty(profile?.address),
      loftName: valueOrEmpty(profile?.loftName),
      email: valueOrEmpty(profile?.email),
      // WhatsApp isn't a separate profile field — reuse the same number.
      whatsapp: resolvedPhone,
    );
  }

  void _cancelCertificateReview() {
    setState(() {
      _pendingTemplate = null;
      _pendingGeneration = null;
      _styleTarget = '';
    });
  }

  Future<void> _continueToPreview(
    PedigreeTree tree, {
    PedigreeReportTemplate? directTemplate,
    int? directGeneration,
  }) async {
    final template = directTemplate ?? _pendingTemplate;
    final maxGeneration = directGeneration ?? _pendingGeneration;
    if (template == null || maxGeneration == null || _preparingExport) return;
    final subjectBirdId = tree.nodes['']?.birdId;
    if (subjectBirdId == null) return;
    setState(() => _preparingExport = true);

    final owner = await _loadOwnerDetails();
    if (!mounted) return;
    final exportKey = tree.nodes['']?.ringNumber ?? _currentTreeKey;
    final birdImageUrl = tree.nodes['']?.photo;
    final styleValues = _certificateCubit.state.styleValues;
    setState(() {
      _preparingExport = false;
      _pendingTemplate = null;
      _pendingGeneration = null;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeCertificatePreviewPage(
          template: template,
          subjectBirdId: subjectBirdId,
          generationDepth: maxGeneration,
          owner: owner,
          birdImageUrl: birdImageUrl,
          exportKey: exportKey,
          styleValues: styleValues,
          // Back to the colour / font / bold editing view for this same
          // template, so styling stays reachable after the first print.
          onEditStyle: () {
            if (!mounted) return;
            setState(() {
              _pendingTemplate = template;
              _pendingGeneration = maxGeneration;
            });
          },
        ),
      ),
    );
  }

  /// Returns whether a template was actually picked (`true`) vs. the picker
  /// being dismissed via its own back arrow with no selection (`false`) —
  /// callers use this to tell "user chose a template" apart from "user
  /// backed out", since both close this same pushed route.
  Future<bool> _openTemplatePicker(PedigreeTree tree, int maxGeneration) async {
    final subjectBirdId = tree.nodes['']?.birdId;
    if (subjectBirdId == null || _preparingExport) return false;
    setState(() => _preparingExport = true);

    final owner = await _loadOwnerDetails();
    // A bird whose certificate was already generated once has had its data
    // reviewed — later prints skip the review step and go straight to the
    // preview (the saved card colours are applied server-side on generate).
    final alreadyRegistered = await _hasGeneratedCertificate(subjectBirdId);
    if (!mounted) return false;
    final birdImageUrl = tree.nodes['']?.photo;
    setState(() => _preparingExport = false);

    PedigreeReportTemplate? pickedTemplate;
    Future<void>? styleLoad;
    final selected = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeTemplatePickerPage(
          subjectBirdId: subjectBirdId,
          generationDepth: maxGeneration,
          owner: owner,
          birdImageUrl: birdImageUrl,
          onTemplateSelected: (template) {
            pickedTemplate = template;
            if (!alreadyRegistered) {
              setState(() {
                _pendingTemplate = template;
                _pendingGeneration = maxGeneration;
              });
            }
            // Loads once here (not per-card, not per-rebuild) — every
            // card's palette icon reads the same catalog off this cubit.
            // The provider's style-parameters endpoint is off-by-one from
            // this screen's own generation depth: `generation: N` only
            // covers ancestor positions up to length (N-1) — e.g. `2`
            // covers just the subject + direct parents, grandparent
            // (length-2) fields only appear from `3` onward — and it 400s
            // below `2`. So the deepest position this export can actually
            // show needs `maxGeneration + 1`, clamped to the provider's own
            // hard cap of 6 (`PEDIGREE_MAX_GENERATION_DEPTH` server-side;
            // deeper than that simply isn't offered by any template).
            styleLoad = _certificateCubit.loadStyleParameters(
              shape: template.pdfId,
              generation: (maxGeneration + 1).clamp(2, 6),
              birdId: subjectBirdId,
              birdIdsByPosition: {
                for (final node in tree.nodes.values)
                  if (node.birdId != null) node.position: node.birdId!,
              },
            );
            Navigator.pop(context, true);
          },
        ),
      ),
    );
    final template = pickedTemplate;
    if ((selected ?? false) && alreadyRegistered && template != null) {
      await styleLoad;
      if (!mounted) return true;
      await _continueToPreview(
        tree,
        directTemplate: template,
        directGeneration: maxGeneration,
      );
    }
    return selected ?? false;
  }

  Future<bool> _hasGeneratedCertificate(int birdId) async {
    final result = await sl<PedigreesRepository>().fetchGeneratedCertificates(
      birdId: birdId,
    );
    return result.fold((_) => false, (certificates) => certificates.isNotEmpty);
  }

  // Every generation the provider actually supports is offered — even ones
  // the user hasn't filled in yet — so the exported certificate can show a
  // full, deeper grid on request; empty slots just render as blank
  // placeholder cards. `0` and `1` ("subject only" / "subject + parents")
  // are deliberately excluded: the live provider rejects `generation_depth`
  // below 2 for every single template (`GET /pedigrees/templates/` always
  // reports `generations` starting at 2 — verified live, not a client-side
  // guess), so offering them would just be a guaranteed 400 on generate.
  static const _allGenerations = [2, 3, 4, 5, 6];

  void _showExportSheet(PedigreeTree tree) {
    // Default selection lands on the deepest generation actually filled in,
    // so the common case needs no scrolling — but floored to the provider's
    // real minimum (2) so a shallow tree (e.g. only direct parents added)
    // doesn't default to an unsupported choice.
    var selected = _filledGenerations(tree).last.clamp(2, 6);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).migratedText133,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Chips size to the sheet's own width rather than a
                      // fixed guess, so they read as one balanced grid on
                      // both narrow phones and wide tablets instead of
                      // wrapping unevenly or leaving a lopsided last row.
                      // A minimum column width keeps labels legible even
                      // when the system font-scale setting is increased.
                      const spacing = 8.0;
                      const minChipWidth = 96.0;
                      final columns =
                          (constraints.maxWidth / (minChipWidth + spacing))
                              .floor()
                              .clamp(2, 4);
                      final chipWidth =
                          (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                      Widget chipFor(int generation) => ChoiceChip(
                        label: Text(
                          AppLocalizations.of(
                            context,
                          ).hta(PedigreeNode.generationName(generation)),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                        showCheckmark: false,
                        selected: selected == generation,
                        selectedColor: AppColors.primaryLight,
                        labelPadding: EdgeInsets.zero,
                        labelStyle: TextStyle(
                          color: selected == generation
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: selected == generation
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) =>
                            setSheetState(() => selected = generation),
                      );

                      // A grid column only reads well once it's wide enough
                      // for the longest label ("حتى الجيل السادس"); below
                      // that it starts ellipsizing mid-word. On narrow
                      // phones, skip the grid and let each chip size to its
                      // own text in one horizontally scrollable row instead,
                      // so every generation label always shows in full.
                      const minReadableChipWidth = 140.0;
                      if (chipWidth < minReadableChipWidth) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final generation in _allGenerations) ...[
                                chipFor(generation),
                                if (generation != _allGenerations.last)
                                  const SizedBox(width: spacing),
                              ],
                            ],
                          ),
                        );
                      }

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final generation in _allGenerations)
                            SizedBox(
                              width: chipWidth,
                              child: chipFor(generation),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.remove_red_eye_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(AppLocalizations.of(context).migratedText135),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _openTemplatePicker(tree, selected);
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The targeted card, or the bird itself when that card is gone (a shallower
  /// template, another tree).
  String _effectiveStyleTarget(PedigreeTree? tree) {
    final cap = _pendingGeneration;
    if (tree == null ||
        !tree.nodes.containsKey(_styleTarget) ||
        (cap != null && _styleTarget.length > cap)) {
      return '';
    }
    return _styleTarget;
  }

  Widget _buildStyleDock(PedigreeTree tree) {
    final position = _effectiveStyleTarget(tree);
    final node = tree.nodes[position];
    return PedigreeStyleDock(
      cubit: _certificateCubit,
      position: position,
      ring: node?.ringNumber ?? '',
      name: node?.name ?? '',
      description: node?.breed ?? '',
      onOpen: (tab) => _openStyleSheet(tree, position, tab),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<PedigreeTreeCubit, PedigreeTreeState>(
      builder: (context, state) {
        var treeKey = _currentTreeKey;
        var tree = state.trees[treeKey];
        if (tree == null && _rootBirdId != null) {
          for (final entry in state.trees.entries) {
            if (entry.value.nodes['']?.birdId == _rootBirdId) {
              treeKey = entry.key;
              tree = entry.value;
              _currentTreeKey = entry.key;
              break;
            }
          }
        }
        if (tree != null) {
          _rootBirdId = tree.nodes['']?.birdId ?? _rootBirdId;
        }
        final cubit = context.read<PedigreeTreeCubit>();
        final reviewTree = tree;
        return PopScope(
          // While reviewing (a template was picked from the picker, which
          // already popped itself off the stack), back should reopen the
          // picker instead of leaving straight to whatever is under this
          // page — matches "Cancel" staying in place, but for the hardware
          // back button / app-bar back arrow. If the user then backs out of
          // *that* reopened picker without picking a (possibly different)
          // template, this must cancel the review — otherwise _pendingTemplate
          // stays set forever with no picker open to satisfy it, and every
          // future back press just reopens another picker in an endless loop
          // with no way to ever actually leave this page.
          canPop: _pendingTemplate == null,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (reviewTree != null && _pendingGeneration != null) {
              final pickedAgain = await _openTemplatePicker(
                reviewTree,
                _pendingGeneration!,
              );
              if (!pickedAgain && mounted) _cancelCertificateReview();
            }
          },
          child: BlocProvider.value(
            value: _certificateCubit,
            child: Scaffold(
              backgroundColor: AppColors.pageBackground,
              appBar: PPWAppBar(
                title: l.pedigreeViewTreeButton,
                showCartAction: false,
                actions: [
                  // Certificate review only: the page background belongs to
                  // the whole certificate, not to one card.
                  if (_pendingTemplate != null &&
                      tree != null &&
                      tree.nodes['']?.birdId != null)
                    IconButton(
                      icon: const Icon(Icons.wallpaper_rounded),
                      tooltip: localizedText(
                        ar: 'خلفية الشهادة',
                        en: 'Certificate background',
                      ),
                      onPressed: () => showPedigreeBackgroundSheet(
                        context,
                        cubit: _certificateCubit,
                      ),
                    ),
                  if (tree != null && tree.nodes['']?.birdId != null)
                    IconButton(
                      icon: const Icon(Icons.history_rounded),
                      tooltip: localizedText(
                        ar: 'الشهادات التي تم إنشاؤها',
                        en: 'Generated certificates',
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PedigreeGeneratedCertificatesPage(
                            birdId: tree!.nodes['']!.birdId!,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              body: tree == null
                  ? (state.status == PedigreeTreeStatus.initial ||
                            state.status == PedigreeTreeStatus.loading)
                        ? const _LoadingTreeState()
                        : const _EmptyTreeState()
                  : _TreeBody(
                      tree: tree,
                      treeKey: treeKey,
                      isReadOnly: widget.isReadOnly,
                      cubit: cubit,
                      repaintKey: _repaintKey,
                      reviewingTemplate: _pendingTemplate,
                      reviewingGeneration: _pendingGeneration,
                      certificateCubit: _certificateCubit,
                      styleTarget: _effectiveStyleTarget(tree),
                      onStyleTargetChanged: _selectStyleTarget,
                      cardKeyFor: _cardKeyFor,
                    ),
              bottomNavigationBar: tree == null
                  ? null
                  : _pendingTemplate != null
                  ? _CertificateReviewBar(
                      templateTitle: _pendingTemplate!.displayTitle,
                      loading: _preparingExport,
                      onCancel: _cancelCertificateReview,
                      onContinue: () => _continueToPreview(tree!),
                      dock: _buildStyleDock(tree),
                    )
                  : _SaveExportBar(
                      label: l.save,
                      loading: _preparingExport,
                      onPressed: () => _showExportSheet(tree!),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _CertificateReviewBar extends StatelessWidget {
  final String templateTitle;
  final bool loading;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  /// The always-visible colours / font / words strip.
  final Widget dock;

  const _CertificateReviewBar({
    required this.templateTitle,
    required this.loading,
    required this.onCancel,
    required this.onContinue,
    required this.dock,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    localizedText(
                      ar: 'مراجعة القالب "$templateTitle" — اضغط على أي طائر لتعديل بياناته',
                      en: 'Reviewing "$templateTitle" — tap any bird to edit its data',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            dock,
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading ? null : onCancel,
                    child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: loading ? null : onContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            localizedText(
                              ar: 'متابعة لمعاينة الشهادة',
                              en: 'Continue to certificate preview',
                            ),
                            style: const TextStyle(fontWeight: FontWeight.bold),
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

class _SaveExportBar extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const _SaveExportBar({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.download_rounded),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

// ── Loading state ─────────────────────────────────────────────────────────────

class _LoadingTreeState extends StatelessWidget {
  const _LoadingTreeState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator.adaptive());
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyTreeState extends StatelessWidget {
  const _EmptyTreeState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_rounded,
              color: AppColors.textHint,
              size: 52,
            ),
            SizedBox(height: 16),
            Text(
              l.migratedText122,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tree body — responsive layout ────────────────────────────────────────────

class _TreeBody extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final bool isReadOnly;
  final PedigreeTreeCubit cubit;
  final GlobalKey repaintKey;
  // Non-null while reviewing a certificate template (see
  // `_PedigreeTreePageState`) — enables each card's palette icon and live
  // color preview, scoped to that one card's fields via `certificateCubit`.
  final PedigreeReportTemplate? reviewingTemplate;
  final int? reviewingGeneration;
  final PedigreeCertificateCubit certificateCubit;

  /// The card the style dock works on (highlighted while reviewing), and how
  /// a tap on a card moves it.
  final String styleTarget;
  final ValueChanged<String> onStyleTargetChanged;
  final GlobalKey Function(String position) cardKeyFor;

  const _TreeBody({
    required this.tree,
    required this.treeKey,
    required this.isReadOnly,
    required this.cubit,
    required this.repaintKey,
    required this.reviewingTemplate,
    required this.reviewingGeneration,
    required this.certificateCubit,
    required this.styleTarget,
    required this.onStyleTargetChanged,
    required this.cardKeyFor,
  });

  // Mirrors the previous placeholder rule: every filled position, plus (in
  // edit mode) each filled position's own two direct children if depth
  // allows — not a full combinatorial grid, so a gap doesn't sprout
  // unrelated "add" cards deeper in the tree. Read-only mode shows exactly
  // the filled positions and nothing else.
  //
  // While reviewing a certificate (`reviewingGeneration` set), this also
  // drops any position deeper than the chosen export depth (position length
  // uses the same 0=subject/1=parents/2=grandparents convention as
  // `reviewingGeneration`) — otherwise the customization canvas shows
  // ancestors that were never selected for export, which is confusing
  // (coloring them visibly does nothing) and doesn't match what the
  // generated certificate will actually contain.
  Set<String> _positionsToShow() {
    final positions = <String>{...tree.nodes.keys};
    if (!isReadOnly) {
      for (final position in tree.nodes.keys) {
        if (position.length >= 6) continue;
        // Ancestors extracted from an AI/OCR scan aren't standalone birds
        // (no `birdId`), so a new bird added below them has no real parent
        // to link its father/mother FK to — don't offer that dead-end slot.
        if (tree.nodes[position]?.birdId == null) continue;
        positions.add('${position}f');
        positions.add('${position}m');
      }
    }
    if (positions.isEmpty) positions.add('');
    final cap = reviewingGeneration;
    if (cap != null) {
      positions.removeWhere((position) => position.length > cap);
    }
    return positions;
  }

  static PedigreeTreeCanvasNode _toCanvasNode(PedigreeNode? node) {
    if (node == null) return const PedigreeTreeCanvasNode(ringNumber: '');
    return PedigreeTreeCanvasNode(
      ringNumber: node.ringNumber,
      name: node.name,
      gender: node.gender,
      description: node.breed,
      hasPhoto: node.photo?.trim().isNotEmpty == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final positionsToShow = _positionsToShow();
    final maxGen = positionsToShow
        .map((position) => position.length)
        .reduce((a, b) => a > b ? a : b);
    final nodes = {
      for (final position in positionsToShow)
        position: _toCanvasNode(tree.nodes[position]),
    };
    final reviewing = reviewingTemplate != null && reviewingGeneration != null;

    return Column(
      children: [
        Expanded(
          child: RepaintBoundary(
            key: repaintKey,
            child: ColoredBox(
              color: AppColors.pageBackground,
              child: reviewing
                  ? BlocBuilder<
                      PedigreeCertificateCubit,
                      PedigreeCertificateState
                    >(
                      bloc: certificateCubit,
                      builder: (context, styleState) => PedigreeTreeCanvas(
                        nodes: nodes,
                        maxGen: maxGen,
                        showEmptyPlaceholders: false,
                        cardBuilder:
                            (context, position, _, selected, width, height) =>
                                _buildReviewCard(
                                  context,
                                  position,
                                  selected,
                                  width,
                                  height,
                                  styleState,
                                ),
                      ),
                    )
                  : PedigreeTreeCanvas(
                      nodes: nodes,
                      maxGen: maxGen,
                      showEmptyPlaceholders: false,
                      // Every editable tree — on every page it's rendered on
                      // — edits its ring/name/description inline on the
                      // card itself; read-only trees fall back to the plain
                      // canvas card (no cardBuilder, no onNodeTapped).
                      cardBuilder: isReadOnly
                          ? null
                          : (context, position, _, selected, width, height) =>
                                PedigreeInlineEditableTreeCard(
                                  key: ValueKey(position),
                                  treeKey: treeKey,
                                  position: position,
                                  node: tree.nodes[position],
                                  selected: selected,
                                  width: width,
                                  height: height,
                                  cubit: cubit,
                                ),
                    ),
            ),
          ),
        ),
        PedigreeTreeNotesBoard(tree: tree),
      ],
    );
  }

  Widget _buildReviewCard(
    BuildContext context,
    String position,
    bool selected,
    double width,
    double height,
    PedigreeCertificateState styleState,
  ) {
    final parts = resolveCardStyleParts(
      position: position,
      catalog: styleState.styleCatalog,
      ringLabel: 'ring',
      nameLabel: 'name',
      descriptionLabel: 'description',
    );
    Color? colorFor(String? key) =>
        key == null ? null : colorFromHex(styleState.styleValues[key]);

    PedigreeCardStylePart? partFor(String label) {
      for (final part in parts) {
        if (part.label == label) return part;
      }
      return null;
    }

    final ringPart = partFor('ring');
    final namePart = partFor('name');
    final descriptionPart = partFor('description');
    // Header (ring strip) and body (name + description) are styled fully
    // independently — each pulls only from its own field(s), no cross-region
    // fallback, so picking a body color never bleeds into the header or vice
    // versa.
    final headerBackgroundColor =
        colorFor(ringPart?.field.keyFor(PedigreeStyleRole.backColor)) ??
        colorFor(ringPart?.field.keyFor(PedigreeStyleRole.boxBackColor));
    final headerBorderColor = colorFor(
      ringPart?.field.keyFor(PedigreeStyleRole.borderColor),
    );
    final bodyBackgroundColor =
        colorFor(namePart?.field.keyFor(PedigreeStyleRole.boxBackColor)) ??
        colorFor(namePart?.field.keyFor(PedigreeStyleRole.backColor)) ??
        colorFor(
          descriptionPart?.field.keyFor(PedigreeStyleRole.boxBackColor),
        ) ??
        colorFor(descriptionPart?.field.keyFor(PedigreeStyleRole.backColor));
    final bodyBorderColor =
        colorFor(namePart?.field.keyFor(PedigreeStyleRole.borderColor)) ??
        colorFor(descriptionPart?.field.keyFor(PedigreeStyleRole.borderColor));
    final ringTextColor = colorFor(
      ringPart?.field.keyFor(PedigreeStyleRole.textColor),
    );
    final nameTextColor = colorFor(
      namePart?.field.keyFor(PedigreeStyleRole.textColor),
    );
    final descriptionTextColor = colorFor(
      descriptionPart?.field.keyFor(PedigreeStyleRole.textColor),
    );
    // Font tab choices (size, bold, font, alignment) shown on the card at once.
    final ringBase = styleBaseKeysForPosition(position).ringBase;
    PedigreeTextPreview textPreview(PedigreeTextPart part) =>
        PedigreeTextPreview.fromValues(styleState.styleValues, ringBase, part);

    final node = tree.nodes[position];
    // Per-word colouring only counts while it still spells its text.
    PedigreeRichText? richFor(PedigreeTextPart part, String? plain) {
      final key = richTextKeyForPart(position, part);
      return key == null
          ? null
          : PedigreeRichText.tryParse(styleState.styleValues[key], plain ?? '');
    }

    final ringRich = richFor(PedigreeTextPart.ring, node?.ringNumber);
    final nameRich = richFor(PedigreeTextPart.name, node?.name);
    final descriptionRich = richFor(PedigreeTextPart.info, node?.breed);
    final ringText = textPreview(PedigreeTextPart.ring);
    final nameText = textPreview(PedigreeTextPart.name);
    final descriptionText = textPreview(PedigreeTextPart.info);
    final hasCustomStyle =
        [ringPart, namePart, descriptionPart].any(
          (part) => part != null && _partHasValue(part, styleState.styleValues),
        ) ||
        [ringRich, nameRich, descriptionRich].any((r) => r?.hasStyle ?? false) ||
        [ringText, nameText, descriptionText].any((t) => !t.isEmpty);

    final cardTitle = node?.ringNumber.trim().isNotEmpty == true
        ? node!.ringNumber.trim()
        : PedigreeNode.positionLabel(position);

    final card = PedigreeInlineEditableTreeCard(
      key: ValueKey(position),
      treeKey: treeKey,
      position: position,
      node: node,
      selected: selected || position == styleTarget,
      width: width,
      height: height,
      cubit: cubit,
      styleHeaderBackgroundColor: headerBackgroundColor,
      styleHeaderBorderColor: headerBorderColor,
      styleBodyBackgroundColor: bodyBackgroundColor,
      styleBodyBorderColor: bodyBorderColor,
      styleRingTextColor: ringTextColor,
      styleNameTextColor: nameTextColor,
      styleDescriptionTextColor: descriptionTextColor,
      styleRingRich: ringRich,
      styleNameRich: nameRich,
      styleDescriptionRich: descriptionRich,
      styleRingText: ringText,
      styleNameText: nameText,
      styleDescriptionText: descriptionText,
      hasCustomStyle: hasCustomStyle,
      // Gated on ring content (any card actually rendering a header),
      // not on `birdId` — manually-typed ancestors (no linked loft bird)
      // are just as colorable as ancestors picked from the loft, since
      // style values key off the tree *position*, not the bird record.
      onEditStyle: (node?.ringNumber.trim().isNotEmpty ?? false)
          ? (cardContext) => showPedigreeCardStyleSheet(
              context,
              cardContext: cardContext,
              cubit: certificateCubit,
              position: position,
              cardTitle: cardTitle,
              ring: node?.ringNumber ?? '',
              name: node?.name ?? '',
              description: node?.breed ?? '',
            )
          : null,
    );
    // A tap on the card (not a drag over it) aims the style dock at it.
    return _TapSelect(
      key: cardKeyFor(position),
      onSelected: () => onStyleTargetChanged(position),
      child: card,
    );
  }

  bool _partHasValue(
    PedigreeCardStylePart part,
    Map<String, String> styleValues,
  ) {
    for (final role in PedigreeStyleRole.values) {
      final key = part.field.keyFor(role);
      if (key != null && styleValues.containsKey(key)) return true;
    }
    return false;
  }
}

/// Reports a tap that lands anywhere on [child] — without taking the tap away
/// from the editors inside it, and ignoring drags (the canvas pans).
class _TapSelect extends StatefulWidget {
  final VoidCallback onSelected;
  final Widget child;

  const _TapSelect({super.key, required this.onSelected, required this.child});

  @override
  State<_TapSelect> createState() => _TapSelectState();
}

class _TapSelectState extends State<_TapSelect> {
  static const _tapSlop = 12.0;
  Offset? _down;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => _down = event.position,
      onPointerUp: (event) {
        final down = _down;
        _down = null;
        if (down != null && (event.position - down).distance < _tapSlop) {
          widget.onSelected();
        }
      },
      onPointerCancel: (_) => _down = null,
      child: widget.child,
    );
  }
}
