import '../../../../core/constants/api_constants.dart';
import '../../../../core/locale/backend_content_localizer.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/network/dio_client.dart';

class PointTransactionModel {
  final int id;
  final int? userId;
  final int? profileId;
  final String transactionType;
  final String _transactionTypeDisplay;
  final int points;
  final int balanceAfter;
  final String _reason;
  final String? sourceType;
  final String? _sourceTypeDisplay;
  final String? sourceId;
  final Map<String, dynamic> metadata;
  final String? reasonAr;
  final String? reasonEn;
  final String created;

  const PointTransactionModel({
    required this.id,
    this.userId,
    this.profileId,
    required this.transactionType,
    required String transactionTypeDisplay,
    required this.points,
    required this.balanceAfter,
    required String reason,
    this.sourceType,
    String? sourceTypeDisplay,
    this.sourceId,
    this.metadata = const {},
    this.reasonAr,
    this.reasonEn,
    required this.created,
  }) : _transactionTypeDisplay = transactionTypeDisplay,
       _reason = reason,
       _sourceTypeDisplay = sourceTypeDisplay;

  String get transactionTypeDisplay => BackendContentLocalizer.transactionType(
    transactionType,
    backendValue: _transactionTypeDisplay,
  );

  String? get sourceTypeDisplay => sourceType == null
      ? _sourceTypeDisplay
      : BackendContentLocalizer.sourceType(
          sourceType!,
          backendValue: _sourceTypeDisplay ?? '',
        );

  String get reason => BackendContentLocalizer.transactionReason(
    backendValue: _reason,
    sourceType: sourceType ?? '',
    transactionType: transactionType,
    metadata: metadata,
    explicitArabic: reasonAr,
    explicitEnglish: reasonEn,
  );

  factory PointTransactionModel.fromJson(Map<String, dynamic> json) {
    return PointTransactionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt(),
      profileId: (json['profile_id'] as num?)?.toInt(),
      transactionType: json['transaction_type'] as String? ?? '',
      transactionTypeDisplay: json['transaction_type_display'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String? ?? '',
      sourceType: json['source_type'] as String?,
      sourceTypeDisplay: json['source_type_display'] as String?,
      sourceId: json['source_id'] as String?,
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const {},
      reasonAr: BackendContentLocalizer.valueForLanguage(json, 'reason', 'ar'),
      reasonEn: BackendContentLocalizer.valueForLanguage(json, 'reason', 'en'),
      created: json['created'] as String? ?? '',
    );
  }
}

class BadgeAwardModel {
  final int id;
  final String badgeType;
  final String _name;
  final String _description;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final bool isActive;
  final String awardedAt;
  final String? expiresAt;
  final String? revokedAt;
  final String iconUrl;
  final String eligibleProfileType;

  const BadgeAwardModel({
    required this.id,
    required this.badgeType,
    required String name,
    required String description,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.isActive,
    required this.awardedAt,
    this.expiresAt,
    this.revokedAt,
    required this.iconUrl,
    required this.eligibleProfileType,
  }) : _name = name,
       _description = description;

  String get name => BackendContentLocalizer.badgeName(
    badgeType: badgeType,
    backendValue: _name,
    explicitArabic: nameAr,
    explicitEnglish: nameEn,
  );

  String get description => BackendContentLocalizer.badgeDescription(
    badgeType: badgeType,
    backendValue: _description,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  factory BadgeAwardModel.fromJson(Map<String, dynamic> json) {
    return BadgeAwardModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      badgeType: json['badge_type'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      nameAr: BackendContentLocalizer.valueForLanguage(json, 'name', 'ar'),
      nameEn: BackendContentLocalizer.valueForLanguage(json, 'name', 'en'),
      descriptionAr: BackendContentLocalizer.valueForLanguage(
        json,
        'description',
        'ar',
      ),
      descriptionEn: BackendContentLocalizer.valueForLanguage(
        json,
        'description',
        'en',
      ),
      isActive: (json['is_active'] as bool?) ?? true,
      awardedAt: json['awarded_at'] as String? ?? '',
      expiresAt: json['expires_at'] as String?,
      revokedAt: json['revoked_at'] as String?,
      iconUrl: json['icon_url'] as String? ?? '',
      eligibleProfileType: json['eligible_profile_type'] as String? ?? '',
    );
  }
}

class BadgeCatalogItem {
  final String badgeType;
  final String _name;
  final String _description;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String criteriaType;
  final String _criteriaTypeDisplay;
  final int? criteriaThreshold;
  final int? pointCost;
  final String iconUrl;
  final String eligibleProfileType;

