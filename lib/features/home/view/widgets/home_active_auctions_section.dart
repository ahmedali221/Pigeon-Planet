import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../auctions/view/pages/auction_detail_page.dart';
import '../../../auctions/view/pages/auctions_page.dart';

import '../../../../l10n/app_localizations.dart';

class HomeActiveAuctionsSection extends StatefulWidget {
  final List<Map<String, dynamic>> auctions;
  final bool isSellerView;

  const HomeActiveAuctionsSection({
    super.key,
    required this.auctions,
    this.isSellerView = false,
  });

  @override
  State<HomeActiveAuctionsSection> createState() =>
      _HomeActiveAuctionsSectionState();
}

class _HomeActiveAuctionsSectionState extends State<HomeActiveAuctionsSection> {
  // null = "all types" selected — resolved to the localized label at build
  // time so it always tracks the current locale instead of freezing on
  // whichever language was active the first time this widget built.
  String? _selectedType;
  String _query = '';
  bool _searchOpen = false;
  bool _isHorizontal = true;
  int _displayCount = 10;
  static const _countOptions = [4, 6, 8, 10, 12];
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _typeOptions {
    final types = <String>{};
    for (final a in widget.auctions) {
      final t = (a['type'] as String?)?.trim();
      if (t != null && t.isNotEmpty) types.add(t);
    }
    return types.toList();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.auctions.where((a) {
      if (_selectedType != null && (a['type'] as String?) != _selectedType) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${a['ring'] ?? ''} ${a['breed'] ?? ''} ${a['desc'] ?? ''}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final l = AppLocalizations.of(context);
    final allTypesLabel = l.klAlanwaa;
    final dropdownOptions = [allTypesLabel, ..._typeOptions];
    final dropdownValue = _selectedType ?? allTypesLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ──────────────────────────────────────────────────
        HomeSectionHeader(
          title: widget.isSellerView ? l.myAuctions : l.activeAuctions,
          onViewAll: widget.isSellerView
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AuctionsPage()),
                ),
          viewAllLabel: l.all,
        ),

        const SizedBox(height: 10),

        // ── Filter row ──────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: HomeFilterDropdown(
                  value: dropdownValue,
                  options: dropdownOptions,
                  onChanged: (v) => setState(
                    () => _selectedType = v == allTypesLabel ? null : v,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // count dropdown — grid (vertical) mode, customers only
              if (!_isHorizontal && !widget.isSellerView) ...[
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
              // Layout toggle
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

        // ── Search field ────────────────────────────────────────────────────
        if (_searchOpen) ...[
          const SizedBox(height: 8),
          HomeSearchField(
            controller: _searchCtrl,
            hintText: l.searchActiveAuctionsHint,
            onChanged: (v) => setState(() => _query = v),
          ),
        ],

        const SizedBox(height: 8),

        // ── Count label ─────────────────────────────────────────────────────
        HomeResultsCountLabel(
          text: () {
            final int shown;
            if (_isHorizontal || widget.isSellerView) {
              shown = filtered.length;
            } else {
              shown = filtered.length > _displayCount
                  ? _displayCount
                  : filtered.length;
            }
            return AppLocalizations.of(
              context,
            ).view6(shown, widget.auctions.length);
          }(),
        ),

        const SizedBox(height: 10),

        // ── Content: grid or horizontal scroll ──────────────────────────────
        if (filtered.isEmpty)
          HomeEmptyState(message: AppLocalizations.of(context).no83)
        else if (_isHorizontal)
          // ── Horizontal carousel ───────────────────────────────────────────
          HomeResponsiveCarousel(
            itemCount: filtered.length,
            itemWidthFactor: 0.42,
            useIntrinsicHeight: true,
            itemBuilder: (context, i) =>
                _ActiveAuctionCard(auction: filtered[i]),
          )
        else ...[
          // ── Responsive grid ───────────────────────────────────────────────
          HomeResponsiveGrid(
            itemCount: widget.isSellerView
                ? filtered.length
                : (filtered.length > _displayCount
                      ? _displayCount
                      : filtered.length),
            itemBuilder: (context, i) =>
                _ActiveAuctionCard(auction: filtered[i]),
          ),
          const SizedBox(height: 14),
          if (!widget.isSellerView)
            HomeViewAllButton(
              label: AppLocalizations.of(context).view7(widget.auctions.length),
              icon: Icons.gavel_rounded,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AuctionsPage()),
              ),
            ),
        ],
      ],
    );
  }
}

// ── Auction grid card ────────────────────────────────────────────────────────
class _ActiveAuctionCard extends StatelessWidget {
  final Map<String, dynamic> auction;

  const _ActiveAuctionCard({required this.auction});

  @override
  Widget build(BuildContext context) {
    final a = auction;
    final auctionId = a['id'] as int?;
    final thumbnailUrl = a['thumbnailUrl'] as String?;

    return GestureDetector(
      onTap: auctionId != null
          ? () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AuctionDetailPage(auctionId: auctionId),
              ),
            )
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image (fixed height, not AspectRatio — an AspectRatio here
            // computes non-normalized constraints once this card sits inside
            // an IntrinsicHeight, which HomeResponsiveGrid/Carousel do) ─────
            SizedBox(
              height: 100,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                    child: (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
                        ? Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                _placeholder(a['color'] as int),
                          )
                        : _placeholder(a['color'] as int),
                  ),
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
                            a['timeLabel'] as String,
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
            ),

            // ── Info ────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a['ring'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a['breed'] as String,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    a['desc'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textHint,
                    ),
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  DualPriceText(
                    (a['price'] as num?) ?? 0,
                    a['currency'] as String,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  if ((a['seller'] as String?)?.isNotEmpty == true) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_rounded,
                          size: 12,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            a['seller'] as String,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.start,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

  Widget _placeholder(int color) => Container(
    color: Color(color),
    child: const Center(
      child: Icon(Icons.flutter_dash, color: Colors.white54, size: 36),
    ),
  );
}
