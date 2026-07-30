import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/di/injection.dart';
import 'package:pigeon_planet/features/auth/viewmodel/auth_bloc.dart';
import 'package:pigeon_planet/features/profile/model/profile_model.dart';
import 'package:pigeon_planet/features/profile/model/profile_repository.dart';
import 'package:pigeon_planet/features/profile/viewmodel/display_name_cubit.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../widgets/pedigree_certificate.dart';
import '../widgets/pedigree_node_actions.dart';
import '../widgets/pedigree_node_card.dart';
import '../widgets/pedigree_tree_notes_board.dart';
import 'pedigree_certificate_preview_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

// Holds computed layout dimensions passed through the canvas hierarchy.
class _LP {
  final double nodeW;
  final double nodeH;
  final double hGap;
  final double vGap = 10.0;
  final double headerH = 36.0;

  const _LP({required this.nodeW, required this.nodeH, required this.hGap});
}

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

  PedigreeTree _trimTree(PedigreeTree tree, int maxGeneration) {
    final nodes = {
      for (final entry in tree.nodes.entries)
        if (entry.key.length <= maxGeneration) entry.key: entry.value,
    };
    return PedigreeTree(nodes: nodes);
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

    return CertificateOwner(
      name: resolvedName,
      phone: valueOrEmpty(profile?.phoneNumber).isNotEmpty
          ? profile!.phoneNumber!.trim()
          : authUser.phoneNumber.trim(),
      country: countryAndCity,
      address: valueOrEmpty(profile?.address),
      loftName: valueOrEmpty(profile?.loftName),
      email: valueOrEmpty(profile?.email),
    );
  }

  Future<Uint8List?> _loadBirdImage(String? url) async {
    final uri = Uri.tryParse(url?.trim() ?? '');
    if (uri == null || !uri.hasScheme) return null;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      // Await the response body before the finally block closes the client.
      // Returning the pending Future here lets `close(force: true)` terminate
      // the stream while it is still being consumed.
      return await consolidateHttpClientResponseBytes(response);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _openCertificatePreview(
    PedigreeTree tree,
    int maxGeneration,
  ) async {
    if (_preparingExport) return;
    setState(() => _preparingExport = true);

    final exportTree = _trimTree(tree, maxGeneration);
    final ownerFuture = _loadOwnerDetails();
    final imageFuture = _loadBirdImage(exportTree.nodes['']?.photo);
    final owner = await ownerFuture;
    var birdImage = await imageFuture;
    if (!mounted) return;
    if (birdImage != null) {
      try {
        await precacheImage(MemoryImage(birdImage), context);
      } catch (_) {
        birdImage = null;
      }
    }
    if (!mounted) return;
    setState(() => _preparingExport = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeCertificatePreviewPage(
          tree: exportTree,
          treeKey: _currentTreeKey,
          owner: owner,
          birdImage: birdImage,
          maxGeneration: maxGeneration,
        ),
      ),
    );
  }

  // All 7 generations (subject + 6 ancestor generations) are always offered
  // — even ones the user hasn't filled in yet — so the exported certificate
  // can show a full, deeper grid on request; empty slots just render as
  // blank placeholder cards. Default selection still lands on the deepest
  // generation actually filled in, so the common case needs no scrolling.
  static const _allGenerations = [0, 1, 2, 3, 4, 5, 6];

  void _showExportSheet(PedigreeTree tree) {
    var selected = _filledGenerations(tree).last;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final generation in _allGenerations)
                      ChoiceChip(
                        label: Text(
                          generation == 0
                              ? AppLocalizations.of(context).altayrFqt
                              : AppLocalizations.of(
                                  context,
                                ).hta(PedigreeNode.generationName(generation)),
                        ),
                        selected: selected == generation,
                        selectedColor: AppColors.primaryLight,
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
                      ),
                  ],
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
                    _openCertificatePreview(tree, selected);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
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
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: l.pedigreeViewTreeButton,
            actions: [
              if (tree != null)
                _preparingExport
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.download_rounded),
                        tooltip: l.save,
                        onPressed: () => _showExportSheet(tree!),
                      ),
            ],
          ),
          body: tree == null
              ? const _EmptyTreeState()
              : _TreeBody(
                  tree: tree,
                  treeKey: treeKey,
                  isReadOnly: widget.isReadOnly,
                  cubit: cubit,
                  repaintKey: _repaintKey,
                ),
        );
      },
    );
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

class _TreeBody extends StatefulWidget {
  final PedigreeTree tree;
  final String treeKey;
  final bool isReadOnly;
  final PedigreeTreeCubit cubit;
  final GlobalKey repaintKey;

  const _TreeBody({
    required this.tree,
    required this.treeKey,
    required this.isReadOnly,
    required this.cubit,
    required this.repaintKey,
  });

