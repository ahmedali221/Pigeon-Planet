class FeedAuctionItemModel {
  final int id;
  final String title;
  final String source; // 'following' | 'discovery'
  final double currentPrice;
  final String currency;
  final String sellerNickname;
  final int? sellerId;
  final String? thumbnailUrl;
  final int? timeRemaining; // seconds until end
  final String status;

  const FeedAuctionItemModel({
    required this.id,
    required this.title,
    required this.source,
    required this.currentPrice,
    required this.currency,
    required this.sellerNickname,
    this.sellerId,
    this.thumbnailUrl,
    this.timeRemaining,
    this.status = 'active',
  });

  factory FeedAuctionItemModel.fromJson(Map<String, dynamic> json) {
    // Backend wraps auction data under 'item'; source is at top level.
    final item = json['item'] as Map<String, dynamic>? ?? json;

    return FeedAuctionItemModel(
      id: item['id'] as int? ?? 0,
      title: item['title'] as String? ?? '',
      source: json['source'] as String? ?? 'discovery',
      currentPrice:
          double.tryParse(item['current_price']?.toString() ?? '') ?? 0.0,
      currency: item['currency'] as String,
      sellerNickname: item['seller_nickname'] as String? ?? '',
      sellerId:
          _readId(item['seller_id']) ??
          _readId(item['seller']) ??
          _readId(item['seller_profile']) ??
          _readId(item['seller_profile_id']) ??
          _readId(item['owner']),
      thumbnailUrl: item['thumbnail_url'] as String?,
      timeRemaining: item['time_remaining'] as int?,
      status: item['status'] as String? ?? 'active',
    );
  }

  static int? _readId(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    if (value is Map<String, dynamic>) {
      return _readId(value['id']) ?? _readId(value['pk']);
    }
    return null;
  }
}

class FeedAuctionResult {
  final List<FeedAuctionItemModel> items;
  final String? nextCursor;

  const FeedAuctionResult({required this.items, this.nextCursor});
}
