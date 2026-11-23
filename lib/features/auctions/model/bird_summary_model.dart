class BirdSummaryModel {
  final int id;
  final String name;
  final String ringNumber;
  final String gender;
  final String colour;
  final String description;
  final double price;
  final double? approximatePrice;
  final String currency;
  final List<String> imageUrls;
  final String? videoUrl;
  final int? sellerId;
  final String sellerNickname;
  final bool isMarketListed;
  final String? qrPayloadUrl;
  final bool isOwner;

  const BirdSummaryModel({
    required this.id,
    required this.name,
    required this.ringNumber,
    required this.gender,
    required this.colour,
    this.description = '',
    this.price = 0.0,
    this.approximatePrice,
    required this.currency,
    this.imageUrls = const [],
    this.videoUrl,
    this.sellerId,
    this.sellerNickname = '',
    this.isMarketListed = false,
    this.qrPayloadUrl,
    this.isOwner = false,
  });

  String? get thumbnailUrl => imageUrls.isNotEmpty ? imageUrls.first : null;

  factory BirdSummaryModel.fromJson(Map<String, dynamic> json) =>
      BirdSummaryModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        ringNumber: json['ring_number'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        colour: json['colour'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: json['price'] != null
            ? double.tryParse(json['price'].toString()) ?? 0.0
            : 0.0,
        approximatePrice: json['approximate_price'] != null
            ? double.tryParse(json['approximate_price'].toString())
            : null,
        currency: json['currency'] as String,
        imageUrls: (json['media'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .where((m) => (m['media_type'] as String? ?? 'image') == 'image')
            .map((m) => m['media_url'] as String? ?? '')
            .where((url) => url.isNotEmpty)
            .toList(),
        videoUrl: (json['media'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .where((m) => m['media_type'] == 'video')
            .map((m) => m['media_url'] as String? ?? '')
            .where((url) => url.isNotEmpty)
            .firstOrNull,
        sellerId: json['seller_id'] as int? ?? json['owner'] as int?,
        sellerNickname: json['seller_nickname'] as String? ?? '',
        isMarketListed: json['is_market_listed'] as bool? ?? false,
        qrPayloadUrl: json['qr_payload_url'] as String?,
        isOwner: json['is_owner'] as bool? ?? false,
      );
}
