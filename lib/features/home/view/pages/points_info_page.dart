import '../widgets/buyer_redeem_package_info.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/shell_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../point_purchases/view/pages/point_packages_page.dart';
import '../../../subscription/view/pages/packages_page.dart';
import '../../model/datasources/points_remote_datasource.dart';
import '../../model/points_earn_rule_ui.dart';
import '../widgets/membership_level_card.dart';
import '../widgets/points_prize_catalog_section.dart';
import 'points_history_page.dart';

class PointsInfoPage extends StatefulWidget {
  final int balance;
  final bool isSeller;

  const PointsInfoPage({
    super.key,
    required this.balance,
    required this.isSeller,
  });

  @override
  State<PointsInfoPage> createState() => _PointsInfoPageState();
}

class _PointsInfoPageState extends State<PointsInfoPage> {
  late Future<List<PointsEarnRuleModel>> _earnRulesFuture;

  @override
  void initState() {
    super.initState();
    _earnRulesFuture = sl<PointsRemoteDataSource>().fetchEarnRules();
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.balance;
    final isSeller = widget.isSeller;
    final l10n = AppLocalizations.of(context);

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
            _EarnNote(text: l10n.pointsEarnedOnCompletionNote),
            const SizedBox(height: 10),
            FutureBuilder<List<PointsEarnRuleModel>>(
              future: _earnRulesFuture,
              builder: (context, snapshot) {
                final rules = snapshot.data ?? const [];
                if (snapshot.connectionState == ConnectionState.waiting &&
                    rules.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                  );
                }
                final earns = pointsEarnEntriesFromRules(rules);
                if (earns.isEmpty) {
                  return _EmptyEarnRules(
                    text: l10n.noEarnRulesYet,
                    onRetry: snapshot.hasError
                        ? () => setState(() {
                              _earnRulesFuture = sl<PointsRemoteDataSource>()
                                  .fetchEarnRules();
                            })
                        : null,
                  );
                }
                return Column(
                  children: earns.map((e) => _EarnTile(item: e)).toList(),
                );
              },
            ),
            const SizedBox(height: 24),

            // ── PP Coins prize catalog (audience is server-controlled) ─────
            _SectionHeader(icon: '🎁', label: l10n.redeemableOffersSection),
            const SizedBox(height: 10),
            PointsPrizeCatalogSection(pointsBalance: balance),
            const SizedBox(height: 24),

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
                  MaterialPageRoute(
                    builder: (_) => PackagesPage(pointsOnly: true),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              _NavCard(
                icon: Icons.inventory_2_rounded,
                color: AppColors.orange,
                colorBg: AppColors.orangeLight,
                title: l10n.buyerRedeemPackageTitle,
                subtitle: l10n.redeemPackageWithPointsBannerSubtitle,
                onTap: () => showBuyerRedeemPackageInfo(context),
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

// ── Earn note ──────────────────────────────────────────────────────────────

class _EarnNote extends StatelessWidget {
  final String text;

  const _EarnNote({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty earn rules ───────────────────────────────────────────────────────────

class _EmptyEarnRules extends StatelessWidget {
  final String text;
  final VoidCallback? onRetry;

  const _EmptyEarnRules({required this.text, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          if (onRetry != null)
            IconButton(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: AppColors.primary),
            ),
        ],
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
  final PointsEarnEntry item;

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


