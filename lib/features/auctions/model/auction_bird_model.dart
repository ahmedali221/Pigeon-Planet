import '../../../core/locale/localized_text.dart';

class AuctionBirdRaceRecordModel {
  final int? id;
  final String raceName;
  final DateTime raceDate;
  final double? distanceKm;
  final int rank;

  const AuctionBirdRaceRecordModel({
    this.id,
    required this.raceName,
    required this.raceDate,
    this.distanceKm,
    required this.rank,
  });

  factory AuctionBirdRaceRecordModel.fromJson(Map<String, dynamic> json) {
    return AuctionBirdRaceRecordModel(
      id: json['id'] as int?,
      raceName: json['race_name'] as String? ?? '',
      raceDate: DateTime.parse(json['race_date'] as String),
      distanceKm: json['distance_km'] != null
          ? double.tryParse(json['distance_km'].toString())
          : null,
      rank: json['rank'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'race_name': raceName,
    'race_date':
        '${raceDate.year.toString().padLeft(4, '0')}-${raceDate.month.toString().padLeft(2, '0')}-${raceDate.day.toString().padLeft(2, '0')}',
    if (distanceKm != null) 'distance_km': distanceKm,
    'rank': rank,
  };
}

class AuctionBirdParentModel {
  final int id;
  final String name;
  final String ringNumber;
  final String? photo;

  const AuctionBirdParentModel({
    required this.id,
    required this.name,
    required this.ringNumber,
    this.photo,
  });

  String get label => ringNumber.isNotEmpty ? ringNumber : name;

  factory AuctionBirdParentModel.fromJson(Map<String, dynamic> json) {
    return AuctionBirdParentModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      ringNumber: json['ring_number'] as String? ?? '',
      photo: (json['photo'] as String?)?.trim().isEmpty ?? true
          ? null
          : json['photo'] as String,
    );
  }
}

class AuctionBirdModel {
  final int id;
  final String name;
  final String ringNumber;
  final String gender;
  final String colour;
  final String breed;
  final String notes;
  final String classification;
  final String? approximatePrice;
  final List<AuctionBirdRaceRecordModel> raceRecords;
  final List<String> mediaUrls;
  final String? videoUrl;
  final DateTime? birthDate;
  final AuctionBirdParentModel? father;
  final AuctionBirdParentModel? mother;

  const AuctionBirdModel({
    required this.id,
    required this.name,
    required this.ringNumber,
    required this.gender,
    required this.colour,
    required this.breed,
    required this.notes,
    this.classification = '',
    this.approximatePrice,
    this.raceRecords = const [],
    required this.mediaUrls,
    this.videoUrl,
    this.birthDate,
    this.father,
    this.mother,
  });

  /// Age computed from [birthDate] as whole years, falling back to months
  /// for squabs under a year old — null when no birth date was recorded.
  String? get ageLabel {
    final date = birthDate;
    if (date == null) return null;
    final now = DateTime.now();
    int months = (now.year - date.year) * 12 + (now.month - date.month);
    if (now.day < date.day) months -= 1;
    if (months < 0) months = 0;
    if (months < 12) {
      return '$months ${localizedText(ar: 'شهر', en: 'mo')}';
    }
    final years = months ~/ 12;
    return '$years ${localizedText(ar: 'سنة', en: 'yr')}';
  }

  String? get thumbnailUrl => mediaUrls.isNotEmpty ? mediaUrls.first : null;

  factory AuctionBirdModel.fromJson(Map<String, dynamic> json) {
    final rawUrls = json['media_urls'];
    final List<String> urls = rawUrls is List
        ? rawUrls
              .map((e) => e.toString())
              .where((url) => url.isNotEmpty)
              .toList()
        : [];
    final rawMedia = json['media'];
    if (rawMedia is List) {
      for (final entry in rawMedia) {
        if (entry is! Map<String, dynamic>) continue;
        final type = entry['media_type'] as String? ?? 'image';
        final url = entry['media_url']?.toString() ?? '';
        if (type == 'image' && url.isNotEmpty && !urls.contains(url)) {
          urls.add(url);
        }
      }
    }
    String? videoUrl = (json['video_url'] as String?)?.trim();
    if ((videoUrl == null || videoUrl.isEmpty) && rawMedia is List) {
      for (final entry in rawMedia) {
        if (entry is! Map<String, dynamic>) continue;
        if (entry['media_type'] != 'video') continue;
        final url = entry['media_url']?.toString().trim() ?? '';
        if (url.isNotEmpty) {
          videoUrl = url;
          break;
        }
      }
    }
    if (videoUrl != null && videoUrl.isEmpty) videoUrl = null;
    final rawRecords = json['race_records'];
    final List<AuctionBirdRaceRecordModel> records = rawRecords is List
        ? rawRecords
              .map(
                (e) => AuctionBirdRaceRecordModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList()
        : [];
    final rawBirthDate = json['birth_date'] as String?;
    final rawFather = json['father'];
    final rawMother = json['mother'];
    return AuctionBirdModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      ringNumber: json['ring_number'] as String? ?? '',
      gender: json['gender'] as String? ?? 'unspecified',
      colour: json['colour'] as String? ?? '',
      breed: json['breed'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      classification: json['classification'] as String? ?? '',
      approximatePrice: json['approximate_price'] as String?,
      raceRecords: records,
      mediaUrls: urls,
      videoUrl: videoUrl,
      birthDate: rawBirthDate == null || rawBirthDate.isEmpty
          ? null
          : DateTime.tryParse(rawBirthDate),
      father: rawFather is Map<String, dynamic>
          ? AuctionBirdParentModel.fromJson(rawFather)
          : null,
      mother: rawMother is Map<String, dynamic>
          ? AuctionBirdParentModel.fromJson(rawMother)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'ring_number': ringNumber,
    'gender': gender,
    'colour': colour,
    'breed': breed,
    'notes': notes,
    if (classification.isNotEmpty) 'classification': classification,
    if (approximatePrice != null && approximatePrice!.isNotEmpty)
      'approximate_price': approximatePrice,
    'media_urls': mediaUrls,
    if (videoUrl != null && videoUrl!.isNotEmpty) 'video_url': videoUrl,
  };
}
