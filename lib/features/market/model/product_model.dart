class ProductModel {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String currency;
  final int count;
  final String? thumbnailUrl;
  // Every photo of the listing, primary first — used by the full-screen viewer.
  final List<String> imageUrls;
  final double rating;
  final int reviewCount;
  final bool isFavorite;
  final String status; // available | sold | inactive

  // Legacy fields kept so mock data still compiles without changes
  final List<String> benefits;
  final bool isBestSeller;
  final int seed;

  // Feed source ('following' | 'discovery' | null for category fetches)
  final String? source;

  // Bird-specific fields (null/empty for non-bird products)
  final String ringNumber;
  final String gender;
  final String colour;

  final String? sellerNickname;
  final String? saleChannel;
  final bool isOwner;
  final Map<String, String> paymentMethods;

  bool get isAvailable => status == 'available';
  bool get isSold => status == 'sold';
  bool get isInactive => status == 'inactive';
  bool get isPlatformProduct => saleChannel?.toUpperCase() == 'PLATFORM';

  /// Whether there's a seller identity to show at all (platform store, or a
  /// named seller). The actual display string is resolved by the view layer
  /// via [AppLocalizations] so the "Pigeon Planet Store" label reacts to an
  /// in-app language switch — see call sites in product_detail_page.dart and
  /// buy_now_page.dart.
  bool get hasDisplayableSeller =>
      isPlatformProduct || (sellerNickname?.isNotEmpty ?? false);

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.count = 0,
    this.thumbnailUrl,
    this.imageUrls = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFavorite = false,
    this.status = 'available',
    this.benefits = const [],
    this.isBestSeller = false,
    this.seed = 0,
    this.source,
    this.ringNumber = '',
    this.gender = '',
    this.colour = '',
    this.sellerNickname,
    this.saleChannel,
    this.isOwner = false,
    this.paymentMethods = const {},
  });

  factory ProductModel.fromJson(Map<String, dynamic> json, String categoryId) {
    final id = json['id']?.toString() ?? '';
    final price = double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;

    // Extract thumbnail from media array
    final imagesList = (json['media'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .where((m) => (m['media_type'] as String? ?? 'image') == 'image')
        .toList();
    final primary = imagesList
        .where((e) => e['is_primary'] == true)
        .firstOrNull;
    final thumbUrl =
        (primary ??
                (imagesList.isNotEmpty ? imagesList.first : null))?['media_url']
            as String?;
    final orderedImages = <Map<String, dynamic>>[
      ?primary,
      ...imagesList.where((e) => !identical(e, primary)),
    ];
    final imageUrls = orderedImages
        .map((e) => e['media_url'] as String?)
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toList();

    // seller_nickname: direct field on non-bird assets, nested on birds.
    // Fallback fields cover the remaining asset serializers, so buyers can
    // always identify the product owner when that data is available.
    final sellerNode = json['seller'];
    final sellerNickname = sellerNode is Map<String, dynamic>
        ? (sellerNode['nickname'] as String? ??
            sellerNode['username'] as String? ??
            sellerNode['loft_name'] as String?)
        : (json['seller_nickname'] as String? ??
            json['owner_nickname'] as String?);

    return ProductModel(
      id: id,
      categoryId: categoryId,
      // Non-bird products return 'title'; birds return both 'title' and 'name'
      name: json['title'] as String? ?? json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: price,
      currency: json['currency'] as String,
      count: json['count'] as int? ?? 0,
      thumbnailUrl: thumbUrl,
      imageUrls: imageUrls,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      isFavorite: json['is_favorited'] as bool? ?? false,
      status: json['status'] as String? ?? 'available',
      seed: int.tryParse(id) ?? 0,
      source: json['source'] as String?,
      ringNumber: json['ring_number'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      colour: json['colour'] as String? ?? '',
      sellerNickname: sellerNickname,
      saleChannel: json['sale_channel'] as String?,
      isOwner: json['is_owner'] as bool? ?? false,
      paymentMethods: (json['payment_methods'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
    );
  }

  ProductModel copyWith({
    bool? isFavorite,
    double? price,
    String? status,
    String? sellerNickname,
    String? saleChannel,
  }) => ProductModel(
    id: id,
    categoryId: categoryId,
    name: name,
    description: description,
    price: price ?? this.price,
    currency: currency,
    count: count,
    thumbnailUrl: thumbnailUrl,
    imageUrls: imageUrls,
    rating: rating,
    reviewCount: reviewCount,
    isFavorite: isFavorite ?? this.isFavorite,
    status: status ?? this.status,
    benefits: benefits,
    isBestSeller: isBestSeller,
    seed: seed,
    source: source,
    ringNumber: ringNumber,
    gender: gender,
    colour: colour,
    sellerNickname: sellerNickname ?? this.sellerNickname,
    saleChannel: saleChannel ?? this.saleChannel,
    isOwner: isOwner,
    paymentMethods: paymentMethods,
  );
}
