import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_tree_model.dart';

/// Minimal, render-only snapshot of one tree slot — decoupled from whatever
/// backing state produced it (live `TextEditingController`s in the AI-scan
/// review editor, static OCR box data in a read-only scan preview).
class PedigreeTreeCanvasNode {
  final String ringNumber;
  final String? name;
  // 'male' | 'female' | null — shown as a header icon (final saved tree).
  final String? gender;
  // Free-text description/breed (final saved tree) — fills the remaining
  // card body height and ellipsizes only once it truly runs out of room.
  final String? description;
  // Has a scanned OCR box linked to this slot (AI-scan flows).
  final bool isLinked;
  final bool hasPhoto;
  // Edited since the OCR guess — editor-only, always false elsewhere.
  final bool isDirty;
  // OCR failed to read this slot's linked box — shown as a warning
  // placeholder instead of the generic empty-slot one.
  final bool hasError;

  const PedigreeTreeCanvasNode({
    required this.ringNumber,
    this.name,
    this.gender,
    this.description,
    this.isLinked = false,
    this.hasPhoto = false,
    this.isDirty = false,
    this.hasError = false,
  });

  bool get isFilled => ringNumber.trim().isNotEmpty;
}

class PedigreeTreeCanvasLP {
  final double nodeW;
  final double nodeH;
  final double hGap;
  final double vGap;
  final double headerH;

  const PedigreeTreeCanvasLP({
    required this.nodeW,
    required this.nodeH,
    this.hGap = 12.0,
    this.vGap = 6.0,
    this.headerH = 28.0,
  });
}

class _NodeLayout {
  final String path;
  final double left;
  final double top;

  const _NodeLayout({
    required this.path,
    required this.left,
    required this.top,
  });

  Offset centerLeft(PedigreeTreeCanvasLP lp) =>
      Offset(left, top + lp.nodeH / 2 + lp.headerH);
  Offset centerRight(PedigreeTreeCanvasLP lp) =>
      Offset(left + lp.nodeW, top + lp.nodeH / 2 + lp.headerH);
}

/// Overrides how a single card renders — used by callers whose cards need
/// more than tap-to-select (e.g. inline per-field editing). The canvas still
/// owns layout/lines/zoom; a supplied builder is responsible for its own
/// gestures (the canvas won't also wrap it in a tap handler).
typedef PedigreeTreeCardBuilder =
    Widget Function(
      BuildContext context,
      String position,
      PedigreeTreeCanvasNode? node,
      bool selected,
      double width,
      double height,
    );

/// Zoomable/pannable tree canvas shared by the AI-scan review editor
/// (editable, tap-to-edit) and the scan-detail preview (read-only) —
/// generation columns left→right, connector lines, father-branch above
/// mother-branch, matching the saved pedigree tree's visual language.
class PedigreeTreeCanvas extends StatefulWidget {
  final Map<String, PedigreeTreeCanvasNode> nodes;
  final int maxGen;
  final String? selectedPath;
  // Null means read-only — cards render but don't respond to taps. Ignored
  // for a position once [cardBuilder] is supplied — that builder owns taps.
  final ValueChanged<String>? onNodeTapped;
  // Read-only previews skip the dashed "+" placeholder and connector lines
  // for unmapped slots — there's nothing there to add.
  final bool showEmptyPlaceholders;
  // Custom per-card rendering (e.g. inline-editable cards). Falls back to
  // the built-in card when omitted.
  final PedigreeTreeCardBuilder? cardBuilder;

  const PedigreeTreeCanvas({
    super.key,
    required this.nodes,
    required this.maxGen,
    this.selectedPath,
    this.onNodeTapped,
    this.showEmptyPlaceholders = true,
    this.cardBuilder,
  });

  @override
  State<PedigreeTreeCanvas> createState() => _PedigreeTreeCanvasState();
}

class _PedigreeTreeCanvasState extends State<PedigreeTreeCanvas> {
  static const double _minScale = 0.4;
  static const double _maxScale = 2.5;

