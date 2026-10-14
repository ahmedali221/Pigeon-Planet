import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../auctions/model/bird_summary_model.dart';
import '../../../auctions/view/pages/bird_detail_page.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_text.dart';

class HomeStoreBirdsSection extends StatefulWidget {
  final List<BirdSummaryModel> birds;
  final bool isLoading;
  final bool isSellerView;
  final VoidCallback? onViewAll;

  const HomeStoreBirdsSection({
    super.key,
    required this.birds,
    this.isLoading = false,
    this.isSellerView = false,
    this.onViewAll,
  });

  @override
  State<HomeStoreBirdsSection> createState() => _HomeStoreBirdsSectionState();
}

class _HomeStoreBirdsSectionState extends State<HomeStoreBirdsSection> {
  String? _selectedGender;
  String _query = '';
  bool _searchOpen = false;
  bool _isHorizontal = true;
  int _displayCount = 4;
  static const _countOptions = [4, 6, 8, 10, 12];

  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _genderOptions {
    final l = AppLocalizations.of(context);
    return [l.all, l.male, l.female, l.genderUnspecified];
  }

  String _selectedGenderLabel(AppLocalizations l) {
    return switch (_selectedGender) {
      'male' => l.male,
      'female' => l.female,
      'unspecified' => l.genderUnspecified,
      _ => l.all,
    };
  }

  void _selectGenderLabel(String label, AppLocalizations l) {
    setState(() {
      _selectedGender = label == l.male
          ? 'male'
          : label == l.female
          ? 'female'
          : label == l.genderUnspecified
          ? 'unspecified'
          : null;
    });
  }

  List<BirdSummaryModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.birds.where((b) {
      if (_selectedGender == 'unspecified') {
        if (b.gender == 'male' || b.gender == 'female') return false;
      } else if (_selectedGender != null && b.gender != _selectedGender) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${b.name} ${b.ringNumber} ${b.colour} ${b.description}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void _navigateToBird(BirdSummaryModel bird) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<CartBloc>(),
          child: BirdDetailPage(
            bird: bird,
            sellerNickname: bird.sellerNickname,
            isOwner: widget.isSellerView,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filtered = _filtered;
    final screenH = MediaQuery.sizeOf(context).height;
    final screenW = MediaQuery.sizeOf(context).width;
    final cardWidth = screenW * 0.42;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ─────────────────────────────────────────────────
        HomeSectionHeader(
          title: widget.isSellerView ? l.myListedBirds : l.fixedPriceBirds,
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.flutter_dash,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          onViewAll: widget.onViewAll ?? (widget.isSellerView ? null : () {}),
          viewAllLabel: widget.isSellerView ? l.viewAll : l.all,
        ),

        const SizedBox(height: 10),

        // ── Filter row ─────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: HomeFilterDropdown(
                  value: _selectedGenderLabel(l),
                  options: _genderOptions,
                  onChanged: (v) => _selectGenderLabel(v, l),
                ),
              ),
              const SizedBox(width: 8),
              // Count dropdown — shown only in vertical/grid mode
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

        // ── Search field ───────────────────────────────────────────────────
        if (_searchOpen) ...[
          const SizedBox(height: 8),
          HomeSearchField(
            controller: _searchCtrl,
            hintText: AppLocalizations.of(context).search9,
            onChanged: (v) => setState(() => _query = v),
          ),
        ],

        const SizedBox(height: 8),

        // ── Count label ────────────────────────────────────────────────────
        HomeResultsCountLabel(
          text: AppLocalizations.of(
            context,
          ).view12(filtered.length, widget.birds.length),
        ),

        const SizedBox(height: 10),

        // ── Content ────────────────────────────────────────────────────────
        if (widget.isLoading)
          SizedBox(
            height: screenH * 0.32,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 4,
              itemBuilder: (_, _) => _SkeletonCard(width: cardWidth),
            ),
          )
        else if (filtered.isEmpty)
          HomeEmptyState(
            icon: Icons.flutter_dash,
            message: widget.birds.isEmpty
                ? AppLocalizations.of(context).no92
                : AppLocalizations.of(context).no93,
          )
        else if (_isHorizontal)
          // ── Horizontal carousel ──────────────────────────────────────────
          HomeResponsiveCarousel(
            itemCount: filtered.length,
            itemWidthFactor: 0.42,
            useIntrinsicHeight: true,
            itemBuilder: (context, i) => _BirdCard(
              bird: filtered[i],
              onTap: () => _navigateToBird(filtered[i]),
              isOwner: widget.isSellerView,
            ),
          )
        else
          // ── Responsive grid ──────────────────────────────────────────────
          HomeResponsiveGrid(
            itemCount: filtered.length > _displayCount
                ? _displayCount
                : filtered.length,
            itemBuilder: (context, i) => _BirdCard(
              bird: filtered[i],
              onTap: () => _navigateToBird(filtered[i]),
              isOwner: widget.isSellerView,
            ),
          ),

        // ── View all button (customers only, horizontal mode) ──────────────
        if (!widget.isLoading &&
            filtered.isNotEmpty &&
            !widget.isSellerView) ...[
          const SizedBox(height: 14),
          HomeViewAllButton(
            label: AppLocalizations.of(context).view13(widget.birds.length),
            icon: Icons.flutter_dash,
            onTap: () {},
          ),
        ],
      ],
    );
  }
}

// ── Bird card ────────────────────────────────────────────────────────────────

class _BirdCard extends StatelessWidget {
  final BirdSummaryModel bird;
  final VoidCallback onTap;
  final bool isOwner;

  const _BirdCard({required this.bird, required this.onTap, this.isOwner = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final thumbnailUrl = bird.thumbnailUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
            // ── Gradient header ────────────────────────────────────────────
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
                borderRadius: const BorderRadius.only(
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
                  if (bird.gender.isNotEmpty)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: bird.gender == 'male'
                              ? AppColors.blue
                              : AppColors.orange,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          bird.gender == 'male'
                              ? l.male
                              : bird.gender == 'female'
                              ? l.female
                              : l.genderUnspecified,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: -24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage:
                              (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
                              ? NetworkImage(thumbnailUrl) as ImageProvider
                              : null,
                          child: (thumbnailUrl == null || thumbnailUrl.isEmpty)
                              ? const Icon(
                                  Icons.flutter_dash,
                                  color: AppColors.primary,
                                  size: 24,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Info ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Text(
                    bird.name.isNotEmpty ? bird.name : bird.ringNumber,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    bird.colour,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (bird.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      bird.description,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  DualPriceText(
                    bird.price,
                    bird.currency,
                    isOwner: isOwner,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  if (bird.approximatePrice != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${l.pedigreeApproximatePriceLabel}: ',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Flexible(
                          child: DualPriceText(
                            bird.approximatePrice!,
                            bird.currency,
                            isOwner: isOwner,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Button ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              child: SizedBox(
                width: double.infinity,
                height: 30,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    l.viewDetails,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ],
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
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}
