import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../../model/auction_raffle_win_model.dart';
import '../../viewmodel/auctions_bloc.dart';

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
      case 'free_shipping':
        return l.rafflePrizeFreeShipping;
      case 'discount_next_auction':
        return l.rafflePrizeDiscountNextAuction;
      default:
        return raffleWin.prizeTypeDisplay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<AuctionsBloc, AuctionsState>(
      buildWhen: (p, c) =>
          p.isFulfillingRaffle != c.isFulfillingRaffle ||
          p.fulfilledRaffleWin?.id != c.fulfilledRaffleWin?.id ||
          p.fulfillRaffleError != c.fulfillRaffleError,
      builder: (context, state) {
        // Reflect a just-completed fulfillment immediately, without
        // waiting for the parent auction/item to be refetched.
        final effectiveWin = state.fulfilledRaffleWin?.id == raffleWin.id
            ? state.fulfilledRaffleWin!
            : raffleWin;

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
              if (auction.isOwner && effectiveWin.winnerUsername != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${l.raffleWinnerLabel}: ${effectiveWin.winnerUsername}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
              if (effectiveWin.needsManualFulfillment) ...[
                const SizedBox(height: 10),
                if (auction.isOwner)
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: OutlinedButton(
                      onPressed: state.isFulfillingRaffle
                          ? null
                          : () => context
                              .read<AuctionsBloc>()
                              .add(AuctionRaffleFulfillRequested(auction.id)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD4A017),
                        side: const BorderSide(color: Color(0xFFD4A017)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: state.isFulfillingRaffle
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFD4A017),
                              ),
                            )
                          : Text(
                              l.raffleFulfillButton,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  )
                else
                  Text(
                    l.raffleToggleDesc,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                if (state.fulfillRaffleError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    state.fulfillRaffleError!,
                    style: const TextStyle(fontSize: 11, color: AppColors.error),
                  ),
                ],
              ] else if (effectiveWin.fulfilledAt != null) ...[
                const SizedBox(height: 4),
                Text(l.raffleFulfilledLabel, style: const TextStyle(fontSize: 11, color: AppColors.success)),
              ],
            ],
          ),
        );
      },
    );
  }
}
