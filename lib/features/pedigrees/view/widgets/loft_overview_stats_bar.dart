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

  /// True when the load failed and no previous value exists to fall back
  /// on — shows a distinct "—" + retry state instead of rendering the same
  /// as a real zero (see [PedigreeBirdsBloc]'s equivalent `_ErrorView`).
  final bool hasError;
  final VoidCallback? onRetry;

  const LoftOverviewStatsBar({
    super.key,
    required this.subscribersCount,
    required this.totalBirdsCount,
    required this.isSubscribersLoading,
    required this.isTotalBirdsLoading,
    this.hasError = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final content = Row(
      children: [
        Expanded(
          child: _StatChip(
            icon: Icons.groups_rounded,
            color: AppColors.blue,
            value: isSubscribersLoading ? null : '$subscribersCount',
            label: l.loftSubscribersLabel,
            hasError: hasError && !isSubscribersLoading,
          ),
        ),
        Container(width: 1, height: 44, color: AppColors.divider),
        Expanded(
          child: _StatChip(
            icon: Icons.flutter_dash_rounded,
            color: AppColors.primary,
            value: isTotalBirdsLoading ? null : '$totalBirdsCount',
            label: l.loftTotalBirdsLabel,
            hasError: hasError && !isTotalBirdsLoading,
          ),
        ),
      ],
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
      child: hasError && onRetry != null
          ? InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onRetry,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: content,
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: content,
            ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String? value;
  final String label;
  final bool hasError;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final effectiveColor = hasError ? AppColors.error : color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          hasError ? Icons.error_outline_rounded : icon,
          color: effectiveColor,
          size: 22,
        ),
        const SizedBox(height: 6),
        value == null && !hasError
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                hasError ? '—' : value!,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: effectiveColor,
                ),
              ),
        const SizedBox(height: 2),
        Text(
          hasError ? l.retry : label,
          style: TextStyle(
            fontSize: 12,
            color: hasError ? AppColors.error : AppColors.textSecondary,
            decoration: hasError ? TextDecoration.underline : null,
          ),
        ),
      ],
    );
  }
}