  const BadgeCatalogItem({
    required this.badgeType,
    required String name,
    required String description,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.criteriaType,
    required String criteriaTypeDisplay,
    required this.criteriaThreshold,
    required this.pointCost,
    required this.iconUrl,
    required this.eligibleProfileType,
  }) : _name = name,
       _description = description,
       _criteriaTypeDisplay = criteriaTypeDisplay;

  String get name => BackendContentLocalizer.badgeName(
    badgeType: badgeType,
    backendValue: _name,
    explicitArabic: nameAr,
    explicitEnglish: nameEn,
  );

  String get description => BackendContentLocalizer.badgeDescription(
    badgeType: badgeType,
    backendValue: _description,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  String get criteriaTypeDisplay => BackendContentLocalizer.criteriaType(
    criteriaType,
    backendValue: _criteriaTypeDisplay,
  );

  // Any active badge with a manager-assigned point_cost can be bought with
  // points, regardless of its criteria_type — an achievement badge can be
  // both earned via its criteria AND purchasable once a price is set.
  bool get isPurchasable => (pointCost ?? 0) > 0;

  factory BadgeCatalogItem.fromJson(Map<String, dynamic> json) =>
      BadgeCatalogItem(
        badgeType: json['badge_type'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        nameAr: BackendContentLocalizer.valueForLanguage(json, 'name', 'ar'),
        nameEn: BackendContentLocalizer.valueForLanguage(json, 'name', 'en'),
        descriptionAr: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'ar',
        ),
        descriptionEn: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'en',
        ),
        criteriaType: json['criteria_type'] as String? ?? '',
        criteriaTypeDisplay: json['criteria_type_display'] as String? ?? '',
        criteriaThreshold: _readCriteriaThreshold(json['criteria_value']),
        pointCost: _readPointCost(json),
        iconUrl: json['icon_url'] as String? ?? '',
        eligibleProfileType: json['eligible_profile_type'] as String? ?? '',
      );

  static int? _readCriteriaThreshold(dynamic value) {
    if (value is num) return value.toInt();
    if (value is Map && value['threshold'] is num) {
      return (value['threshold'] as num).toInt();
    }
    return null;
  }

  static int? _readPointCost(Map<String, dynamic> json) {
    final direct = json['point_cost'];
    if (direct is num) return direct.toInt();
    final cv = json['criteria_value'];
    if (cv is Map && cv['point_cost'] is num) {
      return (cv['point_cost'] as num).toInt();
    }
    return null;
  }
}

class BadgePurchaseRequestModel {
  final int id;
  final String badgeType;
  final String _name;
  final String _description;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String iconUrl;
  final int pointCost;
  final String status;
  final String _statusDisplay;
  final String? buyerNote;
  final String? rejectionReason;
  final String created;

  const BadgePurchaseRequestModel({
    required this.id,
    required this.badgeType,
    required String name,
    required String description,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.iconUrl,
    required this.pointCost,
    required this.status,
    required String statusDisplay,
    this.buyerNote,
    this.rejectionReason,
    required this.created,
  }) : _name = name,
       _description = description,
       _statusDisplay = statusDisplay;

  String get name => BackendContentLocalizer.badgeName(
    badgeType: badgeType,
    backendValue: _name,
    explicitArabic: nameAr,
    explicitEnglish: nameEn,
  );

