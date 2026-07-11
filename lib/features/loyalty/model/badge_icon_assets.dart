/// Maps each backend loyalty badge type (see PPW `apps.loyalty.constants.BadgeType`)
/// to its designer-provided SVG icon.
///
/// The backend badge types (`WELCOME_BUYER`, `TRUSTED_SELLER`, `GOLDEN_WINGS`, ...)
/// have no literal name match in the icon set (`Bold`, `Trusted`, `Gold Rating`, ...),
/// so this is a deliberate semantic pairing rather than a name lookup. Badge types
/// with no entry here fall back to a Material icon at the call site. Badges shared
/// between roles (`eligible_profile_type == "any"`) get a single icon used for both.
const String _customerBadgeDir =
    'assets/جميع الاوسمة/دول الاوسمه الخاصه بالمشتري/';
const String _sellerBadgeDir = 'assets/جميع الاوسمة/دول الخاصين بالبائع/';

const Map<String, String> badgeSvgAssets = {
  // Customer badges
  'WELCOME_BUYER': '${_customerBadgeDir}Active.svg',
  'FIRST_ORDER': '${_customerBadgeDir}Successful Shot.svg',
  'FIRST_BIDDER': '${_customerBadgeDir}Bold.svg',
  'LAST_MINUTE_FIGHTER': '${_customerBadgeDir}Perfect Timing.svg',
  'AUCTION_PURCHASE_CONFIRMED': '${_customerBadgeDir}Winner.svg',
  'MARKET_PURCHASE_CONFIRMED': '${_customerBadgeDir}Decisive.svg',
  'REVIEWER_BUYER': '${_customerBadgeDir}Professional Observer.svg',
  'LOYAL_FOLLOWER': '${_customerBadgeDir}Committed.svg',
  'TRUSTED_BUYER': '${_customerBadgeDir}Distinguished.svg',
  'VIP_BUYER': '${_customerBadgeDir}Elite.svg',

  // Seller badges
  'SELLER_STARTER': '${_sellerBadgeDir}Committed.svg',
  'WELCOME_SELLER': '${_sellerBadgeDir}Active.svg',
  'FIRST_AUCTION_PUBLISHED': '${_sellerBadgeDir}Professional Presentation.svg',
  'FIRST_MARKET_ITEM_LISTED': '${_sellerBadgeDir}Accurate Description.svg',
  'FIRST_AUCTION_SALE_CONFIRMED': '${_sellerBadgeDir}Outstanding.svg',
  'FIRST_MARKET_SALE_CONFIRMED': '${_sellerBadgeDir}Smart Pricing.svg',
  'TRUSTED_SELLER': '${_sellerBadgeDir}Trusted.svg',
  'PREMIUM_SELLER': '${_sellerBadgeDir}High Value.svg',

  // Shared badges (eligible_profile_type == "any")
  'POINTS_STARTER': '${_customerBadgeDir}Advanced.svg',
  'GOLDEN_WINGS': '${_customerBadgeDir}Gold Rating.svg',
};

String? badgeSvgAssetFor(String badgeType) => badgeSvgAssets[badgeType];
