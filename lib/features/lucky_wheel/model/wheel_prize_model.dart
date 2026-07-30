import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../core/locale/backend_content_localizer.dart';

class WheelPrizeModel extends Equatable {
  final String type;
  final String label;
  final String emoji;
  final Color color;
  final int weight;
  final bool isEnabled;
  final String description;
  final bool showIcon;

  const WheelPrizeModel({
    required this.type,
    required this.label,
    required this.emoji,
    required this.color,
    required this.weight,
    required this.isEnabled,
    required this.description,
    this.showIcon = true,
  });

  factory WheelPrizeModel.fromJson(Map<String, dynamic> json) {
    final hexColor = (json['color'] as String? ?? 'FF6366F1')
        .replaceFirst('#', '')
        .padLeft(8, 'F');
    final prizeType = json['prize_type'] as String? ?? '';
    final pointsAmount = (json['points_amount'] as num?)?.toInt();
    final badgeType = json['badge_type'] as String?;
    return WheelPrizeModel(
      type: prizeType,
      label: BackendContentLocalizer.wheelPrizeLabel(
        prizeType: prizeType,
        backendValue: json['label'] as String? ?? '',
        pointsAmount: pointsAmount,
        badgeType: badgeType,
        explicitArabic: BackendContentLocalizer.valueForLanguage(
          json,
          'label',
          'ar',
        ),
        explicitEnglish: BackendContentLocalizer.valueForLanguage(
          json,
          'label',
          'en',
        ),
      ),
      emoji: json['emoji'] as String? ?? '🎁',
      color: Color(int.parse(hexColor, radix: 16)),
      weight: json['weight'] as int? ?? 10,
      isEnabled: json['is_enabled'] as bool? ?? true,
      description: BackendContentLocalizer.wheelPrizeDescription(
        prizeType: prizeType,
        backendValue: json['description'] as String? ?? '',
        pointsAmount: pointsAmount,
        badgeType: badgeType,
        explicitArabic: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'ar',
        ),
        explicitEnglish: BackendContentLocalizer.valueForLanguage(
          json,
          'description',
          'en',
        ),
      ),
      showIcon: json['show_icon'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
    type,
    label,
    emoji,
    weight,
    isEnabled,
    description,
    showIcon,
  ];
}
