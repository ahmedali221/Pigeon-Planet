class FavoriteModel {
  final int id;
  final int? assetId;
  final int? auctionItemId;
  final String targetType;
  final String? title;
  final String? imageUrl;
  final num? price;
  final String? currency;
  final String? status;

  const FavoriteModel({
    required this.id,
    this.assetId,
    this.auctionItemId,
    required this.targetType,
    this.title,
    this.imageUrl,
    this.price,
    this.currency,
    this.status,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'] as int,
      assetId: json['asset_id'] as int?,
      auctionItemId: json['auction_item_id'] as int?,
      targetType: json['target_type'] as String? ?? 'asset',
      title: json['title'] as String?,
      imageUrl: json['image_url'] as String?,
      price: json['price'] as num?,
      currency: json['currency'] as String?,
      status: json['status'] as String?,
    );
  }
}
