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
      'GOLDEN_WINGS' => Icons.auto_awesome_rounded,
      'VIP_BUYER' => Icons.diamond_rounded,
      'PREMIUM_SELLER' => Icons.workspace_premium_rounded,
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
    return BlocConsumer<BadgesBloc, BadgesState>(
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
          _CatalogTab(items: state.unearnedCatalog, state: state),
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
  final BadgesState state;
  const _CatalogTab({required this.items, required this.state});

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
      itemBuilder: (ctx, i) => _CatalogBadgeCard(
        item: items[i],
        pendingRequest: state.pendingRequestFor(items[i].badgeType),
        rejectedRequest: state.lastRejectedRequestFor(items[i].badgeType),
      ),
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
  final BadgePurchaseRequestModel? pendingRequest;
  final BadgePurchaseRequestModel? rejectedRequest;
  const _CatalogBadgeCard({
    required this.item,
    this.pendingRequest,
    this.rejectedRequest,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPurchasable = item.isPurchasable;
    final isPending = pendingRequest != null;

    final chipBg = isPending
        ? const Color(0xFFFFF3E0)
        : isPurchasable
            ? AppColors.primaryLight
            : AppColors.inputBg;
    final chipText = isPending
        ? const Color(0xFFEF6C00)
        : isPurchasable
            ? AppColors.primary
            : AppColors.textHint;
    final chipLabel = isPending
        ? l10n.badgeRequestPending
        : isPurchasable
            ? l10n.buyBadgeFor(item.pointCost!)
            : l10n.badgeNotYetEarned;
    final borderColor = isPending
        ? const Color(0xFFEF6C00).withValues(alpha: 0.3)
        : isPurchasable
            ? AppColors.primary.withValues(alpha: 0.25)
            : AppColors.textHint.withValues(alpha: 0.25);
    final iconColor =
        isPurchasable ? AppColors.primary : AppColors.textHint;
    final iconBg = isPurchasable ? AppColors.primaryLight : AppColors.inputBg;

    return GestureDetector(
      onTap: () => _showCatalogModal(
        context,
        item,
        pendingRequest: pendingRequest,
        rejectedRequest: rejectedRequest,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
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
                  color: chipBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  chipLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: chipText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: item.iconUrl.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          item.iconUrl,
                          fit: BoxFit.cover,
                          colorBlendMode:
                              isPurchasable ? null : BlendMode.saturation,
                          color: isPurchasable ? null : Colors.grey,
                          errorBuilder: (_, _, _) => Icon(
                            _badgeIcon(item.badgeType),
                            size: 28,
                            color: iconColor,
                          ),
                        ),
                      )
                    : Icon(_badgeIcon(item.badgeType),
                        size: 28, color: iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                item.name.isNotEmpty ? item.name : item.badgeType,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isPurchasable
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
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

void _showCatalogModal(
  BuildContext context,
  BadgeCatalogItem item, {
  BadgePurchaseRequestModel? pendingRequest,
  BadgePurchaseRequestModel? rejectedRequest,
}) {
  final bloc = context.read<BadgesBloc>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _CatalogBadgeSheet(
        item: item,
        pendingRequest: pendingRequest,
        rejectedRequest: rejectedRequest,
      ),
    ),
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
                    l10n.howYouEarnedThisBadge,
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
                      label: l10n.badgeRevokedOn,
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

class _CatalogBadgeSheet extends StatefulWidget {
  final BadgeCatalogItem item;
  final BadgePurchaseRequestModel? pendingRequest;
  final BadgePurchaseRequestModel? rejectedRequest;
  const _CatalogBadgeSheet({
    required this.item,
    this.pendingRequest,
    this.rejectedRequest,
  });

  @override
  State<_CatalogBadgeSheet> createState() => _CatalogBadgeSheetState();
}

class _CatalogBadgeSheetState extends State<_CatalogBadgeSheet> {
  final _noteController = TextEditingController();

  BadgeCatalogItem get item => widget.item;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasThreshold =
        item.criteriaThreshold != null && item.criteriaThreshold! > 1;
    final isPending = widget.pendingRequest != null;

    return BlocConsumer<BadgesBloc, BadgesState>(
      listenWhen: (prev, curr) =>
          curr.status == BadgesStatus.purchaseSuccess ||
          curr.status == BadgesStatus.purchaseError,
      listener: (context, state) {
        if (state.status == BadgesStatus.purchaseSuccess) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final isPurchasing = state.status == BadgesStatus.purchasing;

        return DraggableScrollableSheet(
          initialChildSize: item.isPurchasable ? 0.65 : 0.55,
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
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    children: [
                      // Icon
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: item.isPurchasable
                                ? AppColors.primaryLight
                                : AppColors.inputBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.isPurchasable
                                  ? AppColors.primary.withValues(alpha: 0.3)
                                  : AppColors.textHint.withValues(alpha: 0.3),
                              width: 2.5,
                            ),
                          ),
                          child: item.iconUrl.isNotEmpty
                              ? ClipOval(
                                  child: Image.network(
                                    item.iconUrl,
                                    fit: BoxFit.cover,
                                    colorBlendMode: item.isPurchasable
                                        ? null
                                        : BlendMode.saturation,
                                    color: item.isPurchasable
                                        ? null
                                        : Colors.grey,
                                    errorBuilder: (_, _, _) => Icon(
                                      _badgeIcon(item.badgeType),
                                      size: 38,
                                      color: item.isPurchasable
                                          ? AppColors.primary
                                          : AppColors.textHint,
                                    ),
                                  ),
                                )
                              : Icon(
                                  _badgeIcon(item.badgeType),
                                  size: 38,
                                  color: item.isPurchasable
                                      ? AppColors.primary
                                      : AppColors.textHint,
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Status chip
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: isPending
                                ? const Color(0xFFFFF3E0)
                                : item.isPurchasable
                                    ? AppColors.primaryLight
                                    : AppColors.inputBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isPending
                                ? l10n.badgeRequestPending
                                : item.isPurchasable
                                    ? l10n.badgePurchasable
                                    : l10n.badgeNotYetEarned,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isPending
                                  ? const Color(0xFFEF6C00)
                                  : item.isPurchasable
                                      ? AppColors.primary
                                      : AppColors.textHint,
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
                          color: item.isPurchasable
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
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
                      if (item.isPurchasable) ...[
                        // Purchase info section
                        _SheetInfoRow(
                          icon: Icons.toll_rounded,
                          iconColor: AppColors.primary,
                          label: l10n.buyBadgeFor(item.pointCost!),
                          value: '',
                        ),
                        const SizedBox(height: 12),
                        _SheetInfoRow(
                          icon: Icons.info_outline_rounded,
                          iconColor: AppColors.textSecondary,
                          label: l10n.pointsWillBeDeducted(item.pointCost!),
                          value: '',
                        ),
                        if (isPending) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.hourglass_top_rounded,
                                    size: 20, color: Color(0xFFEF6C00)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.badgeRequestPendingInfo,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFFEF6C00),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          if (widget.rejectedRequest != null) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.cancel_outlined,
                                          size: 20, color: AppColors.error),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          l10n.badgeRequestRejectedBanner,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.error,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if ((widget.rejectedRequest!.rejectionReason ??
                                          '')
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.badgeRequestRejectedReason(
                                        widget.rejectedRequest!
                                            .rejectionReason!,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.error
                                            .withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Divider(color: AppColors.inputBg, thickness: 1.5),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _noteController,
                            maxLines: 2,
                            textAlign: TextAlign.start,
                            decoration: InputDecoration(
                              labelText: l10n.badgeRequestNoteLabel,
                              hintText: l10n.badgeRequestNoteHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.all(12),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        // Buy / submit-request button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: (isPurchasing || isPending)
                                ? null
                                : () => _confirmAndBuy(context, l10n),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              disabledBackgroundColor:
                                  AppColors.primary.withValues(alpha: 0.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isPurchasing
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
                                    isPending
                                        ? l10n.badgeRequestPending
                                        : l10n.submitRequestBtn,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ] else ...[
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
                            label: l10n.criteriaActivityType,
                            value: item.criteriaTypeDisplay,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmAndBuy(BuildContext context, AppLocalizations l10n) {
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmPurchaseTitle),
        content: Text(l10n.pointsWillBeDeducted(item.pointCost!)),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<BadgesBloc>().add(
              BadgePurchaseRequested(
                item.badgeType,
                buyerNote: _noteController.text.trim().isEmpty
                    ? null
                    : _noteController.text.trim(),
              ),
            );
      }
    });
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
