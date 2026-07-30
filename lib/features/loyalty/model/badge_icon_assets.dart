/// Resolves a backend loyalty badge (see PPW `apps.loyalty.constants.BadgeType`
/// / `BadgeDefinition`) to its designer-provided SVG icon.
///
/// The backend is the source of truth: each `BadgeDefinition`/`BadgeAward`
/// carries an `icon_url` that is the bare SVG filename (e.g. `"Elite.svg"`)
/// matching one of the files bundled under the seller/customer badge asset
/// folders below. `eligible_profile_type` picks which folder to look in
/// (`"any"` badges fall back to the customer folder). Badges with no
/// `icon_url` fall back to a Material icon at the call site.
const String _customerBadgeDir =
    'assets/Customer Badges/دول الاوسمه الخاصه بالمشتري/';
const String _sellerBadgeDir = 'assets/Seller Badges/دول الخاصين بالبائع/';

String? badgeSvgAssetFor(String iconFileName, String eligibleProfileType) {
  if (iconFileName.isEmpty) return null;
  final dir = eligibleProfileType.toLowerCase() == 'seller'
      ? _sellerBadgeDir
      : _customerBadgeDir;
  return '$dir$iconFileName';
}
