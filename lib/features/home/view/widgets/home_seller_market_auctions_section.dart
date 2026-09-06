import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../auctions/view/pages/auction_detail_page.dart';
import '../pages/seller_my_auctions_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_text.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class HomeSellerMarketAuctionsSection extends StatefulWidget {
  final List<Map<String, dynamic>> auctions;
  final bool isLoading;

  const HomeSellerMarketAuctionsSection({
    super.key,
    required this.auctions,
    this.isLoading = false,
  });

  @override
  State<HomeSellerMarketAuctionsSection> createState() =>
      _HomeSellerMarketAuctionsSectionState();
}

class _HomeSellerMarketAuctionsSectionState
    extends State<HomeSellerMarketAuctionsSection> {
  bool _isHorizontal = true;
  bool _searchOpen = false;
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.auctions;
    return widget.auctions.where((a) {
      final hay = '${a['ring']} ${a['type']} ${a['breed']} ${a['desc']}'
          .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  void _navigateToAll(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SellerMyAuctionsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        HomeSectionHeader(
          title: l.auctions,
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.gavel_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          onViewAll: () => _navigateToAll(context),
          viewAllLabel: l.all,
        ),

        const SizedBox(height: 10),

        // ── Filter row ───────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  localizedText(
                    ar: 'عرض ${filtered.length} من ${widget.auctions.length} مزاد',
                    en: 'View ${filtered.length} from ${widget.auctions.length} auction',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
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

        // ── Search field ─────────────────────────────────────────────────────
        if (_searchOpen) ...[
          const SizedBox(height: 8),
          HomeSearchField(
            controller: _searchCtrl,
            hintText: AppLocalizations.of(context).search7,
            onChanged: (v) => setState(() => _query = v),
          ),
        ],

        const SizedBox(height: 10),

        // ── Content ──────────────────────────────────────────────────────────
        if (widget.isLoading)
          HomeResponsiveCarousel(
            itemCount: 4,
            useIntrinsicHeight: true,
            itemBuilder: (_, _) => const _SkeletonCard(),
          )
        else if (filtered.isEmpty)
          HomeEmptyState(
            icon: Icons.gavel_rounded,
            message: widget.auctions.isEmpty
                ? l.noActiveAuctions
                : AppLocalizations.of(context).no89,
          )
        else if (_isHorizontal)
          HomeResponsiveCarousel(
            itemCount: filtered.length,
            useIntrinsicHeight: true,
            itemBuilder: (context, i) => _AuctionCard(
              auction: filtered[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AuctionDetailPage(auctionId: filtered[i]['id'] as int),
                ),
              ),
            ),
          )
        else
          HomeResponsiveGrid(
            itemCount: filtered.length,
            itemBuilder: (context, i) => _AuctionCard(
              auction: filtered[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AuctionDetailPage(auctionId: filtered[i]['id'] as int),
                ),
              ),
            ),
          ),

        // ── View all button ───────────────────────────────────────────────────
        if (!widget.isLoading && filtered.isNotEmpty) ...[
          const SizedBox(height: 14),
          HomeViewAllButton(
            icon: Icons.gavel_rounded,
            label: localizedText(
              ar: 'عرض جميع المزادات (${widget.auctions.length})',
              en: 'View all auctions (${widget.auctions.length})',
            ),
            onTap: () => _navigateToAll(context),
          ),
        ],
      ],
    );
  }
}

// ── Auction card ──────────────────────────────────────────────────────────────

class _AuctionCard extends StatelessWidget {
  final Map<String, dynamic> auction;
  final VoidCallback onTap;

  const _AuctionCard({required this.auction, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = auction['thumbnailUrl'] as String?;
    final color = Color(auction['color'] as int? ?? 0xFF3E7B52);
    final type = auction['type'] as String? ?? '';
    final ring = auction['ring'] as String? ?? '';
    final rawPrice = (auction['price'] as num?) ?? 0;
    final rawCurrency = auction['currency'] as String;
    final timeLabel = auction['timeLabel'] as String? ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Thumbnail ────────────────────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                        ? Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _placeholder(color),
                          )
                        : _placeholder(color),
                  ),
                ),
                if (type.isNotEmpty)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        type,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if (timeLabel.isNotEmpty)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 8,
                      ),
                      color: AppColors.primary.withValues(alpha: 0.92),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            timeLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // ── Info ────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ring,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 6),
                  DualPriceText(
                    rawPrice,
                    rawCurrency,
                    isOwner: true,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(Color color) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [color.withValues(alpha: 0.85), color.withValues(alpha: 0.55)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ),
    ),
    child: const Center(
      child: Icon(Icons.flutter_dash, color: Colors.white54, size: 36),
    ),
  );
}

// ── Skeleton card ────────────────────────────────────────────────────────────

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
          ),
        ),
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.border.withValues(alpha: 0.6),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}
