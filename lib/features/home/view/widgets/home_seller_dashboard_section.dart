import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../model/seller_home_summary.dart';
import '../../../../l10n/app_localizations.dart';

class HomeSellerDashboardSection extends StatelessWidget {
  final SellerHomeSummary? summary;
  final bool isLoading;
  final VoidCallback? onViewAllStats;

  const HomeSellerDashboardSection({
    super.key,
    this.summary,
    required this.isLoading,
    this.onViewAllStats,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = summary;
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.041).clamp(12.0, 20.0);

    if (isLoading && s == null) return _DashboardSkeleton();

    final pkg = s?.packageLabel ?? l.noPackage;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PackageBadge(label: pkg),
          const SizedBox(height: 12),
          _KpiRow(summary: s),
          const SizedBox(height: 10),
          _FinanceRow(summary: s),
          const SizedBox(height: 10),
          _ViewAllStatsButton(onTap: onViewAllStats),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Package badge chip
// ─────────────────────────────────────────────────────────────────────────────
class _PackageBadge extends StatelessWidget {
  final String label;
  const _PackageBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final iconSz = (w * 0.036).clamp(12.0, 16.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.orange,
            size: iconSz,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4-KPI row
// ─────────────────────────────────────────────────────────────────────────────
class _KpiRow extends StatelessWidget {
  final SellerHomeSummary? summary;
  const _KpiRow({this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final l = AppLocalizations.of(context);
    final w = MediaQuery.of(context).size.width;
    final vPad = (w * 0.041).clamp(12.0, 20.0);
    return Container(
      padding: EdgeInsets.symmetric(vertical: vPad),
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
            child: _KpiChip(
              icon: Icons.gavel_rounded,
              color: AppColors.primary,
              value: '${s?.activeLiveAuctions ?? 0}',
              label: l.miniKpiAuctions,
            ),
          ),
          const _KpiDivider(),
          Expanded(
            child: _KpiChip(
              icon: Icons.trending_up_rounded,
              color: Color(0xFF00897B),
              value: '${s?.totalSoldCount ?? 0}',
              label: l.miniKpiSales,
            ),
          ),
          const _KpiDivider(),
          Expanded(
            child: _KpiChip(
              icon: Icons.pending_actions_rounded,
              color: AppColors.red,
              value: '${s?.pendingOrderItems ?? 0}',
              label: l.miniKpiOrders,
            ),
          ),
          const _KpiDivider(),
          Expanded(
            child: _KpiChip(
              icon: Icons.list_alt_rounded,
              color: AppColors.blue,
              value: '${s?.myActiveListings ?? 0}',
              label: l.miniKpiListings,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _KpiChip({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final iconCont = (w * 0.0974).clamp(32.0, 44.0);
    final iconSz = (w * 0.0513).clamp(17.0, 23.0);
    final valFsz = (w * 0.0513).clamp(16.0, 22.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconCont,
          height: iconCont,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: iconSz),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: valFsz,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _KpiDivider extends StatelessWidget {
  const _KpiDivider();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = (w * 0.133).clamp(44.0, 58.0);
    return Container(width: 1, height: h, color: AppColors.divider);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Balance + Points row
// ─────────────────────────────────────────────────────────────────────────────
class _FinanceRow extends StatelessWidget {
  final SellerHomeSummary? summary;
  const _FinanceRow({this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final l = AppLocalizations.of(context);
    final balanceText = s != null ? '${s.balanceDisplay} ${s.currency}' : '0';
    return Row(
      children: [
        Expanded(
          child: _FinanceCard(
            icon: Icons.account_balance_wallet_rounded,
            color: AppColors.primary,
            value: balanceText,
            label: l.currentBalanceLabel,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FinanceCard(
            icon: Icons.bolt_rounded,
            color: Color(0xFF00897B),
            value: '${s?.pointsBalance ?? 0}',
            label: l.loyaltyPointsLabel,
          ),
        ),
      ],
    );
  }
}

class _FinanceCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _FinanceCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final iconCont = (w * 0.0974).clamp(32.0, 44.0);
    final iconSz = (w * 0.0513).clamp(17.0, 23.0);
    final cardHPad = (w * 0.036).clamp(10.0, 16.0);
    final valFsz = (w * 0.0385).clamp(12.0, 17.0);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: cardHPad, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: iconCont,
            height: iconCont,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: iconSz),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: valFsz,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// View all stats button
// ─────────────────────────────────────────────────────────────────────────────
class _ViewAllStatsButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _ViewAllStatsButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = MediaQuery.of(context).size.width;
    final fSz = (w * 0.033).clamp(11.0, 14.0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bar_chart_rounded,
              color: AppColors.primary,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              l.migratedText115,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: fSz,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.primary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading skeleton
// ─────────────────────────────────────────────────────────────────────────────
class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.041).clamp(12.0, 20.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 0),
      child: Column(
        children: [
          Row(
            children: [
              _SkeletonBox(height: 28, width: 100, radius: 20),
              const Spacer(),
              _SkeletonBox(height: 20, width: 90, radius: 6),
            ],
          ),
          const SizedBox(height: 12),
          _SkeletonBox(height: 94, width: double.infinity),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _SkeletonBox(height: 62)),
              const SizedBox(width: 10),
              Expanded(child: _SkeletonBox(height: 62)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const _SkeletonBox({required this.height, this.width, this.radius = 14});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
