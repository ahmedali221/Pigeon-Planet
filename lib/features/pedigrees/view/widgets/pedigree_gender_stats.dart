import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_bird_model.dart';
import '../../../../l10n/app_localizations.dart';

/// Male/female/unknown breakdown for a set of birds — backs both the
/// category-card badges (my_birds_page) and the per-list summary card
/// (loft_filtered_birds_page, sibling/offspring search results).
class PedigreeGenderCounts {
  final int male;
  final int female;
  final int unknown;

  const PedigreeGenderCounts({
    required this.male,
    required this.female,
    required this.unknown,
  });

  factory PedigreeGenderCounts.fromBirds(Iterable<PedigreeBirdModel> birds) {
    var male = 0, female = 0, unknown = 0;
    for (final bird in birds) {
      switch (bird.sex) {
        case 'male':
          male++;
        case 'female':
          female++;
        default:
          unknown++;
      }
    }
    return PedigreeGenderCounts(male: male, female: female, unknown: unknown);
  }

  int get total => male + female + unknown;
}

/// Compact chip row for the top of a bird list — full label + count. Tapping
/// a chip filters the list by that gender ([onSexTap] receives 'male' /
/// 'female' / 'unknown'); tapping the already-active chip clears the filter.
/// Purely presentational when [onSexTap] is omitted.
class PedigreeGenderStatsCard extends StatelessWidget {
  final PedigreeGenderCounts counts;
  final String activeSex; // '', 'male', 'female', or 'unknown'
  final ValueChanged<String>? onSexTap;

  const PedigreeGenderStatsCard({
    super.key,
    required this.counts,
    this.activeSex = '',
    this.onSexTap,
  });

  void _tap(String sex) {
    final callback = onSexTap;
    if (callback == null) return;
    callback(activeSex == sex ? '' : sex);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatChip(
              icon: Icons.male_rounded,
              color: AppColors.blue,
              label: l.male,
              count: counts.male,
              active: activeSex == 'male',
              onTap: onSexTap == null ? null : () => _tap('male'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatChip(
              icon: Icons.female_rounded,
              color: AppColors.purple,
              label: l.female,
              count: counts.female,
              active: activeSex == 'female',
              onTap: onSexTap == null ? null : () => _tap('female'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatChip(
              icon: Icons.help_outline_rounded,
              color: AppColors.textSecondary,
              label: l.unknownGender,
              count: counts.unknown,
              active: activeSex == 'unknown',
              onTap: onSexTap == null ? null : () => _tap('unknown'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int count;
  final bool active;
  final VoidCallback? onTap;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.1) : null,
          borderRadius: BorderRadius.circular(8),
          border: active
              ? Border.all(color: color.withValues(alpha: 0.4))
              : null,
        ),
        child: content,
      ),
    );
  }
}

/// Tiny overlay badge row for category tile cards — icons + counts only, no
/// labels, meant to sit on top of the tile artwork.
class PedigreeGenderBadgeRow extends StatelessWidget {
  final PedigreeGenderCounts counts;

  const PedigreeGenderBadgeRow({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.male_rounded, size: 13, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            '${counts.male}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.female_rounded, size: 13, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            '${counts.female}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (counts.unknown > 0) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.help_outline_rounded,
              size: 13,
              color: Colors.white,
            ),
            const SizedBox(width: 2),
            Text(
              '${counts.unknown}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
