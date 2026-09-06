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
  final DateTime? expiresAt;

  const OtherProfileSubscriptionStatusModel({
    required this.hasActiveElsewhere,
    this.otherProfileType,
    this.pedigreeTierName,
    this.expiresAt,
  });

  bool get otherIsSeller => otherProfileType == 'Seller';
  bool get otherIsCustomer => otherProfileType == 'Customer';

  factory OtherProfileSubscriptionStatusModel.fromJson(
    Map<String, dynamic> j,
  ) {
    return OtherProfileSubscriptionStatusModel(
      hasActiveElsewhere: j['has_active_elsewhere'] as bool? ?? false,
      otherProfileType: j['other_profile_type'] as String?,
      pedigreeTierName: j['pedigree_tier_name'] as String?,
      expiresAt: j['expires_at'] != null
          ? DateTime.tryParse(j['expires_at'].toString())
          : null,
    );
  }

  static const none = OtherProfileSubscriptionStatusModel(
    hasActiveElsewhere: false,
  );
}