  String get description => BackendContentLocalizer.badgeDescription(
    badgeType: badgeType,
    backendValue: _description,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  String get statusDisplay => BackendContentLocalizer.requestStatus(
    status,
    backendValue: _statusDisplay,
  );

  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  factory BadgePurchaseRequestModel.fromJson(Map<String, dynamic> json) {
    return BadgePurchaseRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      badgeType: json['badge_type'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      nameAr: BackendContentLocalizer.valueForLanguage(json, 'name', 'ar'),
      nameEn: BackendContentLocalizer.valueForLanguage(json, 'name', 'en'),
      descriptionAr: BackendContentLocalizer.valueForLanguage(
        json,
        'description',
        'ar',
      ),
      descriptionEn: BackendContentLocalizer.valueForLanguage(
        json,
        'description',
        'en',
      ),
      iconUrl: json['icon_url'] as String? ?? '',
      pointCost: (json['point_cost'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      statusDisplay: json['status_display'] as String? ?? '',
      buyerNote: json['buyer_note'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      created: json['created'] as String? ?? '',
    );
  }
}

class PointsEarnRuleModel {
  final int id;
  final String _title;
  final String _description;
  final String titleEn;
  final String descriptionEn;
  final int points;
  final String audience;
  final String iconKey;
  final String colorKey;
  final int displayOrder;

  const PointsEarnRuleModel({
    required this.id,
    required String title,
    required String description,
    this.titleEn = '',
    this.descriptionEn = '',
    required this.points,
    required this.audience,
    required this.iconKey,
    required this.colorKey,
    required this.displayOrder,
  }) : _title = title,
       _description = description;

  String get title => localizedText(
    ar: _title,
    en: titleEn.isNotEmpty ? titleEn : _title,
  );

  String get description => localizedText(
    ar: _description,
    en: descriptionEn.isNotEmpty ? descriptionEn : _description,
  );

  factory PointsEarnRuleModel.fromJson(Map<String, dynamic> json) {
    return PointsEarnRuleModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      descriptionEn: json['description_en'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      audience: json['audience'] as String? ?? 'both',
      iconKey: json['icon_key'] as String? ?? 'star',
      colorKey: json['color_key'] as String? ?? 'primary',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }
}

/// PP Coins prize catalog row — deliberately separate from the Lucky Wheel,
/// no code or data shared with it.
class PointsPrizeModel {
  final int id;
  final String label;
  final String description;
  final String labelEn;
  final String descriptionEn;
  final String prizeType;
  final int pointCost;
  final String targetProfileType;
  final int? quantityTotal;
  final int? remaining;

  const PointsPrizeModel({
    required this.id,
    required this.label,
    required this.description,
    required this.labelEn,
    required this.descriptionEn,
    required this.prizeType,
    required this.pointCost,
    required this.targetProfileType,
    this.quantityTotal,
    this.remaining,
  });

  factory PointsPrizeModel.fromJson(Map<String, dynamic> json) {
    return PointsPrizeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      description: json['description'] as String? ?? '',
      labelEn: json['label_en'] as String? ?? '',
      descriptionEn: json['description_en'] as String? ?? '',
      prizeType: json['prize_type'] as String? ?? '',
      pointCost: (json['point_cost'] as num?)?.toInt() ?? 0,
      targetProfileType: json['target_profile_type'] as String? ?? 'both',
      quantityTotal: (json['quantity_total'] as num?)?.toInt(),
      remaining: (json['remaining'] as num?)?.toInt(),
    );
  }
}

class PointsPrizeGrantModel {
  final int id;
  final int prize;
  final String prizeLabel;
  final String prizeLabelEn;
  final String prizeType;
  final String sourceType;
  final int pointsSpent;

  const PointsPrizeGrantModel({
    required this.id,
    required this.prize,
    required this.prizeLabel,
    required this.prizeLabelEn,
    required this.prizeType,
    required this.sourceType,
    required this.pointsSpent,
  });

  factory PointsPrizeGrantModel.fromJson(Map<String, dynamic> json) {
    return PointsPrizeGrantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      prize: (json['prize'] as num?)?.toInt() ?? 0,
      prizeLabel: json['prize_label'] as String? ?? '',
      prizeLabelEn: json['prize_label_en'] as String? ?? '',
      prizeType: json['prize_type'] as String? ?? '',
      sourceType: json['source_type'] as String? ?? '',
      pointsSpent: (json['points_spent'] as num?)?.toInt() ?? 0,
    );
  }
}

class PointsPrizeRedeemResult {
  final int pointBalance;
  final int pointsSpent;
  final PointsPrizeGrantModel grant;

  const PointsPrizeRedeemResult({
    required this.pointBalance,
    required this.pointsSpent,
    required this.grant,
  });

  factory PointsPrizeRedeemResult.fromJson(Map<String, dynamic> json) {
    return PointsPrizeRedeemResult(
      pointBalance: (json['point_balance'] as num?)?.toInt() ?? 0,
      pointsSpent: (json['points_spent'] as num?)?.toInt() ?? 0,
      grant: PointsPrizeGrantModel.fromJson(
        json['grant'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class LoyaltySnapshot {
  final int? balance;
  final int? loyaltyBalance;
  final int? packageBalance;
  final List<PointTransactionModel> transactions;
  final List<BadgeAwardModel> badges;
  final List<BadgeCatalogItem> catalog;
  final List<BadgePurchaseRequestModel> badgeRequests;
  final List<PointsEarnRuleModel> earnRules;
  final List<PointsPrizeModel> prizes;

  const LoyaltySnapshot({
    required this.balance,
    required this.loyaltyBalance,
    required this.packageBalance,
    required this.transactions,
    required this.badges,
    required this.catalog,
    this.badgeRequests = const [],
    this.earnRules = const [],
    this.prizes = const [],
  });
}

class BuyWithCashbackResult {
  final double cashbackBalance;
  final int pointBalance;
  final int pointsAwarded;

  const BuyWithCashbackResult({
    required this.cashbackBalance,
    required this.pointBalance,
    required this.pointsAwarded,
  });

  factory BuyWithCashbackResult.fromJson(Map<String, dynamic> json) {
    return BuyWithCashbackResult(
      cashbackBalance:
          double.tryParse(json['cashback_balance']?.toString() ?? '0') ?? 0,
      pointBalance: (json['point_balance'] as num?)?.toInt() ?? 0,
      pointsAwarded: (json['points_awarded'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class PointsRemoteDataSource {
  /// Combined visible balance: loyalty bonuses + seller package points.
  Future<int?> fetchBalance();
  Future<int?> fetchLoyaltyBalance();
  Future<int?> fetchPackageBalance();
  Future<List<PointTransactionModel>> fetchTransactions();
  Future<({int count, List<PointTransactionModel> results})>
  fetchTransactionPage(int page);
  Future<List<BadgeAwardModel>> fetchMyBadges({bool includeExpired = false});
  Future<List<BadgeCatalogItem>> fetchBadgeCatalog();
  Future<List<BadgePurchaseRequestModel>> fetchMyBadgePurchaseRequests();
  Future<LoyaltySnapshot> fetchSnapshot({bool includePackageBalance = true});

  /// Manager-editable "how to earn points" catalog, pre-filtered by the
  /// backend to the caller's own audience (customer/seller + "both").
  Future<List<PointsEarnRuleModel>> fetchEarnRules();

  /// PP Coins prize catalog, pre-filtered by the backend to the caller's
  /// own audience and current inventory. Separate flow from the Lucky Wheel.
  Future<List<PointsPrizeModel>> fetchRedeemablePrizes();

  /// Spend points on [prizeId]; [idempotencyKey] prevents duplicate spends.
  Future<PointsPrizeRedeemResult> redeemPrize(
    int prizeId, {
    required String idempotencyKey,
  });

  /// Converts [cashbackAmount] into PP Coins (20 PP per 1 cashback unit).
  /// [idempotencyKey] prevents duplicate conversions.
  Future<BuyWithCashbackResult> buyWithCashback({
    required double cashbackAmount,
    required String idempotencyKey,
  });

  /// Submit a request to spend points on a purchasable badge; points are
  /// held immediately and refunded if a manager rejects the request.
  Future<BadgePurchaseRequestModel> createBadgePurchaseRequest(
    String badgeType, {
    String? buyerNote,
  });
}

class RealPointsRemoteDataSource implements PointsRemoteDataSource {
  final DioClient _dio;

  const RealPointsRemoteDataSource(this._dio);

  @override
  Future<int?> fetchBalance() async {
    final loyalty = await _safe<int?>(fetchLoyaltyBalance, null);
    final package = await _safe<int?>(fetchPackageBalance, null);
    if (loyalty == null && package == null) return null;
    return (loyalty ?? 0) + (package ?? 0);
  }

  @override
  Future<int?> fetchLoyaltyBalance() async {
    final response = await _dio.get(ApiConstants.loyaltyPoints);
    final data = response.data;
    if (data is Map && data['balance'] is num) {
      return (data['balance'] as num).toInt();
    }
    return null;
  }

  @override
  Future<int?> fetchPackageBalance() async {
    try {
      final response = await _dio.get(
        ApiConstants.mySellerPackages,
        queryParameters: {'active': 'true'},
      );
      final data = response.data;
      if (data is Map && data['remaining_points'] is num) {
        return (data['remaining_points'] as num).toInt();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<PointTransactionModel>> fetchTransactions() async {
    final response = await _dio.get(ApiConstants.loyaltyPointsTransactions);
    return _readList(response.data)
        .map(
          (item) =>
              PointTransactionModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<({int count, List<PointTransactionModel> results})>
  fetchTransactionPage(int page) async {
    final response = await _dio.get(
      ApiConstants.loyaltyPointsTransactions,
      queryParameters: {'page': page},
    );
    final data = response.data;
    final count = data is Map ? (data['count'] as num?)?.toInt() ?? 0 : 0;
    final results = _readList(data)
        .map(
          (item) =>
              PointTransactionModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    return (count: count, results: results);
  }

  @override
  Future<List<BadgeAwardModel>> fetchMyBadges({
    bool includeExpired = false,
  }) async {
    final response = await _dio.get(
      ApiConstants.loyaltyMyBadges,
      queryParameters: includeExpired ? {'include_expired': 'true'} : null,
    );
    return _readList(response.data)
        .map((item) => BadgeAwardModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<BadgeCatalogItem>> fetchBadgeCatalog() async {
    final response = await _dio.get(ApiConstants.loyaltyBadges);
    return _readList(response.data)
        .map((item) => BadgeCatalogItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<BadgePurchaseRequestModel>> fetchMyBadgePurchaseRequests() async {
    final response = await _dio.get(ApiConstants.loyaltyBadgeRequests);
    return _readList(response.data)
        .map(
          (item) =>
              BadgePurchaseRequestModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<LoyaltySnapshot> fetchSnapshot({
    bool includePackageBalance = true,
  }) async {
    final results = await Future.wait<dynamic>([
      _safe<int?>(fetchLoyaltyBalance, null),
      includePackageBalance
          ? _safe<int?>(fetchPackageBalance, null)
          : Future<int?>.value(null),
      _safe<List<PointTransactionModel>>(
        fetchTransactions,
        const <PointTransactionModel>[],
      ),
      _safe<List<BadgeAwardModel>>(fetchMyBadges, const <BadgeAwardModel>[]),
      _safe<List<BadgeCatalogItem>>(
        fetchBadgeCatalog,
        const <BadgeCatalogItem>[],
      ),
      _safe<List<BadgePurchaseRequestModel>>(
        fetchMyBadgePurchaseRequests,
        const <BadgePurchaseRequestModel>[],
      ),
      _safe<List<PointsEarnRuleModel>>(
        fetchEarnRules,
        const <PointsEarnRuleModel>[],
      ),
      _safe<List<PointsPrizeModel>>(
        fetchRedeemablePrizes,
        const <PointsPrizeModel>[],
      ),
    ]);
    final loyaltyBalance = results[0] as int?;
    final packageBalance = results[1] as int?;
    return LoyaltySnapshot(
      balance: loyaltyBalance == null && packageBalance == null
          ? null
          : (loyaltyBalance ?? 0) + (packageBalance ?? 0),
      loyaltyBalance: loyaltyBalance,
      packageBalance: packageBalance,
      transactions: results[2] as List<PointTransactionModel>,
      badges: results[3] as List<BadgeAwardModel>,
      catalog: results[4] as List<BadgeCatalogItem>,
      badgeRequests: results[5] as List<BadgePurchaseRequestModel>,
      earnRules: results[6] as List<PointsEarnRuleModel>,
      prizes: results[7] as List<PointsPrizeModel>,
    );
  }

  @override
  Future<List<PointsPrizeModel>> fetchRedeemablePrizes() async {
    final response = await _dio.get(ApiConstants.pointsPrizesRedeemable);
    return _readList(response.data)
        .map((item) => PointsPrizeModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PointsPrizeRedeemResult> redeemPrize(
    int prizeId, {
    required String idempotencyKey,
  }) async {
    final response = await _dio.post(
      ApiConstants.pointsPrizeRedeem(prizeId),
      data: {'idempotency_key': idempotencyKey},
    );
    return PointsPrizeRedeemResult.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<BuyWithCashbackResult> buyWithCashback({
    required double cashbackAmount,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post(
      ApiConstants.loyaltyBuyWithCashback,
      data: {
        'cashback_amount': cashbackAmount.toStringAsFixed(2),
        'idempotency_key': idempotencyKey,
      },
    );
    return BuyWithCashbackResult.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<BadgePurchaseRequestModel> createBadgePurchaseRequest(
    String badgeType, {
    String? buyerNote,
  }) async {
    final response = await _dio.post(
      ApiConstants.loyaltyBadgeRequests,
      data: {
        'badge_type': badgeType,
        if (buyerNote != null && buyerNote.isNotEmpty) 'buyer_note': buyerNote,
      },
    );
    return BadgePurchaseRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<List<PointsEarnRuleModel>> fetchEarnRules() async {
    final response = await _dio.get(ApiConstants.loyaltyPointsEarnRules);
    return _readList(response.data)
        .map(
          (item) => PointsEarnRuleModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<T> _safe<T>(Future<T> Function() request, T fallback) async {
    try {
      return await request();
    } catch (_) {
      return fallback;
    }
  }

  List<dynamic> _readList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['results'] is List) {
      return data['results'] as List<dynamic>;
    }
    return const [];
  }
}
