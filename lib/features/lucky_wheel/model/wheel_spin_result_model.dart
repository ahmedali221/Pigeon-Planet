import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../core/locale/backend_content_localizer.dart';
import '../../../core/utils/prize_visuals.dart';
import '../../promotions/model/user_promotion_grant_model.dart';

class WheelSpinResultModel extends Equatable {
  final int spinId;
  final int remainingAttempts;
  final Map<String, dynamic> prize;
  final bool awarded;
  final Map<String, dynamic> balances;
  final UserPromotionGrantModel? userPromotionGrant;

  // Winner index within the segments list — resolved by the bloc after spin.
  final int winnerIndex;

  const WheelSpinResultModel({
    required this.spinId,
    required this.remainingAttempts,
    required this.prize,
    required this.awarded,
    required this.balances,
    this.userPromotionGrant,
    required this.winnerIndex,
  });

  factory WheelSpinResultModel.fromJson(
    Map<String, dynamic> json, {
    required int winnerIndex,
  }) {
    final promoJson = json['user_promotion_grant'];
    return WheelSpinResultModel(
      spinId: (json['spin_id'] as num?)?.toInt() ?? 0,
      remainingAttempts: (json['remaining_attempts'] as num?)?.toInt() ?? 0,
      prize: (json['prize'] as Map<String, dynamic>?) ?? const {},
      awarded: json['awarded'] as bool? ?? false,
      balances: (json['balances'] as Map<String, dynamic>?) ?? const {},
      userPromotionGrant: promoJson != null
          ? UserPromotionGrantModel.fromJson(promoJson as Map<String, dynamic>)
          : null,
      winnerIndex: winnerIndex,
    );
  }

  // ── Display helpers derived from the prize snapshot ───────────────────────

  int get prizeId => (prize['id'] as num?)?.toInt() ?? 0;
  String get prizeType => prize['prize_type'] as String? ?? 'no_prize';
  int? get pointsAmount => (prize['points_amount'] as num?)?.toInt();
  String? get badgeType => prize['badge_type'] as String?;
  String get prizeLabel => BackendContentLocalizer.wheelPrizeLabel(
    prizeType: prizeType,
    backendValue: prize['label'] as String? ?? '',
    pointsAmount: pointsAmount,
    badgeType: badgeType,
    explicitArabic: BackendContentLocalizer.valueForLanguage(
      prize,
      'label',
      'ar',
    ),
    explicitEnglish: BackendContentLocalizer.valueForLanguage(
      prize,
      'label',
      'en',
    ),
  );
  String get prizeDescription => BackendContentLocalizer.wheelPrizeDescription(
    prizeType: prizeType,
    backendValue: prize['description'] as String? ?? '',
    pointsAmount: pointsAmount,
    badgeType: badgeType,
    explicitArabic: BackendContentLocalizer.valueForLanguage(
      prize,
      'description',
      'ar',
    ),
    explicitEnglish: BackendContentLocalizer.valueForLanguage(
      prize,
      'description',
      'en',
    ),
  );

  bool get isNoPrize => prizeType == 'no_prize';

  Color get prizeColor => prizeColorFor(prizeType);

  String get prizeEmoji => prizeEmojiFor(prizeType);

  int? get newPointBalance {
    final v = balances['points'];
    if (v is num) return v.toInt();
    return null;
  }

  @override
  List<Object?> get props => [spinId, prizeType, awarded, winnerIndex];
}
