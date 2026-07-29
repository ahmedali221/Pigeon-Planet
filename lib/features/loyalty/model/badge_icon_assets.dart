import 'package:pigeon_planet/core/locale/localized_text.dart';
/// Resolves a backend loyalty badge (see PPW `apps.loyalty.constants.BadgeType`
/// / `BadgeDefinition`) to its designer-provided SVG icon.
///
/// The backend is the source of truth: each `BadgeDefinition`/`BadgeAward`
/// carries an `icon_url` that is the bare SVG filename (e.g. `"Elite.svg"`)
/// matching one of the files bundled under the seller/customer badge asset
/// folders below. `eligible_profile_type` picks which folder to look in
/// (`"any"` badges fall back to the customer folder). Badges with no
/// `icon_url` fall back to a Material icon at the call site.
String _customerBadgeDir =
    localizedText(ar: 'assets/Customer Badges/دول الاوسمه الخاصه بالمشتري/', en: 'assets/Customer Badges/Countries of buyer badges/');
String _sellerBadgeDir = localizedText(ar: 'assets/Seller Badges/دول الخاصين بالبائع/', en: 'assets/Seller Badges/Seller Badges/');

String? badgeSvgAssetFor(String iconFileName, String eligibleProfileType) {
  if (iconFileName.isEmpty) return null;
  final dir = eligibleProfileType.toLowerCase() == 'seller'
      ? _sellerBadgeDir
      : _customerBadgeDir;
  return '$dir$iconFileName';
}
