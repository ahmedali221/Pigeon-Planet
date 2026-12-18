import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../model/pedigree_tree_model.dart';

/// Builds the widget shown for one grid cell. [node] is null for a
/// generation slot the user has no saved bird for — callers should still
/// return a same-shaped placeholder card rather than an empty box, so the
/// printed grid stays a complete rectangle.
typedef PedigreeCardBuilder =
    Widget Function(
      PedigreeNode? node,
      String position,
      int generation,
      double width,
      double height,
    );

/// Optional decoration painted *behind* every card (e.g. connector lines
/// between a parent card and its two child cards). Receives the exact
/// on-screen rect assigned to every rendered position (including empty
/// slots) and the overall canvas size.
typedef PedigreeLayoutOverlayBuilder =
    Widget Function(Map<String, Rect> cellRects, Size size);

/// Font/padding/line-count breakpoints shared by every template's card
/// content — a card's total size is fixed by its generation rather than its
/// content, so text must adapt to the box instead of growing it.
class PedigreeCertificateCardMetrics {
  final EdgeInsets headerPadding;
  final EdgeInsets bodyPadding;
  final double ringFontSize;
  final double nameFontSize;
  final double detailFontSize;
  final double lineHeight;
  final double rowGap;
  final double cornerRadius;
  final double editIconSize;
  final int nameMaxLines;
  final int detailMaxLines;
  final bool showBody;

  const PedigreeCertificateCardMetrics({
    required this.headerPadding,
    required this.bodyPadding,
    required this.ringFontSize,
    required this.nameFontSize,
    required this.detailFontSize,
    required this.lineHeight,
    required this.rowGap,
    required this.cornerRadius,
    required this.editIconSize,
    required this.nameMaxLines,
    required this.detailMaxLines,
    required this.showBody,
  });

  factory PedigreeCertificateCardMetrics.resolve(double width, double height) {
    if (height < 30) {
      return PedigreeCertificateCardMetrics(
        headerPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        bodyPadding: EdgeInsets.zero,
        ringFontSize: (height * 0.34).clamp(6.0, 8.0),
        nameFontSize: 0,
        detailFontSize: 0,
        lineHeight: 1,
        rowGap: 0,
        cornerRadius: 2,
        editIconSize: 6,
        nameMaxLines: 0,
        detailMaxLines: 0,
        showBody: false,
      );
    }

    if (height < 60) {
      return PedigreeCertificateCardMetrics(
        headerPadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        bodyPadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        ringFontSize: (height * 0.24).clamp(7.0, 10.0),
        nameFontSize: 8.5,
        detailFontSize: 7,
        lineHeight: 1.05,
        rowGap: 1,
        cornerRadius: 2.5,
        editIconSize: 7,
        nameMaxLines: 1,
        detailMaxLines: 1,
        showBody: true,
      );
    }

    if (height < 120 || width < 145) {
      return const PedigreeCertificateCardMetrics(
        headerPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        bodyPadding: EdgeInsets.fromLTRB(5, 3, 5, 3),
        ringFontSize: 11.5,
        nameFontSize: 11,
        detailFontSize: 9,
        lineHeight: 1.1,
        rowGap: 2,
        cornerRadius: 3,
        editIconSize: 9,
        nameMaxLines: 1,
        detailMaxLines: 1,
        showBody: true,
      );
    }

    return const PedigreeCertificateCardMetrics(
      headerPadding: EdgeInsets.fromLTRB(8, 5, 8, 4),
      bodyPadding: EdgeInsets.fromLTRB(8, 6, 8, 6),
      ringFontSize: 22,
      nameFontSize: 19,
      detailFontSize: 13,
      lineHeight: 1.2,
      rowGap: 3,
      cornerRadius: 4,
      editIconSize: 12,
      nameMaxLines: 2,
      detailMaxLines: 2,
      showBody: true,
    );
  }
}

