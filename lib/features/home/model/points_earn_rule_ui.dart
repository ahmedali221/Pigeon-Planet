import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'datasources/points_remote_datasource.dart';

/// UI presentation for a [PointsEarnRuleModel] fetched from the backend —
/// maps its closed-vocabulary icon_key/color_key onto local Flutter
/// constants. See PointsEarnIconKey/PointsEarnColorKey on the backend
/// (apps/loyalty/models.py) for the source vocabulary.
class PointsEarnEntry {
  final IconData icon;
  final Color color;
  final Color colorBg;
  final String title;
  final String subtitle;
  final int points;

  const PointsEarnEntry({
    required this.icon,
    required this.color,
    required this.colorBg,
    required this.title,
    required this.subtitle,
    required this.points,
  });

  factory PointsEarnEntry.fromRule(PointsEarnRuleModel rule) {
    return PointsEarnEntry(
      icon: _iconFor(rule.iconKey),
      color: _colorFor(rule.colorKey),
      colorBg: _colorBgFor(rule.colorKey),
      title: rule.title,
      subtitle: rule.description,
      points: rule.points,
    );
  }
}

List<PointsEarnEntry> pointsEarnEntriesFromRules(
  List<PointsEarnRuleModel> rules,
) => rules.map(PointsEarnEntry.fromRule).toList();

IconData _iconFor(String key) {
  switch (key) {
    case 'shopping_bag':
      return Icons.shopping_bag_rounded;
    case 'bolt':
      return Icons.bolt_rounded;
    case 'person_add':
      return Icons.person_add_rounded;
    case 'share':
      return Icons.share_rounded;
    case 'login':
      return Icons.login_rounded;
    case 'gavel':
      return Icons.gavel_rounded;
    case 'badge':
      return Icons.badge_rounded;
    case 'receipt':
      return Icons.receipt_long_rounded;
    case 'storefront':
      return Icons.storefront_rounded;
    case 'star':
    default:
      return Icons.star_rounded;
  }
}

Color _colorFor(String key) {
  switch (key) {
    case 'orange':
      return AppColors.orange;
    case 'purple':
      return AppColors.purple;
    case 'blue':
      return AppColors.blue;
    case 'text_secondary':
      return AppColors.textSecondary;
    case 'primary':
    default:
      return AppColors.primary;
  }
}

Color _colorBgFor(String key) {
  switch (key) {
    case 'orange':
      return AppColors.orangeLight;
    case 'purple':
      return AppColors.purpleLight;
    case 'blue':
      return AppColors.blueLight;
    case 'text_secondary':
      return AppColors.inputBg;
    case 'primary':
    default:
      return AppColors.primaryLight;
  }
}
