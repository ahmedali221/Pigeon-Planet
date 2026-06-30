import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../home/model/datasources/points_remote_datasource.dart';
import '../../viewmodel/badges_bloc.dart';

import '../../../../l10n/app_localizations.dart';

IconData _badgeIcon(String type) => switch (type) {
      'first_order' => Icons.shopping_bag_rounded,
      'points_starter' => Icons.stars_rounded,
      'seller_starter' => Icons.storefront_rounded,
      'WELCOME_BUYER' => Icons.waving_hand_rounded,
      'WELCOME_SELLER' => Icons.store_rounded,
      'FIRST_BIDDER' => Icons.gavel_rounded,
      'LAST_MINUTE_FIGHTER' => Icons.timer_rounded,
      'AUCTION_PURCHASE_CONFIRMED' => Icons.emoji_events_rounded,
      'MARKET_PURCHASE_CONFIRMED' => Icons.shopping_cart_checkout_rounded,
      'REVIEWER_BUYER' => Icons.rate_review_rounded,
      'LOYAL_FOLLOWER' => Icons.favorite_rounded,
      'FIRST_AUCTION_PUBLISHED' => Icons.public_rounded,
      'FIRST_MARKET_ITEM_LISTED' => Icons.add_business_rounded,
      'FIRST_AUCTION_SALE_CONFIRMED' => Icons.sell_rounded,
      'FIRST_MARKET_SALE_CONFIRMED' => Icons.point_of_sale_rounded,
      'TRUSTED_BUYER' => Icons.verified_user_rounded,
      'TRUSTED_SELLER' => Icons.verified_rounded,
      _ => Icons.military_tech_rounded,
    };

String _shortDate(String iso) {
  try {
    final d = DateTime.parse(iso);
    return '${d.day}/${d.month}/${d.year}';
  } catch (_) {
    return iso;
  }
}

class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BadgesBloc>()..add(const BadgesLoadRequested()),
      child: const _BadgesView(),
    );
  }
}

// Alias keeps existing NavigatorPush calls compiling without changes.
typedef SellerBadgesPage = BadgesPage;

class _BadgesView extends StatefulWidget {
  const _BadgesView();

  @override
  State<_BadgesView> createState() => _BadgesViewState();
}

class _BadgesViewState extends State<_BadgesView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<BadgesBloc, BadgesState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: state.badges.isNotEmpty
                ? l10n.alawsma(state.badges.length)
                : l10n.badgesTitle,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    size: 20, color: Colors.white),
                onPressed: () => context
                    .read<BadgesBloc>()
                    .add(const BadgesLoadRequested()),
              ),
            ],
            bottom: TabBar(
              controller: _tabs,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
              indicatorColor: Colors.white,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              labelStyle:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              unselectedLabelStyle:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              tabs: [
                Tab(text: l10n.myBadgesSection),
                Tab(text: l10n.availableBadges),
              ],
            ),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, BadgesState state) {
    if (state.status == BadgesStatus.loading ||
        state.status == BadgesStatus.initial) {
      return Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (state.status == BadgesStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                state.errorMessage ??
                    AppLocalizations.of(context).badgesLoadError,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context
                    .read<BadgesBloc>()
                    .add(const BadgesLoadRequested()),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                child: Text(AppLocalizations.of(context).retry,
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async =>
          context.read<BadgesBloc>().add(const BadgesLoadRequested()),
      child: TabBarView(
        controller: _tabs,
        children: [
          _EarnedTab(badges: state.badges),
          _CatalogTab(items: state.unearnedCatalog),
        ],
      ),
    );
  }
}

// ── Tab: earned badges ────────────────────────────────────────────────────────

class _EarnedTab extends StatelessWidget {
  final List<BadgeAwardModel> badges;
  const _EarnedTab({required this.badges});

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) return const _EmptyBadges();
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: badges.length,
      itemBuilder: (ctx, i) => _BadgeCard(badge: badges[i]),
    );
  }
}

// ── Tab: unearned catalog ─────────────────────────────────────────────────────

