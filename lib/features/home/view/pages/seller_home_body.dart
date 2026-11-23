import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodel/home_bloc.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_lazy_section.dart';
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
              // Rebind to the live HomeBloc instead of freezing
              // homeState.sellerSummary at push time: a locale switch
              // triggers an async re-fetch (see HomeBloc's
              // LocaleService.notifier listener), and if that fetch hadn't
              // landed yet when this route was pushed, the frozen summary
              // kept showing backend-localized text (notification titles
              // etc.) in the old language for the page's entire lifetime.
              builder: (_) => BlocProvider.value(
                value: context.read<HomeBloc>(),
                child: BlocBuilder<HomeBloc, HomeState>(
                  builder: (_, state) =>
                      SellerStatsPage(summary: state.sellerSummary),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Seller's own auctions + listed birds — share one fetch
        // (sellerPrivateLoading), so one lazy trigger for both instead of
        // firing the same load twice if they scroll into view together.
        HomeLazySection(
          visibilityKey: 'home_seller_private',
          placeholder: Column(
            children: [
              HomeSellerMarketAuctionsSection(
                auctions: const [],
                isLoading: true,
              ),
              const SizedBox(height: 20),
              const HomeStoreBirdsSection(
                birds: [],
                isLoading: true,
                isSellerView: true,
              ),
            ],
          ),
          onVisible: () => context.read<HomeBloc>().add(
            const HomeSectionRequested(
              HomeSection.sellerPrivate,
              isSeller: true,
            ),
          ),
          builder: (_) => Column(
            children: [
              HomeSellerMarketAuctionsSection(
                auctions: myAuctions,
                isLoading: homeState.sellerPrivateLoading,
              ),
              const SizedBox(height: 20),
              HomeStoreBirdsSection(
                birds: homeState.myBirds,
                isLoading: homeState.sellerPrivateLoading,
                isSellerView: true,
                onViewAll: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SellerMyBirdsPage()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Seller's non-bird products — lazy (this widget owns its own bloc
        // and fetches at construction time, so it isn't built at all until
        // visible). Keyed by the active room so switching rooms tears down
        // and recreates its internal bloc (nothing else tells it to
        // refetch when the active room changes).
        HomeLazySection(
          visibilityKey: 'home_seller_products_$activeProfileId',
          placeholder: const HomeSellerProductsSkeleton(),
          builder: (_) =>
              HomeSellerMarketProductsSection(key: ValueKey(activeProfileId)),
        ),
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
