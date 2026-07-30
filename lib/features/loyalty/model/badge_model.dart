import 'package:equatable/equatable.dart';

import '../../../core/locale/backend_content_localizer.dart';

class BadgeModel extends Equatable {
  final int id;
  final String key;
  final String _name;
  final String _description;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? iconUrl;
  final String awardedAt;

  const BadgeModel({
    required this.id,
    required this.key,
    required String name,
    required String description,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.iconUrl,
    required this.awardedAt,
  }) : _name = name,
       _description = description;

  String get name => BackendContentLocalizer.badgeName(
    badgeType: key,
    backendValue: _name,
    explicitArabic: nameAr,
    explicitEnglish: nameEn,
  );

  String get description => BackendContentLocalizer.badgeDescription(
    badgeType: key,
    backendValue: _description,
    explicitArabic: descriptionAr,
    explicitEnglish: descriptionEn,
  );

  factory BadgeModel.fromJson(Map<String, dynamic> j) {
    final badge = j['badge'] as Map<String, dynamic>? ?? j;
    return BadgeModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      key: badge['badge_type'] as String? ?? badge['key'] as String? ?? '',
      name: badge['name'] as String? ?? '',
      description: badge['description'] as String? ?? '',
      nameAr: BackendContentLocalizer.valueForLanguage(badge, 'name', 'ar'),
      nameEn: BackendContentLocalizer.valueForLanguage(badge, 'name', 'en'),
      descriptionAr: BackendContentLocalizer.valueForLanguage(
        badge,
        'description',
        'ar',
      ),
      descriptionEn: BackendContentLocalizer.valueForLanguage(
        badge,
        'description',
        'en',
      ),
      iconUrl: badge['icon_url'] as String?,
      awardedAt: j['awarded_at'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    id,
    key,
    _name,
    _description,
    nameAr,
    nameEn,
    descriptionAr,
    descriptionEn,
    iconUrl,
    awardedAt,
  ];
}
