import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../model/seller_home_summary.dart';
import '../pages/seller_stats_page.dart';

import '../../../../l10n/app_localizations.dart';

class HomeSellerMetricsSection extends StatelessWidget {
  final SellerHomeSummary? summary;

  const HomeSellerMetricsSection({super.key, this.summary});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = summary;
    final pkg = s?.packageLabel ?? l.noPackage;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.orange,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      pkg,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SellerStatsPage(summary: s),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      l.viewAllStats,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // ── Engagement / trust quick-stats ────────────────────────────────
          if (s != null &&
              (s.followersCount > 0 ||
                  s.totalBidsReceived > 0 ||
                  s.averageRating != null)) ...[
            SizedBox(height: 10),
            _EngagementRow(summary: s),
          ],
        ],
      ),
    );
  }
}

// ── Engagement / trust quick-stats row ───────────────────────────────────────

class _EngagementRow extends StatelessWidget {
  final SellerHomeSummary summary;

  const _EngagementRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final rating = s.averageRating;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (s.followersCount > 0)
            _StatCell(
              icon: Icons.people_rounded,
              color: AppColors.blue,
              value: '${s.followersCount}',
              label: AppLocalizations.of(context).followers,
            ),
          if (s.followersCount > 0 && s.totalBidsReceived > 0) _VertDivider(),
          if (s.totalBidsReceived > 0)
            _StatCell(
              icon: Icons.gavel_rounded,
              color: AppColors.primary,
              value: '${s.totalBidsReceived}',
              label: AppLocalizations.of(context).bidsLabel,
            ),
          if (s.totalBidsReceived > 0 && rating != null) _VertDivider(),
          if (rating != null)
            _StatCell(
              icon: Icons.star_rounded,
              color: AppColors.orange,
              value: rating.toStringAsFixed(1),
              label: AppLocalizations.of(context).ratingLabel,
            ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatCell({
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
        Icon(icon, color: color, size: 20),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  const _VertDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: AppColors.border);
  }
}
