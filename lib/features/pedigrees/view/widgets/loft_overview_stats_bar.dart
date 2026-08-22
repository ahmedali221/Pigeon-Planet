import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Two-stat summary shown at the top of the loft manager home page, both
/// platform-wide (same figure for every seller viewing their home page):
/// count of customers with an active pedigree package ("subscribers"), and
/// total pedigree birds owned by those subscribed customers combined.
class LoftOverviewStatsBar extends StatelessWidget {
  final int subscribersCount;
  final int totalBirdsCount;
  final bool isSubscribersLoading;
  final bool isTotalBirdsLoading;

  const LoftOverviewStatsBar({
    super.key,
    required this.subscribersCount,
    required this.totalBirdsCount,
    required this.isSubscribersLoading,
    required this.isTotalBirdsLoading,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatChip(
              icon: Icons.groups_rounded,
              color: AppColors.blue,
              value: isSubscribersLoading ? null : '$subscribersCount',
              label: l.loftSubscribersLabel,
            ),
          ),
          Container(width: 1, height: 44, color: AppColors.divider),
          Expanded(
            child: _StatChip(
              icon: Icons.flutter_dash_rounded,
              color: AppColors.primary,
              value: isTotalBirdsLoading ? null : '$totalBirdsCount',
              label: l.loftTotalBirdsLabel,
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
  final String? value;
  final String label;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        value == null
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                value!,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
