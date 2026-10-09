import '../../../core/locale/localized_text.dart';

/// Result of `GET /subscriptions/my-subscriptions/other-profile-status/` —
/// whether the account's OTHER profile type (customer <-> seller) currently
/// has an active pedigree package. Informational only: packages are per
/// profile type, not shared account-wide, so this never grants entitlement
/// on the current profile — it just lets the UI tell the user "you already
/// have a package, but on your other account".
class OtherProfileSubscriptionStatusModel {
  final bool hasActiveElsewhere;
  final String? otherProfileType;
  final String? pedigreeTierName;
  final String? pedigreeTierNameEn;
  final DateTime? expiresAt;

  const OtherProfileSubscriptionStatusModel({
    required this.hasActiveElsewhere,
    this.otherProfileType,
    this.pedigreeTierName,
    this.pedigreeTierNameEn,
    this.expiresAt,
  });

  bool get otherIsSeller => otherProfileType == 'Seller';
  bool get otherIsCustomer => otherProfileType == 'Customer';

  /// `pedigreeTierName` is the canonical Arabic value; `pedigreeTierNameEn`
  /// is an optional English override set from the dashboard.
  String? get localizedPedigreeTierName {
    final ar = pedigreeTierName;
    if (ar == null) return null;
    final en = pedigreeTierNameEn;
    return localizedText(ar: ar, en: (en != null && en.isNotEmpty) ? en : ar);
  }

  factory OtherProfileSubscriptionStatusModel.fromJson(
    Map<String, dynamic> j,
  ) {
    return OtherProfileSubscriptionStatusModel(
      hasActiveElsewhere: j['has_active_elsewhere'] as bool? ?? false,
      otherProfileType: j['other_profile_type'] as String?,
      pedigreeTierName: j['pedigree_tier_name'] as String?,
      pedigreeTierNameEn: j['pedigree_tier_name_en'] as String?,
      expiresAt: j['expires_at'] != null
          ? DateTime.tryParse(j['expires_at'].toString())
          : null,
    );
  }

  static const none = OtherProfileSubscriptionStatusModel(
    hasActiveElsewhere: false,
  );
}
