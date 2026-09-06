import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../seller_products/model/seller_product_model.dart';
import '../../../seller_products/view/pages/seller_products_page.dart';
import '../../../seller_products/view/widgets/seller_product_card.dart';
import '../../../seller_products/viewmodel/seller_products_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_text.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class HomeSellerMarketProductsSection extends StatelessWidget {
  const HomeSellerMarketProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<SellerProductsBloc>()..add(const SellerProductsStarted()),
      child: const _ProductsSectionBody(),
    );
  }
}

class _ProductsSectionBody extends StatefulWidget {
  const _ProductsSectionBody();

  @override
  State<_ProductsSectionBody> createState() => _ProductsSectionBodyState();
}

class _ProductsSectionBodyState extends State<_ProductsSectionBody> {
  bool _isHorizontal = true;
  bool _searchOpen = false;
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<SellerProductModel> _filtered(List<SellerProductModel> products) {
    final q = _query.trim().toLowerCase();
    final nonBirds = products.where((p) => p.category != 'birds').toList();
    if (q.isEmpty) return nonBirds;
    return nonBirds.where((p) {
      final hay = '${p.title} ${p.description} ${p.categoryDisplayName}'
          .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  void _navigateToAll(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerProductsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return BlocBuilder<SellerProductsBloc, SellerProductsState>(
      builder: (context, state) {
        final isLoading = state.status == SellerProductsStatus.loading;
        final allNonBirds = state.products
            .where((p) => p.category != 'birds')
            .toList();
        final filtered = _filtered(state.products);
        final screenH = MediaQuery.sizeOf(context).height;
        final screenW = MediaQuery.sizeOf(context).width;
        final cardWidth = screenW * 0.44;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────────────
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
                      Icons.shopping_bag_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l.myProducts,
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

            // ── Filter row ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      localizedText(ar: 'عرض ${filtered.length} من ${allNonBirds.length} منتج', en: 'Show ${filtered.length} from ${allNonBirds.length} product'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  _IconBtn(
                    icon: _searchOpen
                        ? Icons.close_rounded
                        : Icons.search_rounded,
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

            // ── Search field ──────────────────────────────────────────────────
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
                    hintText: AppLocalizations.of(context).search8,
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

            // ── Content ───────────────────────────────────────────────────────
            if (isLoading)
              SizedBox(
                height: screenH * 0.20,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: 4,
                  itemBuilder: (_, _) => _SkeletonCard(width: cardWidth),
                ),
              )
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 16,
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: 40,
                        color: AppColors.textHint.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        allNonBirds.isEmpty
                            ? AppLocalizations.of(context).no90
                            : AppLocalizations.of(context).no91,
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
                height: screenH * 0.20,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _ProductPreviewCard(
                    product: filtered[i],
                    width: cardWidth,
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
                        childAspectRatio: 1.5,
                      ),
                      itemCount: filtered.length > 6 ? 6 : filtered.length,
                      itemBuilder: (context, i) => _ProductPreviewCard(
                        product: filtered[i],
                        width: double.infinity,
                      ),
                    );
                  },
                ),
              ),

            // ── View all button ───────────────────────────────────────────────
            if (!isLoading && filtered.isNotEmpty) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToAll(context),
                    icon: const Icon(Icons.shopping_bag_rounded, size: 18),
                    label: Text(
                      localizedText(ar: 'عرض جميع المنتجات (${allNonBirds.length})', en: 'Show all products (${allNonBirds.length})'),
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
      },
    );
  }
}

// ── Product preview card (horizontal) ────────────────────────────────────────

class _ProductPreviewCard extends StatelessWidget {
  final SellerProductModel product;
  final double width;

  const _ProductPreviewCard({required this.product, required this.width});

  @override
  Widget build(BuildContext context) {
    final catColor = sellerCategoryColor(product.category);
    final thumb = product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SellerProductsPage()),
      ),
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
            // ── Image / gradient header ──────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: SizedBox(
                height: 80,
                width: double.infinity,
                child: thumb != null
                    ? Image.network(
                        thumb,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _PlaceholderHeader(color: catColor),
                      )
                    : _PlaceholderHeader(color: catColor),
              ),
            ),

            // ── Info ─────────────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.categoryDisplayName,
                        style: TextStyle(
                          fontSize: 9,
                          color: catColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    DualPriceText(
                      product.price,
                      product.currency,
                      isOwner: true,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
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

class _PlaceholderHeader extends StatelessWidget {
  final Color color;
  const _PlaceholderHeader({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.5)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: Colors.white54,
          size: 28,
        ),
      ),
    );
  }
}

// ── Icon button ───────────────────────────────────────────────────────────────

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

// ── Skeleton card ─────────────────────────────────────────────────────────────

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
