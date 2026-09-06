import '../../../core/locale/backend_content_localizer.dart';
import '../../promotions/model/user_promotion_grant_model.dart';

class LuckyWheelSpinHistoryModel {
  final int id;
  final String status;
  final Map<String, dynamic> prizeSnapshot;
  final String? prizeLabelResolved;
  final String? prizeDescriptionResolved;
  final Map<String, dynamic>? rewardDetail;
  final String? awardedAt;
  final String created;

  LuckyWheelSpinHistoryModel({
    required this.id,
    required this.status,
    required this.prizeSnapshot,
    this.prizeLabelResolved,
    this.prizeDescriptionResolved,
    this.rewardDetail,
    this.awardedAt,
    required this.created,
  });

  factory LuckyWheelSpinHistoryModel.fromJson(Map<String, dynamic> json) {
    return LuckyWheelSpinHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      prizeSnapshot: (json['prize_snapshot'] as Map<String, dynamic>?) ?? {},
      prizeLabelResolved: json['prize_label'] as String?,
      prizeDescriptionResolved: json['prize_description'] as String?,
      rewardDetail: json['reward_detail'] as Map<String, dynamic>?,
      awardedAt: json['awarded_at'] as String?,
      created: json['created'] as String? ?? '',
    );
  }

  String get prizeType => prizeSnapshot['prize_type'] as String? ?? 'no_prize';

  /// Backend already resolves this to the caller's Accept-Language when
  /// present; only fall back to client-side guessing for older cached data.
  String get prizeLabel {
    if (prizeLabelResolved != null && prizeLabelResolved!.isNotEmpty) {
      return prizeLabelResolved!;
    }
    return BackendContentLocalizer.wheelPrizeLabel(
      prizeType: prizeType,
      backendValue: prizeSnapshot['label'] as String? ?? '',
      pointsAmount: (prizeSnapshot['points_amount'] as num?)?.toInt(),
      badgeType: prizeSnapshot['badge_type'] as String?,
      explicitArabic: prizeSnapshot['label'] as String?,
      explicitEnglish: prizeSnapshot['label_en'] as String?,
    );
  }

  String get prizeDescription {
    if (prizeDescriptionResolved != null && prizeDescriptionResolved!.isNotEmpty) {
      return prizeDescriptionResolved!;
    }
    return BackendContentLocalizer.wheelPrizeDescription(
      prizeType: prizeType,
      backendValue: prizeSnapshot['description'] as String? ?? '',
      pointsAmount: (prizeSnapshot['points_amount'] as num?)?.toInt(),
      badgeType: prizeSnapshot['badge_type'] as String?,
      explicitArabic: prizeSnapshot['description'] as String?,
      explicitEnglish: prizeSnapshot['description_en'] as String?,
    );
  }

  bool get wasAwarded => awardedAt != null;

  String get emoji => switch (prizeType) {
    'pp_coins' => '🌕',
    'discount_offer' => '✂️',
    'cashback_offer' => '💰',
    'badge' => '🏅',
    'free_pedigree_upload' => '📜',
    'free_pedigree_scan' => '📷',
    'no_prize' => '🍀',
    _ => '🎁',
  };

  DateTime get createdAt =>
      DateTime.tryParse(created) ?? DateTime.fromMillisecondsSinceEpoch(0);

  String? get rewardKind => rewardDetail?['kind'] as String?;

  UserPromotionGrantModel? get promotionGrant {
    final data = rewardDetail?['promotion_grant'];
    if (data is Map<String, dynamic>) {
      return UserPromotionGrantModel.fromJson(data);
    }
    return null;
  }

  String? get pedigreeCreditStatus => rewardKind == 'pedigree_credit'
      ? (rewardDetail?['status'] as String?)
      : null;

  String? get auctionCreditStatus => rewardKind == 'auction_credit'
      ? (rewardDetail?['status'] as String?)
      : null;
}
