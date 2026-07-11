import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../pages/auction_detail_page.dart';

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
    final ringNumber = a.items.isNotEmpty ? a.items.first.bird.ringNumber : a.title;
    final item = a.items.isNotEmpty ? a.items.first : null;
    final hasBids = item != null && item.hasBids;
    final highestBidPrice = item?.currentPrice ?? a.currentPrice;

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image (flex 2) ─────────────────────────────────────────────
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
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primaryLight,
                              child: const Icon(Icons.image_not_supported_rounded,
                                  color: AppColors.primary, size: 64),
                            ),
                          )
                        : Container(
                            color: AppColors.primaryLight,
                            child: const Icon(Icons.flutter_dash,
                                color: AppColors.primary, size: 64),
                          ),
                  ),
                  // end date strip
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      color: Colors.black.withValues(alpha: 0.45),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              color: Colors.white70, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            '${a.endTime.day}/${a.endTime.month}/${a.endTime.year}',
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Ring + countdown (flex 1) ──────────────────────────────────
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
                        Icon(Icons.access_time_rounded,
                            color: _countdownColor(_remaining), size: 12),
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
                ],
              ),
            ),

            // ── Price + sponsor (flex 1) ───────────────────────────────────
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1, color: AppColors.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                    child: Text(
                      l.highestBid,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: hasBids
                        ? PriceText(
                            highestBidPrice,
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
                  const Spacer(),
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
                        const Icon(Icons.home_work_rounded,
                            color: AppColors.primary, size: 12),
                        const SizedBox(width: 4),
                        Text(l.sponsored,
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textSecondary)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            a.sellerNickname,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500),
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
