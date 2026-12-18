import 'auction_bird_model.dart';
import 'bid_model.dart';
import 'deposit_proof_model.dart';

/// نظام الخصوم (Rival System): the requesting bidder's OWN current rival
/// pick on an item — safe to show them since they picked from a visible
/// username in the first place (see BiddingService.pick_rival).
class RivalPickModel {
  final int id;
  final String? rivalUsername;
  final DateTime created;

  const RivalPickModel({
    required this.id,
    this.rivalUsername,
    required this.created,
  });

  factory RivalPickModel.fromJson(Map<String, dynamic> json) => RivalPickModel(
    id: json['id'] as int,
    rivalUsername: json['rival_username'] as String?,
    created: DateTime.parse(json['created'] as String),
  );
}

/// تحدي الخصوم (Bidder Duel): one incoming challenge received by the
/// requesting bidder — deliberately carries no sender identity, matching
/// BidderChallengeService._notify's anonymity (the target only ever learns
/// THAT they were challenged, never by whom).
class ChallengeReceivedModel {
  final int id;
  final DateTime created;

  const ChallengeReceivedModel({required this.id, required this.created});

  factory ChallengeReceivedModel.fromJson(Map<String, dynamic> json) =>
      ChallengeReceivedModel(
        id: json['id'] as int,
        created: DateTime.parse(json['created'] as String),
      );
}

class AuctionItemModel {
  final int id;
  final int auctionId;
  final String auctionTitle;
  final int? auctionSellerId;
  final String auctionSellerNickname;
  final String status;
  final double startingPrice;
  final double? requiredPrice;

  /// المزاد الصامت only, owner/manager view only — never sent to a bidder.
  final double? silentReservePrice;
  /// Null means the current price is hidden for an active silent auction.
  final double? currentPrice;
  final String currency;
  final String? currentHighestBidder;
  /// Null means bid existence is hidden, not that the item has no bids.
  final bool? hasBids;
  final double? myBidAmount;
  final RivalPickModel? myRivalPick;
  final List<ChallengeReceivedModel> myChallengesReceived;
  final bool isActive;
  final AuctionBirdModel bird;
  final AuctionBirdModel? pairedBird;
  final List<BidModel> bids;
  final int? winnerId;
  final String? winnerUsername;
  final int? winnerPaymentRequestId;
  final String? winnerPaymentStatus;
  final DateTime? winnerPaymentReceiptConfirmedAt;

  // ── Post-win payment state ──────────────────────────────────────────────
  final bool isConditional;
  final List<DepositTier> auctionDepositTiers;
  final Map<String, String> auctionPaymentMethods;
  final String failurePolicy; // '' | 'reopen' | 'second_bidder'
  final DateTime? depositDueAt;
  final int? depositTierDays;
  final double? depositAmount;
  final DateTime? depositPaidAt;
  final DateTime? finalPaymentDueAt;
  final DateTime? depositForfeitedAt;

  /// Instant auctions: `pending` while the seller must decide what to do
  /// after the winner failed to pay (see UnpaidWinDecisionCard).
  final String unpaidResolution;
  final double? remainingAmount;
  final DepositProofModel? depositProof;
  final bool isFavorited;

  const AuctionItemModel({
    required this.id,
    required this.auctionId,
    required this.auctionTitle,
    this.auctionSellerId,
    this.auctionSellerNickname = '',
    required this.status,
    required this.startingPrice,
    this.requiredPrice,
    this.silentReservePrice,
    this.currentPrice,
    required this.currency,
    this.currentHighestBidder,
    this.hasBids = false,
    this.myBidAmount,
    this.myRivalPick,
    this.myChallengesReceived = const [],
    required this.isActive,
    required this.bird,
    this.pairedBird,
    this.bids = const [],
    this.winnerId,
    this.winnerUsername,
    this.winnerPaymentRequestId,
    this.winnerPaymentStatus,
    this.winnerPaymentReceiptConfirmedAt,
    this.isConditional = false,
    this.auctionDepositTiers = const [],
    this.auctionPaymentMethods = const {},
    this.failurePolicy = '',
    this.depositDueAt,
    this.depositTierDays,
    this.depositAmount,
    this.depositPaidAt,
    this.finalPaymentDueAt,
    this.depositForfeitedAt,
    this.unpaidResolution = '',
    this.remainingAmount,
    this.depositProof,
    this.isFavorited = false,
  });

  /// The floor for this bidder's next bid. المزاد الصامت doesn't require
  /// beating the (hidden) global highest — only the starting price and the
  /// bidder's own previous bid, which may be matched, not just exceeded.
  /// Open auctions keep the existing "beat current price by the increment"
  /// rule.
  double minNextBid({required bool isSilent, required double minBidIncrement}) {
    if (isSilent) {
      return myBidAmount ?? startingPrice;
    }
    return (currentPrice ?? startingPrice) + minBidIncrement;
  }

