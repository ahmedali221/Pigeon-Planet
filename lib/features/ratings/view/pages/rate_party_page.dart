import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/ratings_section.dart';

/// Opened from the "deal completed" notification once the buyer confirms
/// receipt — lets the current profile rate the other party in that specific
/// transaction (buyer→seller or seller→buyer) and shows that party's prior
/// ratings for context.
class RatePartyPage extends StatelessWidget {
  final RatingTargetType targetType;
  final int targetId;
  final String partnerName;

  const RatePartyPage({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.partnerName,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Spell out who is being rated: a seller landing here from the "sale
    // completed" notification rates the BUYER, not their own product.
    final ratesBuyer = targetType == RatingTargetType.customer;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: ratesBuyer ? l.rateBuyerTitle : l.rateSellerTitle,
        showCartAction: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    ratesBuyer
                        ? Icons.person_rounded
                        : Icons.storefront_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (partnerName.isNotEmpty)
                          Text(
                            ratesBuyer
                                ? l.ratedBuyerName(partnerName)
                                : l.ratedSellerName(partnerName),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        Text(
                          ratesBuyer
                              ? l.rateBuyerDealHint
                              : l.rateSellerDealHint,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
                canRate: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
