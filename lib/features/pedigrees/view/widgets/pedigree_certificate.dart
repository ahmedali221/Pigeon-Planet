import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_tree_model.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Contact details shown in the certificate header. Loaded from the current
/// user's profile before the certificate is rendered.
class CertificateOwner {
  final String name;
  final String phone;
  final String country;
  final String address;
  final String? loftName;
  final String? email;

  const CertificateOwner({
    required this.name,
    required this.phone,
    required this.country,
    required this.address,
    this.loftName,
    this.email,
  });

  bool get hasAny =>
      name.isNotEmpty ||
      phone.isNotEmpty ||
      country.isNotEmpty ||
      address.isNotEmpty ||
      loftName?.trim().isNotEmpty == true ||
      email?.trim().isNotEmpty == true;
}

/// Print-only certificate, modelled after the supplied portrait pedigree PDF.
/// It deliberately does not reuse the interactive tree's add-placeholders,
/// but every generation up to [maxGeneration] is always rendered as a full
/// column — slots with no saved bird still show an empty card of the same
/// design so the printed grid stays complete even for a shallow tree.
///
/// Rendered directly (not via an offscreen capture) by the export preview
/// screen so the user sees exactly what will be saved/shared, including any
/// per-card title color customization in [titleColors] (keyed by
/// [PedigreeNode.position] — each bird's card colors independently of its
/// generation).
class PedigreeCertificate extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final Map<String, Color> titleColors;
  // How many generations back (0 = subject only) to render — chosen by the
  // user in the export sheet. Columns beyond the tree's actual data still
  // render, just with empty placeholder cards.
  final int maxGeneration;
  // When set, tapping any card's title header calls this with that card's
  // node position — the preview screen uses it to open the color picker
  // right on the card. A small edit icon shows in the title while
  // [showEditHint] is true; both stay off during the actual export capture.
  final void Function(String position)? onTitleTap;
  final bool showEditHint;

  const PedigreeCertificate({
    super.key,
    required this.tree,
    required this.treeKey,
    required this.owner,
    required this.birdImage,
    required this.titleColors,
    required this.maxGeneration,
    this.onTitleTap,
    this.showEditHint = false,
  });

  @override
  Widget build(BuildContext context) {
    final root = tree.nodes[''];
    final generations = List<int>.generate(maxGeneration + 1, (i) => i);

    final isDeepTree = generations.length > 4;
    final gapWidth = _CertificateTree.totalGapWidth(
      generations,
      compact: isDeepTree,
    );
    // Keep the familiar A4-width layout through five visible columns. For
    // six or seven columns, grow only enough to preserve a useful minimum
    // card width; the preview can pan horizontally and the PDF still scales
    // the complete certificate onto one page.
    final contentWidth = math.max(808.0, generations.length * 124.0 + gapWidth);
    final cardWidth = (contentWidth - gapWidth) / generations.length;
    final effectiveOwner = owner?.hasAny == true
        ? owner!
        : CertificateOwner(
            name: root?.owner?.trim() ?? '',
            phone: '',
            country: '',
            address: '',
          );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.white,
        // Keep exported certificates on a deterministic typeface instead of
        // inheriting the app-wide Cairo theme. Text widgets merge their local
        // size/weight/color into this Mada base style.
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Mada'),
          child: Container(
            width: contentWidth + 32,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CertificateHeader(
                  root: root,
                  treeKey: treeKey,
                  owner: effectiveOwner,
                  birdImage: birdImage,
                ),
                const SizedBox(height: 14),
                Container(height: 2, color: AppColors.primary),
                const SizedBox(height: 10),
                // The tree stays flush against the left margin (its own rows
                // already start there) but centers vertically when it's
                // shorter than the space the page reserves for it.
                Align(
                  alignment: Alignment.centerLeft,
                  child: _CertificateTree(
                    tree: tree,
                    generations: generations,
                    cardWidth: cardWidth,
                    titleColors: titleColors,
                    onTitleTap: onTitleTap,
                    showEditHint: showEditHint,
                  ),
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: const Color(0xFFD0D4D9)),
                const SizedBox(height: 10),
                _CertificateFooter(date: DateTime.now()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CertificateHeader extends StatelessWidget {
  final PedigreeNode? root;
  final String treeKey;
  final CertificateOwner owner;
  final Uint8List? birdImage;

  const _CertificateHeader({
    required this.root,
    required this.treeKey,
    required this.owner,
    required this.birdImage,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ringNumber = root?.ringNumber.trim().isNotEmpty == true
        ? root!.ringNumber
        : treeKey;
    final loftName = owner.loftName?.trim() ?? '';
    // owner.name falls back to the loft name when no display name is set —
    // skip the row when it would just repeat the loft name line below it.
    final ownerNameRaw = owner.name.trim();
    final ownerName = ownerNameRaw == loftName ? '' : ownerNameRaw;
    final email = owner.email?.trim() ?? '';
    final hasContactRow = owner.phone.trim().isNotEmpty;
    final hasAnyDetail =
        ownerName.isNotEmpty ||
        loftName.isNotEmpty ||
        owner.country.isNotEmpty ||
        hasContactRow ||
        email.isNotEmpty;

    return SizedBox(
      height: 178,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 178,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F4),
              border: Border.all(color: const Color(0xFFB8BEC4)),
            ),
            child: birdImage == null
                ? const _CertificatePhotoPlaceholder()
                : Image.memory(
                    birdImage!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 8,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Always English, regardless of app locale — this is a
                  // printed certificate heading, not localized UI copy.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: Text(
                          'Pedigree For Pigeon',
                          style: const TextStyle(
                            fontFamily: 'Mada',
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 165),
                        child: Text(
                          ringNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Mada',
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFB61616),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: !hasAnyDetail
                        ? Text(
                            l.migratedText140,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                          )
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (ownerName.isNotEmpty) ...[
                                  Text(
                                    ownerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                if (loftName.isNotEmpty) ...[
                                  Text(
                                    loftName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                if (owner.country.isNotEmpty) ...[
                                  Text(
                                    owner.country,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                if (hasContactRow) ...[
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phone_outlined,
                                        size: 15,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        owner.phone,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 18),
                                      Flexible(
                                        child: Text(
                                          'WhatsApp  ${owner.phone}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                if (email.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.email_outlined,
                                        size: 15,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificatePhotoPlaceholder extends StatelessWidget {
  const _CertificatePhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.flutter_dash_rounded, size: 52, color: AppColors.textHint),
        SizedBox(height: 8),
        Text(
          l.migratedText138,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontSize: 10, color: AppColors.textHint),
        ),
      ],
    );
  }
}

/// Lays out generations left-to-right with every card in a generation sharing
/// one fixed width/height — the height doubles for each generation closer to
/// the root (halving the slot count), matching the reference PDF's rigid
/// grid instead of a height that flexes with content. The subject's own card
/// (generation 0) is not part of that doubling grid — it's a standalone info
/// box kept at a fixed, modest height and vertically centered.
class _CertificateTree extends StatelessWidget {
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
  final Map<String, Color> titleColors;
  final void Function(String position)? onTitleTap;
  final bool showEditHint;

  const _CertificateTree({
    required this.tree,
    required this.generations,
    required this.cardWidth,
    required this.titleColors,
    this.onTitleTap,
    this.showEditHint = false,
  });

  @override
  Widget build(BuildContext context) {
    // Beyond 4 generations the doubling grid's absolute positions blow up
    // exponentially (each shallower generation's cell doubles again),
    // leaving huge dead gaps once cards stop filling them — a compact flow
    // layout keeps cards close together and the whole tree readable on one
    // page instead.
    if (generations.length > 4) {
      return _CompactCertificateTree(
        tree: tree,
        generations: generations,
        cardWidth: cardWidth,
        titleColors: titleColors,
        onTitleTap: onTitleTap,
        showEditHint: showEditHint,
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

        children.add(
          Positioned(
            left: left,
            top: top,
            child: node == null
                ? _CertificateEmptyNodeCard(
                    width: cardWidth,
                    height: cardHeight,
                  )
                : _CertificateNodeCard(
                    key: ValueKey('pedigree-card-$position'),
                    node: node,
                    width: cardWidth,
                    height: cardHeight,
                    titleColor:
                        titleColors[position] ??
                        AppColors.pedigreeGenerationColor(gen),
                    onTap: onTitleTap == null
                        ? null
                        : () => onTitleTap!(position),
                    showEditHint: showEditHint,
                  ),
          ),
        );
      }
    }

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: Stack(children: children),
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
class _CompactCertificateTree extends StatelessWidget {
  static const double maxCardHeight = 260.0;
  static const double baseTreeHeight = 1056.0;
  static const double recentGenerationGap = 8.0;

  final PedigreeTree tree;
  final List<int> generations;
  final double cardWidth;
  final Map<String, Color> titleColors;
  final void Function(String position)? onTitleTap;
  final bool showEditHint;

  const _CompactCertificateTree({
    required this.tree,
    required this.generations,
    required this.cardWidth,
    required this.titleColors,
    this.onTitleTap,
    this.showEditHint = false,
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
          _CertificateTree.gapBetween(previousGeneration, gen, compact: true);
    }
    final totalWidth = lefts[generations.last]! + cardWidth;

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

        cards.add(
          Positioned(
            left: lefts[gen]!,
            top: top,
            child: node == null
                ? _CertificateEmptyNodeCard(
                    width: cardWidth,
                    height: cardHeight,
                  )
                : _CertificateNodeCard(
                    key: ValueKey('pedigree-card-$position'),
                    node: node,
                    width: cardWidth,
                    height: cardHeight,
                    titleColor:
                        titleColors[position] ??
                        AppColors.pedigreeGenerationColor(gen),
                    onTap: onTitleTap == null
                        ? null
                        : () => onTitleTap!(position),
                    showEditHint: showEditHint,
                  ),
          ),
        );
      }
    }

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: Stack(children: cards),
    );
  }
}

class _CertificateCardMetrics {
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

  const _CertificateCardMetrics({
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

  factory _CertificateCardMetrics.resolve(double width, double height) {
    if (height < 30) {
      return _CertificateCardMetrics(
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
      return _CertificateCardMetrics(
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
      return const _CertificateCardMetrics(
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

    return const _CertificateCardMetrics(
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

/// Fixed [width] and [height] — the caller assigns both from the node's
/// generation. Content density adapts to those dimensions, and content that
/// still does not fit is clipped rather than growing the card, so every card
/// in a generation stays identical.
class _CertificateNodeCard extends StatelessWidget {
  final PedigreeNode node;
  final double width;
  final double height;
  final Color titleColor;
  final VoidCallback? onTap;
  final bool showEditHint;

  const _CertificateNodeCard({
    super.key,
    required this.node,
    required this.width,
    required this.height,
    required this.titleColor,
    this.onTap,
    this.showEditHint = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final metrics = _CertificateCardMetrics.resolve(width, height);
    // Name gets its own bold, larger line. The description (breed) gets an
    // expanding row of its own further down so it isn't cut short by the
    // same 1-2-line cap as the short facts — everything else is a plain,
    // compact detail row.
    final name = node.name?.trim().isNotEmpty == true
        ? node.name!.trim()
        : null;
    final description = node.breed?.trim().isNotEmpty == true
        ? node.breed!.trim()
        : null;
    final facts = <String>[
      if (node.owner?.trim().isNotEmpty == true) node.owner!.trim(),
      // Notes are intentionally screen-only and must not appear in exports.
      if (node.gender == 'male') l.male,
      if (node.gender == 'female') l.female,
      ...node.raceResults
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty),
    ];

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFB7BCC1)),
        borderRadius: BorderRadius.circular(metrics.cornerRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: metrics.headerPadding,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Colors.black87)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      node.ringNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: metrics.ringFontSize,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFB61616),
                      ),
                    ),
                  ),
                  if (showEditHint && onTap != null) ...[
                    SizedBox(width: metrics.rowGap),
                    Icon(
                      Icons.edit_rounded,
                      size: metrics.editIconSize,
                      color: titleColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Body always renders, even with no details — every card keeps
          // the same header-plus-body shape whether or not it has data.
          // The card's total height is fixed by its generation rather than
          // content, so long text must never grow it. Facts are short and
          // stay compact (ellipsized at 1-2 lines); when there's a
          // description it's capped to a single fact row above it so the
          // description gets the rest of the card as an expanding row
          // instead of being squeezed by the same fixed line cap.
          Expanded(
            child: !metrics.showBody
                ? const SizedBox.shrink()
                : Padding(
                    padding: metrics.bodyPadding,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final nameRowHeight =
                            metrics.nameFontSize *
                                metrics.lineHeight *
                                metrics.nameMaxLines +
                            metrics.rowGap;
                        final canShowName =
                            name != null &&
                            constraints.maxHeight >= nameRowHeight;
                        final factRowHeight =
                            metrics.detailFontSize *
                                metrics.lineHeight *
                                metrics.detailMaxLines +
                            metrics.rowGap;
                        final maxFactRows = description != null
                            ? 1
                            : facts.length;
                        final availableForFacts =
                            constraints.maxHeight -
                            (canShowName ? nameRowHeight : 0);
                        final maxVisibleFacts =
                            availableForFacts <= 0 || factRowHeight <= 0
                            ? 0
                            : math.max(
                                0,
                                math.min(
                                  math.min(maxFactRows, facts.length),
                                  (availableForFacts / factRowHeight).floor(),
                                ),
                              );
                        final visibleFacts = facts.take(maxVisibleFacts);
                        // Whatever's left after name + facts goes entirely
                        // to the description, sized to exactly how many
                        // lines fit — it uses all the space it can, but
                        // ellipsizes cleanly at the card's edge instead of
                        // overflowing it.
                        final usedHeight =
                            (canShowName ? nameRowHeight : 0) +
                            visibleFacts.length * factRowHeight;
                        final descLineHeight =
                            metrics.detailFontSize * metrics.lineHeight;
                        final descriptionMaxLines = descLineHeight <= 0
                            ? 0
                            : math.max(
                                0,
                                ((constraints.maxHeight - usedHeight) /
                                        descLineHeight)
                                    .floor(),
                              );

                        return Directionality(
                          textDirection: TextDirection.rtl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (canShowName)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: metrics.rowGap,
                                  ),
                                  child: Text(
                                    name,
                                    maxLines: metrics.nameMaxLines,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: metrics.nameFontSize,
                                      height: metrics.lineHeight,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              for (final fact in visibleFacts)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: metrics.rowGap,
                                  ),
                                  child: Text(
                                    fact,
                                    maxLines: metrics.detailMaxLines,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: metrics.detailFontSize,
                                      height: metrics.lineHeight,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              if (description != null &&
                                  descriptionMaxLines > 0)
                                Expanded(
                                  child: Text(
                                    description,
                                    maxLines: descriptionMaxLines,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: metrics.detailFontSize,
                                      height: metrics.lineHeight,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Same fixed size/border as [_CertificateNodeCard] but for a generation
/// slot the user has no saved bird for — keeps the printed grid a complete
/// rectangle for whatever generation depth was chosen, instead of leaving a
/// hole where an ancestor hasn't been entered.
class _CertificateEmptyNodeCard extends StatelessWidget {
  final double width;
  final double height;

  const _CertificateEmptyNodeCard({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final metrics = _CertificateCardMetrics.resolve(width, height);
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFB7BCC1)),
        borderRadius: BorderRadius.circular(metrics.cornerRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: metrics.headerPadding,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.black54)),
            ),
            // Empty string keeps this row's height identical to a filled
            // card's ring-number line, so headers align across a mixed row
            // of real and placeholder cards.
            child: Text(
              '',
              maxLines: 1,
              style: TextStyle(
                fontSize: metrics.ringFontSize,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          // Body always renders, blank, so an empty slot keeps the same
          // header-plus-body shape as a filled card instead of looking like
          // just a title bar.
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _CertificateFooter extends StatelessWidget {
  final DateTime date;

  const _CertificateFooter({required this.date});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final formatted =
        '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';

    return Row(
      children: [
        Text(
          formatted,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          l.migratedText141,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        // Placeholder only for now — not yet wired to a real verification
        // link/payload.
        QrImageView(
          data: 'PIGEON_PLANET_PEDIGREE_PLACEHOLDER',
          version: QrVersions.auto,
          size: 32,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
