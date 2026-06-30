import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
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
    final rewards = _rewards(l10n);
    final tiers = _tiers(l10n);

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
            leading: IconButton(
              icon: const Icon(Icons.arrow_forward_ios_rounded,
                  size: 20, color: Colors.white),
              onPressed: () => Navigator.pop(context),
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
                            Icon(Icons.monetization_on_rounded,
                                color: AppColors.orange, size: 18),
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
                                  color: Colors.white70, fontSize: 13),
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
            const SizedBox(height: 24),

            // ── How to earn ───────────────────────────────────────────────
            _SectionHeader(icon: '⚡', label: l10n.howEarnPoints),
            const SizedBox(height: 10),
            ...earns.map((e) => _EarnTile(item: e)),
            const SizedBox(height: 24),

            // ── Rewards progress ──────────────────────────────────────────
            _SectionHeader(icon: '🎁', label: l10n.rewardsProgress),
            const SizedBox(height: 10),
            ...rewards.map((r) => _RewardProgressCard(
                  reward: r,
                  balance: balance,
                  l10n: l10n,
                )),
            const SizedBox(height: 24),

            // ── Membership tiers ──────────────────────────────────────────
            _SectionHeader(icon: '⭐', label: l10n.membershipLevels),
            const SizedBox(height: 10),
            _TiersBlock(tiers: tiers),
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
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_back_ios_new_rounded,
                size: 14, color: AppColors.textHint),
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
            decoration:
                BoxDecoration(color: item.colorBg, shape: BoxShape.circle),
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
                      fontSize: 12, color: AppColors.textSecondary),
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
                Icon(Icons.monetization_on_rounded,
                    color: AppColors.orange, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reward progress card ───────────────────────────────────────────────────────

class _RewardProgressCard extends StatelessWidget {
  final _RewardEntry reward;
  final int balance;
  final AppLocalizations l10n;

  const _RewardProgressCard({
    required this.reward,
    required this.balance,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isUnlocked = balance >= reward.cost;
    final left = reward.cost - balance;
    final progress = (balance / reward.cost).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
          width: isUnlocked ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: reward.categoryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(reward.emoji,
                    style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          reward.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : reward.categoryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isUnlocked
                              ? l10n.readyToRedeem
                              : l10n.pointsLeft(left),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isUnlocked
                                ? AppColors.primary
                                : reward.categoryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reward.subtitle,
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: AppColors.inputBg,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isUnlocked ? AppColors.primary : reward.categoryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.monetization_on_rounded,
                          color: AppColors.orange, size: 12),
                      const SizedBox(width: 3),
                      Text(
                        '${balance < reward.cost ? balance : reward.cost} / ${reward.cost}',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tiers block ────────────────────────────────────────────────────────────────

class _TiersBlock extends StatelessWidget {
  final List<_TierEntry> tiers;

  const _TiersBlock({required this.tiers});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(tiers.length, (i) {
          final t = tiers[i];
          final isLast = i == tiers.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: t.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(t.emoji,
                            style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: t.color,
                            ),
                          ),
                          Text(
                            t.range,
                            style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.workspace_premium_rounded,
                        color: t.color, size: 22),
                  ],
                ),
              ),
              if (!isLast)
                Divider(height: 1, indent: 14, endIndent: 14),
            ],
          );
        }),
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

class _RewardEntry {
  final String emoji;
  final String title;
  final String subtitle;
  final int cost;
  final String category;
  final Color categoryColor;

  const _RewardEntry({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.category,
    required this.categoryColor,
  });
}

class _TierEntry {
  final String emoji;
  final String name;
  final String range;
  final Color color;
  final Color bg;

  const _TierEntry({
    required this.emoji,
    required this.name,
    required this.range,
    required this.color,
    required this.bg,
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

List<_RewardEntry> _rewards(AppLocalizations l) => [
      _RewardEntry(
        emoji: '🎟️',
        title: l.rewardAuctionFeeDiscount,
        subtitle: l.rewardAuctionFeeDiscountSub,
        cost: 100,
        category: l.rewardDiscountsCategory,
        categoryColor: AppColors.primary,
      ),
      _RewardEntry(
        emoji: '📦',
        title: l.rewardFreeWeeklySubscription,
        subtitle: l.rewardFreeWeeklySubscriptionSub,
        cost: 200,
        category: l.rewardSubscriptionsCategory,
        categoryColor: AppColors.blue,
      ),
      _RewardEntry(
        emoji: '🔝',
        title: l.rewardAdUpgrade,
        subtitle: l.rewardAdUpgradeSub,
        cost: 500,
        category: l.rewardPromotionCategory,
        categoryColor: AppColors.orange,
      ),
      _RewardEntry(
        emoji: '✅',
        title: l.rewardTrustedSellerBadge,
        subtitle: l.rewardTrustedSellerBadgeSub,
        cost: 750,
        category: l.rewardFeaturesCategory,
        categoryColor: AppColors.purple,
      ),
      _RewardEntry(
        emoji: '🌟',
        title: l.rewardFreeMonthlySubscription,
        subtitle: l.rewardFreeMonthlySubscriptionSub,
        cost: 1000,
        category: l.rewardSubscriptionsCategory,
        categoryColor: AppColors.blue,
      ),
      _RewardEntry(
        emoji: '📣',
        title: l.rewardFeaturedHomepageAd,
        subtitle: l.rewardFeaturedHomepageAdSub,
        cost: 2500,
        category: l.rewardPromotionCategory,
        categoryColor: AppColors.orange,
      ),
      _RewardEntry(
        emoji: '👑',
        title: l.rewardVipMembership,
        subtitle: l.rewardVipMembershipSub,
        cost: 5000,
        category: 'VIP',
        categoryColor: const Color(0xFFD4A017),
      ),
    ];

List<_TierEntry> _tiers(AppLocalizations l) => [
      _TierEntry(
        emoji: '🥉',
        name: l.tierBronze,
        range: l.tierBronzeRange,
        color: const Color(0xFFCD7F32),
        bg: const Color(0xFFFFF8F0),
      ),
      _TierEntry(
        emoji: '🥈',
        name: l.tierSilver,
        range: l.tierSilverRange,
        color: const Color(0xFF9E9E9E),
        bg: const Color(0xFFF5F5F5),
      ),
      _TierEntry(
        emoji: '🥇',
        name: l.tierGold,
        range: l.tierGoldRange,
        color: const Color(0xFFD4A017),
        bg: const Color(0xFFFFFDE7),
      ),
      _TierEntry(
        emoji: '💎',
        name: 'VIP',
        range: l.tierVipRange,
        color: AppColors.purple,
        bg: AppColors.purpleLight,
      ),
    ];
