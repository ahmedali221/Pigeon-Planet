import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../model/category_model.dart';

import '../../../../l10n/app_localizations.dart';

/// Resolves the buyer-facing display name for a market category through
/// [AppLocalizations] so it updates immediately when the app language is
/// switched. [CategoryModel.name] is kept only as a defensive fallback for
/// ids this doesn't recognize (e.g. a category added on the backend before
/// the app ships a translation for it).
String marketCategoryName(BuildContext context, CategoryModel category) {
  final l = AppLocalizations.of(context);
  switch (category.id) {
    case 'supplies':
      return l.marketCategorySupplies;
    case 'accessories':
      return l.marketCategoryAccessories;
    case 'supplements':
      return l.marketCategorySupplements;
    case 'feeds':
      return l.marketCategoryFeeds;
    case 'birds':
      return l.marketCategoryBirdsForSale;
    default:
      return category.name;
  }
}

class MarketCategoryTile extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const MarketCategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          // RTL: first child = rightmost. Order: emoji | name+count | spacer | arrow
          children: [
            // emoji icon — start (right in RTL)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(category.emoji, style: TextStyle(fontSize: 26)),
              ),
            ),

            SizedBox(width: 14),

            // name + count
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  marketCategoryName(context, category),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).browseProducts,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            Spacer(),

            // arrow — end (left in RTL)
            Icon(Icons.arrow_forward_ios, color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
