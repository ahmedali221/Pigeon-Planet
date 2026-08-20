import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../model/pedigree_tree_model.dart';
import '../pedigree_certificate.dart' show CertificateOwner;
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'pedigree_certificate_grid.dart';

/// The original pedigree certificate design (photo box, full owner/loft
/// contact block, colorable generation grid, QR-placeholder footer) —
/// preserved as the "Detailed" template so nothing is lost when the other
/// visual templates were introduced alongside it.
class DetailedPedigreeCertificate extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final Map<String, Color> titleColors;
  final int maxGeneration;
  final void Function(String position)? onTitleTap;
  final bool showEditHint;

  const DetailedPedigreeCertificate({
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
    final gapWidth = PedigreeCertificateGrid.totalGapWidth(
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
                  child: PedigreeCertificateGrid(
                    tree: tree,
                    generations: generations,
                    cardWidth: cardWidth,
                    cardBuilder: (node, position, gen, width, height) =>
                        node == null
                        ? _CertificateEmptyNodeCard(
                            width: width,
                            height: height,
                          )
                        : _CertificateNodeCard(
                            key: ValueKey('pedigree-card-$position'),
                            node: node,
                            width: width,
                            height: height,
                            titleColor:
                                titleColors[position] ??
                                AppColors.pedigreeGenerationColor(gen),
                            onTap: onTitleTap == null
                                ? null
                                : () => onTitleTap!(position),
                            showEditHint: showEditHint,
                          ),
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
    final metrics = PedigreeCertificateCardMetrics.resolve(width, height);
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

                        // Name/facts/description are pedigree data — always
                        // pasted in English/Latin script — so this stays LTR
                        // like the rest of the certificate instead of
                        // flipping back to RTL.
                        return Directionality(
                          textDirection: TextDirection.ltr,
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
    final metrics = PedigreeCertificateCardMetrics.resolve(width, height);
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
        // link/payload. See docs/PEDIGREE_QR_FOLLOWUP.md for the deferred
        // backend work needed to make this scannable.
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
