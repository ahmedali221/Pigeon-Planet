import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../model/pedigree_tree_model.dart';
import '../pedigree_certificate.dart' show CertificateOwner;
import 'pedigree_certificate_grid.dart';
import 'pedigree_certificate_label_helpers.dart';

/// Reference: `7-G2.png` — a minimal, thin gray-bordered ledger: a title
/// with a loft-origin subtitle (country/city), a small square photo box,
/// and "C"/"H" (Cock/Hen) corner labels on every ancestor card.
class OriginLedgerPedigreeCertificate extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final int maxGeneration;

  const OriginLedgerPedigreeCertificate({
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
    final origin = owner?.country.trim() ?? '';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.white,
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Mada'),
          child: Container(
            width: contentWidth + 40,
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F4),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: birdImage == null
                          ? Icon(
                              Icons.flutter_dash_rounded,
                              size: 30,
                              color: AppColors.textHint,
                            )
                          : Image.memory(
                              birdImage!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                    ),
                    Positioned(
                      left: 92,
                      top: 0,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              const Text(
                                'Pedigree For Pigeon :',
                                style: TextStyle(
                                  fontFamily: 'Mada',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ringNumber,
                                style: const TextStyle(
                                  fontFamily: 'Mada',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFB61616),
                                ),
                              ),
                            ],
                          ),
                          if (origin.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              origin,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                PedigreeCertificateGrid(
                  tree: tree,
                  generations: generations,
                  cardWidth: cardWidth,
                  cardBuilder: (node, position, gen, width, height) =>
                      _OriginLedgerCard(
                        key: ValueKey('origin-ledger-card-$position'),
                        node: node,
                        position: position,
                        width: width,
                        height: height,
                      ),
                ),
                const SizedBox(height: 20),
                Container(height: 1, color: const Color(0xFFB7BCC1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OriginLedgerCard extends StatelessWidget {
  final PedigreeNode? node;
  final String position;
  final double width;
  final double height;

  const _OriginLedgerCard({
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
    final label = switch (side) {
      PedigreeAncestorSide.male => 'C',
      PedigreeAncestorSide.female => 'H',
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
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: metrics.headerPadding,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black54)),
            ),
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
                if (label != null)
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: metrics.ringFontSize,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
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
