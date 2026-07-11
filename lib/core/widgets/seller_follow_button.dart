import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// Instagram-style follow/unfollow toggle for a seller.
///
/// - Not following → solid primary button, "Follow".
/// - Following → neutral outlined button, "Following" with a checkmark;
///   tapping opens a confirm sheet before unfollowing (mirrors Instagram's
///   "tap Following to unfollow" pattern instead of a silent instant toggle).
enum SellerFollowButtonSize { compact, full }

class SellerFollowButton extends StatelessWidget {
  final bool isFollowing;
  final bool isBlocked;
  final String sellerName;
  final VoidCallback onFollow;
  final VoidCallback onUnfollow;
  final SellerFollowButtonSize size;

  const SellerFollowButton({
    super.key,
    required this.isFollowing,
    required this.sellerName,
    required this.onFollow,
    required this.onUnfollow,
    this.isBlocked = false,
    this.size = SellerFollowButtonSize.compact,
  });

  bool get _compact => size == SellerFollowButtonSize.compact;

  Future<void> _confirmUnfollow(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _UnfollowSheet(
        title: l.unfollowConfirmTitle(
          sellerName.isNotEmpty ? sellerName : l.followed,
        ),
        body: l.unfollowConfirmBody,
      ),
    );
    if (confirmed == true) onUnfollow();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final iconSize = _compact ? 15.0 : 18.0;
    final fontSize = _compact ? 12.0 : 14.0;
    final radius = _compact ? 20.0 : 10.0;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    if (isBlocked) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: Icon(Icons.block_rounded, size: iconSize),
        label: Text(
          l.blocked,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          disabledForegroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
          padding: _compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
              : null,
          minimumSize: _compact ? Size.zero : null,
          tapTargetSize: _compact ? MaterialTapTargetSize.shrinkWrap : null,
          shape: shape,
        ),
      );
    }

    if (isFollowing) {
      return OutlinedButton.icon(
        onPressed: () => _confirmUnfollow(context),
        icon: Icon(
          Icons.check_rounded,
          size: iconSize,
          color: AppColors.textPrimary,
        ),
        label: Text(
          l.followed,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.pageBackground,
          side: const BorderSide(color: AppColors.border),
          padding: _compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
              : null,
          minimumSize: _compact ? Size.zero : null,
          tapTargetSize: _compact ? MaterialTapTargetSize.shrinkWrap : null,
          shape: shape,
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onFollow,
      icon: Icon(Icons.person_add_alt_1_rounded, size: iconSize),
      label: Text(
        l.follow,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: _compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
            : null,
        minimumSize: _compact ? Size.zero : null,
        tapTargetSize: _compact ? MaterialTapTargetSize.shrinkWrap : null,
        shape: shape,
      ),
    );
  }
}

class _UnfollowSheet extends StatelessWidget {
  final String title;
  final String body;
  const _UnfollowSheet({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                    child: Column(
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  InkWell(
                    onTap: () => Navigator.pop(context, true),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        l.unfollow,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () => Navigator.pop(context, false),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l.cancel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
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
