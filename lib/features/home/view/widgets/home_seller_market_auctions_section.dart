import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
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
    final screenH = MediaQuery.sizeOf(context).height;
    final screenW = MediaQuery.sizeOf(context).width;
    final cardWidth = screenW * 0.44;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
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
              const SizedBox(width: 8),
              Text(
                l.auctions,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _navigateToAll(context),
                child: Row(
                  children: [
                    Text(
                      l.all,
                      style: TextStyle(
                        color: AppColors.primary.withValues(alpha: 0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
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
              _IconBtn(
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
              _IconBtn(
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              textAlign: TextAlign.start,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).search7,
                hintStyle: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ],

        const SizedBox(height: 10),

        // ── Content ──────────────────────────────────────────────────────────
        if (widget.isLoading)
          SizedBox(
            height: screenH * 0.22,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 4,
              itemBuilder: (_, _) => _SkeletonCard(width: cardWidth),
            ),
          )
        else if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.gavel_rounded,
                    size: 40,
                    color: AppColors.textHint.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.auctions.isEmpty
                        ? l.noActiveAuctions
                        : AppLocalizations.of(context).no89,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_isHorizontal)
          SizedBox(
            height: screenH * 0.22,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: filtered.length,
              itemBuilder: (context, i) => _AuctionCard(
                auction: filtered[i],
                width: cardWidth,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AuctionDetailPage(auctionId: filtered[i]['id'] as int),
                  ),
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final w = constraints.maxWidth;
                final cols = w < 380
                    ? 1
                    : w < 640
                    ? 2
                    : 3;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.6,
                  ),
                  itemCount: filtered.length > 6 ? 6 : filtered.length,
                  itemBuilder: (context, i) => _AuctionCard(
                    auction: filtered[i],
                    width: double.infinity,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuctionDetailPage(
                          auctionId: filtered[i]['id'] as int,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        // ── View all button ───────────────────────────────────────────────────
        if (!widget.isLoading && filtered.isNotEmpty) ...[
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToAll(context),
                icon: const Icon(Icons.gavel_rounded, size: 18),
                label: Text(
                  localizedText(
                    ar: 'عرض جميع المزادات (${widget.auctions.length})',
                    en: 'View all auctions (${widget.auctions.length})',
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
        ],
      ],
    );
  }
}

// ── Auction card ──────────────────────────────────────────────────────────────

class _AuctionCard extends StatelessWidget {
  final Map<String, dynamic> auction;
  final double width;
  final VoidCallback onTap;

  const _AuctionCard({
    required this.auction,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = auction['thumbnailUrl'] as String?;
    final color = Color(auction['color'] as int? ?? 0xFF3E7B52);
    final type = auction['type'] as String? ?? '';
    final ring = auction['ring'] as String? ?? '';
    final rawPrice = (auction['price'] as num?) ?? 0;
    final timeLabel = auction['timeLabel'] as String? ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        margin: const EdgeInsets.symmetric(horizontal: 5),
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
          children: [
            // ── Gradient header with thumbnail ──────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  SizedBox(
                    height: 80,
                    width: double.infinity,
                    child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                        ? Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    color.withValues(alpha: 0.85),
                                    color.withValues(alpha: 0.55),
                                  ],
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.flutter_dash,
                                  color: Colors.white54,
                                  size: 32,
                                ),
                              ),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  color.withValues(alpha: 0.85),
                                  color.withValues(alpha: 0.55),
                                ],
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.flutter_dash,
                                color: Colors.white54,
                                size: 32,
                              ),
                            ),
                          ),
                  ),
                  if (type.isNotEmpty)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          type,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── Info ────────────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ring,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        PriceText(
                          rawPrice,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        if (timeLabel.isNotEmpty)
                          Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 11,
                                color: AppColors.orange,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                timeLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Icon button ──────────────────────────────────────────────────────────────

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          color: active ? AppColors.primary : AppColors.textSecondary,
          size: 20,
        ),
      ),
    );
  }
}

// ── Skeleton card ────────────────────────────────────────────────────────────

class _SkeletonCard extends StatelessWidget {
  final double width;

  const _SkeletonCard({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
