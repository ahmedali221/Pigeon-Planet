import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../model/pedigree_tree_model.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

const double kNodeCardWidth = 160.0;
const double kNodeCardHeight = 130.0;

class PedigreeNodeCard extends StatelessWidget {
  final PedigreeNode? node;
  final String position;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;
  final double width;
  final double height;

  const PedigreeNodeCard({
    super.key,
    required this.position,
    required this.isReadOnly,
    this.node,
    this.onTap,
    this.onAddTap,
    this.width = kNodeCardWidth,
    this.height = kNodeCardHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (node == null) {
      return isReadOnly
          ? SizedBox(width: width, height: height)
          : _EmptyCard(onTap: onAddTap, width: width, height: height);
    }
    return GestureDetector(
      onTap: onTap,
      child: _FilledCard(node: node!, width: width, height: height),
    );
  }
}

// ── Filled card — database-table style ─────────────────────────────────────

class _FilledCard extends StatelessWidget {
  final PedigreeNode node;
  final double width;
  final double height;

  const _FilledCard({
    required this.node,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final genColor = AppColors.pedigreeGenerationColor(node.generation);
    // breed carries the backend's free-text `description` field.
    final hasDescription = node.breed?.trim().isNotEmpty == true;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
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
          // ── Colored header: ring number + name + gender ───────────
          Container(
            padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
            decoration: BoxDecoration(
              color: genColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(9),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        node.ringNumber,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: genColor,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (node.name?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          node.name!.trim(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: genColor.withValues(alpha: 0.85),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (node.gender != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: 4),
                    child: Icon(
                      node.gender == 'male'
                          ? Icons.male_rounded
                          : Icons.female_rounded,
                      size: 14,
                      color: node.gender == 'male'
                          ? AppColors.blue
                          : AppColors.purple,
                    ),
                  ),
              ],
            ),
          ),
          // ── White body: description only ───────────────────────────
          if (hasDescription)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasDescription)
                      Text(
                        node.breed!.trim(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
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

// ── Empty card ────────────────────────────────────────────────────────────────

class _EmptyCard extends StatelessWidget {
  final VoidCallback? onTap;
  final double width;
  final double height;

  const _EmptyCard({this.onTap, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: AppColors.primary, size: 24),
            SizedBox(height: 6),
            Text(
              l.migratedText150,
              style: TextStyle(fontSize: 10, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
