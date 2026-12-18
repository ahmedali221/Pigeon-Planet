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
  final double hGap;
  final double vGap;
  final double headerH;

  const PedigreeTreeCanvasLP({
    required this.nodeW,
    this.hGap = 12.0,
    this.vGap = 6.0,
    this.headerH = 28.0,
  });
}

// Every node now has its own height (grown to fit its name/description, see
// [pedigreeCardContentHeight]) instead of one size shared by the whole tree.
class _NodeLayout {
  final String path;
  final double left;
  final double top;
  final double height;

  const _NodeLayout({
    required this.path,
    required this.left,
    required this.top,
    required this.height,
  });

  Offset centerLeft(PedigreeTreeCanvasLP lp) =>
      Offset(left, top + height / 2 + lp.headerH);
  Offset centerRight(PedigreeTreeCanvasLP lp) =>
      Offset(left + lp.nodeW, top + height / 2 + lp.headerH);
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

  /// Pans the canvas enclosing [cardContext] (no zoom change) so that card
  /// sits inside the part of the viewport above [visibleBottom] (a global
  /// y) — used to keep a card in view while an overlay (e.g. the color
  /// sheet) covers the lower part of the screen. Returns the transform to
  /// hand back to [restoreTransform] afterwards, or null when [cardContext]
  /// isn't inside a canvas or no pan was needed.
  static Matrix4? revealCard(
    BuildContext cardContext, {
    required double visibleBottom,
  }) {
    final state = cardContext
        .findAncestorStateOfType<_PedigreeTreeCanvasState>();
    final cardBox = cardContext.findRenderObject();
    if (state == null || cardBox is! RenderBox || !cardBox.hasSize) {
      return null;
    }
    final cardRect = cardBox.localToGlobal(Offset.zero) & cardBox.size;
    return state._reveal(cardRect, visibleBottom);
  }

  /// Animates the canvas enclosing [cardContext] back to [transform] (as
  /// returned by [revealCard]).
  static void restoreTransform(BuildContext cardContext, Matrix4 transform) {
    cardContext.findAncestorStateOfType<_PedigreeTreeCanvasState>()?._animateTo(
      transform,
    );
  }
}

