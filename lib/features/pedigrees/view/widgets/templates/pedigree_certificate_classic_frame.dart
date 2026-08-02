import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../model/pedigree_tree_model.dart';
import '../pedigree_certificate.dart' show CertificateOwner;
import 'pedigree_certificate_grid.dart';

/// Reference: `4-G2.png` — a gold-framed page, plain sharp-corner cards
/// with a soft drop shadow and no fills, linked by right-angle "family
/// line" connectors instead of just floating side by side.
class ClassicFramePedigreeCertificate extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final int maxGeneration;

  const ClassicFramePedigreeCertificate({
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

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: Colors.white,
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Mada'),
          child: Container(
            width: contentWidth + 80,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        ringNumber,
                        style: const TextStyle(
                          fontFamily: 'Mada',
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFB61616),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  PedigreeCertificateGrid(
                    tree: tree,
                    generations: generations,
                    cardWidth: cardWidth,
                    layoutOverlayBuilder: (rects, size) =>
                        CustomPaint(painter: _FamilyLinePainter(rects)),
                    cardBuilder: (node, position, gen, width, height) =>
                        _ClassicFrameCard(
                          key: ValueKey('classic-frame-card-$position'),
                          node: node,
                          width: width,
                          height: height,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the right-angle "bracket" connecting every card that has two
/// children to those children — a horizontal stub out of the parent card,
/// a vertical spine spanning both child cards' centers, then a horizontal
/// stub into each child. Runs across every rendered generation transition,
/// not just self→parents, so deeper generation selections stay connected.
class _FamilyLinePainter extends CustomPainter {
  final Map<String, Rect> rects;

  _FamilyLinePainter(this.rects);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final position in rects.keys) {
      final parentRect = rects[position];
      final fatherRect = rects['${position}f'];
      final motherRect = rects['${position}m'];
      if (parentRect == null || fatherRect == null || motherRect == null) {
        continue;
      }

      final spineX =
          parentRect.right + (fatherRect.left - parentRect.right) / 2;
      final parentMidY = parentRect.center.dy;
      final fatherMidY = fatherRect.center.dy;
      final motherMidY = motherRect.center.dy;

      canvas.drawLine(
        Offset(parentRect.right, parentMidY),
        Offset(spineX, parentMidY),
        paint,
      );
      canvas.drawLine(
        Offset(spineX, fatherMidY),
        Offset(spineX, motherMidY),
        paint,
      );
      canvas.drawLine(
        Offset(spineX, fatherMidY),
        Offset(fatherRect.left, fatherMidY),
        paint,
      );
      canvas.drawLine(
        Offset(spineX, motherMidY),
        Offset(motherRect.left, motherMidY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FamilyLinePainter oldDelegate) =>
      oldDelegate.rects != rects;
}

class _ClassicFrameCard extends StatelessWidget {
  final PedigreeNode? node;
  final double width;
  final double height;

  const _ClassicFrameCard({
    super.key,
    required this.node,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = PedigreeCertificateCardMetrics.resolve(width, height);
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
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black87),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      padding: metrics.bodyPadding,
      child: node == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  node!.ringNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: metrics.ringFontSize,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFB61616),
                  ),
                ),
                if (metrics.showBody) ...[
                  SizedBox(height: metrics.rowGap),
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
              ],
            ),
    );
  }
}
