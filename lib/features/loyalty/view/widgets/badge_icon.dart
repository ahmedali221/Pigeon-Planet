import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../model/badge_icon_assets.dart';

/// Material-icon fallback per badge type, used while the SVG asset loads
/// and for badge types with no matching designer icon yet.
IconData badgeFallbackIcon(String type) => switch (type) {
      'FIRST_ORDER' => Icons.shopping_bag_rounded,
      'POINTS_STARTER' => Icons.stars_rounded,
      'SELLER_STARTER' => Icons.storefront_rounded,
      'WELCOME_BUYER' => Icons.waving_hand_rounded,
      'WELCOME_SELLER' => Icons.store_rounded,
      'FIRST_BIDDER' => Icons.gavel_rounded,
      'LAST_MINUTE_FIGHTER' => Icons.timer_rounded,
      'AUCTION_PURCHASE_CONFIRMED' => Icons.emoji_events_rounded,
      'MARKET_PURCHASE_CONFIRMED' => Icons.shopping_cart_checkout_rounded,
      'REVIEWER_BUYER' => Icons.rate_review_rounded,
      'LOYAL_FOLLOWER' => Icons.favorite_rounded,
      'FIRST_AUCTION_PUBLISHED' => Icons.public_rounded,
      'FIRST_MARKET_ITEM_LISTED' => Icons.add_business_rounded,
      'FIRST_AUCTION_SALE_CONFIRMED' => Icons.sell_rounded,
      'FIRST_MARKET_SALE_CONFIRMED' => Icons.point_of_sale_rounded,
      'TRUSTED_BUYER' => Icons.verified_user_rounded,
      'TRUSTED_SELLER' => Icons.verified_rounded,
      'GOLDEN_WINGS' => Icons.auto_awesome_rounded,
      'VIP_BUYER' => Icons.diamond_rounded,
      'PREMIUM_SELLER' => Icons.workspace_premium_rounded,
      _ => Icons.military_tech_rounded,
    };

/// Renders a badge's designer SVG (resolved via [badgeSvgAssetFor]) inside a
/// fixed [size] x [size] box, falling back to a Material icon when no SVG
/// is available.
///
/// The bundled SVGs are edge-to-edge circular medal art with no internal
/// margin, so they're drawn at ~72% of [size] and centered — otherwise the
/// medal touches the surrounding badge container's ring/border with no
/// breathing room.
class BadgeIcon extends StatelessWidget {
  final String badgeType;
  final String iconUrl;
  final String eligibleProfileType;
  final double size;
  final Color color;
  final bool desaturate;

  const BadgeIcon({
    super.key,
    required this.badgeType,
    required this.iconUrl,
    required this.eligibleProfileType,
    required this.size,
    required this.color,
    this.desaturate = false,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = badgeSvgAssetFor(iconUrl, eligibleProfileType);
    final svgSize = size * 0.72;
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: assetPath != null
            ? SvgPicture.asset(
                assetPath,
                width: svgSize,
                height: svgSize,
                fit: BoxFit.contain,
                colorFilter: desaturate
                    ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                    : null,
                placeholderBuilder: (_) => Icon(
                  badgeFallbackIcon(badgeType),
                  size: size * 0.5,
                  color: color,
                ),
              )
            : Icon(badgeFallbackIcon(badgeType), size: size * 0.5, color: color),
      ),
    );
  }
}