class _PedigreeTreeCanvasState extends State<PedigreeTreeCanvas>
    with SingleTickerProviderStateMixin {
  // Low enough that _fitToScreen can always shrink a full, tall tree (deep
  // generations with long multi-line OCR text routinely need well under 40%
  // to fit) — otherwise the fit clamps short, the deepest generation lands
  // outside the viewport, and it reads as "missing" until manually panned to.
  static const double _minScale = 0.1;
  static const double _maxScale = 2.5;

  final _transformController = TransformationController();
  // Auto-fit once per generation count, so adding a generation re-fits but
  // typing/mapping edits at the same depth don't fight the user's zoom.
  int? _fittedMaxGen;

  late final AnimationController _panController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  Animation<Matrix4>? _panAnimation;

  @override
  void initState() {
    super.initState();
    _panController.addListener(() {
      final animation = _panAnimation;
      if (animation != null) _transformController.value = animation.value;
    });
  }

  @override
  void dispose() {
    _panController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    if (!mounted) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _transformController.value = target;
      return;
    }
    _panAnimation =
        Matrix4Tween(
          begin: _transformController.value.clone(),
          end: target,
        ).animate(
          CurvedAnimation(parent: _panController, curve: Curves.easeOutCubic),
        );
    _panController.forward(from: 0);
  }

  // Global-coordinate pan that brings [cardRect] inside this canvas's
  // viewport, clipped at [visibleBottom]. Translation deltas in global px
  // equal deltas in viewport px, since only the content is scaled.
  Matrix4? _reveal(Rect cardRect, double visibleBottom) {
    final viewportBox = context.findRenderObject();
    if (viewportBox is! RenderBox || !viewportBox.hasSize) return null;
    final viewport = viewportBox.localToGlobal(Offset.zero) & viewportBox.size;
    const margin = 12.0;
    final top = viewport.top + margin;
    final bottom = math.min(viewport.bottom, visibleBottom) - margin;
    final left = viewport.left + margin;
    final right = viewport.right - margin;

    double dy = 0;
    if (cardRect.height > bottom - top || cardRect.top < top) {
      dy = top - cardRect.top;
    } else if (cardRect.bottom > bottom) {
      dy = bottom - cardRect.bottom;
    }
    double dx = 0;
    if (cardRect.width > right - left || cardRect.left < left) {
      dx = left - cardRect.left;
    } else if (cardRect.right > right) {
      dx = right - cardRect.right;
    }
    if (dx == 0 && dy == 0) return null;

    final previous = _transformController.value.clone();
    _animateTo(
      Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..multiply(previous),
    );
    return previous;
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
        const hGap = 4.0;
        const vGap = 3.0;
        const padding = 20.0;
        final totalCols = widget.maxGen + 1;
        final fittedW =
            (constraints.maxWidth - padding - hGap * (totalCols - 1)) /
            totalCols;
        final nodeW = fittedW.clamp(200.0, 260.0);
        final lp = PedigreeTreeCanvasLP(nodeW: nodeW, hGap: hGap, vGap: vGap);

        final visiblePaths = <String>{
          for (int gen = 0; gen <= widget.maxGen; gen++)
            for (final path in PedigreeNode.positionsForGeneration(gen))
              if (widget.showEmptyPlaceholders ||
                  widget.nodes.containsKey(path))
                path,
        };

        // Every card in a generation shares that generation's height — the
        // tallest content any node in that column needs (see
        // [pedigreeCardContentHeight]) — so typing a longer note into one
        // card grows every card in its column together, not just itself.
        final colHeights = <int, double>{};
        for (final path in visiblePaths) {
          final needed = pedigreeCardContentHeight(
            context,
            widget.nodes[path],
            nodeW,
          );
          final gen = path.length;
          colHeights[gen] = math.max(colHeights[gen] ?? 0.0, needed);
        }
        final ownHeights = <String, double>{
          for (final path in visiblePaths) path: colHeights[path.length]!,
        };

        // Bottom-up: each node's vertical span is at least its own height,
        // but grows to fit its two children (stacked with a gap) if those
        // need more room — same shape a family-tree chart is drawn in.
        final subtreeHeights = <String, double>{};
        double computeSubtreeHeight(String path, int gen) {
          if (!visiblePaths.contains(path)) return 0.0;
          final own = ownHeights[path]!;
          if (gen >= widget.maxGen) {
            return subtreeHeights[path] = own;
          }
          final fatherPath = '${path}f';
          final motherPath = '${path}m';
          final fatherVisible = visiblePaths.contains(fatherPath);
          final motherVisible = visiblePaths.contains(motherPath);
          final fatherH = fatherVisible
              ? computeSubtreeHeight(fatherPath, gen + 1)
              : 0.0;
          final motherH = motherVisible
              ? computeSubtreeHeight(motherPath, gen + 1)
              : 0.0;
          final childrenH =
              fatherH + motherH + (fatherVisible && motherVisible ? vGap : 0);
          return subtreeHeights[path] = math.max(own, childrenH);
        }

        computeSubtreeHeight('', 0);

        // Top-down: position each node centered within its span, then lay
        // its children out stacked inside that same span.
        final layouts = <_NodeLayout>[];
        void assignTop(String path, int gen, double top) {
          if (!visiblePaths.contains(path)) return;
          final subtreeH = subtreeHeights[path]!;
          final ownH = ownHeights[path]!;
          layouts.add(
            _NodeLayout(
              path: path,
              left: gen * (lp.nodeW + lp.hGap),
              top: top + (subtreeH - ownH) / 2,
              height: ownH,
            ),
          );
          if (gen >= widget.maxGen) return;
          final fatherPath = '${path}f';
          final motherPath = '${path}m';
          final fatherVisible = visiblePaths.contains(fatherPath);
          final motherVisible = visiblePaths.contains(motherPath);
          var cursor = top;
          if (fatherVisible) {
            assignTop(fatherPath, gen + 1, cursor);
            cursor += subtreeHeights[fatherPath]! + (motherVisible ? vGap : 0);
          }
          if (motherVisible) {
            assignTop(motherPath, gen + 1, cursor);
          }
        }

        assignTop('', 0, 0);

        final contentW = totalCols * (lp.nodeW + lp.hGap) - lp.hGap;
        final contentH = lp.headerH + (subtreeHeights[''] ?? 0.0) + 24;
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
                                    nl.height,
                                  )
                                : _TreeCanvasNodeCard(
                                    node: widget.nodes[nl.path],
                                    position: nl.path,
                                    selected: widget.selectedPath == nl.path,
                                    width: lp.nodeW,
                                    height: nl.height,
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

// Cards below this height look identical to the old fixed-size grid — a
// node only grows past it once its name/description genuinely need the
// room. Kept as the floor for empty/unfilled slots too, so those still
// render at the familiar placeholder size.
const double pedigreeCardMinHeight = 150.0;

// Size of the palette (edit-style) icon in the inline-editable card header —
// the largest header icon, so it sets that header's minimum height.
const double pedigreeCardPaletteIconSize = 20.0;

const TextStyle _cardRingStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.bold,
  fontFamily: 'monospace',
);
const TextStyle _cardNameStyle = TextStyle(
  fontSize: 9.5,
  height: 1.15,
  fontWeight: FontWeight.w600,
);
const TextStyle _cardDescStyle = TextStyle(fontSize: 8.5, height: 1.15);

