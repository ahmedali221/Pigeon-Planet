import 'package:flutter/material.dart';
import 'package:pigeon_planet/core/constants/app_colors.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Seller-written auction terms (stored in the bird's `notes` field),
/// shown to buyers as a titled box with a thin red border.
class AuctionTermsSection extends StatelessWidget {
  final String text;
  const AuctionTermsSection({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.auctionTermsTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.red),
            ),
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
