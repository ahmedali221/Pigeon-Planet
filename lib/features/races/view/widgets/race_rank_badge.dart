import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Colored circular badge for a race result rank (gold/silver/bronze/default).
///
/// `rank == null` renders an "unclassified" badge for birds with no race
/// history yet, instead of a rank number.
class RaceRankBadge extends StatelessWidget {
  const RaceRankBadge({super.key, required this.rank, this.size = 28});

  final int? rank;
  final double size;

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rank = this.rank;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: rank != null ? _rankColor(rank) : AppColors.textSecondary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        rank != null ? '$rank' : '—',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.43,
        ),
      ),
    );
  }
}
