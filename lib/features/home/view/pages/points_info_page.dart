import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/shell_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../point_purchases/view/pages/point_packages_page.dart';
import '../../../promotions/view/widgets/redeemable_offers_section.dart';
import '../../../subscription/view/pages/packages_page.dart';
import '../widgets/membership_level_card.dart';
import 'points_history_page.dart';

class PointsInfoPage extends StatelessWidget {
  final int balance;
  final bool isSeller;

  const PointsInfoPage({
    super.key,
    required this.balance,
    required this.isSeller,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final earns = isSeller ? _sellerEarns(l10n) : _customerEarns(l10n);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: NestedScrollView(
        headerSliverBuilder: (_, innerBoxIsScrolled) => [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            expandedHeight: 160,
            leading: ShellBackButton(
              color: Colors.white,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          l10n.pointsSystemTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.monetization_on_rounded,
                              color: AppColors.orange,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.pointsAmount(balance),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.currentBalance,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          children: [
            // ── Transaction history link ──────────────────────────────────
            _NavCard(
              icon: Icons.history_rounded,
              color: AppColors.primary,
              colorBg: AppColors.primaryLight,
              title: l10n.pointsLog,
              subtitle: l10n.viewAllTransactions,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PointsHistoryPage()),
              ),
            ),
            const SizedBox(height: 12),

            // ── Buy points with cash ────────────────────────────────────────
            _NavCard(
              icon: Icons.add_card_rounded,
              color: AppColors.success,
              colorBg: AppColors.primaryLight,
              title: l10n.buyPointsCardTitle,
              subtitle: l10n.buyPointsCardSubtitle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PointPackagesPage()),
              ),
            ),
            const SizedBox(height: 24),

            // ── How to earn ───────────────────────────────────────────────
            _SectionHeader(icon: '⚡', label: l10n.howEarnPoints),
            const SizedBox(height: 10),
            ...earns.map((e) => _EarnTile(item: e)),
            const SizedBox(height: 24),

            // ── Redeem points for a voucher (customer) ─────────────────────
            if (!isSeller) ...[
              _SectionHeader(icon: '🎁', label: l10n.redeemableOffersSection),
              const SizedBox(height: 10),
              RedeemableOffersSection(pointsBalance: balance),
              const SizedBox(height: 24),
            ],

            // ── Redeem a free package with points (seller) ─────────────────
            if (isSeller) ...[
              _NavCard(
                icon: Icons.inventory_2_rounded,
                color: AppColors.orange,
                colorBg: AppColors.orangeLight,
                title: l10n.redeemPackageWithPointsBannerTitle,
                subtitle: l10n.redeemPackageWithPointsBannerSubtitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PackagesPage()),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ── Membership level ────────────────────────────────────────────
            _SectionHeader(icon: '⭐', label: l10n.membershipLevelSectionTitle),
            const SizedBox(height: 10),
            MembershipLevelCard(isSeller: isSeller),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String icon;
  final String label;

  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Navigation card ────────────────────────────────────────────────────────────

class _NavCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color colorBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.color,
    required this.colorBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: colorBg, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Earn tile ──────────────────────────────────────────────────────────────────

class _EarnTile extends StatelessWidget {
  final _EarnEntry item;

  const _EarnTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.colorBg,
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.orangeLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+${item.points}',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.orange,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data models ────────────────────────────────────────────────────────────────

class _EarnEntry {
  final IconData icon;
  final Color color;
  final Color colorBg;
  final String title;
  final String subtitle;
  final int points;

  const _EarnEntry({
    required this.icon,
    required this.color,
    required this.colorBg,
    required this.title,
    required this.subtitle,
    required this.points,
  });
}

// ── Static data ────────────────────────────────────────────────────────────────

List<_EarnEntry> _customerEarns(AppLocalizations l) => [
  _EarnEntry(
    icon: Icons.shopping_bag_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnCompletePurchase,
    subtitle: l.earnCompletePurchaseSub,
    points: 100,
  ),
  _EarnEntry(
    icon: Icons.bolt_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnPayOnTime,
    subtitle: l.earnPayOnTimeSub,
    points: 50,
  ),
  _EarnEntry(
    icon: Icons.star_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnFiveStarRating,
    subtitle: l.earnFiveStarRatingSub,
    points: 30,
  ),
  _EarnEntry(
    icon: Icons.person_add_rounded,
    color: AppColors.purple,
    colorBg: AppColors.purpleLight,
    title: l.earnInviteFriend,
    subtitle: l.earnInviteFriendSub,
    points: 30,
  ),
  _EarnEntry(
    icon: Icons.share_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnShareAuction,
    subtitle: l.earnShareAuctionSub,
    points: 10,
  ),
  _EarnEntry(
    icon: Icons.login_rounded,
    color: AppColors.textSecondary,
    colorBg: AppColors.inputBg,
    title: l.earnDailyLogin,
    subtitle: l.earnDailyLoginSub,
    points: 5,
  ),
];

List<_EarnEntry> _sellerEarns(AppLocalizations l) => [
  _EarnEntry(
    icon: Icons.gavel_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnCompleteSale,
    subtitle: l.earnCompleteSaleSub,
    points: 100,
  ),
  _EarnEntry(
    icon: Icons.star_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnFiveStarRating,
    subtitle: l.earnFiveStarRatingSub,
    points: 30,
  ),
  _EarnEntry(
    icon: Icons.person_add_rounded,
    color: AppColors.purple,
    colorBg: AppColors.purpleLight,
    title: l.earnInviteFriend,
    subtitle: l.earnInviteFriendSub,
    points: 30,
  ),
  _EarnEntry(
    icon: Icons.badge_rounded,
    color: AppColors.blue,
    colorBg: AppColors.blueLight,
    title: l.earnAddDigitalId,
    subtitle: l.earnAddDigitalIdSub,
    points: 20,
  ),
  _EarnEntry(
    icon: Icons.share_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnShareAuction,
    subtitle: l.earnShareAuctionSub,
    points: 10,
  ),
  _EarnEntry(
    icon: Icons.login_rounded,
    color: AppColors.textSecondary,
    colorBg: AppColors.inputBg,
    title: l.earnDailyLogin,
    subtitle: l.earnDailyLoginSub,
    points: 5,
  ),
];

