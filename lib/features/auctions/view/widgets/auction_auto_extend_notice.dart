import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Tells bidders whether the seller enabled auto-extension on this auction.
class AuctionAutoExtendNotice extends StatelessWidget {
  final bool enabled;

  const AuctionAutoExtendNotice({super.key, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = enabled ? AppColors.primary : AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.more_time_rounded : Icons.timer_off_outlined,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              enabled ? l.autoExtendOnHint : l.autoExtendOffHint,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