  final _transformController = TransformationController();
  // Auto-fit once per generation count, so adding a generation re-fits but
  // typing/mapping edits at the same depth don't fight the user's zoom.
  int? _fittedMaxGen;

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
        // Tight column/row gaps — cards read as one connected tree instead
        // of scattered islands.
        const hGap = 12.0;
        const vGap = 6.0;
        const padding = 32.0;
        final totalCols = widget.maxGen + 1;
        final fittedW =
            (constraints.maxWidth - padding - hGap * (totalCols - 1)) /
            totalCols;
        final nodeW = fittedW.clamp(170.0, 230.0);
        final nodeH = (nodeW * 0.78).clamp(140.0, 180.0);
        final lp = PedigreeTreeCanvasLP(
          nodeW: nodeW,
          nodeH: nodeH,
          hGap: hGap,
          vGap: vGap,
        );

        final totalSlots = math.max(1, 1 << widget.maxGen);
        final nodeAreaH = totalSlots * (lp.nodeH + lp.vGap) - lp.vGap;

        final layouts = <_NodeLayout>[];
        for (int gen = 0; gen <= widget.maxGen; gen++) {
          final cellH = (nodeAreaH + lp.vGap) / math.max(1, 1 << gen);
          for (final path in PedigreeNode.positionsForGeneration(gen)) {
            final slot = PedigreeNode.slotIndex(path);
            layouts.add(
              _NodeLayout(
                path: path,
                left: gen * (lp.nodeW + lp.hGap),
                top: slot * cellH + (cellH - lp.nodeH) / 2,
              ),
            );
          }
        }

        final visiblePaths = widget.showEmptyPlaceholders
            ? {for (final nl in layouts) nl.path}
            : {
                for (final nl in layouts)
                  if (widget.nodes.containsKey(nl.path)) nl.path,
              };

