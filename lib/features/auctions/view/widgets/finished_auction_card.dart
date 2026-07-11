import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../pages/finished_auction_page.dart';

/// Card for a seller's finished auction: thumbnail, final price, and the
/// winner of the first item. Tapping opens the items-and-winners page.
class FinishedAuctionCard extends StatelessWidget {
  final AuctionModel auction;

  const FinishedAuctionCard({super.key, required this.auction});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = auction;
    final item = a.items.isNotEmpty ? a.items.first : null;
    final ringNumber = item?.bird.ringNumber ?? a.title;
    final winnerName = item?.winnerUsername;
    final soldCount = a.items.where((i) => i.winnerId != null).length;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FinishedAuctionPage(auctionId: a.id),
        ),
      ),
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image ──────────────────────────────────────────────────────
            Expanded(
              flex: 2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14),
                    ),
                    child: a.thumbnailUrl != null
                        ? Image.network(
                            a.thumbnailUrl!,
                            fit: BoxFit.cover,
                            color: Colors.white.withValues(alpha: 0.25),
                            colorBlendMode: BlendMode.lighten,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primaryLight,
                              child: const Icon(
                                Icons.image_not_supported_rounded,
                                color: AppColors.primary,
                                size: 48,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.primaryLight,
                            child: const Icon(Icons.flutter_dash,
                                color: AppColors.primary, size: 48),
                          ),
                  ),
                  // ended strip
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      color: Colors.black.withValues(alpha: 0.55),
                      child: Row(
                        children: [
                          const Icon(Icons.flag_rounded,
                              color: Colors.white70, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            '${l.auctionEnded2} • '
                            '${a.endTime.day}/${a.endTime.month}/${a.endTime.year}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Ring + sold count ──────────────────────────────────────────
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 3),
                    child: Text(
                      ringNumber,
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
                    child: Row(
                      children: [
                        const Icon(Icons.sell_rounded,
                            color: AppColors.textSecondary, size: 12),
                        const SizedBox(width: 3),
                        Text(
                          '${l.statusSold}: $soldCount/${a.items.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Final price + winner ───────────────────────────────────────
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1, color: AppColors.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                    child: Text(
                      l.finalPriceLabel,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: PriceText(
                      item?.currentPrice ?? a.currentPrice,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          winnerName != null
                              ? Icons.emoji_events_rounded
                              : Icons.person_off_rounded,
                          color: winnerName != null
                              ? AppColors.orange
                              : AppColors.textHint,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            winnerName != null
                                ? l.winnerLabel(winnerName)
                                : l.noWinner,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: winnerName != null
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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
