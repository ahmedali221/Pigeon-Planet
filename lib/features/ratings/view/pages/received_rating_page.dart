import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/ratings_section.dart';

/// Opened from the "rating received" notification — shows the rated party
/// (product owner, seller or buyer) the rating they just got, its comment,
/// and every rating on that same target. Read-only: nothing to rate here.
class ReceivedRatingPage extends StatelessWidget {
  final RatingTargetType targetType;
  final int targetId;
  final String reviewerName;
  final int stars;
  final String comment;

  /// Product title when [targetType] is [RatingTargetType.asset].
  final String? assetTitle;

  const ReceivedRatingPage({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.reviewerName,
    required this.stars,
    required this.comment,
    this.assetTitle,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.receivedRatingTitle,
        showCartAction: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ReceivedRatingCard(
              reviewerName: reviewerName,
              stars: stars,
              comment: comment,
              assetTitle: assetTitle,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: RatingsSection(
                targetType: targetType,
                targetId: targetId,
                canComment: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceivedRatingCard extends StatelessWidget {
  final String reviewerName;
  final int stars;
  final String comment;
  final String? assetTitle;

  const _ReceivedRatingCard({
    required this.reviewerName,
    required this.stars,
    required this.comment,
    this.assetTitle,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((assetTitle ?? '').isNotEmpty)
            Text(
              l.ratingOnProduct(assetTitle!),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (reviewerName.isNotEmpty) ...[
                Text(
                  reviewerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              ...List.generate(
                5,
                (i) => Icon(
                  i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 18,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              comment,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
