import 'package:flutter/material.dart';
import '../../viewmodel/home_bloc.dart';
import '../widgets/home_active_auctions_section.dart';
import '../widgets/home_auctions_section.dart';
import '../widgets/home_breeders_section.dart';
import '../widgets/home_coming_soon_section.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_section_skeletons.dart';
import '../widgets/home_store_birds_section.dart';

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
        // Announcements banner
        if (homeState.announcementsLoading)
          const HomeHeroBannerSkeleton()
        else if (announcementBanners.isNotEmpty)
          HomeHeroBanner(banners: announcementBanners),
        if (homeState.announcementsLoading || announcementBanners.isNotEmpty)
          const SizedBox(height: 20),

        // Breeders
        if (homeState.sellersLoading)
          const HomeBreedersSkeleton()
        else
          HomeBreedersSection(sellers: homeState.sellers),
        const SizedBox(height: 20),

        // Active marketplace auctions
        if (homeState.activeAuctionsLoading)
          const HomeActiveAuctionsSkeleton()
        else if (activeAuctions.isNotEmpty)
          HomeActiveAuctionsSection(auctions: activeAuctions),
        if (homeState.activeAuctionsLoading || activeAuctions.isNotEmpty)
          const SizedBox(height: 20),

        // Featured store birds
        HomeStoreBirdsSection(
          birds: homeState.featuredBirds,
          isLoading: homeState.featuredBirdsLoading,
        ),
        const SizedBox(height: 20),

        // Coming soon
        if (homeState.comingSoonLoading)
          const HomeComingSoonSkeleton()
        else
          HomeComingSoonSection(
            auctions: homeState.comingSoonAuctions,
            onAuctionStarted: onAuctionStatusChanged,
          ),
        const SizedBox(height: 20),

        // Ending soon
        if (homeState.endingSoonLoading)
          const HomeEndingSoonSkeleton()
        else if (endingSoon.isNotEmpty)
          HomeAuctionsSection(
            auctions: endingSoon,
            onAuctionEnded: onAuctionStatusChanged,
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