/// Lays out generations left-to-right with every card in a generation
/// sharing one fixed width/height — the height doubles for each generation
/// closer to the root (halving the slot count). The subject's own card
/// (generation 0) is not part of that doubling grid — it's a standalone info
/// box kept at a fixed, modest height and vertically centered.
///
/// Shared by every certificate template: only card *content/decoration*
/// (via [cardBuilder]) and an optional decorative underlay (via
/// [layoutOverlayBuilder]) differ between templates — the position/size math
/// itself must stay identical everywhere so a chosen generation depth looks
/// consistent regardless of which template renders it.
class PedigreeCertificateGrid extends StatelessWidget {
  static const double columnGap = 6.0;
  // The gap between the subject's own card and the first ancestor
  // generation is tighter still than the gap between ancestor generations.
  static const double rootColumnGap = 4.0;
  static const double compactColumnGap = 4.0;
  static const double compactRootColumnGap = 2.0;
  static const double vGap = 8.0;
  // Fixed height of the deepest generation's cards; every shallower
  // generation's card height is this value doubled once per generation.
  static const double leafCardHeight = 130.0;
  // Minimum height of the subject's own card for a shallow tree — for
  // deeper trees it grows toward (but noticeably shorter than) its own
  // generation-1 (parents) card height, so it scales with tree depth
  // without ever matching or dwarfing the ancestor columns.
  static const double rootCardHeight = 200.0;
  static const double rootGrowthFactor = 0.5;

  // Sum of the gaps between every consecutive pair of rendered generations
  // — used by the caller to divide a fixed total width evenly across
  // whatever number of generations/cards are actually being shown.
  static double gapBetween(
    int previousGeneration,
    int generation, {
    bool compact = false,
  }) {
    if (previousGeneration == 0 && generation == 1) {
      return compact ? compactRootColumnGap : rootColumnGap;
    }
    return compact ? compactColumnGap : columnGap;
  }

  static double totalGapWidth(List<int> generations, {bool compact = false}) {
    var total = 0.0;
    for (var i = 1; i < generations.length; i++) {
      total += gapBetween(generations[i - 1], generations[i], compact: compact);
    }
    return total;
  }

  final PedigreeTree tree;
  final List<int> generations;
  final double cardWidth;
  final PedigreeCardBuilder cardBuilder;
  final PedigreeLayoutOverlayBuilder? layoutOverlayBuilder;

  const PedigreeCertificateGrid({
    super.key,
    required this.tree,
    required this.generations,
    required this.cardWidth,
    required this.cardBuilder,
    this.layoutOverlayBuilder,
  });

