import 'package:pigeon_planet/core/locale/localized_text.dart';
enum PigeonGender {
  male('male', 'ذكر', 'Male'),
  female('female', 'أنثى', 'Female'),
  unspecified('unspecified', 'غير محدد', 'Unspecified');

  const PigeonGender(this.apiValue, this._labelAr, this._labelEn);
  final String apiValue;
  final String _labelAr;
  final String _labelEn;

  String get label => localizedText(ar: _labelAr, en: _labelEn);
}

class PigeonModel {
  final int? id;
  final String? publicId;
  final String? qrPayloadUrl;
  final String ringNumber;
  final String name;
  final String breed;
  final PigeonGender gender;
  final List<String> photoPaths;
  final String? videoPath;
  final List<String> raceResults;
  final String? qrData;
  final String? thumbnailUrl;
  final double price;
  final double? approximatePrice;
  final String description;
  final bool isMarketListed;
  final String status;
  final String? sellerNickname;
  final double? avgRating;
  final int? ratingsCount;
  final DateTime? created;
  final Map<String, String> paymentMethods;

  const PigeonModel({
    this.id,
    this.publicId,
    this.qrPayloadUrl,
    required this.ringNumber,
    this.name = '',
    required this.breed,
    required this.gender,
    this.photoPaths = const [],
    this.videoPath,
    this.raceResults = const [],
    this.qrData,
    this.thumbnailUrl,
    this.price = 0.0,
    this.approximatePrice,
    this.description = '',
    this.isMarketListed = true,
    this.status = 'available',
    this.sellerNickname,
    this.avgRating,
    this.ratingsCount,
    this.created,
    this.paymentMethods = const {},
  });

  factory PigeonModel.fromJson(Map<String, dynamic> json) {
    final rawMedia = (json['media'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList()
      ..sort((a, b) {
        final aOrder = a['order'] as int? ?? 0;
        final bOrder = b['order'] as int? ?? 0;
        return aOrder.compareTo(bOrder);
      });

    final imageMedia = rawMedia
        .where((m) => (m['media_type'] as String? ?? 'image') == 'image')
        .toList();
    final videoMedia = rawMedia
        .where((m) => m['media_type'] == 'video')
        .firstOrNull;

    final primaryImage = imageMedia
            .where((m) => m['is_primary'] == true)
            .firstOrNull ??
        (imageMedia.isNotEmpty ? imageMedia.first : null);

    final thumbnailUrl = primaryImage?['media_url'] as String?;
    final photoPaths = imageMedia
        .map((m) => m['media_url'] as String? ?? '')
        .where((u) => u.isNotEmpty)
        .toList();
    final videoPath = videoMedia?['media_url'] as String?;

    final sellerNode = json['seller'];
    final sellerNickname = sellerNode is Map<String, dynamic>
        ? sellerNode['nickname'] as String?
        : json['seller_nickname'] as String? ?? json['owner_nickname'] as String?;

    return PigeonModel(
      id: json['id'] as int?,
      publicId: json['public_id'] as String?,
      qrPayloadUrl: json['qr_payload_url'] as String?,
      ringNumber: json['ring_number'] as String? ?? '',
      name: json['name'] as String? ?? json['title'] as String? ?? '',
      breed: json['colour'] as String? ?? '',
      gender: _parseGender(json['gender'] as String?),
      thumbnailUrl: thumbnailUrl,
      photoPaths: photoPaths,
      videoPath: (videoPath?.isNotEmpty ?? false) ? videoPath : null,
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      approximatePrice: json['approximate_price'] != null
          ? double.tryParse(json['approximate_price'].toString())
          : null,
      description: json['description'] as String? ?? '',
      isMarketListed: json['is_market_listed'] as bool? ?? true,
      status: json['status'] as String? ?? 'available',
      sellerNickname: sellerNickname,
      avgRating: double.tryParse((json['rating'] ?? json['avg_rating'])?.toString() ?? ''),
      ratingsCount: json['review_count'] as int? ?? json['ratings_count'] as int?,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'] as String)
          : null,
      paymentMethods: (json['payment_methods'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
    );
  }

  static PigeonGender _parseGender(String? value) {
    switch (value) {
      case 'female':
        return PigeonGender.female;
      case 'unspecified':
        return PigeonGender.unspecified;
      default:
        return PigeonGender.male;
    }
  }

  PigeonModel copyWith({
    int? id,
    String? publicId,
    String? qrPayloadUrl,
    String? ringNumber,
    String? name,
    String? breed,
    PigeonGender? gender,
    List<String>? photoPaths,
    String? videoPath,
    List<String>? raceResults,
    String? qrData,
    String? thumbnailUrl,
    double? price,
    double? approximatePrice,
    String? description,
    bool? isMarketListed,
    String? status,
    String? sellerNickname,
    double? avgRating,
    int? ratingsCount,
    DateTime? created,
    Map<String, String>? paymentMethods,
  }) =>
      PigeonModel(
        id: id ?? this.id,
        publicId: publicId ?? this.publicId,
        qrPayloadUrl: qrPayloadUrl ?? this.qrPayloadUrl,
        ringNumber: ringNumber ?? this.ringNumber,
        name: name ?? this.name,
        breed: breed ?? this.breed,
        gender: gender ?? this.gender,
        photoPaths: photoPaths ?? this.photoPaths,
        videoPath: videoPath ?? this.videoPath,
        raceResults: raceResults ?? this.raceResults,
        qrData: qrData ?? this.qrData,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        price: price ?? this.price,
        approximatePrice: approximatePrice ?? this.approximatePrice,
        description: description ?? this.description,
        isMarketListed: isMarketListed ?? this.isMarketListed,
        status: status ?? this.status,
        sellerNickname: sellerNickname ?? this.sellerNickname,
        avgRating: avgRating ?? this.avgRating,
        ratingsCount: ratingsCount ?? this.ratingsCount,
        created: created ?? this.created,
        paymentMethods: paymentMethods ?? this.paymentMethods,
      );
}
