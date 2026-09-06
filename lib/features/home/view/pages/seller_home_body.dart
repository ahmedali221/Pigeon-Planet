import 'package:flutter/material.dart';
import '../../viewmodel/home_bloc.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_section_skeletons.dart';
import '../widgets/home_seller_dashboard_section.dart';
import '../widgets/home_seller_market_auctions_section.dart';
import '../widgets/home_seller_market_products_section.dart';
import '../widgets/home_store_birds_section.dart';
import 'seller_my_birds_page.dart';
import 'seller_stats_page.dart';

import '../../../../l10n/app_localizations.dart';

class SellerHomeBody extends StatelessWidget {
  final HomeState homeState;
  final List<Map<String, dynamic>> myAuctions;
  final List<Map<String, dynamic>> announcementBanners;
  final int? activeProfileId;

  const SellerHomeBody({
    super.key,
    required this.homeState,
    required this.myAuctions,
    required this.announcementBanners,
    this.activeProfileId,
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
          const SizedBox(height: 16),

        // Statistics dashboard
        HomeSellerDashboardSection(
          summary: homeState.sellerSummary,
          isLoading: homeState.summaryLoading,
          onViewAllStats: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SellerStatsPage(summary: homeState.sellerSummary),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Seller's own auctions
        HomeSellerMarketAuctionsSection(
          auctions: myAuctions,
          isLoading: homeState.sellerPrivateLoading,
        ),
        const SizedBox(height: 20),

        // Seller's own listed birds
        HomeStoreBirdsSection(
          birds: homeState.myBirds,
          isLoading: homeState.sellerPrivateLoading,
          isSellerView: true,
          onViewAll: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SellerMyBirdsPage()),
          ),
        ),
        const SizedBox(height: 20),

        // Seller's non-bird products — keyed by the active room so
        // switching rooms tears down and recreates its internal bloc
        // (SellerProductsBloc lives in a BlocProvider created inside this
        // widget, independent of HomeBloc's own refresh cycle, so nothing
        // else tells it to refetch when the active room changes).
        HomeSellerMarketProductsSection(key: ValueKey(activeProfileId)),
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