  @override
  Widget build(BuildContext context) {
    // Beyond 4 generations the doubling grid's absolute positions blow up
    // exponentially (each shallower generation's cell doubles again),
    // leaving huge dead gaps once cards stop filling them — a compact flow
    // layout keeps cards close together and the whole tree readable on one
    // page instead.
    if (generations.length > 4) {
      return _CompactPedigreeCertificateGrid(
        tree: tree,
        generations: generations,
        cardWidth: cardWidth,
        cardBuilder: cardBuilder,
        layoutOverlayBuilder: layoutOverlayBuilder,
      );
    }

    final maxGen = generations.last;
    final leafCellHeight = leafCardHeight + vGap;
    final totalSlotsAtMaxGen = 1 << maxGen;
    final nodeAreaHeight = totalSlotsAtMaxGen * leafCellHeight - vGap;
    final totalHeight = nodeAreaHeight + vGap;
    // Root height grows toward a fraction of its own generation-1 (parents)
    // cell height once the tree has ancestors, clamped to never shrink below
    // the compact minimum nor exceed the total node area.
    final gen1CellHeight = maxGen == 0
        ? nodeAreaHeight
        : (leafCellHeight * (1 << (maxGen - 1)) - vGap) * rootGrowthFactor;
    final resolvedRootHeight = math.min(
      math.max(rootCardHeight, gen1CellHeight),
      nodeAreaHeight,
    );

    // Column gaps aren't uniform — the root-to-first-generation gap is
    // tighter than the gap between ancestor generations.
    final lefts = <int, double>{};
    for (var i = 0; i < generations.length; i++) {
      final gen = generations[i];
      if (i == 0) {
        lefts[gen] = 0;
        continue;
      }
      final prevGen = generations[i - 1];
      final gap = gapBetween(prevGen, gen);
      lefts[gen] = lefts[prevGen]! + cardWidth + gap;
    }
    final totalWidth = lefts[generations.last]! + cardWidth;

    final rects = <String, Rect>{};
    final children = <Widget>[];
    for (var i = 0; i < generations.length; i++) {
      final gen = generations[i];
      final left = lefts[gen]!;
      final isRoot = gen == 0;
      final cellHeight = leafCellHeight * (1 << (maxGen - gen));
      final cardHeight = isRoot ? resolvedRootHeight : cellHeight - vGap;

      for (final position in PedigreeNode.positionsForGeneration(gen)) {
        final node = tree.nodes[position];
        final slot = PedigreeNode.slotIndex(position);
        final top = isRoot
            ? vGap / 2 + (nodeAreaHeight - resolvedRootHeight) / 2
            : slot * cellHeight + vGap / 2;

        rects[position] = Rect.fromLTWH(left, top, cardWidth, cardHeight);
        children.add(
          Positioned(
            left: left,
            top: top,
            child: cardBuilder(node, position, gen, cardWidth, cardHeight),
          ),
        );
      }
    }

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: Stack(
        children: [
          if (layoutOverlayBuilder != null)
            Positioned.fill(
              child: layoutOverlayBuilder!(
                rects,
                Size(totalWidth, totalHeight),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Adaptive lineage grid used once five or more columns are visible.
///
/// The deepest generation establishes a compact vertical rhythm. Every
/// shallower generation gets a cell twice as tall, but its visible card is
/// capped at [maxCardHeight] and centered inside that lineage cell. Because
/// every cell is exactly twice the next generation's cell height, each card's
/// center is the midpoint of its two descendants in the following column.
/// The first two ancestor generations fill their cells with only
/// [recentGenerationGap] between sibling cards, combining close spacing with
/// exact midpoint alignment. Distant generations progressively become compact
/// rows without making the certificate thousands of pixels tall.
class _CompactPedigreeCertificateGrid extends StatelessWidget {
  static const double maxCardHeight = 260.0;
  static const double baseTreeHeight = 1056.0;
  static const double recentGenerationGap = 8.0;

  final PedigreeTree tree;
  final List<int> generations;
  final double cardWidth;
  final PedigreeCardBuilder cardBuilder;
  final PedigreeLayoutOverlayBuilder? layoutOverlayBuilder;

  const _CompactPedigreeCertificateGrid({
    required this.tree,
    required this.generations,
    required this.cardWidth,
    required this.cardBuilder,
    this.layoutOverlayBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final maxGen = generations.last;
    const totalHeight = baseTreeHeight;
    final deepestSlotCount = 1 << maxGen;
    final leafCellHeight = totalHeight / deepestSlotCount;
    final verticalGap = (leafCellHeight * 0.08).clamp(1.5, 6.0);

    final lefts = <int, double>{};
    for (var i = 0; i < generations.length; i++) {
      final gen = generations[i];
      if (i == 0) {
        lefts[gen] = 0;
        continue;
      }
      final previousGeneration = generations[i - 1];
      lefts[gen] =
          lefts[previousGeneration]! +
          cardWidth +
          PedigreeCertificateGrid.gapBetween(
            previousGeneration,
            gen,
            compact: true,
          );
    }
    final totalWidth = lefts[generations.last]! + cardWidth;

    final rects = <String, Rect>{};
    final cards = <Widget>[];
    for (final gen in generations) {
      final cellHeight = leafCellHeight * (1 << (maxGen - gen));
      final isRecentAncestor = gen == 1 || gen == 2;
      final gapForGeneration = isRecentAncestor
          ? recentGenerationGap
          : verticalGap;
      final availableCardHeight = cellHeight - gapForGeneration;
      final cardHeight = math.max(
        8.0,
        isRecentAncestor
            ? availableCardHeight
            : math.min(maxCardHeight, availableCardHeight),
      );
      final positions = PedigreeNode.positionsForGeneration(gen);

      for (final position in positions) {
        final node = tree.nodes[position];
        final slot = PedigreeNode.slotIndex(position);
        final top = slot * cellHeight + (cellHeight - cardHeight) / 2;

        rects[position] = Rect.fromLTWH(
          lefts[gen]!,
          top,
          cardWidth,
          cardHeight,
        );
        cards.add(
          Positioned(
            left: lefts[gen]!,
            top: top,
            child: cardBuilder(node, position, gen, cardWidth, cardHeight),
          ),
        );
      }
    }

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: Stack(
        children: [
          if (layoutOverlayBuilder != null)
            Positioned.fill(
              child: layoutOverlayBuilder!(
                rects,
                Size(totalWidth, totalHeight),
              ),
            ),
          ...cards,
        ],
      ),
    );
  }
}
