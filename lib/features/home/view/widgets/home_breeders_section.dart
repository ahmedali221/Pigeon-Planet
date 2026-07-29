import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../../features/feed/view/pages/people_you_may_know_page.dart';
import '../../../../features/feed/viewmodel/feed_bloc.dart';
import '../../model/seller_model.dart';
import '../pages/breeder_profile_page.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class HomeBreedersSection extends StatefulWidget {
  final List<SellerModel> sellers;

  const HomeBreedersSection({super.key, required this.sellers});

  @override
  State<HomeBreedersSection> createState() => _HomeBreedersSectionState();
}

class _HomeBreedersSectionState extends State<HomeBreedersSection> {
  String get _allCountries => AppLocalizations.of(context).klAldwl2;
  static const _countOptions = [4, 6, 8, 10, 12];

  String _selectedCountry = '';
  String _query = '';
  bool _searchOpen = false;
  bool _isHorizontal = true;
  int _displayCount = 8;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _countryOptions {
    final countries = <String>{};
    for (final s in widget.sellers) {
      if (s.country.trim().isNotEmpty) countries.add(s.country.trim());
    }
    return [_allCountries, ...countries];
  }

  List<SellerModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.sellers.where((s) {
      if (_selectedCountry != _allCountries && s.country != _selectedCountry) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${s.nickname} ${s.country}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sellers.isEmpty) return const SizedBox.shrink();

    final options = _countryOptions;
    if (!options.contains(_selectedCountry)) _selectedCountry = _allCountries;
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ─────────────────────────────────────────────────
        HomeSectionHeader(
          title: AppLocalizations.of(context).breedersYouMayKnow,
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.people_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          onViewAll: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<FeedBloc>(),
                child: PeopleYouMayKnowPage(),
              ),
            ),
          ),
          viewAllLabel: AppLocalizations.of(context).all,
        ),

        const SizedBox(height: 10),

        // ── Filter row ─────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: HomeFilterDropdown(
                  value: _selectedCountry,
                  options: options,
                  onChanged: (v) => setState(() => _selectedCountry = v),
                ),
              ),
              const SizedBox(width: 8),
              if (!_isHorizontal) ...[
                HomeCountDropdown(
                  value: _displayCount,
                  options: _countOptions,
                  onChanged: (v) => setState(() => _displayCount = v),
                ),
                const SizedBox(width: 8),
              ],
              HomeIconToggleButton(
                icon: _searchOpen ? Icons.close_rounded : Icons.search_rounded,
                active: _searchOpen,
                onTap: () => setState(() {
                  _searchOpen = !_searchOpen;
                  if (!_searchOpen) {
                    _searchCtrl.clear();
                    _query = '';
                  }
                }),
              ),
              const SizedBox(width: 8),
              HomeIconToggleButton(
                icon: _isHorizontal
                    ? Icons.grid_view_rounded
                    : Icons.view_carousel_rounded,
                active: false,
                onTap: () => setState(() => _isHorizontal = !_isHorizontal),
              ),
            ],
          ),
        ),

        // ── Search field ───────────────────────────────────────────────────
        if (_searchOpen) ...[
          const SizedBox(height: 8),
          HomeSearchField(
            controller: _searchCtrl,
            hintText: AppLocalizations.of(context).no86,
            onChanged: (v) => setState(() => _query = v),
          ),
        ],

        const SizedBox(height: 8),

        // ── Count label ────────────────────────────────────────────────────
        HomeResultsCountLabel(
          text: () {
            final shown = _isHorizontal
                ? filtered.length
                : (filtered.length > _displayCount
                      ? _displayCount
                      : filtered.length);
            return AppLocalizations.of(context).view9(shown, widget.sellers.length);
          }(),
        ),

        const SizedBox(height: 10),

        // ── Content ────────────────────────────────────────────────────────
        if (filtered.isEmpty)
          HomeEmptyState(
            icon: Icons.people_outline_rounded,
            message: AppLocalizations.of(context).no87,
          )
        else if (_isHorizontal)
          HomeResponsiveCarousel(
            itemCount: filtered.length,
            itemWidthFactor: 0.42,
            useIntrinsicHeight: true,
            itemBuilder: (context, i) => _BreederCard(seller: filtered[i]),
          )
        else
          HomeResponsiveGrid(
            itemCount: filtered.length > _displayCount
                ? _displayCount
                : filtered.length,
            aspectRatioFor: (cols) => cols == 2 ? 0.66 : 0.76,
            singleColumnAsList: true,
            itemBuilder: (context, i) => _BreederCard(seller: filtered[i]),
          ),
      ],
    );
  }
}

// ── Breeder card ──────────────────────────────────────────────────────────────
class _BreederCard extends StatelessWidget {
  final SellerModel seller;

  const _BreederCard({required this.seller});

  @override
  Widget build(BuildContext context) {
    final s = seller;
    final hasNew = s.activeAuctionsCount > 0;

    return BlocBuilder<FeedBloc, FeedState>(
      buildWhen: (prev, curr) =>
          prev.followedSellerIds.contains(s.id) !=
          curr.followedSellerIds.contains(s.id),
      builder: (context, feedState) {
        final isFollowing = feedState.followedSellerIds.contains(s.id);

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<FeedBloc>(),
                child: BreederProfilePage(seller: s),
              ),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                // ── Gradient header ──────────────────────────────────────────
                Container(
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.85),
                        AppColors.primary.withValues(alpha: 0.55),
                      ],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: -10,
                        left: -10,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.07),
                          ),
                        ),
                      ),
                      if (hasNew)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              AppLocalizations.of(context).newAuction,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      // avatar — bottom centre, overflowing
                      Positioned(
                        bottom: -24,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.primaryLight,
                              backgroundImage:
                                  (s.avatarUrl != null &&
                                      s.avatarUrl!.isNotEmpty)
                                  ? NetworkImage(s.avatarUrl!) as ImageProvider
                                  : null,
                              child:
                                  (s.avatarUrl == null || s.avatarUrl!.isEmpty)
                                  ? Text(
                                      s.nickname.isNotEmpty
                                          ? s.nickname[0].toUpperCase()
                                          : localizedText(ar: 'م', en: 'M'),
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── Info ─────────────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      Text(
                        s.nickname,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 3),
                      Text(
                        s.country,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 11,
                            color: Colors.amber,
                          ),
                          SizedBox(width: 2),
                          Text(
                            s.avgRating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textHint,
                            ),
                          ),
                          Container(
                            width: 3,
                            height: 3,
                            margin: EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.textHint,
                            ),
                          ),
                          Icon(
                            Icons.gavel_rounded,
                            size: 10,
                            color: AppColors.textHint,
                          ),
                          SizedBox(width: 2),
                          Text(
                            '${s.activeAuctionsCount} ${AppLocalizations.of(context).auctionCountUnit}',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Spacer(),

                // ── Follow button ─────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(10, 0, 10, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 30,
                    child: isFollowing
                        ? OutlinedButton(
                            onPressed: () => context.read<FeedBloc>().add(
                              FeedUnfollowRequested(s.id),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              side: BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_rounded, size: 13),
                                SizedBox(width: 3),
                                Text(
                                  AppLocalizations.of(context).followed,
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          )
                        : ElevatedButton(
                            onPressed: () => context.read<FeedBloc>().add(
                              FeedFollowRequested(s.id),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_rounded, size: 13),
                                SizedBox(width: 3),
                                Text(
                                  AppLocalizations.of(context).follow,
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
