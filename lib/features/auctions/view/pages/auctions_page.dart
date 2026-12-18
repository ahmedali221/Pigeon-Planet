import '../../../app_ads/view/widgets/popup_ad_host.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/home_list_controls.dart';
import '../../../../core/widgets/shell_scaffold.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../home/view/widgets/welcome_tape_bar.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_card.dart';
import '../widgets/finished_auction_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'auction_type_select_page.dart';
import 'my_bids_page.dart';

class AuctionsPage extends StatelessWidget {
  const AuctionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // authStateUser covers every auth state that carries a user (success,
    // switching, switch-failure) so a seller is never misread as a customer.
    final isSeller = context.select<AuthBloc, bool>(
      (b) => authStateUser(b.state)?.isSeller ?? false,
    );

    return BlocProvider(
      create: (_) {
        final bloc = sl<AuctionsBloc>();
        if (isSeller) {
          bloc.add(const AuctionsFilterChanged('my_auctions'));
        } else {
          bloc.add(const AuctionsStarted());
          bloc.add(const AuctionsEndingSoonRequested());
        }
        return bloc;
      },
      child: _AuctionsView(isSeller: isSeller),
    );
  }
}

class _AuctionsView extends StatefulWidget {
  final bool isSeller;

  const _AuctionsView({required this.isSeller});

  @override
  State<_AuctionsView> createState() => _AuctionsViewState();
}

class _AuctionsViewState extends State<_AuctionsView> {
  static const _sortKeys = ['default', 'recent', 'bidders'];

  String _searchQuery = '';
  bool _searchOpen = false;
  String _sortBy = 'default';
  final _searchCtrl = TextEditingController();
  Timer? _pricePollTimer;

