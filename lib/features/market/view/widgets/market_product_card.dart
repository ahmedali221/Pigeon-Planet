import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../model/product_model.dart';
import '../../viewmodel/market_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_text.dart';

class MarketProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const MarketProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image ──────────────────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) => Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                  child: SizedBox(
                    height: constraints.maxWidth * 0.72,
                    width: double.infinity,
                    child: product.thumbnailUrl != null
                        ? Image.network(
                            product.thumbnailUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primaryLight,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: AppColors.primary,
                                size: 36,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.primaryLight,
                            child: Icon(
                              Icons.storefront_outlined,
                              color: AppColors.primary,
                              size: 36,
                            ),
                          ),
                  ),
                ),
                // best seller badge
                if (product.isBestSeller)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        AppLocalizations.of(context).bestSeller,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // favorite button
                Positioned(
                  top: 6,
                  left: 6,
                  child: GestureDetector(
                    onTap: () => context.read<MarketBloc>().add(
                      MarketFavoriteToggled(product.id),
                    ),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        product.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: product.isFavorite
                            ? AppColors.red
                            : AppColors.textHint,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ),

            // ── Info ───────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: Text(
                product.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // rating
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                  SizedBox(width: 3),
                  Text(
                    product.rating.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: 3),
                  Text(
                    '(${product.reviewCount})',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),

            Spacer(),

            // ── Price + cart ────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Row(
                // RTL: price first (rightmost), cart button last (leftmost)
                children: [
                  // price — start (right in RTL)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: product.price > 0
                          ? DualPriceText(
                              product.price,
                              product.currency,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            )
                          : const Text(
                              '—',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // cart button — end (left in RTL); hidden for own listings
                  if (!product.isOwner)
                    GestureDetector(
                      onTap: () {
                        final assetId = int.tryParse(product.id);
                        if (assetId == null) return;
                        context.read<CartBloc>().add(
                          CartItemAdded(assetId, 1),
                        );
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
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
