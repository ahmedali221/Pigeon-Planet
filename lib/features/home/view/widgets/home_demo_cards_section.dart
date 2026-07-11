import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

class HomeDemoCardsSection extends StatelessWidget {
  const HomeDemoCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.041).clamp(12.0, 20.0);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_CompactReferralBanner()],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact referral strip
// ─────────────────────────────────────────────────────────────────────────────
class _CompactReferralBanner extends StatefulWidget {
  const _CompactReferralBanner();

  @override
  State<_CompactReferralBanner> createState() => _CompactReferralBannerState();
}

class _CompactReferralBannerState extends State<_CompactReferralBanner> {
  bool _copied = false;

  void _copy() {
    setState(() => _copied = true);
    Future.delayed(
      Duration(seconds: 2),
      () => mounted ? setState(() => _copied = false) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final hPad = (w * 0.036).clamp(10.0, 16.0);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.person_add_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).rewardsProgram,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  AppLocalizations.of(context).referralCodeHint,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: _copy,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _copied ? AppColors.primaryLight : AppColors.inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    color: _copied
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    _copied
                        ? AppLocalizations.of(context).copied
                        : AppLocalizations.of(context).copy,
                    style: TextStyle(
                      fontSize: 11,
                      color: _copied
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Color(0xFF25D366).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.chat_rounded,
                color: Color(0xFF25D366),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
