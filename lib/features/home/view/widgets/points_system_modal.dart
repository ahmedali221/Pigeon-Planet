import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../model/datasources/points_remote_datasource.dart';
import '../pages/points_history_page.dart';
import '../pages/points_info_page.dart';
import '../widgets/membership_level_card.dart';
import '../../../loyalty/view/pages/seller_badges_page.dart';
import '../../../loyalty/view/widgets/badge_icon.dart';
import '../../../loyalty/viewmodel/badges_bloc.dart';
import '../../../point_purchases/view/pages/point_packages_page.dart';
import '../../../promotions/view/widgets/redeemable_offers_section.dart';
import '../../../subscription/view/pages/packages_page.dart';

import '../../../../l10n/app_localizations.dart';
// ── Entry point ───────────────────────────────────────────────────────────────

class PointsSystemModal extends StatelessWidget {
  final int pointsBalance;
  final bool isSeller;

  PointsSystemModal({
    super.key,
    required this.pointsBalance,
    required this.isSeller,
  });

  static void show(
    BuildContext context, {
    int pointsBalance = 0,
    bool isSeller = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          PointsSystemModal(pointsBalance: pointsBalance, isSeller: isSeller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (_, controller) => _ModalBody(
        pointsBalance: pointsBalance,
        isSeller: isSeller,
        scrollController: controller,
      ),
    );
  }
}

// ── Main body with tabs ───────────────────────────────────────────────────────

class _ModalBody extends StatefulWidget {
  final int pointsBalance;
  final bool isSeller;
  final ScrollController scrollController;

  _ModalBody({
    required this.pointsBalance,
    required this.isSeller,
    required this.scrollController,
  });

