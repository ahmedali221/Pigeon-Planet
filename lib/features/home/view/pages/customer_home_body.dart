import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../viewmodel/home_bloc.dart';
import '../widgets/home_active_auctions_section.dart';
import '../widgets/home_auctions_section.dart';
import '../widgets/home_breeders_section.dart';
import '../widgets/home_coming_soon_section.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_lazy_section.dart';
import '../widgets/home_section_skeletons.dart';
import '../widgets/home_store_birds_section.dart';
import 'fixed_price_birds_page.dart';

import '../../../../l10n/app_localizations.dart';

class CustomerHomeBody extends StatelessWidget {
  final HomeState homeState;
  final List<Map<String, dynamic>> activeAuctions;
  final List<Map<String, dynamic>> endingSoon;
  final List<Map<String, dynamic>> announcementBanners;

  /// Fired by a live countdown card (Coming Soon or Ending Soon) the
  /// instant it hits zero, so the caller can reload the feed and reflect
  /// the auction's new status.
  final VoidCallback? onAuctionStatusChanged;

  const CustomerHomeBody({
    super.key,
    required this.homeState,
    required this.activeAuctions,
    required this.endingSoon,
    required this.announcementBanners,
    this.onAuctionStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Announcements banner — above the fold, always eager.
        if (homeState.announcementsLoading)
          const HomeHeroBannerSkeleton()
        else if (announcementBanners.isNotEmpty)
          HomeHeroBanner(banners: announcementBanners),
        if (homeState.announcementsLoading || announcementBanners.isNotEmpty)
          const SizedBox(height: 20),

        // Breeders — fetched only once this scrolls into view.
        HomeLazySection(
          visibilityKey: 'home_breeders',
          placeholder: const HomeBreedersSkeleton(),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(HomeSection.breeders),
          ),
          builder: (_) => homeState.sellersLoading
              ? const HomeBreedersSkeleton()
              : HomeBreedersSection(sellers: homeState.sellers),
        ),
        const SizedBox(height: 20),

        // Active marketplace auctions — lazy.
        HomeLazySection(
          visibilityKey: 'home_active_auctions',
          placeholder: const HomeActiveAuctionsSkeleton(),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(HomeSection.activeAuctions),
          ),
          builder: (_) => homeState.activeAuctionsLoading
              ? const HomeActiveAuctionsSkeleton()
              : (activeAuctions.isNotEmpty
                    ? HomeActiveAuctionsSection(auctions: activeAuctions)
                    : const SizedBox.shrink()),
        ),
        if (homeState.activeAuctionsLoading || activeAuctions.isNotEmpty)
          const SizedBox(height: 20),

        // Featured store birds — lazy.
        HomeLazySection(
          visibilityKey: 'home_featured_birds',
          placeholder: const HomeStoreBirdsSection(birds: [], isLoading: true),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(HomeSection.featuredBirds),
          ),
          builder: (_) => HomeStoreBirdsSection(
            birds: homeState.featuredBirds,
            isLoading: homeState.featuredBirdsLoading,
            onViewAll: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<CartBloc>(),
                  child: FixedPriceBirdsPage(birds: homeState.featuredBirds),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Coming soon — lazy.
        HomeLazySection(
          visibilityKey: 'home_coming_soon',
          placeholder: const HomeComingSoonSkeleton(),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(HomeSection.comingSoon),
          ),
          builder: (_) => homeState.comingSoonLoading
              ? const HomeComingSoonSkeleton()
              : HomeComingSoonSection(
                  auctions: homeState.comingSoonAuctions,
                  onAuctionStarted: onAuctionStatusChanged,
                ),
        ),
        const SizedBox(height: 20),

        // Ending soon — lazy.
        HomeLazySection(
          visibilityKey: 'home_ending_soon',
          placeholder: const HomeEndingSoonSkeleton(),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(HomeSection.endingSoon),
          ),
          builder: (_) => homeState.endingSoonLoading
              ? const HomeEndingSoonSkeleton()
              : (endingSoon.isNotEmpty
                    ? HomeAuctionsSection(
                        auctions: endingSoon,
                        onAuctionEnded: onAuctionStatusChanged,
                      )
                    : const SizedBox.shrink()),
        ),
        if (homeState.endingSoonLoading || endingSoon.isNotEmpty)
          const SizedBox(height: 20),

        // Error banner
        if (homeState.status == HomeStatus.error)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              homeState.errorMessage ??
                  AppLocalizations.of(context).dataLoadError,
              style: const TextStyle(color: Colors.red, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
