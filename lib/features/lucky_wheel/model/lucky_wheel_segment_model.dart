import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../core/locale/backend_content_localizer.dart';

class LuckyWheelSegmentModel extends Equatable {
  final int id;
  final String _label;
  final String _description;
  final String? labelAr;
  final String? labelEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String prizeType;
  final int weight;
  final int? pointsAmount;
  final String? badgeType;
  final String? icon;
  final Map<String, dynamic> metadata;

  const LuckyWheelSegmentModel({
    required this.id,
    required String label,
    required String description,
    this.labelAr,
    this.labelEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.prizeType,
    this.weight = 1,
    this.pointsAmount,
    this.badgeType,
    this.icon,
    this.metadata = const {},
  }) : _label = label,
       _description = description;

  String get label => BackendContentLocalizer.wheelPrizeLabel(
    prizeType: prizeType,
    backendValue: _label,
    pointsAmount: pointsAmount,
    badgeType: badgeType,
    explicitArabic: labelAr,
    explicitEnglish: labelEn,
  );

  String get description => BackendContentLocalizer.wheelPrizeDescription(
    prizeType: prizeType,
    backendValue: _description,
    pointsAmount: pointsAmount,
    badgeType: badgeType,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  factory LuckyWheelSegmentModel.fromJson(Map<String, dynamic> json) {
    final metadata = (json['metadata'] as Map<String, dynamic>?) ?? const {};
    return LuckyWheelSegmentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      description: json['description'] as String? ?? '',
      labelAr: BackendContentLocalizer.valueForLanguage(json, 'label', 'ar'),
      labelEn: BackendContentLocalizer.valueForLanguage(json, 'label', 'en'),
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
      prizeType: json['prize_type'] as String? ?? 'no_prize',
      weight: (json['weight'] as num?)?.toInt() ?? 1,
      pointsAmount: (json['points_amount'] as num?)?.toInt(),
      badgeType: json['badge_type'] as String?,
      icon:
          (json['icon'] as String?) ??
          (json['emoji'] as String?) ??
          (metadata['icon'] as String?) ??
          (metadata['emoji'] as String?),
      metadata: metadata,
    );
  }

  Color get color => switch (prizeType) {
    'pp_coins' => const Color(0xFFF59E0B),
    'discount_offer' => const Color(0xFFEC4899),
    'cashback_offer' => const Color(0xFF14B8A6),
    'badge' => const Color(0xFF8B5CF6),
    'free_pedigree_upload' => const Color(0xFF0EA5E9),
    'free_pedigree_scan' => const Color(0xFF14B8A6),
    'free_auction' => const Color(0xFFEF4444),
    'no_prize' => const Color(0xFF22C55E),
    _ => const Color(0xFF6366F1),
  };

  String get emoji =>
      icon ??
      switch (prizeType) {
        'pp_coins' => '🌕',
        'discount_offer' => '✂️',
        'cashback_offer' => '💰',
        'badge' => '🏅',
        'free_pedigree_upload' => '📜',
        'free_pedigree_scan' => '📷',
        'free_auction' => '🔨',
        'no_prize' => '🍀',
        _ => '🎁',
      };

  @override
  List<Object?> get props => [
    id,
    _label,
    _description,
    labelAr,
    labelEn,
    descriptionAr,
    descriptionEn,
    prizeType,
    weight,
    pointsAmount,
    badgeType,
    icon,
    metadata,
  ];
}
