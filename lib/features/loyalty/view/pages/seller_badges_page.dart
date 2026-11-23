import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../home/model/datasources/points_remote_datasource.dart';
import '../../viewmodel/badges_bloc.dart';
import '../widgets/badge_icon.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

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
              content: Text(
                state.purchaseErrorMessage ?? l10n.badgeRequestSubmitFailed,
              ),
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
          _EarnedTab(
            badges: state.badges,
            pendingRequests:
                state.myRequests.where((r) => r.isPending).toList(),
            rejectedRequests:
                state.myRequests.where((r) => r.isRejected).toList(),
            catalog: state.catalog,
          ),
          _CatalogTab(items: state.unearnedCatalog, state: state),
        ],
      ),
    );
  }
}

// ── Tab: earned badges ────────────────────────────────────────────────────────

class _EarnedTab extends StatelessWidget {
  final List<BadgeAwardModel> badges;
  final List<BadgePurchaseRequestModel> pendingRequests;
  final List<BadgePurchaseRequestModel> rejectedRequests;
  final List<BadgeCatalogItem> catalog;
  const _EarnedTab({
    required this.badges,
    required this.pendingRequests,
    required this.rejectedRequests,
    required this.catalog,
  });

  String _profileTypeFor(String badgeType) {
    for (final c in catalog) {
      if (c.badgeType == badgeType) return c.eligibleProfileType;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty && pendingRequests.isEmpty && rejectedRequests.isEmpty) {
      return const _EmptyBadges();
    }

    final l10n = AppLocalizations.of(context);
    final sectionCount = (pendingRequests.isNotEmpty ? 1 : 0) +
        (rejectedRequests.isNotEmpty ? 1 : 0) +
        (badges.isNotEmpty ? 1 : 0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        if (pendingRequests.isNotEmpty) ...[
          _BadgeSectionHeader(
            title: l10n.pendingBadgeRequestsSection,
            icon: Icons.hourglass_top_rounded,
            color: AppColors.pending,
          ),
          const SizedBox(height: 12),
          _RequestBadgeGrid(
            requests: pendingRequests,
            profileTypeOf: _profileTypeFor,
          ),
          const SizedBox(height: 24),
        ],
        if (rejectedRequests.isNotEmpty) ...[
          _BadgeSectionHeader(
            title: l10n.rejectedBadgeRequestsSection,
            icon: Icons.cancel_outlined,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          _RequestBadgeGrid(
            requests: rejectedRequests,
            profileTypeOf: _profileTypeFor,
          ),
          const SizedBox(height: 24),
        ],
        if (badges.isNotEmpty) ...[
          if (sectionCount > 1) ...[
            _BadgeSectionHeader(
              title: l10n.myEarnedBadgesSection,
              icon: Icons.military_tech_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
          ],
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: badges.length,
            itemBuilder: (ctx, i) => _BadgeCard(badge: badges[i]),
          ),
        ],
      ],
    );
  }
}

// ── Section header (pending / rejected / earned) ──────────────────────────────

class _BadgeSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _BadgeSectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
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

// ── Pending / rejected request grid ───────────────────────────────────────────