  bool get isSold => status == 'sold';
  bool get hasWinner => winnerId != null;
  bool get isAwaitingDeposit => status == 'awaiting_deposit';
  bool get isReserved => status == 'reserved';
  bool get isDepositForfeited => depositForfeitedAt != null;
  bool get isUnpaidDecisionPending => unpaidResolution == 'pending';
  bool get isPaymentApproved => winnerPaymentStatus == 'approved';
  bool get isReceiptConfirmed => winnerPaymentReceiptConfirmedAt != null;

  static DateTime? _date(dynamic raw) =>
      raw != null ? DateTime.tryParse(raw.toString()) : null;

  static double? _decimal(dynamic raw) =>
      raw != null ? double.tryParse(raw.toString()) : null;

  factory AuctionItemModel.fromJson(Map<String, dynamic> json) {
    final pairedBirdJson = json['paired_bird'] as Map<String, dynamic>?;
    final proofJson = json['deposit_proof'] as Map<String, dynamic>?;
    final methodsRaw =
        json['auction_payment_methods'] as Map<String, dynamic>? ?? const {};
    return AuctionItemModel(
      id: json['id'] as int,
      auctionId: json['auction_id'] as int? ?? 0,
      auctionTitle: json['auction_title'] as String? ?? '',
      auctionSellerId: (json['auction_seller_id'] as num?)?.toInt(),
      auctionSellerNickname: json['auction_seller_nickname'] as String? ?? '',
      status: json['status'] as String? ?? '',
      startingPrice: double.parse(json['starting_price'].toString()),
      requiredPrice: _decimal(json['required_price']),
      silentReservePrice: _decimal(json['silent_reserve_price']),
      // المزاد الصامت: current_price comes back null for a bidder who isn't
      // the owner/manager/settled winner — fall back to starting_price
      // rather than crash; that's already-public information and today's
      // display convention for an item with no bids yet.
      currentPrice: _decimal(json['current_price']),
      currency: json['currency'] as String,
      currentHighestBidder: json['current_highest_bidder'] as String?,
      hasBids: json['has_bids'] as bool?,
      myBidAmount: _decimal(json['my_bid_amount']),
      myRivalPick: json['my_rival_pick'] != null
          ? RivalPickModel.fromJson(
              json['my_rival_pick'] as Map<String, dynamic>,
            )
          : null,
      myChallengesReceived:
          (json['my_challenges_received'] as List<dynamic>? ?? [])
              .map((c) =>
                  ChallengeReceivedModel.fromJson(c as Map<String, dynamic>))
              .toList(),
      isActive: json['is_active'] as bool? ?? false,
      bird: AuctionBirdModel.fromJson(
        json['bird'] as Map<String, dynamic>? ?? {},
      ),
      pairedBird: pairedBirdJson != null
          ? AuctionBirdModel.fromJson(pairedBirdJson)
          : null,
      bids: (json['bids'] as List<dynamic>? ?? [])
          .map((b) => BidModel.fromJson(b as Map<String, dynamic>))
          .toList(),
      winnerId: json['winner'] as int?,
      winnerUsername: json['winner_username'] as String?,
      winnerPaymentRequestId: json['winner_payment_request_id'] as int?,
      winnerPaymentStatus: json['winner_payment_status'] as String?,
      winnerPaymentReceiptConfirmedAt:
          _date(json['winner_payment_receipt_confirmed_at']),
      isConditional: json['is_conditional'] as bool? ?? false,
      auctionDepositTiers:
          (json['auction_deposit_tiers'] as List<dynamic>? ?? const [])
              .map((t) => DepositTier.fromJson(t as Map<String, dynamic>))
              .toList(),
      auctionPaymentMethods: methodsRaw.map(
        (k, v) => MapEntry(k, v?.toString() ?? ''),
      ),
      failurePolicy: json['failure_policy'] as String? ?? '',
      depositDueAt: _date(json['deposit_due_at']),
      depositTierDays: (json['deposit_tier_days'] as num?)?.toInt(),
      depositAmount: _decimal(json['deposit_amount']),
      depositPaidAt: _date(json['deposit_paid_at']),
      finalPaymentDueAt: _date(json['final_payment_due_at']),
      depositForfeitedAt: _date(json['deposit_forfeited_at']),
      unpaidResolution: json['unpaid_resolution']?.toString() ?? '',
      remainingAmount: _decimal(json['remaining_amount']),
      depositProof: proofJson != null
          ? DepositProofModel.fromJson(proofJson)
          : null,
      isFavorited: json['is_favorited'] as bool? ?? false,
    );
  }