class _CatalogTab extends StatelessWidget {
  final List<BadgeCatalogItem> items;
  const _CatalogTab({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const _EmptyBadges();
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (ctx, i) => _CatalogBadgeCard(item: items[i]),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyBadges extends StatelessWidget {
  const _EmptyBadges();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.military_tech_rounded,
                size: 52,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context).noBadgesYet,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).completeDealsForBadges,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Earned badge card ─────────────────────────────────────────────────────────

class _BadgeCard extends StatelessWidget {
  final BadgeAwardModel badge;
  const _BadgeCard({required this.badge});

  @override
  Widget build(BuildContext context) {
    final isRevoked = badge.revokedAt != null;
    final isExpired = !badge.isActive && !isRevoked;

    final Color borderColor;
    final Color bgColor;
    final Color iconColor;
    if (isRevoked) {
      borderColor = AppColors.error.withValues(alpha: 0.3);
      bgColor = const Color(0xFFFFEBEE);
      iconColor = AppColors.error;
    } else if (isExpired) {
      borderColor = AppColors.textHint.withValues(alpha: 0.4);
      bgColor = AppColors.inputBg;
      iconColor = AppColors.textHint;
    } else {
      borderColor = AppColors.primary.withValues(alpha: 0.3);
      bgColor = AppColors.primaryLight;
      iconColor = AppColors.primary;
    }

    return GestureDetector(
      onTap: () => _showEarnedModal(context, badge),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: borderColor, width: isRevoked ? 1.5 : 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isRevoked
                      ? AppColors.error.withValues(alpha: 0.1)
                      : isExpired
                          ? AppColors.inputBg
                          : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isRevoked
                      ? AppLocalizations.of(context).mlgha
                      : isExpired
                          ? AppLocalizations.of(context).expired
                          : AppLocalizations.of(context).statusActive,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isRevoked
                        ? AppColors.error
                        : isExpired
                            ? AppColors.textHint
                            : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: badge.iconUrl.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          badge.iconUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            _badgeIcon(badge.badgeType),
                            size: 28,
                            color: iconColor,
                          ),
                        ),
                      )
                    : Icon(_badgeIcon(badge.badgeType),
                        size: 28, color: iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                badge.name.isNotEmpty ? badge.name : badge.badgeType,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isRevoked || isExpired
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  decoration:
                      isRevoked ? TextDecoration.lineThrough : null,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (badge.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  badge.description,
                  style: TextStyle(
                    fontSize: 10,
                    color: isRevoked || isExpired
                        ? AppColors.textHint
                        : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (badge.expiresAt != null && !isRevoked && !isExpired) ...[
                const SizedBox(height: 4),
                Text(
                  'ينتهي ${_shortDate(badge.expiresAt!)}',
                  style:
                      TextStyle(fontSize: 10, color: AppColors.textHint),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Unearned catalog card ─────────────────────────────────────────────────────

class _CatalogBadgeCard extends StatelessWidget {
  final BadgeCatalogItem item;
  const _CatalogBadgeCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCatalogModal(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.textHint.withValues(alpha: 0.25), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppLocalizations.of(context).badgeNotYetEarned,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHint,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppColors.textHint.withValues(alpha: 0.25),
                      width: 2),
                ),
                child: item.iconUrl.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          item.iconUrl,
                          fit: BoxFit.cover,
                          colorBlendMode: BlendMode.saturation,
                          color: Colors.grey,
                          errorBuilder: (_, _, _) => Icon(
                            _badgeIcon(item.badgeType),
                            size: 28,
                            color: AppColors.textHint,
                          ),
                        ),
                      )
                    : Icon(_badgeIcon(item.badgeType),
                        size: 28, color: AppColors.textHint),
              ),
              const SizedBox(height: 10),
              Text(
                item.name.isNotEmpty ? item.name : item.badgeType,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: TextStyle(fontSize: 10, color: AppColors.textHint),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Modal helpers ─────────────────────────────────────────────────────────────

void _showEarnedModal(BuildContext context, BadgeAwardModel badge) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _EarnedBadgeSheet(badge: badge),
  );
}

void _showCatalogModal(BuildContext context, BadgeCatalogItem item) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CatalogBadgeSheet(item: item),
  );
}

// ── Earned badge modal sheet ──────────────────────────────────────────────────

class _EarnedBadgeSheet extends StatelessWidget {
  final BadgeAwardModel badge;
  const _EarnedBadgeSheet({required this.badge});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRevoked = badge.revokedAt != null;
    final isExpired = !badge.isActive && !isRevoked;

    final Color iconColor;
    final Color bgColor;
    final Color borderColor;
    final String chipLabel;
    final Color chipBg;
    final Color chipText;

