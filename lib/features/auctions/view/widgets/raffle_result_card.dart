import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../../model/auction_raffle_win_model.dart';

/// السحب الإلكتروني بعد المزاد result card — shown to every viewer once the
/// raffle is drawn (auction overview page + single-item detail page): the
/// prize, its non-stackable rule, the winner's public name, and a
/// "better luck next time" line for participants who didn't win.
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

  /// Owner/manager get the real username; every other viewer gets the
  /// backend's public display name (shown to all, per client report).
  String? get _winnerName {
    if (auction.isOwner && raffleWin.winnerUsername != null) {
      return raffleWin.winnerUsername;
    }
    final name = raffleWin.winnerDisplayName;
    return (name == null || name.isEmpty) ? null : name;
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
          if (raffleWin.prizeType == 'discount_next_auction') ...[
            const SizedBox(height: 4),
            _RaffleNote(
              icon: Icons.block_rounded,
              text: l.discountNonStackableNote,
              color: AppColors.textSecondary,
            ),
          ],
          if (_winnerName != null) ...[
            const SizedBox(height: 6),
            Text(
              '${l.raffleWinnerLabel}: $_winnerName',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (raffleWin.isMine) ...[
            const SizedBox(height: 4),
            _RaffleNote(
              icon: Icons.emoji_events_rounded,
              text: l.raffleYouWon,
              color: const Color(0xFFB8860B),
            ),
          ] else if (raffleWin.viewerParticipated) ...[
            const SizedBox(height: 4),
            _RaffleNote(
              icon: Icons.casino_rounded,
              text: l.raffleBetterLuck,
              color: AppColors.textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

class _RaffleNote extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _RaffleNote({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 1),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.start,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ),
      ],
    );
  }
}
