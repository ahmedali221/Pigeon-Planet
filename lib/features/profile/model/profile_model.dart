import 'package:equatable/equatable.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class ProfileModel extends Equatable {
  final int id;
  final String type; // 'Seller' | 'Customer'
  final String? nickname; // seller only
  final String? loftName; // seller and customer
  final String? description; // seller only — public room bio
  final String? username;
  final String? phoneNumber;
  final String? email;
  final String? avatarUrl;
  final String country;
  final String currency;
  final double? cashbackBalance; // customer only
  final double? avgRating; // seller only
  final int? ratingsCount; // seller only
  final bool activated;
  final bool isActive;
  final bool isValid;
  final DateTime? created;
  final String? nationalId;
  final String? address;
  final String? city;
  final String? recodedVoice; // seller only
  final int successfulInvitesCount;
  final int completedOrdersCount;
  final String? sellerLevel; // seller only — e.g. "bronze"
  final String? sellerLevelLabel; // seller only — human-readable
  final String? customerLevel; // customer only
  final String? customerLevelLabel; // customer only
  final double? levelDiscountPercent; // customer only
  final double? levelCashbackPercent; // customer only
  final bool isPrimary; // seller only — the account's original room
  final int activeAuctionsCount; // seller only
  final int activeProductsCount; // seller only
  final int activeBirdsCount; // seller only — market birds + active-auction birds
  final int activeMarketBirdsCount; // seller only — assets.Asset birds
  final int activeAuctionBirdsCount; // seller only — birds in active auction items
  final bool loftNameEditable; // false once the 60-day self-edit window closes
  final int loftNameEditDaysRemaining; // counts down to 0, then locked

  const ProfileModel({
    required this.id,
    required this.type,
    this.nickname,
    this.loftName,
    this.description,
    this.username,
    this.phoneNumber,
    this.email,
    this.avatarUrl,
    required this.country,
    required this.currency,
    this.cashbackBalance,
    this.avgRating,
    this.ratingsCount,
    required this.activated,
    required this.isActive,
    required this.isValid,
    this.created,
    this.nationalId,
    this.address,
    this.city,
    this.recodedVoice,
    this.successfulInvitesCount = 0,
    this.completedOrdersCount = 0,
    this.sellerLevel,
    this.sellerLevelLabel,
    this.customerLevel,
    this.customerLevelLabel,
    this.levelDiscountPercent,
    this.levelCashbackPercent,
    this.isPrimary = false,
    this.activeAuctionsCount = 0,
    this.activeProductsCount = 0,
    this.activeBirdsCount = 0,
    this.activeMarketBirdsCount = 0,
    this.activeAuctionBirdsCount = 0,
    this.loftNameEditable = true,
    this.loftNameEditDaysRemaining = 0,
  });

  bool get isSeller => type == 'Seller';

  /// Mirrors the backend's `get_seller_display_name`: the account's
  /// primary (original) room shows the account username, every additional
  /// room shows its own nickname — so a room switcher/profile view never
  /// shows a name that's just an internal room label for the seller's main
  /// identity.
  String get displayName {
    if (isSeller) {
      if (isPrimary && (username != null && username!.isNotEmpty)) {
        return username!;
      }
      return (nickname != null && nickname!.isNotEmpty)
          ? nickname!
          : localizedText(ar: 'بائع', en: 'Seller');
    }
    return (username != null && username!.isNotEmpty)
        ? username!
        : localizedText(ar: 'مشتري', en: 'Buyer');
  }

  static Map<String, String> get _countryNames => {
    'EG': localizedText(ar: 'مصر', en: 'Egypt'),
    'SA': localizedText(ar: 'السعودية', en: 'Saudi Arabia'),
    'AE': localizedText(ar: 'الإمارات', en: 'The UAE'),
    'KW': localizedText(ar: 'الكويت', en: 'Kuwait'),
    'QA': localizedText(ar: 'قطر', en: 'Qatar'),
    'BH': localizedText(ar: 'البحرين', en: 'Bahrain'),
    'OM': localizedText(ar: 'عُمان', en: 'Oman'),
    'JO': localizedText(ar: 'الأردن', en: 'Jordan'),
    'IQ': localizedText(ar: 'العراق', en: 'Iraq'),
    'LB': localizedText(ar: 'لبنان', en: 'Lebanon'),
    'SY': localizedText(ar: 'سوريا', en: 'Syria'),
    'PS': localizedText(ar: 'فلسطين', en: 'Palestine'),
    'YE': localizedText(ar: 'اليمن', en: 'Yemen'),
    'MA': localizedText(ar: 'المغرب', en: 'Morocco'),
    'TN': localizedText(ar: 'تونس', en: 'Tunisia'),
    'DZ': localizedText(ar: 'الجزائر', en: 'Algeria'),
    'LY': localizedText(ar: 'ليبيا', en: 'Libya'),
    'SD': localizedText(ar: 'السودان', en: 'Sudan'),
    'US': localizedText(ar: 'الولايات المتحدة', en: 'US'),
    'EU': localizedText(ar: 'الاتحاد الأوروبي', en: 'European Union'),
  };

  static const Map<String, String> countryCurrency = {
    'EG': 'EGP',
    'SA': 'SAR',
    'AE': 'AED',
    'KW': 'KWD',
    'QA': 'QAR',
    'BH': 'BHD',
    'OM': 'OMR',
    'JO': 'JOD',
    'IQ': 'USD',
    'LB': 'LBP',
    'SY': 'USD',
    'PS': 'USD',
    'YE': 'YER',
    'MA': 'MAD',
    'TN': 'TND',
    'DZ': 'DZD',
    'LY': 'LYD',
    'SD': 'SDG',
    'US': 'USD',
    'EU': 'EUR',
  };

  static List<String> get countryCodes => _countryNames.keys.toList();

  String get countryName => _countryNames[country] ?? country;

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    id: (json['id'] as int?) ?? 0,
    type: json['type'] as String? ?? 'Customer',
    nickname: json['nickname'] as String?,
    loftName: json['loft_name'] as String?,
    description: json['description'] as String?,
    username: json['username'] as String?,
    phoneNumber: json['phone_number'] as String?,
    email: json['email'] as String?,
    avatarUrl: json['avatar_url'] as String?,
    country: json['country'] as String? ?? '',
    currency: json['currency'] as String? ?? '',
    cashbackBalance: double.tryParse(
      json['cashback_balance']?.toString() ?? '',
    ),
    avgRating: double.tryParse(json['avg_rating']?.toString() ?? ''),
    ratingsCount: json['ratings_count'] as int?,
    activated: json['activated'] as bool? ?? false,
    isActive: json['is_active'] as bool? ?? true,
    isValid: json['is_valid'] as bool? ?? true,
    created: json['created'] != null
        ? DateTime.tryParse(json['created'] as String)
        : null,
    nationalId: json['national_id'] as String?,
    address: json['address'] as String?,
    city: json['city'] as String?,
    recodedVoice: json['recoded_voice'] as String?,
    successfulInvitesCount: (json['successful_invites_count'] as int?) ?? 0,
    completedOrdersCount: (json['completed_orders_count'] as int?) ?? 0,
    sellerLevel: json['seller_level'] as String?,
    sellerLevelLabel: json['seller_level_label'] as String?,
    customerLevel: json['customer_level'] as String?,
    customerLevelLabel: json['customer_level_label'] as String?,
    levelDiscountPercent: double.tryParse(
      json['level_discount_percent']?.toString() ?? '',
    ),
    levelCashbackPercent: double.tryParse(
      json['level_cashback_percent']?.toString() ?? '',
    ),
    isPrimary: json['is_primary'] as bool? ?? false,
    activeAuctionsCount: (json['active_auctions_count'] as int?) ?? 0,
    activeProductsCount: (json['active_products_count'] as int?) ?? 0,
    activeBirdsCount: (json['active_birds_count'] as int?) ?? 0,
    activeMarketBirdsCount: (json['active_market_birds_count'] as int?) ?? 0,
    activeAuctionBirdsCount:
        (json['active_auction_birds_count'] as int?) ?? 0,
    loftNameEditable: json['loft_name_editable'] as bool? ?? true,
    loftNameEditDaysRemaining:
        (json['loft_name_edit_days_remaining'] as int?) ?? 0,
  );

  ProfileModel copyWith({
    String? nickname,
    String? loftName,
    String? description,
    String? avatarUrl,
    String? country,
    String? currency,
    String? nationalId,
    String? address,
    String? city,
    String? phoneNumber,
  }) => ProfileModel(
    id: id,
    type: type,
    nickname: nickname ?? this.nickname,
    loftName: loftName ?? this.loftName,
    description: description ?? this.description,
    username: username,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    email: email,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    country: country ?? this.country,
    currency: currency ?? this.currency,
    cashbackBalance: cashbackBalance,
    avgRating: avgRating,
    ratingsCount: ratingsCount,
    activated: activated,
    isActive: isActive,
    isValid: isValid,
    created: created,
    nationalId: nationalId ?? this.nationalId,
    address: address ?? this.address,
    city: city ?? this.city,
    recodedVoice: recodedVoice,
    successfulInvitesCount: successfulInvitesCount,
    completedOrdersCount: completedOrdersCount,
    sellerLevel: sellerLevel,
    sellerLevelLabel: sellerLevelLabel,
    customerLevel: customerLevel,
    customerLevelLabel: customerLevelLabel,
    levelDiscountPercent: levelDiscountPercent,
    levelCashbackPercent: levelCashbackPercent,
    isPrimary: isPrimary,
    activeAuctionsCount: activeAuctionsCount,
    activeProductsCount: activeProductsCount,
    activeBirdsCount: activeBirdsCount,
    activeMarketBirdsCount: activeMarketBirdsCount,
    activeAuctionBirdsCount: activeAuctionBirdsCount,
    loftNameEditable: loftNameEditable,
    loftNameEditDaysRemaining: loftNameEditDaysRemaining,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    nickname,
    loftName,
    description,
    username,
    phoneNumber,
    email,
    avatarUrl,
    country,
    currency,
    cashbackBalance,
    avgRating,
    ratingsCount,
    activated,
    isActive,
    isValid,
    created,
    nationalId,
    address,
    city,
    recodedVoice,
    successfulInvitesCount,
    completedOrdersCount,
    sellerLevel,
    sellerLevelLabel,
    customerLevel,
    customerLevelLabel,
    levelDiscountPercent,
    levelCashbackPercent,
    isPrimary,
    activeAuctionsCount,
    activeProductsCount,
    activeBirdsCount,
    activeMarketBirdsCount,
    activeAuctionBirdsCount,
    loftNameEditable,
    loftNameEditDaysRemaining,
  ];
}
