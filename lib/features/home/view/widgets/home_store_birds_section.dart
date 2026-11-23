import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../auctions/model/bird_summary_model.dart';
import '../../../auctions/view/pages/bird_detail_page.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/currency/currency_cubit.dart';

class HomeStoreBirdsSection extends StatefulWidget {
  final List<BirdSummaryModel> birds;
  final bool isLoading;
  final bool isSellerView;
  final VoidCallback? onViewAll;

  /// Full-list mode used by [FixedPriceBirdsPage]: starts in grid layout,
  /// shows every bird (no count cap), and hides the "view all" entry points.
  final bool showAll;

  const HomeStoreBirdsSection({
    super.key,
    required this.birds,
    this.isLoading = false,
    this.isSellerView = false,
    this.onViewAll,
    this.showAll = false,
  });

  @override
  State<HomeStoreBirdsSection> createState() => _HomeStoreBirdsSectionState();
}

class _HomeStoreBirdsSectionState extends State<HomeStoreBirdsSection> {
  String? _selectedGender;
  String _query = '';
  bool _searchOpen = false;
  late bool _isHorizontal = !widget.showAll;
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
            isOwner: widget.isSellerView || bird.isOwner,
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
          onViewAll: widget.showAll ? null : widget.onViewAll,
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
              if (!_isHorizontal && !widget.showAll) ...[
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
            itemCount: widget.showAll || filtered.length <= _displayCount
                ? filtered.length
                : _displayCount,
            itemBuilder: (context, i) => _BirdCard(
              bird: filtered[i],
              onTap: () => _navigateToBird(filtered[i]),
              isOwner: widget.isSellerView,
            ),
          ),

        // ── View all button (customers only, horizontal mode) ──────────────
        if (!widget.isLoading &&
            filtered.isNotEmpty &&
            !widget.isSellerView &&
            !widget.showAll &&
            widget.onViewAll != null) ...[
          const SizedBox(height: 14),
          HomeViewAllButton(
            label: AppLocalizations.of(context).view13(widget.birds.length),
            icon: Icons.flutter_dash,
            onTap: widget.onViewAll!,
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image ────────────────────────────────────────────────────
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
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primaryLight,
                              child: const Icon(
                                Icons.flutter_dash,
                                color: AppColors.primary,
                                size: 40,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.primaryLight,
                            child: const Icon(
                              Icons.flutter_dash,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                  ),
                  if (bird.gender.isNotEmpty)
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          bird.gender == 'male'
                              ? l.male
                              : bird.gender == 'female'
                              ? l.female
                              : l.genderUnspecified,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── Name / ring ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 3),
              child: Text(
                bird.name.isNotEmpty ? bird.name : bird.ringNumber,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                maxLines: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
              child: SizedBox(
                height: 15,
                child: bird.colour.isEmpty
                    ? null
                    : Text(
                        bird.colour,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ),

            // ── Price (seller's own currency) / approx (viewer's own currency) ──
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Divider(height: 1, color: AppColors.divider),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Text(
                context.dualPriceString(
                  bird.price,
                  bird.currency,
                  isOwner: true,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
              child: SizedBox(
                height: 14,
                child: BlocBuilder<CurrencyCubit, CurrencyState>(
                  buildWhen: (prev, curr) =>
                      prev.currencyCode != curr.currencyCode ||
                      prev.rates != curr.rates,
                  builder: (context, state) {
                    if (!state.hasCurrency ||
                        bird.currency == state.currencyCode ||
                        !state.canConvertBetween(
                          bird.currency,
                          state.currencyCode,
                        )) {
                      return const SizedBox.shrink();
                    }
                    final isArabic =
                        Localizations.localeOf(context).languageCode == 'ar';
                    final converted = state.convertBetween(
                      bird.price,
                      bird.currency,
                      state.currencyCode,
                    );
                    return Row(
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
                          child: Text(
                            state.formatIn(
                              converted,
                              state.currencyCode,
                              isArabic: isArabic,
                            ),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Seller footer ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.home_work_rounded,
                    color: AppColors.primary,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l.presentedBy,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      bird.sellerNickname,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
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
