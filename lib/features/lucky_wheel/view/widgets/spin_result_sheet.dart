import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/wheel_spin_result_model.dart';
import '../../../../l10n/app_localizations.dart';

class SpinResultSheet extends StatelessWidget {
  final WheelSpinResultModel result;

  /// Called after the user dismisses the sheet — the page uses this to reset
  /// hasSpun so the wheel becomes spinnable again (if attempts remain).
  final VoidCallback onCollect;

  const SpinResultSheet({
    super.key,
    required this.result,
    required this.onCollect,
  });

  String? _usageHint(AppLocalizations l) => switch (result.prizeType) {
        'pp_coins' => l.prizeUsagePpCoins,
        'discount_offer' => l.prizeUsageDiscountOffer,
        'badge' => l.prizeUsageBadge,
        'free_pedigree_upload' => l.prizeUsageFreePedigreeUpload,
        'free_pedigree_scan' => l.prizeUsageFreePedigreeScan,
        'free_auction' => l.prizeUsageFreeAuction,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // "Try again" segments come from the backend as prize_type 'no_prize'.
    final isLuckyNext = result.isNoPrize || result.prizeType == 'lucky_next';
    final hasMoreAttempts = result.remainingAttempts > 0;
    final usageHint = _usageHint(l);

    // Scale everything against a 812px reference (iPhone 12).
    // Clamped so it never goes below 75% (small phones) or above 100% (tablets).
    final sh = MediaQuery.sizeOf(context).height;
    final s = (sh / 812).clamp(0.75, 1.0);

    final iconSize = 64.0 * s;
    final spaceAfterHandle = 20.0 * s;
    final spaceAfterHeader = 14.0 * s;
    final spaceBeforeHint = 14.0 * s;
    final spaceBeforeAttempts = 12.0 * s;
    final spaceBeforeButton = 22.0 * s;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 16 * s, 24, 24 * s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: spaceAfterHandle),

            // Icon beside title + prize name
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    color: result.prizeColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: result.prizeColor.withValues(alpha: 0.4),
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      result.prizeEmoji,
                      style: TextStyle(fontSize: 30 * s),
                    ),
                  ),
                ),
                SizedBox(width: 14 * s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isLuckyNext ? l.betterLuckNextTime : l.thanyna,
                        style: TextStyle(
                          fontSize: 18 * s,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4 * s),
                      Text(
                        result.prizeLabel,
                        style: TextStyle(
                          fontSize: 15 * s,
                          fontWeight: FontWeight.bold,
                          color: result.prizeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: spaceAfterHeader),

            // Description
            if (result.prizeDescription.isNotEmpty)
              Text(
                result.prizeDescription,
                style: TextStyle(
                  fontSize: 14 * s,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

            // Usage hint — tells the user what they can do with their prize
            if (usageHint != null) ...[
              SizedBox(height: spaceBeforeHint),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * s,
                  vertical: 12 * s,
                ),
                decoration: BoxDecoration(
                  color: result.prizeColor.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: result.prizeColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16 * s,
                      color: result.prizeColor,
                    ),
                    SizedBox(width: 8 * s),
                    Expanded(
                      child: Text(
                        usageHint,
                        style: TextStyle(
                          fontSize: 13 * s,
                          color: result.prizeColor,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Remaining attempts hint — shown when user can spin again
            if (hasMoreAttempts) ...[
              SizedBox(height: spaceBeforeAttempts),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * s,
                  vertical: 8 * s,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  l.spinAttemptsRemaining(result.remainingAttempts),
                  style: TextStyle(
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],

            SizedBox(height: spaceBeforeButton),

            // Collect / confirm button — always collects and returns to wheel
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onCollect();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isLuckyNext ? AppColors.textSecondary : result.prizeColor,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 52 * s),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isLuckyNext ? l.upcoming2 : l.rayaAstlmJayztk,
                  style: TextStyle(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