        final contentW = totalCols * (lp.nodeW + lp.hGap) - lp.hGap;
        final contentH = lp.headerH + nodeAreaH + 24;
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);

        if (_fittedMaxGen != widget.maxGen) {
          _fittedMaxGen = widget.maxGen;
          _fitToScreen(contentW, contentH, viewport);
        }

        return Stack(
          children: [
            InteractiveViewer(
              transformationController: _transformController,
              constrained: false,
              minScale: _minScale,
              maxScale: _maxScale,
              boundaryMargin: const EdgeInsets.all(300),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: contentW,
                  height: contentH,
                  child: Stack(
                    children: [
                      for (int gen = 0; gen <= widget.maxGen; gen++)
                        Positioned(
                          left: gen * (lp.nodeW + lp.hGap),
                          top: 0,
                          width: lp.nodeW,
                          height: lp.headerH,
                          child: Center(
                            child: Text(
                              PedigreeNode.generationName(gen),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.pedigreeGenerationColor(gen),
                              ),
                            ),
                          ),
                        ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _TreeCanvasLinesPainter(
                            layouts: layouts,
                            nodes: widget.nodes,
                            visiblePaths: visiblePaths,
                            lp: lp,
                          ),
                        ),
                      ),
                      for (final nl in layouts)
                        if (visiblePaths.contains(nl.path))
                          Positioned(
                            left: nl.left,
                            top: lp.headerH + nl.top,
                            child: widget.cardBuilder != null
                                ? widget.cardBuilder!(
                                    context,
                                    nl.path,
                                    widget.nodes[nl.path],
                                    widget.selectedPath == nl.path,
                                    lp.nodeW,
                                    lp.nodeH,
                                  )
                                : _TreeCanvasNodeCard(
                                    node: widget.nodes[nl.path],
                                    position: nl.path,
                                    selected: widget.selectedPath == nl.path,
                                    width: lp.nodeW,
                                    height: lp.nodeH,
                                    onTap: widget.onNodeTapped == null
                                        ? null
                                        : () => widget.onNodeTapped!(nl.path),
                                  ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: _TreeCanvasZoomControls(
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

// ── Tree connector lines ───────────────────────────────────────────────────────

class _TreeCanvasLinesPainter extends CustomPainter {
  final List<_NodeLayout> layouts;
  final Map<String, PedigreeTreeCanvasNode> nodes;
  final Set<String> visiblePaths;
  final PedigreeTreeCanvasLP lp;

  const _TreeCanvasLinesPainter({
    required this.layouts,
    required this.nodes,
    required this.visiblePaths,
    required this.lp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final filledPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final emptyPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final layoutMap = {for (final l in layouts) l.path: l};

    for (final nl in layouts) {
      if (nl.path.isEmpty) continue;
      if (!visiblePaths.contains(nl.path)) continue;
      final parentPath = nl.path.substring(0, nl.path.length - 1);
      if (!visiblePaths.contains(parentPath)) continue;
      final parentLayout = layoutMap[parentPath];
      if (parentLayout == null) continue;

      final childFilled = nodes[nl.path]?.isFilled == true;
      final start = parentLayout.centerRight(lp);
      final end = nl.centerLeft(lp);
      final midX = (start.dx + end.dx) / 2;

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(midX, start.dy, midX, end.dy, end.dx, end.dy);

      canvas.drawPath(path, childFilled ? filledPaint : emptyPaint);
    }
  }

  @override
  bool shouldRepaint(_TreeCanvasLinesPainter old) => true;
}

// ── Zoom controls ───────────────────────────────────────────────────────────────

class _TreeCanvasZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;

  const _TreeCanvasZoomControls({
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
          _TreeCanvasZoomButton(icon: Icons.add_rounded, onTap: onZoomIn),
          const Divider(height: 1),
          _TreeCanvasZoomButton(
            icon: Icons.center_focus_strong_rounded,
            onTap: onFit,
          ),
          const Divider(height: 1),
          _TreeCanvasZoomButton(icon: Icons.remove_rounded, onTap: onZoomOut),
        ],
      ),
    );
  }
}

class _TreeCanvasZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TreeCanvasZoomButton({required this.icon, required this.onTap});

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

// A bare TextStyle inherits from the ambient DefaultTextStyle when rendered
// by a real Text widget (Text/RichText merge the two internally). Measuring
// with the bare style alone under-counts height/wrapping whenever the
// DefaultTextStyle supplies non-default height, letterSpacing, or font —
// exactly what caused these cards to overflow despite the "measured" line
// height, since the measurement wasn't seeing what Text would actually use.
TextStyle _resolveCardTextStyle(BuildContext context, TextStyle style) {
  return style.inherit
      ? DefaultTextStyle.of(context).style.merge(style)
      : style;
}

// How many lines [text] naturally wraps to at [maxWidth] with [style] — used
// instead of a hardcoded line cap so a short name only claims one line and a
// long one can claim more, with whatever's left going to the description.
int pedigreeCardWrappedLineCount(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth,
) {
  if (text.isEmpty || maxWidth <= 0) return 0;
  final painter = TextPainter(
    text: TextSpan(text: text, style: _resolveCardTextStyle(context, style)),
    textDirection: Directionality.of(context),
  )..layout(maxWidth: maxWidth);
  return painter.computeLineMetrics().length;
}

// The actual rendered height of a single line in [style] — measured rather
// than assumed (fontSize * some constant), since font metrics (e.g. Cairo)
// don't follow a fixed ratio and an assumed multiplier drifts out of sync
// with real layout, causing bottom overflow.
double pedigreeCardLineHeight(BuildContext context, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Ag', style: _resolveCardTextStyle(context, style)),
    textDirection: Directionality.of(context),
  )..layout();
  final metrics = painter.computeLineMetrics();
  return metrics.isEmpty ? (style.fontSize ?? 14) * 1.2 : metrics.first.height;
}

// ── Node card ─────────────────────────────────────────────────────────────────

class _TreeCanvasNodeCard extends StatelessWidget {
  final PedigreeTreeCanvasNode? node;
  final String position;
  final bool selected;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const _TreeCanvasNodeCard({
    required this.node,
    required this.position,
    required this.selected,
    required this.width,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ring = node?.ringNumber.trim() ?? '';
    final name = node?.name?.trim() ?? '';
    final genColor = AppColors.pedigreeGenerationColor(position.length);

    if (ring.isEmpty) {
      final hasError = node?.hasError == true;
      final tint = hasError ? AppColors.error : AppColors.primary;
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.purple : tint.withValues(alpha: 0.3),
              width: selected ? 2.2 : 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasError
                    ? Icons.warning_amber_rounded
                    : onTap == null
                    ? Icons.help_outline_rounded
                    : Icons.add_circle_outline,
                color: tint,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                PedigreeNode.positionLabel(position),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 9, color: tint),
              ),
            ],
          ),
        ),
      );
    }

    final borderColor = selected
        ? AppColors.purple
        : node?.isDirty == true
        ? AppColors.success
        : AppColors.border;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: selected ? 2.2 : 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
              decoration: BoxDecoration(
                color: genColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(9),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      ring,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: genColor,
                        fontFamily: 'monospace',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (node?.gender == 'male')
                    const Icon(
                      Icons.male_rounded,
                      size: 12,
                      color: AppColors.blue,
                    )
                  else if (node?.gender == 'female')
                    const Icon(
                      Icons.female_rounded,
                      size: 12,
                      color: AppColors.purple,
                    ),
                  if (node?.isLinked == true)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: Icon(
                        Icons.link_rounded,
                        size: 12,
                        color: genColor,
                      ),
                    ),
                  if (node?.hasPhoto == true)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: Icon(
                        Icons.photo_rounded,
                        size: 12,
                        color: genColor,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                // The description can be long — size it to exactly how many
                // lines fit the remaining body height so it uses all the
                // space it can, but ellipsizes cleanly at the container's
                // edge instead of overflowing it.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const nameFontSize = 9.5;
                    const descFontSize = 8.5;
                    const lineHeight = 1.15;
                    const rowGap = 2.0;
                    const nameStyle = TextStyle(
                      fontSize: nameFontSize,
                      height: lineHeight,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    );
                    const descStyle = TextStyle(
                      fontSize: descFontSize,
                      height: lineHeight,
                      color: AppColors.textHint,
                    );
                    final description = node?.description?.trim();
                    final hasDescription =
                        description != null && description.isNotEmpty;
                    final nameLineH = pedigreeCardLineHeight(
                      context,
                      nameStyle,
                    );
                    final descLineH = pedigreeCardLineHeight(
                      context,
                      descStyle,
                    );

                    // Only claim as many name lines as the name actually
                    // needs (measured, not assumed) — leaving the rest of
                    // the card to the description.
                    final naturalNameLines = name.isEmpty
                        ? 0
                        : pedigreeCardWrappedLineCount(
                            context,
                            name,
                            nameStyle,
                            constraints.maxWidth,
                          );
                    final maxNameH = hasDescription
                        ? constraints.maxHeight - rowGap - descLineH
                        : constraints.maxHeight;
                    final nameMaxLines = naturalNameLines == 0
                        ? 0
                        : math.max(
                            1,
                            math.min(
                              naturalNameLines,
                              (maxNameH / nameLineH).floor(),
                            ),
                          );
                    final nameRowH = name.isEmpty
                        ? 0.0
                        : nameMaxLines * nameLineH + rowGap;
                    final descMaxLines = !hasDescription || descLineH <= 0
                        ? 0
                        : math.max(
                            0,
                            ((constraints.maxHeight - nameRowH) / descLineH)
                                .floor(),
                          );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (name.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: rowGap),
                            child: Text(
                              name,
                              style: nameStyle,
                              maxLines: nameMaxLines,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (hasDescription && descMaxLines > 0)
                          Text(
                            description,
                            style: descStyle,
                            maxLines: descMaxLines,
                            overflow: TextOverflow.ellipsis,
                          )
                        else if (!hasDescription)
                          Text(
                            PedigreeNode.positionLabel(position),
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
