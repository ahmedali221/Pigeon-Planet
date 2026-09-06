class AuctionItemInput {
  final int? birdId;
  final int? pairedBirdId;
  final String startingPrice;
  final String? requiredPrice;

  /// المزاد الصامت only — secret minimum the winning bid must clear at
  /// settlement. Distinct from [requiredPrice] (the conditional-auction
  /// deposit amount) — unrelated concepts that happen to share a UI shape.
  final String? silentReservePrice;

  const AuctionItemInput({
    this.birdId,
    this.pairedBirdId,
    required this.startingPrice,
    this.requiredPrice,
    this.silentReservePrice,
  });

  Map<String, dynamic> toJson() => {
    if (birdId != null) 'bird_id': birdId,
    if (pairedBirdId != null) 'paired_bird_id': pairedBirdId,
    'starting_price': startingPrice,
    if (requiredPrice != null && requiredPrice!.isNotEmpty)
      'required_price': requiredPrice,
    if (silentReservePrice != null && silentReservePrice!.isNotEmpty)
      'silent_reserve_price': silentReservePrice,
  };
}

class AuctionCreatePayload {
  final String title;
  final String description;
  final String auctionType;
  final String startTime;
  final String endTime;
  final bool autoExtendEnabled;
  final int? autoExtendMinutes;
  final bool depositRequired;
  final String minBidIncrement;

  /// المزاد الصامت: 'open' (default) or 'silent'. Locked after creation.
  final String biddingMode;

  /// السحب الإلكتروني بعد المزاد (spec §3.5) — opt-in, locked after creation.
  final bool raffleEnabled;
  final String? rafflePrizeType; // 'free_shipping' | 'discount_next_auction'
  final bool isConditional;
  final Map<String, String> paymentMethods;
  final String? depositDeadline;

  /// Conditional auctions: enabled deposit tiers in days (7=30%, 14=40%, 30=50%).
  final List<int> depositTiers;

  /// Conditional auctions: 'reopen' | 'second_bidder' — what happens when the
  /// winner doesn't pay the deposit within 60 minutes.
  final String? failurePolicy;

  final String? tags;
  final List<AuctionItemInput> items;
  final int? sellerPackageId;

  /// خصوصية الغرف (Room Privacy): 'public' (everyone) or 'followers_only'
  /// (this seller's room subscribers only).
  final String visibility;

  /// Local file path of the cover image to upload to Cloudinary before sending.
  /// Not serialized; the datasource uploads it and injects the resulting URL.
  final String? thumbnailPath;

  /// Already-uploaded Cloudinary URL.
  final String? thumbnailUrl;

  const AuctionCreatePayload({
    required this.title,
    required this.description,
    required this.auctionType,
    required this.startTime,
    required this.endTime,
    this.autoExtendEnabled = false,
    this.autoExtendMinutes,
    this.depositRequired = false,
    required this.minBidIncrement,
    this.biddingMode = 'open',
    this.raffleEnabled = false,
    this.rafflePrizeType,
    this.isConditional = false,
    this.paymentMethods = const {},
    this.depositDeadline,
    this.depositTiers = const [],
    this.failurePolicy,
    this.tags,
    required this.items,
    this.sellerPackageId,
    this.thumbnailPath,
    this.thumbnailUrl,
    this.visibility = 'public',
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'auction_type': auctionType,
    'start_time': startTime,
    'end_time': endTime,
    'auto_extend_enabled': autoExtendEnabled,
    if (autoExtendMinutes != null) 'auto_extend_minutes': autoExtendMinutes,
    'deposit_required': depositRequired,
    'min_bid_increment': minBidIncrement,
    'bidding_mode': biddingMode,
    'raffle_enabled': raffleEnabled,
    if (raffleEnabled && rafflePrizeType != null) 'raffle_prize_type': rafflePrizeType,
    'is_conditional': isConditional,
    // Winners need the seller's payment instructions before uploading
    // their receipt, regardless of instant/conditional settlement mode.
    'payment_methods': paymentMethods,
    if (isConditional) 'deposit_tiers': depositTiers,
    if (isConditional && failurePolicy != null && failurePolicy!.isNotEmpty)
      'failure_policy': failurePolicy,
    if (tags != null && tags!.isNotEmpty) 'tags': tags,
    'visibility': visibility,
    if (sellerPackageId != null) 'seller_package_id': sellerPackageId,
    if (thumbnailUrl != null && thumbnailUrl!.isNotEmpty)
      'thumbnail_url': thumbnailUrl,
    'items': items.map((i) => i.toJson()).toList(),
  };

  AuctionCreatePayload copyWith({String? thumbnailUrl, int? sellerPackageId}) =>
      AuctionCreatePayload(
        title: title,
        description: description,
        auctionType: auctionType,
        startTime: startTime,
        endTime: endTime,
        autoExtendEnabled: autoExtendEnabled,
        autoExtendMinutes: autoExtendMinutes,
        depositRequired: depositRequired,
        minBidIncrement: minBidIncrement,
        biddingMode: biddingMode,
        raffleEnabled: raffleEnabled,
        rafflePrizeType: rafflePrizeType,
        isConditional: isConditional,
        paymentMethods: paymentMethods,
        depositDeadline: depositDeadline,
        depositTiers: depositTiers,
        failurePolicy: failurePolicy,
        tags: tags,
        items: items,
        sellerPackageId: sellerPackageId ?? this.sellerPackageId,
        thumbnailPath: thumbnailPath,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        visibility: visibility,
      );
}