  @override
  State<_TreeBody> createState() => _TreeBodyState();
}

class _TreeBodyState extends State<_TreeBody> {
  static const double _minScale = 0.3;
  static const double _maxScale = 2.5;
  static const _outerPadding = 16.0;

  final _transformController = TransformationController();
  // Auto-fit once per tree, so switching birds re-fits, but user zooming on
  // the same tree isn't fought on every rebuild.
  String? _fittedTreeKey;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _zoomBy(double factor, Size viewport) {
    final currentScale = _transformController.value.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(_minScale, _maxScale);
    final effective = targetScale / currentScale;
    if (effective == 1.0) return;
    final center = Offset(viewport.width / 2, viewport.height / 2);
    final zoomMatrix = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(effective, effective, effective, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
    _transformController.value = zoomMatrix * _transformController.value;
  }

  void _fitToScreen(double contentW, double contentH, Size viewport) {
    final scale = math
        .min(viewport.width / contentW, viewport.height / contentH)
        .clamp(_minScale, 1.0);
    final dx = ((viewport.width - contentW * scale) / 2).clamp(
      0.0,
      double.infinity,
    );
    _transformController.value = Matrix4.identity()
      ..translateByDouble(dx, 12, 0, 1)
      ..scaleByDouble(scale, scale, scale, 1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tree = widget.tree;
        final isReadOnly = widget.isReadOnly;
        final filledMaxGen = tree.maxGeneration;
        final layoutMaxGen = !isReadOnly && filledMaxGen < 6
            ? filledMaxGen + 1
            : filledMaxGen;
        final totalCols = layoutMaxGen + 1;

        const hGap = 24.0;
        const padding = 32.0;
        final fittedW =
            (constraints.maxWidth - padding - hGap * (totalCols - 1)) /
            totalCols;
        final nodeW = fittedW.clamp(145.0, 175.0);
        final nodeH = (nodeW * 0.87).clamp(120.0, 145.0);

        final lp = _LP(nodeW: nodeW, nodeH: nodeH, hGap: hGap);
        final layout = _TreeLayout.compute(
          tree,
          showPlaceholders: !isReadOnly,
          lp: lp,
        );

        // Mirrors the padding stack wrapping _TreeCanvas below: outer
        // Padding(_outerPadding) + inner Padding(8) on each side.
        const framePadding = (_outerPadding + 8) * 2;
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final contentW = layout.totalWidth + 48 + framePadding;
        final contentH = layout.totalHeight + framePadding;

        // Layout is derived purely from tree data (not from rendered sizes),
        // so the fit scale is already known here — no need to wait a frame.
        if (_fittedTreeKey != widget.treeKey) {
          _fittedTreeKey = widget.treeKey;
          _fitToScreen(contentW, contentH, viewport);
        }

        return Stack(
          children: [
            InteractiveViewer(
              transformationController: _transformController,
              constrained: false,
              minScale: _minScale,
              maxScale: _maxScale,
              boundaryMargin: const EdgeInsets.all(400),
              child: Padding(
                padding: const EdgeInsets.all(_outerPadding),
                child: RepaintBoundary(
                  key: widget.repaintKey,
                  child: ColoredBox(
                    color: AppColors.pageBackground,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: _TreeCanvas(
                        tree: tree,
                        treeKey: widget.treeKey,
                        isReadOnly: isReadOnly,
                        cubit: widget.cubit,
                        lp: lp,
                        layout: layout,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: _ZoomControls(
                onZoomIn: () => _zoomBy(1.25, viewport),
                onZoomOut: () => _zoomBy(0.8, viewport),
                onFit: () => _fitToScreen(contentW, contentH, viewport),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Zoom controls ─────────────────────────────────────────────────────────────

class _ZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;

  const _ZoomControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(icon: Icons.add_rounded, onTap: onZoomIn),
          const Divider(height: 1),
          _ZoomButton(icon: Icons.center_focus_strong_rounded, onTap: onFit),
          const Divider(height: 1),
          _ZoomButton(icon: Icons.remove_rounded, onTap: onZoomOut),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
    );
  }
}

// ── Layout computation ────────────────────────────────────────────────────────

class _NodeLayout {
  final String position;
  final PedigreeNode? node;
  final double left;
  final double top;

  const _NodeLayout({
    required this.position,
    required this.node,
    required this.left,
    required this.top,
  });

  Offset centerLeft(_LP lp) => Offset(left, top + lp.nodeH / 2 + lp.headerH);

  Offset centerRight(_LP lp) =>
      Offset(left + lp.nodeW, top + lp.nodeH / 2 + lp.headerH);
}

class _TreeLayout {
  final List<_NodeLayout> layouts;
  final double totalWidth;
  final double totalHeight;

  const _TreeLayout({
    required this.layouts,
    required this.totalWidth,
    required this.totalHeight,
  });

  static _TreeLayout compute(
    PedigreeTree tree, {
    required bool showPlaceholders,
    required _LP lp,
  }) {
    final filled = Set<String>.from(tree.nodes.keys);
    final toShow = <String>{...filled};

    if (showPlaceholders) {
      for (final pos in filled) {
        if (pos.length < 6) {
          toShow.add('${pos}f');
          toShow.add('${pos}m');
        }
      }
    }

    if (toShow.isEmpty) toShow.add('');

    final maxGen = toShow.map((p) => p.length).reduce((a, b) => a > b ? a : b);
    final totalSlots = math.max(1, 1 << maxGen);

    final nodeAreaH = totalSlots * (lp.nodeH + lp.vGap) - lp.vGap;
    final canvasW = (maxGen + 1) * (lp.nodeW + lp.hGap) - lp.hGap;
    final totalH = lp.headerH + nodeAreaH + 24;

    final layouts = <_NodeLayout>[];
    for (final pos in toShow) {
      final gen = pos.length;
      final slot = PedigreeNode.slotIndex(pos);
      final cellH = (nodeAreaH + lp.vGap) / math.max(1, 1 << gen);
      final top = slot * cellH + (cellH - lp.nodeH) / 2;
      final left = gen * (lp.nodeW + lp.hGap);

      layouts.add(
        _NodeLayout(position: pos, node: tree.nodes[pos], left: left, top: top),
      );
    }

    return _TreeLayout(
      layouts: layouts,
      totalWidth: math.max(canvasW, lp.nodeW + 48),
      totalHeight: totalH,
    );
  }
}

// ── Canvas ────────────────────────────────────────────────────────────────────

class _TreeCanvas extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final bool isReadOnly;
  final PedigreeTreeCubit cubit;
  final _LP lp;
  final _TreeLayout layout;

  const _TreeCanvas({
    required this.tree,
    required this.treeKey,
    required this.isReadOnly,
    required this.cubit,
    required this.lp,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final maxGen = layout.layouts
        .map((l) => l.position.length)
        .reduce(math.max);

    return SizedBox(
      width: layout.totalWidth + 48,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: layout.totalHeight,
            child: Stack(
              children: [
                ..._buildHeaders(maxGen),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LinesPainter(
                      layouts: layout.layouts,
                      filledPositions: Set.from(tree.nodes.keys),
                      lp: lp,
                    ),
                  ),
                ),
                for (final nl in layout.layouts)
                  Positioned(
                    left: nl.left,
                    top: lp.headerH + nl.top,
                    child: PedigreeNodeCard(
                      position: nl.position,
                      node: nl.node,
                      isReadOnly: isReadOnly,
                      width: lp.nodeW,
                      height: lp.nodeH,
                      onTap: nl.node == null
                          ? null
                          : () => openPedigreeTreeNode(
                              context: context,
                              treeKey: treeKey,
                              position: nl.position,
                              node: nl.node,
                              cubit: cubit,
                              isReadOnly: isReadOnly,
                            ),
                      onAddTap: nl.node == null && !isReadOnly
                          ? () => openPedigreeTreeNode(
                              context: context,
                              treeKey: treeKey,
                              position: nl.position,
                              node: null,
                              cubit: cubit,
                              isReadOnly: isReadOnly,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          if (tree.nodes.values.any(
            (node) => node.notes?.trim().isNotEmpty == true,
          )) ...[
            const SizedBox(height: 12),
            PedigreeTreeNotesBoard(tree: tree),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildHeaders(int maxGen) {
    return [
      for (int g = 0; g <= maxGen; g++)
        Positioned(
          left: g * (lp.nodeW + lp.hGap),
          top: 0,
          width: lp.nodeW,
          height: lp.headerH,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.pedigreeGenerationColor(
                  g,
                ).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                PedigreeNode.generationName(g),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.pedigreeGenerationColor(g),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
    ];
  }
}

// ── Lines painter ─────────────────────────────────────────────────────────────

class _LinesPainter extends CustomPainter {
  final List<_NodeLayout> layouts;
  final Set<String> filledPositions;
  final _LP lp;

  const _LinesPainter({
    required this.layouts,
    required this.filledPositions,
    required this.lp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final layoutMap = {for (final l in layouts) l.position: l};

    for (final nl in layouts) {
      if (nl.position.isEmpty) continue;
      if (!filledPositions.contains(nl.position)) continue;

      final parentPos = nl.position.substring(0, nl.position.length - 1);
      final parentLayout = layoutMap[parentPos];
      if (parentLayout == null) continue;

      final start = parentLayout.centerRight(lp);
      final end = nl.centerLeft(lp);
      final midX = (start.dx + end.dx) / 2;

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(midX, start.dy, midX, end.dy, end.dx, end.dy);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.layouts != layouts || old.filledPositions != filledPositions;
}