  @override
  State<_ModalBody> createState() => _ModalBodyState();
}

class _ModalBodyState extends State<_ModalBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  late final Future<LoyaltySnapshot> _snapshotFuture;
  int? _balanceOverride;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
    _snapshotFuture = sl<PointsRemoteDataSource>().fetchSnapshot(
      includePackageBalance: widget.isSeller,
    );
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _reloadSnapshot() {
    setState(() {
      _snapshotFuture = sl<PointsRemoteDataSource>().fetchSnapshot(
        includePackageBalance: widget.isSeller,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoyaltySnapshot>(
      future: _snapshotFuture,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final isLoading =
            snapshot.connectionState == ConnectionState.waiting && data == null;
        final balance =
            _balanceOverride ?? data?.balance ?? widget.pointsBalance;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.pageBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────────
              _ModalHeader(
                tabController: _tab,
                pointsBalance: balance,
                isSeller: widget.isSeller,
              ),

              _BalanceBreakdown(
                totalBalance: balance,
                loyaltyBalance: data?.loyaltyBalance,
                packageBalance: data?.packageBalance,
              ),

              _BuyPointsButton(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PointPackagesPage()),
                ),
              ),

              if (snapshot.hasError)
                _InlineNotice(
                  icon: Icons.info_outline_rounded,
                  text: AppLocalizations.of(context).pointsLoyaltyLoadError,
                ),

              // ── Tab views ───────────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tab,
                  children: [
                    _PointsTab(
                      isLoading: isLoading,
                      transactions: data?.transactions ?? [],
                      isSeller: widget.isSeller,
                      pointsBalance: balance,
                      scrollController: widget.scrollController,
                    ),
                    _RewardsTab(
                      isLoading: isLoading,
                      badges: data?.badges ?? [],
                      catalog: data?.catalog ?? [],
                      badgeRequests: data?.badgeRequests ?? [],
                      isSeller: widget.isSeller,
                      pointsBalance: balance,
                      scrollController: widget.scrollController,
                      onBalanceChanged: (next) =>
                          setState(() => _balanceOverride = next),
                      onBadgePurchased: _reloadSnapshot,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _ModalHeader extends StatelessWidget {
  final TabController tabController;
  final int pointsBalance;
  final bool isSeller;

  _ModalHeader({
    required this.tabController,
    required this.pointsBalance,
    required this.isSeller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // drag handle
          Container(
            margin: EdgeInsets.only(top: 10, bottom: 4),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                // coin icon (rightmost)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.monetization_on_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).pointsSystemTitle,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context).pointsSystemSubtitle,
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 17),
                  ),
                ),
              ],
            ),
          ),

          // user-type badge
          Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isSeller
                      ? AppColors.orange.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSeller
                        ? AppColors.orange.withValues(alpha: 0.5)
                        : Colors.white38,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSeller
                          ? Icons.storefront_rounded
                          : Icons.shopping_bag_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      isSeller
                          ? AppLocalizations.of(context).pointsForSeller
                          : AppLocalizations.of(context).pointsForCustomer,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // current balance chip
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white70,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context).currentBalance,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Spacer(),
                  Text(
                    AppLocalizations.of(context).pointsAmount(pointsBalance),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.orange,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          // tabs
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              dividerColor: Colors.transparent,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.white70,
              labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              unselectedLabelStyle: TextStyle(fontSize: 14),
              tabs: [
                Tab(text: AppLocalizations.of(context).pointsTabLabel),
                Tab(text: AppLocalizations.of(context).rewardsTabLabel),
              ],
            ),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _BuyPointsButton extends StatelessWidget {
  final VoidCallback onTap;

  _BuyPointsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Material(
        color: AppColors.success,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.add_card_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.buyPointsCardTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Tab 1: Points ─────────────────────────────────────────────────────────────

class _BalanceBreakdown extends StatelessWidget {
  final int totalBalance;
  final int? loyaltyBalance;
  final int? packageBalance;

  _BalanceBreakdown({
    required this.totalBalance,
    required this.loyaltyBalance,
    required this.packageBalance,
  });

  @override
  Widget build(BuildContext context) {
    final packagePoints = packageBalance ?? 0;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _BalanceRow(
            icon: Icons.account_balance_wallet_rounded,
            label: AppLocalizations.of(context).totalPoints,
            value: totalBalance,
            color: AppColors.primary,
            isStrong: true,
          ),
          Divider(height: 18),
          _BalanceRow(
            icon: Icons.card_giftcard_rounded,
            label: AppLocalizations.of(context).loyaltyPoints,
            value: loyaltyBalance ?? 0,
            color: AppColors.orange,
          ),
          if (packagePoints > 0) ...[
            SizedBox(height: 8),
            _BalanceRow(
              icon: Icons.inventory_2_rounded,
              label: AppLocalizations.of(context).packagePoints,
              value: packagePoints,
              color: AppColors.blue,
            ),
          ],
        ],
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final bool isStrong;

  _BalanceRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isStrong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isStrong ? AppColors.textPrimary : AppColors.textSecondary,
              fontSize: isStrong ? 14 : 12,
              fontWeight: isStrong ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
        Text(
          AppLocalizations.of(context).pointsAmount(value),
          style: TextStyle(
            color: color,
            fontSize: isStrong ? 16 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _PointsTab extends StatelessWidget {
  final bool isLoading;
  final List<PointTransactionModel> transactions;
  final bool isSeller;
  final int pointsBalance;
  final ScrollController scrollController;

  _PointsTab({
    required this.isLoading,
    required this.transactions,
    required this.isSeller,
    required this.pointsBalance,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      controller: scrollController,
      padding: EdgeInsets.all(16),
      children: [
        // ── Full-page nav banner ────────────────────────────────────────
        _ModalNavBanner(
          icon: Icons.monetization_on_rounded,
          title: l10n.pointsSystemTitle,
          subtitle: l10n.rewardsProgress,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PointsInfoPage(balance: pointsBalance, isSeller: isSeller),
            ),
          ),
        ),
        SizedBox(height: 16),
        _SectionTitle(icon: '•', label: l10n.pointsLog),
        SizedBox(height: 10),
        if (isLoading)
          _LoadingCard()
        else if (transactions.isEmpty)
          _InlineNotice(
            icon: Icons.receipt_long_rounded,
            text: AppLocalizations.of(context).noPointTransactions,
          )
        else
          ...transactions
              .take(5)
              .map((tx) => _TransactionTile(transaction: tx)),

        if (!isLoading && transactions.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PointsHistoryPage()),
              ),
              icon: Icon(Icons.history_rounded, size: 16),
              label: Text(AppLocalizations.of(context).viewAllTransactions),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 8),
                textStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),

        SizedBox(height: 20),

        // How to earn
        _SectionTitle(
          icon: '⚡',
          label: AppLocalizations.of(context).howEarnPoints,
        ),
        SizedBox(height: 10),
        ...(isSeller
                ? _sellerEarnItems(AppLocalizations.of(context))
                : _customerEarnItems(AppLocalizations.of(context)))
            .map((e) => _EarnTile(item: e)),

        SizedBox(height: 20),

        // Note
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.orangeLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.orange.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Text('💡', style: TextStyle(fontSize: 16)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).pointsExpiryNote,
                  style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
}

// earn items data — split by user type
List<_EarnItem> _customerEarnItems(AppLocalizations l) => [
  _EarnItem(
    icon: Icons.shopping_bag_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnCompletePurchase,
    subtitle: l.earnCompletePurchaseSub,
    points: 100,
  ),
  _EarnItem(
    icon: Icons.bolt_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnPayOnTime,
    subtitle: l.earnPayOnTimeSub,
    points: 50,
  ),
  _EarnItem(
    icon: Icons.star_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnFiveStarRating,
    subtitle: l.earnFiveStarRatingSub,
    points: 30,
  ),
  _EarnItem(
    icon: Icons.person_add_rounded,
    color: AppColors.purple,
    colorBg: AppColors.purpleLight,
    title: l.earnInviteFriend,
    subtitle: l.earnInviteFriendSub,
    points: 30,
  ),
  _EarnItem(
    icon: Icons.share_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnShareAuction,
    subtitle: l.earnShareAuctionSub,
    points: 10,
  ),
  _EarnItem(
    icon: Icons.login_rounded,
    color: AppColors.textSecondary,
    colorBg: AppColors.inputBg,
    title: l.earnDailyLogin,
    subtitle: l.earnDailyLoginSub,
    points: 5,
  ),
];

List<_EarnItem> _sellerEarnItems(AppLocalizations l) => [
  _EarnItem(
    icon: Icons.gavel_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnCompleteSale,
    subtitle: l.earnCompleteSaleSub,
    points: 100,
  ),
  _EarnItem(
    icon: Icons.star_rounded,
    color: AppColors.orange,
    colorBg: AppColors.orangeLight,
    title: l.earnFiveStarRating,
    subtitle: l.earnFiveStarRatingSub,
    points: 30,
  ),
  _EarnItem(
    icon: Icons.person_add_rounded,
    color: AppColors.purple,
    colorBg: AppColors.purpleLight,
    title: l.earnInviteFriend,
    subtitle: l.earnInviteFriendSub,
    points: 30,
  ),
  _EarnItem(
    icon: Icons.badge_rounded,
    color: AppColors.blue,
    colorBg: AppColors.blueLight,
    title: l.earnAddDigitalId,
    subtitle: l.earnAddDigitalIdSub,
    points: 20,
  ),
  _EarnItem(
    icon: Icons.share_rounded,
    color: AppColors.primary,
    colorBg: AppColors.primaryLight,
    title: l.earnShareAuction,
    subtitle: l.earnShareAuctionSub,
    points: 10,
  ),
  _EarnItem(
    icon: Icons.login_rounded,
    color: AppColors.textSecondary,
    colorBg: AppColors.inputBg,
    title: l.earnDailyLogin,
    subtitle: l.earnDailyLoginSub,
    points: 5,
  ),
];

class _EarnItem {
  final IconData icon;
  final Color color;
  final Color colorBg;
  final String title;
  final String subtitle;
  final int points;
  _EarnItem({
    required this.icon,
    required this.color,
    required this.colorBg,
    required this.title,
    required this.subtitle,
    required this.points,
  });
}

class _EarnTile extends StatelessWidget {
  final _EarnItem item;
  _EarnTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // icon (rightmost)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.colorBg,
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // points badge (leftmost)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                SizedBox(width: 3),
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

// ── Tab 2: Rewards ────────────────────────────────────────────────────────────

class _RewardsTab extends StatelessWidget {
  final bool isLoading;
  final List<BadgeAwardModel> badges;
  final List<BadgeCatalogItem> catalog;
  final List<BadgePurchaseRequestModel> badgeRequests;
  final bool isSeller;
  final int pointsBalance;
  final ValueChanged<int>? onBalanceChanged;
  final VoidCallback onBadgePurchased;
  final ScrollController scrollController;

  _RewardsTab({
    required this.isLoading,
    required this.badges,
    required this.catalog,
    required this.badgeRequests,
    required this.isSeller,
    required this.pointsBalance,
    this.onBalanceChanged,
    required this.onBadgePurchased,
    required this.scrollController,
  });

  BadgePurchaseRequestModel? _pendingFor(String badgeType) {
    for (final r in badgeRequests) {
      if (r.badgeType == badgeType && r.isPending) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider<BadgesBloc>(
      create: (_) => sl<BadgesBloc>(),
      child: BlocListener<BadgesBloc, BadgesState>(
        listenWhen: (prev, curr) =>
            curr.status == BadgesStatus.purchaseSuccess ||
            curr.status == BadgesStatus.purchaseError,
        listener: (context, state) {
          if (state.status == BadgesStatus.purchaseSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.badgeRequestSubmitted),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
            onBadgePurchased();
          } else if (state.status == BadgesStatus.purchaseError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.badgeRequestSubmitFailed),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.all(16),
          children: [
            _SectionTitle(
              icon: '•',
              label: l10n.myBadgesSection,
            ),
            SizedBox(height: 10),
            if (isLoading)
              _LoadingCard()
            else if (badges.isEmpty)
              _InlineNotice(
                icon: Icons.workspace_premium_rounded,
                text: l10n.noEarnedBadges,
              )
            else
              ...badges.take(5).map((badge) => _BadgeAwardTile(badge: badge)),

            if (!isLoading) ...[
              SizedBox(height: 8),
              _ModalNavBanner(
                icon: Icons.military_tech_rounded,
                title: l10n.myBadges,
                subtitle: l10n.viewAllBadges,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SellerBadgesPage()),
                ),
              ),
            ],

            SizedBox(height: 20),

            // Badge catalog from backend
            if (!isLoading && catalog.isNotEmpty) ...[
              _SectionTitle(
                icon: '🏅',
                label: l10n.availableBadges,
              ),
              SizedBox(height: 10),
              ...catalog.map(
                (item) => _BadgeCatalogTile(
                  item: item,
                  earned: badges.any((b) => b.badgeType == item.badgeType),
                  pendingRequest: _pendingFor(item.badgeType),
                ),
              ),
              SizedBox(height: 20),
            ],

            // How to redeem
            _SectionTitle(
              icon: '🎁',
              label: l10n.howGetReward,
            ),
            SizedBox(height: 10),
            _HowToRedeemCard(),

            SizedBox(height: 20),

            // Real points-for-voucher redemption (customer only — backend
            // scopes manager_grant discount/cashback redemption to customer
            // profiles)
            if (!isSeller) ...[
              _SectionTitle(
                icon: '🏆',
                label: l10n.redeemableOffersSection,
              ),
              SizedBox(height: 10),
              RedeemableOffersSection(
                pointsBalance: pointsBalance,
                onBalanceChanged: onBalanceChanged,
              ),
              SizedBox(height: 20),
            ],

            // Free package activation with points (seller only)
            if (isSeller) ...[
              _ModalNavBanner(
                icon: Icons.inventory_2_rounded,
                title: l10n.redeemPackageWithPointsBannerTitle,
                subtitle: l10n.redeemPackageWithPointsBannerSubtitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PackagesPage()),
                ),
              ),
              SizedBox(height: 20),
            ],

            // Real membership level, driven by completed-order count
            _SectionTitle(
              icon: '⭐',
              label: l10n.membershipLevelSectionTitle,
            ),
            SizedBox(height: 10),
            MembershipLevelCard(isSeller: isSeller),

            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HowToRedeemCard extends StatelessWidget {
  _HowToRedeemCard();

  static List<({IconData icon, Color color, String text})> _steps(
    AppLocalizations l,
  ) => [
    (
      icon: Icons.monetization_on_rounded,
      color: AppColors.orange,
      text: l.howRedeemEarnPoints,
    ),
    (
      icon: Icons.search_rounded,
      color: AppColors.blue,
      text: l.howRedeemChooseReward,
    ),
    (
      icon: Icons.touch_app_rounded,
      color: AppColors.primary,
      text: l.howRedeemTapRedeem,
    ),
    (
      icon: Icons.check_circle_rounded,
      color: AppColors.purple,
      text: l.howRedeemRewardAppears,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(_steps(AppLocalizations.of(context)).length, (
          i,
        ) {
          final s = _steps(AppLocalizations.of(context))[i];
          return Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // step number (rightmost)
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: s.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: s.color,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text(
                        s.text,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Icon(s.icon, color: s.color, size: 20),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ── Shared ────────────────────────────────────────────────────────────────────

class _LoadingCard extends StatelessWidget {
  _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  final IconData icon;
  final String text;

  _InlineNotice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final PointTransactionModel transaction;

  _TransactionTile({required this.transaction});

  bool get _isEarn => transaction.transactionType == 'earn';

  @override
  Widget build(BuildContext context) {
    final color = _isEarn ? AppColors.primary : AppColors.orange;
    final sign = _isEarn ? '+' : '-';
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isEarn ? Icons.add_rounded : Icons.remove_rounded,
              color: color,
              size: 20,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.reason.isEmpty
                      ? AppLocalizations.of(context).pointsTransactionFallback
                      : transaction.reason,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  AppLocalizations.of(
                    context,
                  ).balanceAfterTransaction(transaction.balanceAfter),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$sign${transaction.points}',
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeAwardTile extends StatelessWidget {
  final BadgeAwardModel badge;

  _BadgeAwardTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRevoked = badge.revokedAt != null;
    final isExpired = !badge.isActive && !isRevoked;
    final Color iconFg;
    final Color chipBg;
    final Color chipFg;
    if (isRevoked) {
      iconFg = AppColors.error;
      chipBg = AppColors.redLight;
      chipFg = AppColors.error;
    } else if (isExpired) {
      iconFg = AppColors.textHint;
      chipBg = AppColors.inputBg;
      chipFg = AppColors.textHint;
    } else {
      iconFg = AppColors.purple;
      chipBg = AppColors.purpleLight;
      chipFg = AppColors.purple;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BadgeIcon(
            badgeType: badge.badgeType,
            iconUrl: badge.iconUrl,
            eligibleProfileType: badge.eligibleProfileType,
            size: 40,
            color: iconFg,
            desaturate: isExpired || isRevoked,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.name.isEmpty ? badge.badgeType : badge.name,
                  style: TextStyle(
                    color: isRevoked || isExpired
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: isRevoked ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (badge.description.isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    badge.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
                SizedBox(height: 3),
                Text(
                  '${l10n.badgeAwardedOn}: ${_shortDate(badge.awardedAt)}',
                  style: TextStyle(color: AppColors.textHint, fontSize: 10),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isRevoked
                  ? l10n.revoked
                  : isExpired
                  ? l10n.expired
                  : l10n.statusActive,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: chipFg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _shortDate(String iso) {
  try {
    final d = DateTime.parse(iso);
    return '${d.day}/${d.month}/${d.year}';
  } catch (_) {
    return iso;
  }
}

class _BadgeCatalogTile extends StatelessWidget {
  final BadgeCatalogItem item;
  final bool earned;
  final BadgePurchaseRequestModel? pendingRequest;

  _BadgeCatalogTile({
    required this.item,
    required this.earned,
    this.pendingRequest,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPending = pendingRequest != null;
    final canBuy = item.isPurchasable && !earned && !isPending;

    final chipLabel = earned
        ? l10n.earnedBadge
        : isPending
        ? l10n.badgeRequestPending
        : l10n.available;
    final chipColor = earned
        ? AppColors.primary
        : isPending
        ? AppColors.pending
        : AppColors.textSecondary;
    final chipBg = earned
        ? AppColors.primaryLight
        : isPending
        ? AppColors.pendingLight
        : AppColors.inputBg;

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: earned
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
          width: earned ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BadgeIcon(
            badgeType: item.badgeType,
            iconUrl: item.iconUrl,
            eligibleProfileType: item.eligibleProfileType,
            size: 40,
            color: earned ? AppColors.primary : AppColors.textHint,
            desaturate: !earned,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.isEmpty ? item.badgeType : item.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (!earned && item.criteriaThreshold != null) ...[
                  SizedBox(height: 3),
                  Text(
                    l10n.thresholdLabel(item.criteriaThreshold ?? 0),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8),
          if (canBuy)
            _BuyBadgeButton(
              badgeType: item.badgeType,
              pointCost: item.pointCost!,
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                chipLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: chipColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BuyBadgeButton extends StatelessWidget {
  final String badgeType;
  final int pointCost;

  const _BuyBadgeButton({required this.badgeType, required this.pointCost});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<BadgesBloc, BadgesState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        final isPurchasing = state.status == BadgesStatus.purchasing;
        return Material(
          color: isPurchasing
              ? AppColors.orange.withValues(alpha: 0.5)
              : AppColors.orange,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isPurchasing ? null : () => _confirm(context, l10n),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: isPurchasing
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      l10n.buyBadgeFor(pointCost),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  void _confirm(BuildContext context, AppLocalizations l10n) {
    final bloc = context.read<BadgesBloc>();
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmPurchaseTitle),
        content: Text(l10n.pointsWillBeDeducted(pointCost)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.confirm, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        bloc.add(BadgePurchaseRequested(badgeType));
      }
    });
  }
}

class _ModalNavBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModalNavBanner({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.08),
              AppColors.primaryLight,
            ],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String icon;
  final String label;
  _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: TextStyle(fontSize: 16)),
        SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
