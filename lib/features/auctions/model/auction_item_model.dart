import 'auction_bird_model.dart';
import 'bid_model.dart';
import 'deposit_proof_model.dart';

class AuctionItemModel {
  final int id;
  final int auctionId;
  final String auctionTitle;
  final int? auctionSellerId;
  final String auctionSellerNickname;
  final String status;
  final double startingPrice;
  final double? requiredPrice;
  final double currentPrice;
  final String currency;
  final String? currentHighestBidder;
  final bool hasBids;
  final double? myBidAmount;
  final bool isActive;
  final AuctionBirdModel bird;
  final AuctionBirdModel? pairedBird;
  final List<BidModel> bids;
  final int? winnerId;
  final String? winnerUsername;
  final int? winnerPaymentRequestId;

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
  final double? remainingAmount;
  final DepositProofModel? depositProof;

  const AuctionItemModel({
    required this.id,
    required this.auctionId,
    required this.auctionTitle,
    this.auctionSellerId,
    this.auctionSellerNickname = '',
    required this.status,
    required this.startingPrice,
    this.requiredPrice,
    required this.currentPrice,
    this.currency = 'EGP',
    this.currentHighestBidder,
    this.hasBids = false,
    this.myBidAmount,
    required this.isActive,
    required this.bird,
    this.pairedBird,
    this.bids = const [],
    this.winnerId,
    this.winnerUsername,
    this.winnerPaymentRequestId,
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
    this.remainingAmount,
    this.depositProof,
  });

  bool get isSold => status == 'sold';
  bool get hasWinner => winnerId != null;
  bool get isAwaitingDeposit => status == 'awaiting_deposit';
  bool get isReserved => status == 'reserved';
  bool get isDepositForfeited => depositForfeitedAt != null;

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
      currentPrice: double.parse(json['current_price'].toString()),
      currency: json['currency'] as String? ?? 'EGP',
      currentHighestBidder: json['current_highest_bidder'] as String?,
      hasBids: json['has_bids'] as bool? ?? false,
      myBidAmount: _decimal(json['my_bid_amount']),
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
      remainingAmount: _decimal(json['remaining_amount']),
      depositProof: proofJson != null
          ? DepositProofModel.fromJson(proofJson)
          : null,
    );
  }
}
