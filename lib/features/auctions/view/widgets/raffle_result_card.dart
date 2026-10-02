import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../../model/auction_raffle_win_model.dart';

/// السحب الإلكتروني بعد المزاد result card — shown wherever a winner (or the
/// auction owner) can land after the raffle is drawn: the auction overview
/// page, and the single-item detail page it auto-redirects to.
class RaffleResultCard extends StatelessWidget {
  final AuctionModel auction;
  final AuctionRaffleWinModel raffleWin;

  const RaffleResultCard({
    super.key,
    required this.auction,
    required this.raffleWin,
  });

  String _prizeLabel(AppLocalizations l) {
    switch (raffleWin.prizeType) {
      case 'discount_next_auction':
        return l.rafflePrizeDiscountNextAuction;
      default:
        return raffleWin.prizeTypeDisplay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.celebration_rounded, size: 18, color: Color(0xFFD4A017)),
              const SizedBox(width: 8),
              Text(
                l.raffleResultTitle,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_prizeLabel(l), style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
          if (auction.isOwner && raffleWin.winnerUsername != null) ...[
            const SizedBox(height: 4),
            Text(
              '${l.raffleWinnerLabel}: ${raffleWin.winnerUsername}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
