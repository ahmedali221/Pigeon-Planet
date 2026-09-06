import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Live "time remaining" banner for an active auction item, escalating in
/// urgency inside the spec §3.4 windows: normal → last 10 minutes (Bidder
/// Duel eligible) → last 5 minutes (Last-Moments Reward eligible).
class AuctionEndCountdownBanner extends StatefulWidget {
  final DateTime endTime;

  const AuctionEndCountdownBanner({super.key, required this.endTime});

  @override
  State<AuctionEndCountdownBanner> createState() =>
      _AuctionEndCountdownBannerState();
}

class _AuctionEndCountdownBannerState
    extends State<AuctionEndCountdownBanner> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = widget.endTime.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = widget.endTime.difference(DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining.isNegative) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final isFinalFive = _remaining <= const Duration(minutes: 5);
    final isFinalTen = _remaining <= const Duration(minutes: 10);

    final Color color;
    final IconData icon;
    String? message;
    if (isFinalFive) {
      color = AppColors.red;
      icon = Icons.bolt_rounded;
      message = l.auctionUrgencyFiveMin;
    } else if (isFinalTen) {
      color = AppColors.orange;
      icon = Icons.local_fire_department_rounded;
      message = l.auctionUrgencyTenMin;
    } else {
      color = AppColors.textSecondary;
      icon = Icons.access_time_rounded;
      message = null;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: message != null ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(10),
        border: message != null
            ? Border.all(color: color.withValues(alpha: 0.35))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: message != null
                ? Text(
                    message,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Text(
            _format(_remaining),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
