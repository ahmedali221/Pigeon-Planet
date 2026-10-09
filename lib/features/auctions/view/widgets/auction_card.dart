import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/local_datetime_text.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../pages/auction_detail_page.dart';
import 'auction_raffle_badge.dart';

class AuctionCard extends StatefulWidget {
  final AuctionModel auction;

  const AuctionCard({super.key, required this.auction});

  @override
  State<AuctionCard> createState() => _AuctionCardState();
}

class _AuctionCardState extends State<AuctionCard> {
  Timer? _timer;
  int _remaining = 0;

  @override
  void initState() {
    super.initState();
    _remaining = widget.auction.timeRemaining ?? 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _remaining > 0) setState(() => _remaining--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTimeLeft(BuildContext context, int? seconds) {
    final l = AppLocalizations.of(context);
    if (seconds == null || seconds <= 0) return l.auctionEnded;
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color _countdownColor(int? seconds) {
    if (seconds == null || seconds <= 0) return AppColors.textHint;
    if (seconds < 3600) return AppColors.red;
    if (seconds < 21600) return AppColors.orange;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = widget.auction;
    final ringNumber = a.items.isNotEmpty
        ? a.items.first.bird.ringNumber
        : a.title;
    final item = a.items.isNotEmpty ? a.items.first : null;
    final hasBids = item?.hasBids == true;
    final highestBidPrice = item?.currentPrice ?? a.currentPrice;
    // The backend only ever nulls the price for a silent, non-owner viewer —
    // check that directly instead of trusting isActive/isEnded flags, so a
    // masking bug on the list endpoint can't leak a real price here too.
    final isSilentHidden = a.isSilent && !a.isOwner && highestBidPrice == null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AuctionDetailPage(auctionId: a.id)),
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image (fixed height — the card's height must never depend on
            // an arbitrary photo's own aspect ratio) ───────────────────────
            SizedBox(
              height: 100,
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
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primaryLight,
                              child: const Icon(
                                Icons.image_not_supported_rounded,
                                color: AppColors.primary,
                                size: 40,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.primaryLight,
                            child: const Icon(
                              Icons.flutter_dash,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                  ),
                  if (a.raffleEnabled)
                    const PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: AuctionRaffleBadge(),
                    ),
                  if (a.isSilent)
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l.silentPriceHiddenLabel,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  // end date strip
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      color: Colors.black.withValues(alpha: 0.45),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: Colors.white70,
                            size: 10,
                          ),
                          const SizedBox(width: 4),
                          LocalDateTimeText(
                            a.endTime,
                            showTime: false,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Ring + countdown ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 3),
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
                  Icon(
                    Icons.access_time_rounded,
                    color: _countdownColor(_remaining),
                    size: 12,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _formatTimeLeft(context, _remaining),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _countdownColor(_remaining),
                    ),
                  ),
                ],
              ),
            ),

            // ── Price + sponsor ──────────────────────────────────────────
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Divider(height: 1, color: AppColors.divider),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
              child: Text(
                l.highestBid,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
              child: isSilentHidden
                  ? Text(
                      l.silentBidsHiddenMessage,
                      style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                    )
                  : hasBids && highestBidPrice != null
                  ? OwnerAwarePriceText(
                      highestBidPrice,
                      a.currency,
                      isOwner: a.isOwner,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : Text(
                      l.noBidsYet,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textHint,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.home_work_rounded,
                    color: AppColors.primary,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l.presentedBy,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      a.sellerNickname,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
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
