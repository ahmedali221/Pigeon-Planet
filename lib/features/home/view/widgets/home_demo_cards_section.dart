import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../auctions/view/pages/auctions_page.dart';
import '../../../market/view/pages/market_page.dart';
import '../pages/points_history_page.dart';

import '../../../../l10n/app_localizations.dart';

class HomeDemoCardsSection extends StatelessWidget {
  HomeDemoCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.041).clamp(12.0, 20.0);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(),
          SizedBox(height: 12),
          _FeatureGrid(),
          SizedBox(height: 10),
          _CompactReferralBanner(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section header
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.grid_view_rounded, color: AppColors.primary, size: 18),
        SizedBox(width: 8),
        Text(
          AppLocalizations.of(context).platformFeatures,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Spacer(),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2×2 feature grid — content-driven height, no fixed aspect ratio
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureGrid extends StatelessWidget {
  _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    final auctions = _FeatureTile(
      icon: Icons.gavel_rounded,
      label: l.auctionSystem,
      subtitle: l.auctionSystemSub,
      color: AppColors.blue,
      bg: AppColors.blueLight,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AuctionsPage()),
      ),
    );
    final market = _FeatureTile(
      icon: Icons.storefront_rounded,
      label: l.market,
      subtitle: l.marketSubtitle,
      color: AppColors.orange,
      bg: AppColors.orangeLight,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MarketPage()),
      ),
    );
    final points = _FeatureTile(
      icon: Icons.bolt_rounded,
      label: l.pointsAndLoyalty,
      subtitle: l.pointsAndLoyaltySub,
      color: AppColors.primary,
      bg: AppColors.primaryLight,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PointsHistoryPage()),
      ),
    );

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: auctions),
              SizedBox(width: 10),
              Expanded(child: market),
            ],
          ),
        ),
        SizedBox(height: 10),
        points,
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color bg;
  final VoidCallback? onTap;

  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.bg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final iconCont = (w * 0.0974).clamp(32.0, 44.0);
    final iconSz = (w * 0.0513).clamp(17.0, 23.0);
    final pad = (w * 0.031).clamp(10.0, 14.0);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: onTap != null
                  ? color.withValues(alpha: 0.35)
                  : AppColors.border,
              width: onTap != null ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: iconCont,
                height: iconCont,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: iconSz),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                SizedBox(width: 4),
                Icon(Icons.chevron_left_rounded,
                    color: color.withValues(alpha: 0.5), size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact referral strip
// ─────────────────────────────────────────────────────────────────────────────
class _CompactReferralBanner extends StatefulWidget {
  const _CompactReferralBanner();

  @override
  State<_CompactReferralBanner> createState() =>
      _CompactReferralBannerState();
}

class _CompactReferralBannerState
    extends State<_CompactReferralBanner> {
  bool _copied = false;

  void _copy() {
    setState(() => _copied = true);
    Future.delayed(Duration(seconds: 2),
        () => mounted ? setState(() => _copied = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.036).clamp(10.0, 16.0);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.person_add_rounded,
                color: AppColors.primary, size: 18),
          ),
          SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).rewardsProgram,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  AppLocalizations.of(context).referralCodeHint,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: _copy,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _copied
                    ? AppColors.primaryLight
                    : AppColors.inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _copied
                        ? Icons.check_rounded
                        : Icons.copy_rounded,
                    color: _copied
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    _copied
                        ? AppLocalizations.of(context).copied
                        : AppLocalizations.of(context).copy,
                    style: TextStyle(
                      fontSize: 11,
                      color: _copied
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Color(0xFF25D366).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.chat_rounded,
                color: Color(0xFF25D366),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