    if (isRevoked) {
      iconColor = AppColors.error;
      bgColor = const Color(0xFFFFEBEE);
      borderColor = AppColors.error.withValues(alpha: 0.3);
      chipLabel = l10n.mlgha;
      chipBg = AppColors.error.withValues(alpha: 0.1);
      chipText = AppColors.error;
    } else if (isExpired) {
      iconColor = AppColors.textHint;
      bgColor = AppColors.inputBg;
      borderColor = AppColors.textHint.withValues(alpha: 0.4);
      chipLabel = l10n.expired;
      chipBg = AppColors.inputBg;
      chipText = AppColors.textHint;
    } else {
      iconColor = AppColors.primary;
      bgColor = AppColors.primaryLight;
      borderColor = AppColors.primary.withValues(alpha: 0.3);
      chipLabel = l10n.earnedBadge;
      chipBg = AppColors.primaryLight;
      chipText = AppColors.primary;
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding:
                    const EdgeInsets.fromLTRB(24, 20, 24, 40),
                children: [
                  // Icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: bgColor,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: borderColor, width: 2.5),
                      ),
                      child: badge.iconUrl.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                badge.iconUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  _badgeIcon(badge.badgeType),
                                  size: 38,
                                  color: iconColor,
                                ),
                              ),
                            )
                          : Icon(_badgeIcon(badge.badgeType),
                              size: 38, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Status chip
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: chipBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        chipLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: chipText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Name
                  Text(
                    badge.name.isNotEmpty ? badge.name : badge.badgeType,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isRevoked || isExpired
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                      decoration: isRevoked
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (badge.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      badge.description,
                      style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Divider(color: AppColors.inputBg, thickness: 1.5),
                  const SizedBox(height: 16),
                  // How you won it
                  Text(
                    'كيف حصلت على هذه الوسمة',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SheetInfoRow(
                    icon: Icons.emoji_events_rounded,
                    iconColor: iconColor,
                    label: l10n.badgeAwardedOn,
                    value: _shortDate(badge.awardedAt),
                  ),
                  if (badge.expiresAt != null) ...[
                    const SizedBox(height: 12),
                    _SheetInfoRow(
                      icon: Icons.schedule_rounded,
                      iconColor: AppColors.textSecondary,
                      label: l10n.badgeExpireson,
                      value: _shortDate(badge.expiresAt!),
                    ),
                  ],
                  if (isRevoked && badge.revokedAt != null) ...[
                    const SizedBox(height: 12),
                    _SheetInfoRow(
                      icon: Icons.cancel_outlined,
                      iconColor: AppColors.error,
                      label: 'تاريخ الإلغاء',
                      value: _shortDate(badge.revokedAt!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Catalog badge modal sheet ─────────────────────────────────────────────────

class _CatalogBadgeSheet extends StatelessWidget {
  final BadgeCatalogItem item;
  const _CatalogBadgeSheet({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasThreshold = item.criteriaThreshold != null &&
        item.criteriaThreshold! > 1;

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding:
                    const EdgeInsets.fromLTRB(24, 20, 24, 40),
                children: [
                  // Icon (greyed out)
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.inputBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.textHint
                                .withValues(alpha: 0.3),
                            width: 2.5),
                      ),
                      child: item.iconUrl.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                item.iconUrl,
                                fit: BoxFit.cover,
                                colorBlendMode: BlendMode.saturation,
                                color: Colors.grey,
                                errorBuilder: (_, _, _) => Icon(
                                  _badgeIcon(item.badgeType),
                                  size: 38,
                                  color: AppColors.textHint,
                                ),
                              ),
                            )
                          : Icon(_badgeIcon(item.badgeType),
                              size: 38, color: AppColors.textHint),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Status chip
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.inputBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.badgeNotYetEarned,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Name
                  Text(
                    item.name.isNotEmpty ? item.name : item.badgeType,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Divider(color: AppColors.inputBg, thickness: 1.5),
                  const SizedBox(height: 16),
                  // How to earn it
                  Text(
                    l10n.howToEarnThisBadge,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SheetInfoRow(
                    icon: hasThreshold
                        ? Icons.repeat_rounded
                        : Icons.check_circle_outline_rounded,
                    iconColor: AppColors.primary,
                    label: hasThreshold
                        ? l10n.badgeRequiredCount(
                            item.criteriaThreshold!)
                        : l10n.badgeCriteriaOnce,
                    value: '',
                  ),
                  if (item.criteriaTypeDisplay.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SheetInfoRow(
                      icon: Icons.category_outlined,
                      iconColor: AppColors.textSecondary,
                      label: 'نوع النشاط',
                      value: item.criteriaTypeDisplay,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared modal info row ─────────────────────────────────────────────────────

class _SheetInfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _SheetInfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: value.isNotEmpty
              ? Text.rich(
                  TextSpan(
                    style: TextStyle(
                        fontSize: 14, color: AppColors.textSecondary),
                    children: [
                      TextSpan(
                        text: '$label: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(text: value),
                    ],
                  ),
                )
              : Text(
                  label,
                  style: TextStyle(
                      fontSize: 14, color: AppColors.textSecondary),
                ),
        ),
      ],
    );
  }
}