  @override
  void initState() {
    super.initState();
    _pricePollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      context.read<AuctionsBloc>().add(const AuctionsPricesPollTick());
    });
  }

  @override
  void didUpdateWidget(covariant _AuctionsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Profile switched while this page is alive (customer ⇄ seller) —
    // reload with the correct scope instead of keeping the old list.
    if (widget.isSeller != oldWidget.isSeller) {
      final bloc = context.read<AuctionsBloc>();
      if (widget.isSeller) {
        bloc.add(const AuctionsFilterChanged('my_auctions'));
      } else {
        bloc.add(const AuctionsStarted());
      }
    }
  }

  @override
  void dispose() {
    _pricePollTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _onScrollNotification(ScrollNotification n, AuctionsState state) {
    if (n.metrics.pixels >= n.metrics.maxScrollExtent - 300 &&
        state.auctionsHasMore &&
        !state.auctionsLoadingMore &&
        _searchQuery.isEmpty) {
      context.read<AuctionsBloc>().add(const AuctionsLoadMoreRequested());
    }
    return false;
  }

  String _sortLabel(String key, AppLocalizations l) {
    switch (key) {
      case 'recent':
        return l.sortMostRecent;
      case 'bidders':
        return l.sortMostBidders;
      default:
        return l.sortDefault;
    }
  }

  /// Reorders [auctions] in place per the active sort choice. When 'default'
  /// is selected, [fallback] (the section's own natural order — e.g. time
  /// remaining, start time) is used instead of leaving the list untouched.
  List<AuctionModel> _applySort(
    List<AuctionModel> auctions,
    int Function(AuctionModel a, AuctionModel b)? fallback,
  ) {
    switch (_sortBy) {
      case 'recent':
        auctions.sort((a, b) {
          final aCreated = a.created ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bCreated = b.created ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bCreated.compareTo(aCreated);
        });
        break;
      case 'bidders':
        auctions.sort((a, b) {
          final aCount = a.biddersCount;
          final bCount = b.biddersCount;
          if (aCount == null && bCount == null) return 0;
          if (aCount == null) return 1;
          if (bCount == null) return -1;
          return bCount.compareTo(aCount);
        });
        break;
      default:
        if (fallback != null) auctions.sort(fallback);
    }
    return auctions;
  }

  List<AuctionModel> _applySearch(List<AuctionModel> auctions) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return auctions;
    return auctions.where((a) {
      final ring = a.items.isNotEmpty
          ? a.items.first.bird.ringNumber.toLowerCase()
          : '';
      return a.title.toLowerCase().contains(q) ||
          a.sellerNickname.toLowerCase().contains(q) ||
          ring.contains(q) ||
          a.auctionTypeDisplay.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      floatingActionButton: widget.isSeller
          ? FloatingActionButton.extended(
              onPressed: () async {
                final bloc = context.read<AuctionsBloc>();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: bloc,
                      child: const AuctionTypeSelectPage(),
                    ),
                  ),
                );
                // A new auction must show up without a manual pull-to-refresh.
                if (!bloc.isClosed) bloc.add(const AuctionsRefreshRequested());
              },
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                l.newAuction,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: PopupAdHost(
        screen: 'auctions',
        child: Column(
          children: [
            // ── Green header ──────────────────────────────────────────────────
            BlocBuilder<AuctionsBloc, AuctionsState>(
              buildWhen: (p, c) => p.auctions.length != c.auctions.length,
              builder: (context, state) => _AuctionsHeader(
                auctionCount: state.auctions.length,
                isSeller: widget.isSeller,
                onRefresh: () => context.read<AuctionsBloc>().add(
                  const AuctionsRefreshRequested(),
                ),
                onMyBids: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyBidsPage()),
                ),
              ),
            ),

            const WelcomeTapeBar(),

            // ── Filter row: sort + search + layout toggle ───────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: HomeFilterDropdown(
                      value: _sortLabel(_sortBy, l),
                      options: _sortKeys.map((k) => _sortLabel(k, l)).toList(),
                      onChanged: (label) {
                        final key = _sortKeys.firstWhere(
                          (k) => _sortLabel(k, l) == label,
                          orElse: () => 'default',
                        );
                        setState(() => _sortBy = key);
                      },
                    ),
                  ),
                  const Spacer(),
                  HomeIconToggleButton(
                    icon: _searchOpen
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    active: _searchOpen,
                    onTap: () => setState(() {
                      _searchOpen = !_searchOpen;
                      if (!_searchOpen) {
                        _searchCtrl.clear();
                        _searchQuery = '';
                      }
                    }),
                  ),
                ],
              ),
            ),
            if (_searchOpen) ...[
              const SizedBox(height: 8),
              HomeSearchField(
                controller: _searchCtrl,
                hintText: l.searchAuctionHint,
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ],

            // ── Content ───────────────────────────────────────────────────────
            Expanded(
              child: BlocConsumer<AuctionsBloc, AuctionsState>(
                listenWhen: (p, c) =>
                    p.errorMessage != c.errorMessage && c.errorMessage != null,
                listener: (context, state) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? l.errorOccurred),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
                builder: (context, state) {
                  if (state.status == AuctionsStatus.loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (state.status == AuctionsStatus.error) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 56,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.errorMessage ?? l.errorOccurred,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => context.read<AuctionsBloc>().add(
                                const AuctionsRefreshRequested(),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(l.retry),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Exclude ended auctions, then apply search.
                  // Sellers only ever see their own auctions here — the bloc
                  // loads 'my_auctions' for them, and this guard keeps foreign
                  // auctions out even if the list was loaded under another
                  // profile before a switch.
                  final visible = widget.isSeller
                      ? state.auctions.where((a) => a.isOwner)
                      : state.auctions;
                  final displayed = _applySearch(
                    visible.where((a) => !a.isEnded).toList(),
                  );

                  // Sellers also get a section of their finished auctions
                  // (ended/closed, not cancelled) with items and winners.
                  final finished = widget.isSeller
                      ? _applySearch(
                          visible
                              .where(
                                (a) =>
                                    a.status != 'cancelled' &&
                                    (a.isEnded ||
                                        a.status == 'ended' ||
                                        a.status == 'closed'),
                              )
                              .toList()
                            ..sort((a, b) => b.endTime.compareTo(a.endTime)),
                        )
                      : const <AuctionModel>[];

                  // ── Split into 3 sections ────────────────────────────────────
                  // Each section keeps its own natural order (time remaining /
                  // start time) unless the user picked an explicit sort above.
                  // Customers: "ending soon" comes from the dedicated backend
                  // endpoint (un-scoped, so unusable for sellers' own-auctions
                  // view) rather than a client-side filter of the loaded list.
                  final endingSoonIds = <int>{};
                  final endingSoon =
                      widget.isSeller
                            ? _applySort(
                                displayed
                                    .where(
                                      (a) =>
                                          a.isActive &&
                                          a.timeRemaining != null &&
                                          a.timeRemaining! <= 10800,
                                    )
                                    .toList(),
                                (a, b) => a.timeRemaining!.compareTo(
                                  b.timeRemaining!,
                                ),
                              )
                            : _applySearch(state.endingSoonAuctions)
                        ..forEach((a) => endingSoonIds.add(a.id));

                  final ongoing = _applySort(
                    displayed
                        .where(
                          (a) =>
                              a.isActive &&
                              !endingSoonIds.contains(a.id) &&
                              (widget.isSeller
                                  ? (a.timeRemaining == null ||
                                        a.timeRemaining! > 10800)
                                  : true),
                        )
                        .toList(),
                    null,
                  );

                  final upcoming = _applySort(
                    displayed.where((a) => !a.isActive && !a.isEnded).toList(),
                    (a, b) => a.startTime.compareTo(b.startTime),
                  );

                  final hasAny =
                      endingSoon.isNotEmpty ||
                      ongoing.isNotEmpty ||
                      upcoming.isNotEmpty ||
                      finished.isNotEmpty;

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => context.read<AuctionsBloc>().add(
                      const AuctionsRefreshRequested(),
                    ),
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) => _onScrollNotification(n, state),
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          // count row
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 10, 0, 4),
                              child: HomeResultsCountLabel(
                                text: l.activeAuctionsCount(displayed.length),
                              ),
                            ),
                          ),

                          // ── Sections (always rendered; placeholder when empty) ──
                          if (_searchQuery.isNotEmpty && !hasAny)
                            SliverFillRemaining(
                              child: HomeEmptyState(
                                icon: Icons.search_off_rounded,
                                message: l.no4(_searchQuery),
                              ),
                            )
                          else ...[
                            SliverToBoxAdapter(
                              child: _AuctionSection(
                                title: l.endingSoon,
                                emptyLabel: l.noAuctionsInCategory,
                                icon: Icons.timer_rounded,
                                accentColor: AppColors.red,
                                auctions: endingSoon,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: _AuctionSection(
                                title: l.ongoingAuctions,
                                emptyLabel: l.noAuctionsInCategory,
                                icon: Icons.gavel_rounded,
                                accentColor: AppColors.primary,
                                auctions: ongoing,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: _AuctionSection(
                                title: l.upcomingAuctions,
                                emptyLabel: l.noAuctionsInCategory,
                                icon: Icons.schedule_rounded,
                                accentColor: AppColors.orange,
                                auctions: upcoming,
                              ),
                            ),
                            if (widget.isSeller)
                              SliverToBoxAdapter(
                                child: _AuctionSection(
                                  title: l.finishedAuctions,
                                  emptyLabel: l.noAuctionsInCategory,
                                  icon: Icons.flag_rounded,
                                  accentColor: AppColors.textSecondary,
                                  auctions: finished,
                                  cardBuilder: (a) =>
                                      FinishedAuctionCard(auction: a),
                                ),
                              ),
                          ],

                          // ── Pagination status (auto-loads on scroll) ────────────
                          if (_searchQuery.isEmpty)
                            if (state.auctionsLoadingMore)
                              const SliverToBoxAdapter(
                                child: _AuctionLoadingMoreIndicator(),
                              )
                            else if (!state.auctionsHasMore &&
                                state.auctionsCurrentPage > 1 &&
                                hasAny)
                              SliverToBoxAdapter(
                                child: _AuctionEndOfListIndicator(
                                  count: displayed.length,
                                ),
                              ),

                          const SliverToBoxAdapter(child: SizedBox(height: 90)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pagination status indicators ───────────────────────────────────────────────
// More auctions load automatically as the user scrolls near the bottom of the
// list (see _onScrollNotification) — these widgets only communicate progress,
// they never require the user to notice or tap anything.
class _AuctionLoadingMoreIndicator extends StatelessWidget {
  const _AuctionLoadingMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            AppLocalizations.of(context).loadingMore,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuctionEndOfListIndicator extends StatelessWidget {
  final int count;

  const _AuctionEndOfListIndicator({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.textHint,
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).allAuctionsLoaded(count),
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────
class _AuctionsHeader extends StatelessWidget {
  final int auctionCount;
  final bool isSeller;
  final VoidCallback onRefresh;
  final VoidCallback onMyBids;

  const _AuctionsHeader({
    required this.auctionCount,
    required this.isSeller,
    required this.onRefresh,
    required this.onMyBids,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(16, topPadding + 12, 16, 16),
      child: Row(
        children: [
          const ShellBackButton(color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  isSeller ? l.myAuctions : l.activeAuctions,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (auctionCount > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l.auctionCountBadge(auctionCount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!isSeller) ...[
            const SizedBox(width: 8),
            _HeaderBtn(
              icon: Icons.gavel_rounded,
              tooltip: AppLocalizations.of(context).myBids2,
              onTap: onMyBids,
            ),
          ],
          const SizedBox(width: 8),
          _HeaderBtn(
            icon: Icons.refresh_rounded,
            tooltip: AppLocalizations.of(context).refresh,
            onTap: onRefresh,
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

// ── Auction section (ending soon / ongoing / upcoming) ────────────────────────
// Each section owns its layout (grid ⇄ carousel) and visible-card count —
// controls are per-section, not shared across the page.
class _AuctionSection extends StatefulWidget {
  final String title;
  final String emptyLabel;
  final IconData icon;
  final Color accentColor;
  final List<AuctionModel> auctions;

  /// Builds one card; defaults to the live [AuctionCard]. The finished
  /// section swaps in [FinishedAuctionCard].
  final Widget Function(AuctionModel auction)? cardBuilder;

  const _AuctionSection({
    required this.title,
    required this.emptyLabel,
    required this.icon,
    required this.accentColor,
    required this.auctions,
    this.cardBuilder,
  });

  @override
  State<_AuctionSection> createState() => _AuctionSectionState();
}

class _AuctionSectionState extends State<_AuctionSection> {
  static const _countOptions = [4, 6, 8, 10, 12];
  static const _viewMoreStep = 6;

  bool _isHorizontal = false;
  int _displayCount = 8;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header + per-section controls ──────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
          child: HomeSectionHeader(
            title: widget.title,
            leading: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: widget.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(widget.icon, color: widget.accentColor, size: 18),
            ),
            badgeText: '${widget.auctions.length}',
          ),
        ),
        if (widget.auctions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                const Spacer(),
                if (!_isHorizontal) ...[
                  HomeCountDropdown(
                    value: _displayCount,
                    options: _countOptions,
                    onChanged: (v) => setState(() => _displayCount = v),
                  ),
                  const SizedBox(width: 8),
                ],
                HomeIconToggleButton(
                  icon: _isHorizontal
                      ? Icons.grid_view_rounded
                      : Icons.view_carousel_rounded,
                  onTap: () => setState(() => _isHorizontal = !_isHorizontal),
                ),
              ],
            ),
          ),

        // ── Content ────────────────────────────────────────────────────────
        _buildContent(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCard(AuctionModel auction) =>
      widget.cardBuilder?.call(auction) ?? AuctionCard(auction: auction);

  Widget _buildContent() {
    final auctions = widget.auctions;
    if (auctions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: HomeEmptyState(icon: widget.icon, message: widget.emptyLabel),
      );
    }

    if (_isHorizontal) {
      return HomeResponsiveCarousel(
        itemCount: auctions.length,
        itemBuilder: (context, i) => _buildCard(auctions[i]),
      );
    }

    // Grid mode — capped by the per-section count dropdown, extendable via
    // the "view more" button below the grid.
    final shown = auctions.length > _displayCount
        ? _displayCount
        : auctions.length;
    return Column(
      children: [
        HomeResponsiveGrid(
          itemCount: shown,
          columnsFor: (w) => w >= 920 ? 4 : (w >= 640 ? 3 : 2),
          itemBuilder: (context, i) => _buildCard(auctions[i]),
        ),
        if (shown < auctions.length) ...[
          const SizedBox(height: 12),
          HomeViewAllButton(
            label: AppLocalizations.of(context).loadMore,
            icon: Icons.expand_more_rounded,
            onTap: () => setState(
              () => _displayCount = shown + _viewMoreStep > auctions.length
                  ? auctions.length
                  : shown + _viewMoreStep,
            ),
          ),
        ],
      ],
    );
  }
}