  AuctionItemModel copyWithFavorite(bool value) => AuctionItemModel(
    id: id,
    auctionId: auctionId,
    auctionTitle: auctionTitle,
    auctionSellerId: auctionSellerId,
    auctionSellerNickname: auctionSellerNickname,
    status: status,
    startingPrice: startingPrice,
    requiredPrice: requiredPrice,
    silentReservePrice: silentReservePrice,
    currentPrice: currentPrice,
    currency: currency,
    currentHighestBidder: currentHighestBidder,
    hasBids: hasBids,
    myBidAmount: myBidAmount,
    myRivalPick: myRivalPick,
    myChallengesReceived: myChallengesReceived,
    isActive: isActive,
    bird: bird,
    pairedBird: pairedBird,
    bids: bids,
    winnerId: winnerId,
    winnerUsername: winnerUsername,
    winnerPaymentRequestId: winnerPaymentRequestId,
    winnerPaymentStatus: winnerPaymentStatus,
    winnerPaymentReceiptConfirmedAt: winnerPaymentReceiptConfirmedAt,
    isConditional: isConditional,
    auctionDepositTiers: auctionDepositTiers,
    auctionPaymentMethods: auctionPaymentMethods,
    failurePolicy: failurePolicy,
    depositDueAt: depositDueAt,
    depositTierDays: depositTierDays,
    depositAmount: depositAmount,
    depositPaidAt: depositPaidAt,
    finalPaymentDueAt: finalPaymentDueAt,
    depositForfeitedAt: depositForfeitedAt,
    unpaidResolution: unpaidResolution,
    remainingAmount: remainingAmount,
    depositProof: depositProof,
    isFavorited: value,
  );

  /// Optimistic patch applied right after a successful bid — lets UI that
  /// gates on [myBidAmount] (e.g. the rival-duel picker) react immediately
  /// instead of waiting on the follow-up network refetch.
  AuctionItemModel copyWithMyBid(double value) => AuctionItemModel(
    id: id,
    auctionId: auctionId,
    auctionTitle: auctionTitle,
    auctionSellerId: auctionSellerId,
    auctionSellerNickname: auctionSellerNickname,
    status: status,
    startingPrice: startingPrice,
    requiredPrice: requiredPrice,
    silentReservePrice: silentReservePrice,
    currentPrice: currentPrice,
    currency: currency,
    currentHighestBidder: currentHighestBidder,
    hasBids: hasBids,
    myBidAmount: value,
    myRivalPick: myRivalPick,
    myChallengesReceived: myChallengesReceived,
    isActive: isActive,
    bird: bird,
    pairedBird: pairedBird,
    bids: bids,
    winnerId: winnerId,
    winnerUsername: winnerUsername,
    winnerPaymentRequestId: winnerPaymentRequestId,
    winnerPaymentStatus: winnerPaymentStatus,
    winnerPaymentReceiptConfirmedAt: winnerPaymentReceiptConfirmedAt,
    isConditional: isConditional,
    auctionDepositTiers: auctionDepositTiers,
    auctionPaymentMethods: auctionPaymentMethods,
    failurePolicy: failurePolicy,
    depositDueAt: depositDueAt,
    depositTierDays: depositTierDays,
    depositAmount: depositAmount,
    depositPaidAt: depositPaidAt,
    finalPaymentDueAt: finalPaymentDueAt,
    depositForfeitedAt: depositForfeitedAt,
    unpaidResolution: unpaidResolution,
    remainingAmount: remainingAmount,
    depositProof: depositProof,
    isFavorited: isFavorited,
  );

  /// Optimistic patch applied right after a successful pick_rival call —
  /// same reasoning as [copyWithMyBid].
  AuctionItemModel copyWithRivalPick(RivalPickModel value) => AuctionItemModel(
    id: id,
    auctionId: auctionId,
    auctionTitle: auctionTitle,
    auctionSellerId: auctionSellerId,
    auctionSellerNickname: auctionSellerNickname,
    status: status,
    startingPrice: startingPrice,
    requiredPrice: requiredPrice,
    silentReservePrice: silentReservePrice,
    currentPrice: currentPrice,
    currency: currency,
    currentHighestBidder: currentHighestBidder,
    hasBids: hasBids,
    myBidAmount: myBidAmount,
    myRivalPick: value,
    myChallengesReceived: myChallengesReceived,
    isActive: isActive,
    bird: bird,
    pairedBird: pairedBird,
    bids: bids,
    winnerId: winnerId,
    winnerUsername: winnerUsername,
    winnerPaymentRequestId: winnerPaymentRequestId,
    winnerPaymentStatus: winnerPaymentStatus,
    winnerPaymentReceiptConfirmedAt: winnerPaymentReceiptConfirmedAt,
    isConditional: isConditional,
    auctionDepositTiers: auctionDepositTiers,
    auctionPaymentMethods: auctionPaymentMethods,
    failurePolicy: failurePolicy,
    depositDueAt: depositDueAt,
    depositTierDays: depositTierDays,
    depositAmount: depositAmount,
    depositPaidAt: depositPaidAt,
    finalPaymentDueAt: finalPaymentDueAt,
    depositForfeitedAt: depositForfeitedAt,
    unpaidResolution: unpaidResolution,
    remainingAmount: remainingAmount,
    depositProof: depositProof,
    isFavorited: isFavorited,
  );
}
