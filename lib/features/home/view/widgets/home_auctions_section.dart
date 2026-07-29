import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../auctions/view/pages/auction_detail_page.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class HomeAuctionsSection extends StatefulWidget {
  final List<Map<String, dynamic>> auctions;

  const HomeAuctionsSection({super.key, required this.auctions});

  @override
  State<HomeAuctionsSection> createState() => _HomeAuctionsSectionState();
}

class _HomeAuctionsSectionState extends State<HomeAuctionsSection> {
  static const _countOptions = [4, 6, 8, 10, 12];

  String _query = '';
  bool _searchOpen = false;
  bool _isHorizontal = false;
  int _displayCount = 6;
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
      final hay = '${a['name'] ?? ''} ${a['origin'] ?? ''} ${a['note'] ?? ''}'
          .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ──────────────────────────────────────────────────
        HomeSectionHeader(
          title: l.endingSoon,
          badgeText: '${widget.auctions.length}',
        ),

        const SizedBox(height: 10),

        // ── Filter row ──────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Spacer(),
              // Count dropdown — shown only in grid mode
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

        // ── Search field ────────────────────────────────────────────────────
        if (_searchOpen) ...[
          const SizedBox(height: 8),
          HomeSearchField(
            controller: _searchCtrl,
            hintText: AppLocalizations.of(context).no84,
            onChanged: (v) => setState(() => _query = v),
          ),
        ],

        const SizedBox(height: 8),

        // ── Count label ─────────────────────────────────────────────────────
        HomeResultsCountLabel(
          text: () {
            final shown = _isHorizontal
                ? filtered.length
                : (filtered.length > _displayCount
                      ? _displayCount
                      : filtered.length);
            return AppLocalizations.of(context).view8(shown, widget.auctions.length);
          }(),
        ),

        const SizedBox(height: 10),

        if (filtered.isEmpty)
          HomeEmptyState(message: AppLocalizations.of(context).no85)
        else if (_isHorizontal)
          // ── Horizontal carousel ─────────────────────────────────────────
          HomeResponsiveCarousel(
            itemCount: filtered.length,
            itemWidthFactor: 0.67,
            useIntrinsicHeight: true,
            itemBuilder: (context, i) => _AuctionCard(auction: filtered[i]),
          )
        else
          // ── Responsive grid ───────────────────────────────────────────────
          HomeResponsiveGrid(
            itemCount: filtered.length > _displayCount
                ? _displayCount
                : filtered.length,
            columnsFor: (w) => w < 680 ? 1 : 2,
            aspectRatioFor: (cols) => 0.7,
            singleColumnAsList: true,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, i) => _AuctionCard(auction: filtered[i]),
          ),
      ],
    );
  }
}

class _AuctionCard extends StatelessWidget {
  final Map<String, dynamic> auction;

  const _AuctionCard({required this.auction});

  @override
  Widget build(BuildContext context) {
    final auctionId = auction['id'] as int?;
    final thumbnailUrl = auction['thumbnailUrl'] as String?;
    final placeholderColor = Color(auction['color'] as int);
    final l = AppLocalizations.of(context);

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
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // image + countdown overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                        ? Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: placeholderColor,
                                  child: const Center(
                                    child: Icon(
                                      Icons.flutter_dash,
                                      color: Colors.white54,
                                      size: 50,
                                    ),
                                  ),
                                ),
                          )
                        : Container(
                            color: placeholderColor,
                            child: const Center(
                              child: Icon(
                                Icons.flutter_dash,
                                color: Colors.white54,
                                size: 50,
                              ),
                            ),
                          ),
                  ),
                ),
                // rating + views
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      _OverlayChip(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 13,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              auction['rating'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      _OverlayChip(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.visibility_outlined,
                              color: Colors.white70,
                              size: 12,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              auction['views'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // countdown bar
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    color: AppColors.primary.withValues(alpha: 0.92),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _CountdownUnit(
                          value: auction['seconds'] as String,
                          label: l.thanya,
                        ),
                        _sep(),
                        _CountdownUnit(
                          value: auction['minutes'] as String,
                          label: l.dqyqa,
                        ),
                        _sep(),
                        _CountdownUnit(
                          value: auction['hours'] as String,
                          label: l.saaa2,
                        ),
                        _sep(),
                        _CountdownUnit(
                          value: auction['days'] as String,
                          label: l.ywm2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // details
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auction['name'] as String,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    auction['origin'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if ((auction['note'] as String).isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      auction['note'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            size: 16,
                          ),
                          label: Text(
                            l.notifyWhenAvailable,
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l.expectedPrice,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          PriceText(
                            (auction['price'] as num?) ?? 0,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        auction['seller'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          localizedText(ar: 'م', en: 'M'),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.primary,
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
      ),
    );
  }

  Widget _sep() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 6),
    child: Text(
      ':',
      style: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _CountdownUnit extends StatelessWidget {
  final String value;
  final String label;

  const _CountdownUnit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9)),
      ],
    );
  }
}

class _OverlayChip extends StatelessWidget {
  final Widget child;

  const _OverlayChip({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );
  }
}
