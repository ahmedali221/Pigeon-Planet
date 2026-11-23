/// السحب الإلكتروني بعد المزاد (Post-Auction Raffle) result.
class AuctionRaffleWinModel {
  final int id;
  final String prizeType; // 'discount_next_auction'
  // 'cashback_last_win' deliberately removed — see
  // apps.auctions.models.AuctionRafflePrizeType (backend). `cashbackAmount`
  // below stays for backward display compat with any pre-existing rows.
  final String prizeTypeDisplay;
  final String? winnerUsername;
  /// Public winner name shown to every viewer (masked as "anonymous" by
  /// the backend when the winner uses the anonymous-bidding perk).
  final String? winnerDisplayName;
  final bool isMine;
  final bool viewerParticipated;
  final double? cashbackAmount;
  final String? discountGrantStatus;
  final DateTime created;

  const AuctionRaffleWinModel({
    required this.id,
    required this.prizeType,
    this.prizeTypeDisplay = '',
    this.winnerUsername,
    this.winnerDisplayName,
    this.isMine = false,
    this.viewerParticipated = false,
    this.cashbackAmount,
    this.discountGrantStatus,
    required this.created,
  });

  factory AuctionRaffleWinModel.fromJson(Map<String, dynamic> json) {
    return AuctionRaffleWinModel(
      id: json['id'] as int,
      prizeType: json['prize_type'] as String? ?? '',
      prizeTypeDisplay: json['prize_type_display'] as String? ?? '',
      winnerUsername: json['winner_username'] as String?,
      winnerDisplayName: json['winner_display_name'] as String?,
      isMine: json['is_mine'] as bool? ?? false,
      viewerParticipated: json['viewer_participated'] as bool? ?? false,
      cashbackAmount: json['cashback_amount'] != null
          ? double.tryParse(json['cashback_amount'].toString())
          : null,
      discountGrantStatus: json['discount_grant_status'] as String?,
      created: DateTime.tryParse(json['created']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
