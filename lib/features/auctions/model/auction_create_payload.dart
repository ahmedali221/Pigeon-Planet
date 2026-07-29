class AuctionItemInput {
  final int? birdId;
  final int? pairedBirdId;
  final String startingPrice;
  final String? requiredPrice;

  const AuctionItemInput({
    this.birdId,
    this.pairedBirdId,
    required this.startingPrice,
    this.requiredPrice,
  });

  Map<String, dynamic> toJson() => {
        if (birdId != null) 'bird_id': birdId,
        if (pairedBirdId != null) 'paired_bird_id': pairedBirdId,
        'starting_price': startingPrice,
        if (requiredPrice != null && requiredPrice!.isNotEmpty)
          'required_price': requiredPrice,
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
  final bool isConditional;
  final Map<String, String> paymentMethods;
  final String? depositDeadline;

  /// Conditional auctions: enabled deposit tiers in days (7=30%, 14=40%, 30=50%).
  final List<int> depositTiers;

  /// Conditional auctions: 'reopen' | 'second_bidder' — what happens when the
  /// winner doesn't pay the deposit within 60 minutes.
  final String? failurePolicy;

  /// Pre-bid entry-deposit gate — independent from isConditional (post-win).
  /// Locked at creation; there is no edit path for these fields afterward.
  final bool requiresEntryDeposit;
  final String? entryDepositAmount;
  final Map<String, String> entryDepositPaymentMethods;
  final String? entryDepositDeadline;

  final String? tags;
  final List<AuctionItemInput> items;
  final int? sellerPackageId;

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
    this.isConditional = false,
    this.paymentMethods = const {},
    this.depositDeadline,
    this.depositTiers = const [],
    this.failurePolicy,
    this.requiresEntryDeposit = false,
    this.entryDepositAmount,
    this.entryDepositPaymentMethods = const {},
    this.entryDepositDeadline,
    this.tags,
    required this.items,
    this.sellerPackageId,
    this.thumbnailPath,
    this.thumbnailUrl,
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
        'is_conditional': isConditional,
        'payment_methods': isConditional ? paymentMethods : {},
        if (isConditional) 'deposit_tiers': depositTiers,
        if (isConditional && failurePolicy != null && failurePolicy!.isNotEmpty)
          'failure_policy': failurePolicy,
        'requires_entry_deposit': requiresEntryDeposit,
        if (requiresEntryDeposit) ...{
          'entry_deposit_amount': entryDepositAmount,
          'entry_deposit_payment_methods': entryDepositPaymentMethods,
          if (entryDepositDeadline != null)
            'entry_deposit_deadline': entryDepositDeadline,
        },
        if (tags != null && tags!.isNotEmpty) 'tags': tags,
        if (sellerPackageId != null) 'seller_package_id': sellerPackageId,
        if (thumbnailUrl != null && thumbnailUrl!.isNotEmpty)
          'thumbnail_url': thumbnailUrl,
        'items': items.map((i) => i.toJson()).toList(),
      };

  AuctionCreatePayload copyWith({
    String? thumbnailUrl,
    int? sellerPackageId,
  }) =>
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
        isConditional: isConditional,
        paymentMethods: paymentMethods,
        depositDeadline: depositDeadline,
        depositTiers: depositTiers,
        failurePolicy: failurePolicy,
        requiresEntryDeposit: requiresEntryDeposit,
        entryDepositAmount: entryDepositAmount,
        entryDepositPaymentMethods: entryDepositPaymentMethods,
        entryDepositDeadline: entryDepositDeadline,
        tags: tags,
        items: items,
        sellerPackageId: sellerPackageId ?? this.sellerPackageId,
        thumbnailPath: thumbnailPath,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      );
}
