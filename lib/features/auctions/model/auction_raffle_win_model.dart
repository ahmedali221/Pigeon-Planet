/// السحب الإلكتروني بعد المزاد (Post-Auction Raffle) result.
class AuctionRaffleWinModel {
  final int id;
  final String prizeType; // 'free_shipping' | 'discount_next_auction'
  // 'cashback_last_win' deliberately removed — see
  // apps.auctions.models.AuctionRafflePrizeType (backend). `cashbackAmount`
  // below stays for backward display compat with any pre-existing rows.
  final String prizeTypeDisplay;
  final String? winnerUsername;
  final double? cashbackAmount;
  final String? discountGrantStatus;
  final DateTime? fulfilledAt;
  final DateTime created;

  const AuctionRaffleWinModel({
    required this.id,
    required this.prizeType,
    this.prizeTypeDisplay = '',
    this.winnerUsername,
    this.cashbackAmount,
    this.discountGrantStatus,
    this.fulfilledAt,
    required this.created,
  });

  bool get needsManualFulfillment =>
      prizeType == 'free_shipping' && fulfilledAt == null;

  factory AuctionRaffleWinModel.fromJson(Map<String, dynamic> json) {
    return AuctionRaffleWinModel(
      id: json['id'] as int,
      prizeType: json['prize_type'] as String? ?? '',
      prizeTypeDisplay: json['prize_type_display'] as String? ?? '',
      winnerUsername: json['winner_username'] as String?,
      cashbackAmount: json['cashback_amount'] != null
          ? double.tryParse(json['cashback_amount'].toString())
          : null,
      discountGrantStatus: json['discount_grant_status'] as String?,
      fulfilledAt: json['fulfilled_at'] != null
          ? DateTime.tryParse(json['fulfilled_at'].toString())
          : null,
      created: DateTime.tryParse(json['created']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