class _RequestBadgeGrid extends StatelessWidget {
  final List<BadgePurchaseRequestModel> requests;
  final String Function(String badgeType) profileTypeOf;
  const _RequestBadgeGrid({required this.requests, required this.profileTypeOf});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: requests.length,
      itemBuilder: (ctx, i) => _RequestBadgeCard(
        request: requests[i],
        eligibleProfileType: profileTypeOf(requests[i].badgeType),
      ),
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
    final Color iconColor;
    if (isRevoked) {
      borderColor = AppColors.error.withValues(alpha: 0.3);
      iconColor = AppColors.error;
    } else if (isExpired) {
      borderColor = AppColors.textHint.withValues(alpha: 0.4);
      iconColor = AppColors.textHint;
    } else {
      borderColor = AppColors.primary.withValues(alpha: 0.3);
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
              BadgeIcon(
                badgeType: badge.badgeType,
                iconUrl: badge.iconUrl,
                eligibleProfileType: badge.eligibleProfileType,
                size: 56,
                color: iconColor,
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
                  localizedText(ar: 'ينتهي ${_shortDate(badge.expiresAt!)}', en: 'Ends ${_shortDate(badge.expiresAt!)}'),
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

// ── Pending / rejected purchase-request card ──────────────────────────────────

class _RequestBadgeCard extends StatelessWidget {
  final BadgePurchaseRequestModel request;
  final String eligibleProfileType;
  const _RequestBadgeCard({
    required this.request,
    required this.eligibleProfileType,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRejected = request.isRejected;

    final Color chipBg = isRejected ? AppColors.redLight : AppColors.pendingLight;
    final Color chipColor = isRejected ? AppColors.error : AppColors.pending;
    final Color borderColor =
        (isRejected ? AppColors.error : AppColors.pending).withValues(alpha: 0.3);
    final String chipLabel =
        isRejected ? l10n.badgeRequestRejected : l10n.badgeRequestPending;

    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _RequestBadgeSheet(
          request: request,
          eligibleProfileType: eligibleProfileType,
        ),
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
                    color: chipColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              BadgeIcon(
                badgeType: request.badgeType,
                iconUrl: request.iconUrl,
                eligibleProfileType: eligibleProfileType,
                size: 56,
                color: chipColor,
                desaturate: isRejected,
              ),
              const SizedBox(height: 10),
              Text(
                request.name.isNotEmpty ? request.name : request.badgeType,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (isRejected) ...[
                const SizedBox(height: 4),
                Text(
                  (request.rejectionReason ?? '').isNotEmpty
                      ? request.rejectionReason!
                      : l10n.badgeRequestNoReasonGiven,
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

// ── Pending / rejected request modal sheet ────────────────────────────────────

class _RequestBadgeSheet extends StatelessWidget {
  final BadgePurchaseRequestModel request;
  final String eligibleProfileType;
  const _RequestBadgeSheet({
    required this.request,
    required this.eligibleProfileType,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRejected = request.isRejected;
    final Color iconColor = isRejected ? AppColors.error : AppColors.pending;
    final Color chipBg = isRejected ? AppColors.redLight : AppColors.pendingLight;
    final String chipLabel =
        isRejected ? l10n.badgeRequestRejected : l10n.badgeRequestPending;

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.35,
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
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                children: [
                  Center(
                    child: BadgeIcon(
                      badgeType: request.badgeType,
                      iconUrl: request.iconUrl,
                      eligibleProfileType: eligibleProfileType,
                      size: 80,
                      color: iconColor,
                      desaturate: isRejected,
                    ),
                  ),
                  const SizedBox(height: 12),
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
                          color: iconColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    request.name.isNotEmpty ? request.name : request.badgeType,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (request.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      request.description,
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
                  _SheetInfoRow(
                    icon: Icons.toll_rounded,
                    iconColor: AppColors.primary,
                    label: l10n.buyBadgeFor(request.pointCost),
                    value: '',
                  ),
                  const SizedBox(height: 12),
                  _SheetInfoRow(
                    icon: Icons.event_outlined,
                    iconColor: AppColors.textSecondary,
                    label: l10n.badgeRequestedOn,
                    value: _shortDate(request.created),
                  ),
                  if ((request.buyerNote ?? '').isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SheetInfoRow(
                      icon: Icons.sticky_note_2_outlined,
                      iconColor: AppColors.textSecondary,
                      label: l10n.badgeRequestNoteLabel,
                      value: request.buyerNote!,
                    ),
                  ],
                  if (isRejected) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.cancel_outlined,
                              size: 20, color: AppColors.error),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              (request.rejectionReason ?? '').isNotEmpty
                                  ? request.rejectionReason!
                                  : l10n.badgeRequestNoReasonGiven,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.error,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pendingLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.hourglass_top_rounded,
                              size: 20, color: AppColors.pending),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.badgeRequestPendingInfo,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.pending,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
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
        ? AppColors.pendingLight
        : isPurchasable
            ? AppColors.primaryLight
            : AppColors.inputBg;
    final chipText = isPending
        ? AppColors.pending
        : isPurchasable
            ? AppColors.primary
            : AppColors.textHint;
    final chipLabel = isPending
        ? l10n.badgeRequestPending
        : isPurchasable
            ? l10n.buyBadgeFor(item.pointCost!)
            : l10n.badgeNotYetEarned;
    final borderColor = isPending
        ? AppColors.pending.withValues(alpha: 0.3)
        : isPurchasable
            ? AppColors.primary.withValues(alpha: 0.25)
            : AppColors.textHint.withValues(alpha: 0.25);
    final iconColor =
        isPurchasable ? AppColors.primary : AppColors.textHint;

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
              BadgeIcon(
                badgeType: item.badgeType,
                iconUrl: item.iconUrl,
                eligibleProfileType: item.eligibleProfileType,
                size: 56,
                color: iconColor,
                desaturate: !isPurchasable,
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
    final String chipLabel;
    final Color chipBg;
    final Color chipText;

    if (isRevoked) {
      iconColor = AppColors.error;
      chipLabel = l10n.mlgha;
      chipBg = AppColors.error.withValues(alpha: 0.1);
      chipText = AppColors.error;
    } else if (isExpired) {
      iconColor = AppColors.textHint;
      chipLabel = l10n.expired;
      chipBg = AppColors.inputBg;
      chipText = AppColors.textHint;
    } else {
      iconColor = AppColors.primary;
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
                    child: BadgeIcon(
                      badgeType: badge.badgeType,
                      iconUrl: badge.iconUrl,
                      eligibleProfileType: badge.eligibleProfileType,
                      size: 80,
                      color: iconColor,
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
                        child: BadgeIcon(
                          badgeType: item.badgeType,
                          iconUrl: item.iconUrl,
                          eligibleProfileType: item.eligibleProfileType,
                          size: 80,
                          color: item.isPurchasable
                              ? AppColors.primary
                              : AppColors.textHint,
                          desaturate: !item.isPurchasable,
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
                                ? AppColors.pendingLight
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
                                  ? AppColors.pending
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
                              color: AppColors.pendingLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.hourglass_top_rounded,
                                    size: 20, color: AppColors.pending),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.badgeRequestPendingInfo,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.pending,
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
                                color: AppColors.redLight,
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