// The exact card height needed to show [node]'s ring header plus its full
// name/description with no ellipsis, at a card of width [nodeW] — the tree
// layout uses this to size (and space out) every node's slot, and the
// default/inline-editable cards mirror the same padding and styles so what
// gets reserved always matches what actually gets drawn.
double pedigreeCardContentHeight(
  BuildContext context,
  PedigreeTreeCanvasNode? node,
  double nodeW,
) {
  if (node == null || !node.isFilled) return pedigreeCardMinHeight;

  const headerVPad = 12.0; // 6 + 6, matches the header Container's padding
  const bodyHPad = 16.0; // 8 + 8
  const bodyVPad = 8.0; // 4 + 4
  const rowGap = 2.0;

  final ringLineH = pedigreeCardLineHeight(context, _cardRingStyle);
  final nameLineH = pedigreeCardLineHeight(context, _cardNameStyle);
  final descLineH = pedigreeCardLineHeight(context, _cardDescStyle);
  final contentW = math.max(0.0, nodeW - bodyHPad);

  // Ring rarely wraps, but it's editable/measured the same bulk, no-ellipsis
  // way as name/description now, so a long one still gets the room it needs.
  final ring = node.ringNumber.trim();
  final ringLines = ring.isEmpty
      ? 1
      : pedigreeCardWrappedLineCount(context, ring, _cardRingStyle, contentW);
  // Inline-editable header (4 + 4 padding) must also fit the palette icon.
  final headerH = math.max(
    ringLines * ringLineH + headerVPad,
    pedigreeCardPaletteIconSize + 8.0,
  );

  final name = node.name?.trim() ?? '';
  final description = node.description?.trim() ?? '';
  final nameLines = name.isEmpty
      ? 0
      : pedigreeCardWrappedLineCount(context, name, _cardNameStyle, contentW);
  // Empty description still reserves one line — it renders as a fallback
  // (read-only card) or an "+ Add description" placeholder (editable card).
  final descLines = description.isEmpty
      ? 1
      : pedigreeCardWrappedLineCount(
          context,
          description,
          _cardDescStyle,
          contentW,
        );

  final bodyH =
      bodyVPad +
      nameLines * nameLineH +
      (nameLines > 0 ? rowGap : 0.0) +
      descLines * descLineH;

  return math.max(pedigreeCardMinHeight, headerH + bodyH);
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

    final description = node?.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        // A floor, not a fixed size — [height] already matches this node's
        // measured content (see [pedigreeCardContentHeight]), but staying a
        // minHeight rather than a hard height means a rare mismatch between
        // the estimate and Flutter's actual text layout just grows the card
        // a little further instead of clipping/overflowing it.
        constraints: BoxConstraints(minHeight: height),
        child: Container(
          width: width,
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
          // Ring/name/description are pedigree data — always pasted in
          // English/Latin script regardless of app locale — so this card's
          // content forces LTR instead of following the ambient (possibly
          // RTL) Directionality.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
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
                          style: _cardRingStyle.copyWith(color: genColor),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  // No line caps or ellipsis — the card is already sized to
                  // fit this content exactly, so it just renders in full.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (name.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            name,
                            style: _cardNameStyle.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      Text(
                        hasDescription
                            ? description
                            : PedigreeNode.positionLabel(position),
                        style: _cardDescStyle.copyWith(
                          color: hasDescription
                              ? AppColors.textPrimary
                              : AppColors.textHint,
                        ),
                      ),
                    ],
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
