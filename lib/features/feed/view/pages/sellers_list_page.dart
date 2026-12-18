import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/home_list_controls.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/model/seller_model.dart';
import '../../../home/view/pages/breeder_profile_page.dart';
import '../../../home/view/widgets/welcome_tape_bar.dart';
import '../../viewmodel/feed_bloc.dart';

enum _RoomsLayoutMode { grid, horizontal }

/// Caps the filter row + content width on tablet/web so cards don't stretch
/// edge-to-edge on very wide canvases, while staying full-width on phones.
const _maxContentWidth = 1100.0;

class SellersListPage extends StatefulWidget {
  const SellersListPage({super.key, this.initialSearch = ''});

  /// Opens the page with the search field already filled and applied.
  final String initialSearch;

  @override
  State<SellersListPage> createState() => _SellersListPageState();
}

class _SellersListPageState extends State<SellersListPage> {
  String get _allCountries => AppLocalizations.of(context).klAldwl;

  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _query = '';
  String _selectedCountry = '';
  bool _searchOpen = false;
  _RoomsLayoutMode _layoutMode = _RoomsLayoutMode.grid;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final bloc = context.read<FeedBloc>();
    if (widget.initialSearch.trim().isNotEmpty) {
      _query = widget.initialSearch.trim();
      _searchOpen = true;
      _searchController.text = _query;
    }
    // The shell-level FeedBloc is created without any start event, so the
    // follow state (followedSellerIds) must be loaded here — otherwise every
    // card shows "Follow" even for sellers the user already follows.
    bloc.add(const FeedHomeEssentialsRequested());
    // The bloc is shared with other screens: start from the full list when
    // it was last loaded with a search term (or never loaded at all).
    if (_query.isNotEmpty) {
      bloc.add(FeedSellersListRequested(search: _query));
    } else if (bloc.state.sellersStatus == SellersListStatus.initial ||
        bloc.state.sellersSearch.isNotEmpty) {
      bloc.add(const FeedSellersListRequested());
    }
  }

  void _reload() {
    context.read<FeedBloc>()
      ..add(FeedSellersListRequested(search: _query))
      ..add(const FeedHomeEssentialsRequested());
  }

  /// Searches on the server (all pages), not just the 20 loaded sellers.
  void _onSearchChanged(String value) {
    setState(() => _query = value.trim());
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<FeedBloc>().add(FeedSellersListRequested(search: _query));
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_selectedCountry != _allCountries) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 240) {
      context.read<FeedBloc>().add(const FeedSellersListNextPageRequested());
    }
  }

  _RoomsLayoutMode get _nextLayoutMode => _layoutMode == _RoomsLayoutMode.grid
      ? _RoomsLayoutMode.horizontal
      : _RoomsLayoutMode.grid;

  IconData get _layoutToggleIcon => _layoutMode == _RoomsLayoutMode.grid
      ? Icons.view_carousel_rounded
      : Icons.grid_view_rounded;

  List<String> _countryOptions(List<SellerModel> sellers) {
    final countries = <String>{};
    for (final s in sellers) {
      if (s.country.trim().isNotEmpty) countries.add(s.country.trim());
    }
    return [_allCountries, ...countries];
  }

  List<SellerModel> _filtered(List<SellerModel> sellers) {
    return sellers.where((seller) {
      if (_selectedCountry != _allCountries &&
          seller.country != _selectedCountry) {
        return false;
      }
      // The text query is applied by the server (across every page).
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: BlocConsumer<FeedBloc, FeedState>(
        listenWhen: (p, c) =>
            p.actionError != c.actionError && c.actionError != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        buildWhen: (p, c) =>
            p.sellersList != c.sellersList ||
            p.sellersStatus != c.sellersStatus ||
            p.followedSellerIds != c.followedSellerIds,
        builder: (context, state) {
          final countryOptions = _countryOptions(state.sellersList);
          if (!countryOptions.contains(_selectedCountry)) {
            _selectedCountry = _allCountries;
          }
          final sellers = _filtered(state.sellersList);
          final hasFilter =
              _query.isNotEmpty || _selectedCountry != _allCountries;
          final isInitialLoading =
              state.sellersStatus == SellersListStatus.loading &&
              state.sellersList.isEmpty;
          final isError =
              state.sellersStatus == SellersListStatus.error &&
              state.sellersList.isEmpty;

          return Column(
            children: [
              // ── Green header ────────────────────────────────────────────
              _RoomsHeader(
                totalRooms: state.sellersList.length,
                visibleRooms: sellers.length,
                onRefresh: _reload,
              ),

              const WelcomeTapeBar(),

              // ── Responsive body: filter row + search field + content ────
              // Capped to _maxContentWidth and centered so cards don't
              // stretch edge-to-edge on tablet/web; unaffected on phones.
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _maxContentWidth,
                    ),
                    child: Column(
                      children: [
                        // ── Filter row: country + search toggle + layout ──
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: HomeFilterDropdown(
                                  value: _selectedCountry,
                                  options: countryOptions,
                                  onChanged: (v) =>
                                      setState(() => _selectedCountry = v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              HomeIconToggleButton(
                                icon: _searchOpen
                                    ? Icons.close_rounded
                                    : Icons.search_rounded,
                                active: _searchOpen,
                                onTap: () => setState(() {
                                  _searchOpen = !_searchOpen;
                                  if (!_searchOpen) {
                                    _searchController.clear();
                                    _searchDebounce?.cancel();
                                    if (_query.isNotEmpty) {
                                      _query = '';
                                      context.read<FeedBloc>().add(
                                        const FeedSellersListRequested(),
                                      );
                                    }
                                  }
                                }),
                              ),
                              const SizedBox(width: 8),
                              HomeIconToggleButton(
                                icon: _layoutToggleIcon,
                                onTap: () => setState(
                                  () => _layoutMode = _nextLayoutMode,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_searchOpen) ...[
                          const SizedBox(height: 8),
                          HomeSearchField(
                            controller: _searchController,
                            hintText: AppLocalizations.of(context).search2,
                            onChanged: _onSearchChanged,
                          ),
                        ],

                        const SizedBox(height: 8),

                        // ── Content ───────────────────────────────────────
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async => _reload(),
                            child: CustomScrollView(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverToBoxAdapter(
                                  child: HomeResultsCountLabel(
                                    text: AppLocalizations.of(context).view5(
                                      sellers.length,
                                      state.sellersList.length,
                                    ),
                                  ),
                                ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 6),
                                ),
                                if (isInitialLoading)
                                  const SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else if (isError)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: _ErrorState(onRetry: _reload),
                                  )
                                else if (sellers.isEmpty)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: _EmptyState(hasFilter: hasFilter),
                                  )
                                else ...[
                                  SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      0,
                                      0,
                                      0,
                                      12,
                                    ),
                                    sliver: SliverToBoxAdapter(
                                      child:
                                          _layoutMode ==
                                              _RoomsLayoutMode.horizontal
                                          ? HomeResponsiveCarousel(
                                              itemCount: sellers.length,
                                              useIntrinsicHeight: true,
                                              itemWidthFactor: 0.8,
                                              itemBuilder: (context, i) =>
                                                  _RoomCard(
                                                    seller: sellers[i],
                                                    isFollowing: state
                                                        .followedSellerIds
                                                        .contains(
                                                          sellers[i].id,
                                                        ),
                                                  ),
                                            )
                                          : HomeResponsiveGrid(
                                              itemCount: sellers.length,
                                              columnsFor: (w) => w >= 1000
                                                  ? 3
                                                  : (w >= 620 ? 2 : 1),
                                              itemBuilder: (context, i) =>
                                                  _RoomCard(
                                                    seller: sellers[i],
                                                    isFollowing: state
                                                        .followedSellerIds
                                                        .contains(
                                                          sellers[i].id,
                                                        ),
                                                  ),
                                            ),
                                    ),
                                  ),
                                  if (state.sellersStatus ==
                                      SellersListStatus.loadingMore)
                                    const SliverToBoxAdapter(
                                      child: Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          0,
                                          4,
                                          0,
                                          24,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SliverPadding(
                                    padding: EdgeInsets.only(bottom: 78),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoomsHeader extends StatelessWidget {
  final int totalRooms;
  final int visibleRooms;
  final VoidCallback onRefresh;

  const _RoomsHeader({
    required this.totalRooms,
    required this.visibleRooms,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final textScale = _textScaleOf(context);
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(16, top + 8, 16, 16 + (textScale - 1) * 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (Navigator.canPop(context))
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                  color: Colors.white,
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).rooms,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).migratedText111,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded),
                color: Colors.white,
                tooltip: AppLocalizations.of(context).refresh2,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _HeaderStat(
                icon: Icons.meeting_room_rounded,
                value: '$totalRooms',
                label: AppLocalizations.of(context).room,
              ),
              const SizedBox(width: 8),
              _HeaderStat(
                icon: Icons.visibility_rounded,
                value: '$visibleRooms',
                label: AppLocalizations.of(context).listed,
                color: AppColors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _HeaderStat({
    required this.icon,
    required this.value,
    required this.label,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.76),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final SellerModel seller;
  final bool isFollowing;

  const _RoomCard({required this.seller, required this.isFollowing});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textScale = _textScaleOf(context);
    final compact = MediaQuery.of(context).size.width < 360 || textScale > 1.25;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openRoom(context, seller),
        child: Container(
          padding: EdgeInsets.all(compact ? 12 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RoomAvatar(seller: seller, radius: compact ? 24 : 28),
                  SizedBox(width: compact ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _displayName(context, seller),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: compact ? 14.5 : 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _RatingPill(rating: seller.avgRating),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                seller.country.isEmpty
                                    ? seller.username
                                    : seller.country,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: compact ? 11 : 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (seller.description.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  seller.description.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _MiniStat(
                    icon: Icons.gavel_rounded,
                    value: '${seller.activeAuctionsCount}',
                    label: AppLocalizations.of(context).auction4,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 8),
                  _MiniStat(
                    icon: Icons.collections_bookmark_rounded,
                    value: '${seller.totalBirdsCount}',
                    label: AppLocalizations.of(context).item,
                    color: const Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 8),
                  _MiniStat(
                    icon: Icons.reviews_rounded,
                    value: '${seller.ratingsCount}',
                    label: AppLocalizations.of(context).rating,
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: compact ? 44 : 40,
                      child: isFollowing
                          ? OutlinedButton.icon(
                              onPressed: () => context.read<FeedBloc>().add(
                                FeedUnfollowRequested(seller.id),
                              ),
                              icon: const Icon(
                                Icons.favorite_rounded,
                                size: 16,
                              ),
                              label: Text(l.followed),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.orange,
                                side: const BorderSide(color: AppColors.orange),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            )
                          : ElevatedButton.icon(
                              onPressed: () => context.read<FeedBloc>().add(
                                FeedFollowRequested(seller.id),
                              ),
                              icon: const Icon(
                                Icons.person_add_alt_rounded,
                                size: 16,
                              ),
                              label: Text(l.follow),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomAvatar extends StatelessWidget {
  final SellerModel seller;
  final double radius;

  const _RoomAvatar({required this.seller, required this.radius});

  @override
  Widget build(BuildContext context) {
    final avatarUrl = seller.avatarUrl?.trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
    return CircleAvatar(
      radius: radius + 2,
      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primaryLight,
        backgroundImage: hasAvatar ? NetworkImage(avatarUrl) : null,
        onBackgroundImageError: hasAvatar ? (_, _) {} : null,
        child: hasAvatar
            ? null
            : Text(
                _initial(context, seller),
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: radius * 0.7,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  final double rating;

  const _RatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    final compact = _textScaleOf(context) > 1.25;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.orange, size: 14),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 10.5 : 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final compact = _textScaleOf(context) > 1.25;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 7 : 8,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: compact ? 14 : 15),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                '$value $label',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 10.5 : 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilter;

  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilter ? Icons.search_off_rounded : Icons.groups_rounded,
                size: 52,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              hasFilter
                  ? AppLocalizations.of(context).no7
                  : AppLocalizations.of(context).no6,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasFilter
                  ? AppLocalizations.of(context).search3
                  : AppLocalizations.of(context).refresh3,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 52,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l.migratedText112,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l.migratedText113,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _displayName(BuildContext context, SellerModel seller) {
  final nickname = seller.nickname.trim();
  if (nickname.isNotEmpty) return nickname;
  final username = seller.username.trim();
  return username.isEmpty ? AppLocalizations.of(context).room2 : username;
}

String _initial(BuildContext context, SellerModel seller) {
  final name = _displayName(context, seller);
  return name[0];
}

void _openRoom(BuildContext context, SellerModel seller) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => BreederProfilePage(seller: seller)),
  );
}

double _textScaleOf(BuildContext context) {
  return MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.8).toDouble();
}
