import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../model/pedigree_tree_model.dart';
import '../pedigree_certificate.dart' show CertificateOwner;
import 'pedigree_certificate_grid.dart';
import 'pedigree_certificate_label_helpers.dart';

/// Reference: `5-G2.png` — a fully rounded "badge" card: a top pill bar, a
/// circular bird photo, a light-blue self card, yellow ancestor cards with a
/// male/female glyph, and a footer with a loft badge + QR box.
class ModernBadgePedigreeCertificate extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final int maxGeneration;

  const ModernBadgePedigreeCertificate({
    super.key,
    required this.tree,
    required this.treeKey,
    required this.owner,
    required this.birdImage,
    required this.maxGeneration,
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
    final contentWidth = math.max(808.0, generations.length * 124.0 + gapWidth);
    final cardWidth = (contentWidth - gapWidth) / generations.length;
    final ringNumber = root?.ringNumber.trim().isNotEmpty == true
        ? root!.ringNumber
        : treeKey;
    final loftName = owner?.loftName?.trim().isNotEmpty == true
        ? owner!.loftName!.trim()
        : (owner?.name.trim().isNotEmpty == true ? owner!.name.trim() : '');

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.white,
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Mada'),
          child: Container(
            width: contentWidth + 64,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TopPill(loftName: loftName, ringNumber: ringNumber),
                const SizedBox(height: 18),
                ClipOval(
                  child: Container(
                    width: 88,
                    height: 88,
                    color: const Color(0xFFF4F6F4),
                    child: birdImage == null
                        ? Icon(
                            Icons.flutter_dash_rounded,
                            size: 40,
                            color: AppColors.textHint,
                          )
                        : Image.memory(
                            birdImage!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                PedigreeCertificateGrid(
                  tree: tree,
                  generations: generations,
                  cardWidth: cardWidth,
                  cardBuilder: (node, position, gen, width, height) =>
                      _ModernBadgeCard(
                        key: ValueKey('modern-badge-card-$position'),
                        node: node,
                        position: position,
                        width: width,
                        height: height,
                      ),
                ),
                const SizedBox(height: 16),
                Container(height: 1, color: AppColors.border),
                const SizedBox(height: 10),
                _BadgeFooter(loftName: loftName),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopPill extends StatelessWidget {
  final String loftName;
  final String ringNumber;

  const _TopPill({required this.loftName, required this.ringNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              loftName.isEmpty ? 'Pedigree For Pigeon' : loftName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(width: 1, height: 22, color: AppColors.border),
          const SizedBox(width: 14),
          Text(
            ringNumber,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFFB61616),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.black87,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernBadgeCard extends StatelessWidget {
  final PedigreeNode? node;
  final String position;
  final double width;
  final double height;

  const _ModernBadgeCard({
    super.key,
    required this.node,
    required this.position,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = PedigreeCertificateCardMetrics.resolve(width, height);
    final side = pedigreeAncestorSideOf(position);
    final headerColor = side == PedigreeAncestorSide.none
        ? AppColors.lightBlue
        : AppColors.lightYellow;
    final glyph = switch (side) {
      PedigreeAncestorSide.male => '♂',
      PedigreeAncestorSide.female => '♀',
      PedigreeAncestorSide.none => null,
    };
    final name = node?.name?.trim();
    final facts = <String>[
      if (node?.owner?.trim().isNotEmpty == true) node!.owner!.trim(),
      if (node?.breed?.trim().isNotEmpty == true) node!.breed!.trim(),
      ...?node?.raceResults
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty),
    ];

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: metrics.headerPadding,
            color: headerColor,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    node?.ringNumber ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: metrics.ringFontSize,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFB61616),
                    ),
                  ),
                ),
                if (glyph != null)
                  Text(
                    glyph,
                    style: TextStyle(
                      fontSize: metrics.ringFontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
          if (metrics.showBody && node != null)
            Expanded(
              child: Padding(
                padding: metrics.bodyPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name != null && name.isNotEmpty)
                      Text(
                        name,
                        maxLines: metrics.nameMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: metrics.nameFontSize,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    for (final fact in facts.take(metrics.detailMaxLines + 1))
                      Text(
                        fact,
                        maxLines: metrics.detailMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: metrics.detailFontSize,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _BadgeFooter extends StatelessWidget {
  final String loftName;

  const _BadgeFooter({required this.loftName});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEFF3FA),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              loftName.isEmpty ? 'PIGEON\nLOFT' : loftName.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1D3E8F),
                height: 1.1,
              ),
            ),
          ),
        ),
        const Spacer(),
        // Placeholder only for now — not yet wired to a real verification
        // link/payload. See docs/PEDIGREE_QR_FOLLOWUP.md.
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
          ),
          child: QrImageView(
            data: 'PIGEON_PLANET_PEDIGREE_PLACEHOLDER',
            version: QrVersions.auto,
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
