import 'package:flutter/material.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../model/pedigree_tree_model.dart';

/// Screen-only notes panel shown below the interactive pedigree tree.
/// The printable certificate uses a separate renderer and never includes it.
class PedigreeTreeNotesBoard extends StatelessWidget {
  final PedigreeTree tree;

  const PedigreeTreeNotesBoard({super.key, required this.tree});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notedNodes =
        tree.nodes.values
            .where((node) => node.notes?.trim().isNotEmpty == true)
            .toList()
          ..sort((a, b) {
            final generationOrder = a.generation.compareTo(b.generation);
            if (generationOrder != 0) return generationOrder;
            return PedigreeNode.slotIndex(
              a.position,
            ).compareTo(PedigreeNode.slotIndex(b.position));
          });

    if (notedNodes.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notes_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                l.notes,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          for (final node in notedNodes) ...[
            const SizedBox(height: 10),
            Text(
              node.name?.trim().isNotEmpty == true
                  ? '${node.ringNumber} — ${node.name!.trim()}'
                  : node.ringNumber,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              node.notes!.trim(),
              style: const TextStyle(
                fontSize: 12,
                height: 1.35,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
