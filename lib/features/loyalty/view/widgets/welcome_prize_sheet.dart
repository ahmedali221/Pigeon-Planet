import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/prize_visuals.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../notifications/model/notification_model.dart';

/// Reveal sheet for a `welcome_prize_granted` notification — the mobile
/// side of the onboarding "welcome prize" was previously invisible; the
/// user only found out by stumbling on a bumped balance elsewhere. Title
/// and body are already localized server-side (see NotificationService),
/// this just adds the prize-type icon on top, matching the Lucky Wheel's
/// SpinResultSheet look.
class WelcomePrizeSheet extends StatelessWidget {
  final NotificationModel notification;

  const WelcomePrizeSheet({super.key, required this.notification});

  static Future<void> show(BuildContext context, NotificationModel notification) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => WelcomePrizeSheet(notification: notification),
    );
  }

  // Same mapping as the Lucky Wheel's SpinResultSheet, which grants the
  // exact same prize_type values — so the welcome prize reads consistently
  // with the wheel prize instead of just repeating the generic notification
  // text with no indication of what the prize actually does.
  String? _usageHint(AppLocalizations l, String prizeType) => switch (prizeType) {
        'pp_coins' => l.prizeUsagePpCoins,
        'discount_offer' => l.prizeUsageDiscountOffer,
        'badge' => l.prizeUsageBadge,
        'free_pedigree_upload' => l.prizeUsageFreePedigreeUpload,
        'free_pedigree_scan' => l.prizeUsageFreePedigreeScan,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final prizeType = notification.metadata['prize_type'] as String? ?? '';
    final color = prizeColorFor(prizeType);
    final emoji = prizeEmojiFor(prizeType);
    final usageHint = _usageHint(l, prizeType);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.4), width: 2.5),
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
            ),
            const SizedBox(height: 16),
            Text(
              notification.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            if (notification.body.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                notification.body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            if (usageHint != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        usageHint,
                        style: TextStyle(fontSize: 13, color: color, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l.close,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
