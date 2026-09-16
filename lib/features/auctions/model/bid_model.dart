/// Per-bid payment-mode choice on a conditional-enabled auction: 'instant'
/// (48h full payment if it wins) or 'conditional' (deposit then balance).
/// Always 'instant' on non-conditional auctions — nothing to choose there.
class BidMode {
  static const instant = 'instant';
  static const conditional = 'conditional';
}

class BidModel {
  final int id;
  final int? bidder;
  final String? bidderUsername;
  final String? bidderPhone;
  /// Null means the server masked this row's amount — an anonymized (not
  /// mine) row on an active silent auction, per BidSerializer.
  final double? amount;
  final String currency;
  final String bidMode;
  final DateTime created;
  /// Null means the server intentionally withheld the result (active silent
  /// auction). It is not equivalent to losing.
  final bool? isWinningBid;
  final int? itemId;
  final String? auctionTitle;
  /// True when this row is the requesting bidder's own bid — safe to trust
  /// even in anonymized lists (`bidder`/`bidderUsername` null for
  /// non-owners), since the backend only sets it for the caller's own rows.
  final bool isMine;

  const BidModel({
    required this.id,
    this.bidder,
    this.bidderUsername,
    this.bidderPhone,
    this.amount,
    required this.currency,
    this.bidMode = BidMode.instant,
    required this.created,
    required this.isWinningBid,
    this.itemId,
    this.auctionTitle,
    this.isMine = false,
  });

  factory BidModel.fromJson(Map<String, dynamic> json) => BidModel(
    id: json['id'] as int,
    bidder: json['bidder'] as int?,
    bidderUsername: json['bidder_username'] as String?,
    bidderPhone: json['bidder_phone'] as String?,
    amount: json['amount'] == null
        ? null
        : double.tryParse(json['amount'].toString()),
    currency: json['currency'] as String,
    bidMode: json['bid_mode'] as String? ?? BidMode.instant,
    created: DateTime.parse(json['created'] as String),
    isWinningBid: json['is_winning_bid'] as bool?,
    itemId: json['item'] as int?,
    auctionTitle: json['auction_title'] as String?,
    isMine: json['is_mine'] as bool? ?? false,
  );
}
