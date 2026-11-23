import 'package:pigeon_planet/core/locale/localized_text.dart';

class OrderItemBreakdownModel {
  final int quantity;
  final double grossTotal;
  final double discountAmount;
  final double cashbackRedeemedAmount;
  final double cashbackEarnedAmount;

  const OrderItemBreakdownModel({
    required this.quantity,
    required this.grossTotal,
    required this.discountAmount,
    required this.cashbackRedeemedAmount,
    required this.cashbackEarnedAmount,
  });

  bool get hasDiscount => discountAmount > 0;
  bool get hasCashbackRedeemed => cashbackRedeemedAmount > 0;
  bool get hasCashbackEarned => cashbackEarnedAmount > 0;
  bool get hasAnyContext =>
      hasDiscount || hasCashbackRedeemed || hasCashbackEarned;

  factory OrderItemBreakdownModel.fromJson(
    Map<String, dynamic> json,
  ) => OrderItemBreakdownModel(
    quantity: int.tryParse(json['quantity']?.toString() ?? '') ?? 1,
    grossTotal: double.tryParse(json['gross_total']?.toString() ?? '') ?? 0.0,
    discountAmount:
        double.tryParse(json['discount_amount']?.toString() ?? '') ?? 0.0,
    cashbackRedeemedAmount:
        double.tryParse(json['cashback_redeemed_amount']?.toString() ?? '') ??
        0.0,
    cashbackEarnedAmount:
        double.tryParse(json['cashback_earned_amount']?.toString() ?? '') ??
        0.0,
  );
}

class PaymentRequestModel {
  final int id;
  final String status; // pending, approved, rejected, cancelled
  final String type; // auction, market  (mapped from request_type)
  final double amount;
  final String currency;
  final String? buyerNote;
  final String? sellerNote;
  final int? auctionItemId;
  final int? orderItemId;
  // Parent market Order id — the canonical "طلب #<id>" number shown on
  // the buyer/seller order screens and searched on the dashboard.
  final int? orderId;
  final int? assetId;
  final String assetTitle;
  final String assetCategory;
  final int? buyerProfileId;
  final String? buyerName;
  final String? buyerPhone;
  final int? sellerProfileId;
  final DateTime created;
  final DateTime? modified;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? paymentProofUrl;
  final String? paymentMethod;
  final Map<String, String> assetPaymentMethods;
  // Deposit context for conditional-auction balance payments: `amount` above
  // is already the balance owed, these explain the split against the full bid.
  final double? winningBid;
  final int? depositTierDays;
  final double? depositAmount;
  final DateTime? depositPaidAt;
  final OrderItemBreakdownModel? orderItemBreakdown;

  const PaymentRequestModel({
    required this.id,
    required this.status,
    required this.type,
    required this.amount,
    required this.currency,
    this.buyerNote,
    this.sellerNote,
    this.auctionItemId,
    this.orderItemId,
    this.orderId,
    this.assetId,
    this.assetTitle = '',
    this.assetCategory = '',
    this.buyerProfileId,
    this.buyerName,
    this.buyerPhone,
    this.sellerProfileId,
    required this.created,
    this.modified,
    this.approvedAt,
    this.rejectedAt,
    this.paymentProofUrl,
    this.paymentMethod,
    this.assetPaymentMethods = const {},
    this.winningBid,
    this.depositTierDays,
    this.depositAmount,
    this.depositPaidAt,
    this.orderItemBreakdown,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
  bool get isAuction => type == 'auction';

  /// Rejections are final on mobile: auction items revert to UNSOLD, and
  /// market order items are cancelled with their quantity returned to sale.
  bool get canUpdate => status == 'pending';

  factory PaymentRequestModel.fromJson(Map<String, dynamic> json) {
    // Detail serializer returns auction_item_id / order_item_id as flat ints.
    // Fall back to nested/int shapes for any future variance.
    int? auctionItemId = json['auction_item_id'] as int?;
    if (auctionItemId == null) {
      final ai = json['auction_item'];
      if (ai is int) {
        auctionItemId = ai;
      } else if (ai is Map) {
        auctionItemId = ai['id'] as int?;
      }
    }

    int? orderItemId = json['order_item_id'] as int?;
    if (orderItemId == null) {
      final oi = json['order_item'];
      if (oi is int) {
        orderItemId = oi;
      } else if (oi is Map) {
        orderItemId = oi['id'] as int?;
      }
    }

    final asset = json['asset'] as Map<String, dynamic>?;
    final buyer = json['buyer'] as Map<String, dynamic>?;
    final seller = json['seller'] as Map<String, dynamic>?;

    return PaymentRequestModel(
      id: json['id'] as int,
      status: json['status'] as String? ?? 'pending',
      // BE field is request_type; keep json['type'] as fallback
      type:
          json['request_type'] as String? ??
          json['type'] as String? ??
          'market',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      currency: json['currency'] as String,
      buyerNote: (json['buyer_note'] as String?)?.isEmpty == true
          ? null
          : json['buyer_note'] as String?,
      sellerNote: (json['seller_note'] as String?)?.isEmpty == true
          ? null
          : json['seller_note'] as String?,
      auctionItemId: auctionItemId,
      orderItemId: orderItemId,
      orderId: json['order_id'] as int?,
      assetId: asset?['id'] as int?,
      assetTitle: asset?['title'] as String? ?? '',
      assetCategory: asset?['category'] as String? ?? '',
      buyerProfileId: buyer?['id'] as int?,
      buyerName: buyer?['name'] as String?,
      buyerPhone: buyer?['phone'] as String?,
      sellerProfileId: seller?['id'] as int?,
      created: DateTime.parse(json['created'] as String),
      modified: DateTime.tryParse(json['modified'] as String? ?? ''),
      approvedAt: DateTime.tryParse(json['approved_at'] as String? ?? ''),
      rejectedAt: DateTime.tryParse(json['rejected_at'] as String? ?? ''),
      paymentProofUrl: json['payment_proof'] as String?,
      paymentMethod: (json['payment_method'] as String?)?.isEmpty == true
          ? null
          : json['payment_method'] as String?,
      assetPaymentMethods: (asset?['payment_methods'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
      winningBid: json['winning_bid'] != null
          ? double.tryParse(json['winning_bid'].toString())
          : null,
      depositTierDays: json['deposit_tier_days'] as int?,
      depositAmount: json['deposit_amount'] != null
          ? double.tryParse(json['deposit_amount'].toString())
          : null,
      depositPaidAt: json['deposit_paid_at'] != null
          ? DateTime.tryParse(json['deposit_paid_at'].toString())
          : null,
      orderItemBreakdown: json['order_item_breakdown'] is Map
          ? OrderItemBreakdownModel.fromJson(
              Map<String, dynamic>.from(json['order_item_breakdown'] as Map),
            )
          : null,
    );
  }

  bool get hasDepositContext => depositAmount != null && depositPaidAt != null;

  PaymentRequestModel copyWith({
    String? status,
    String? buyerNote,
    String? sellerNote,
    String? paymentProofUrl,
  }) => PaymentRequestModel(
    id: id,
    status: status ?? this.status,
    type: type,
    amount: amount,
    currency: currency,
    buyerNote: buyerNote ?? this.buyerNote,
    sellerNote: sellerNote ?? this.sellerNote,
    auctionItemId: auctionItemId,
    orderItemId: orderItemId,
    orderId: orderId,
    assetId: assetId,
    assetTitle: assetTitle,
    assetCategory: assetCategory,
    buyerProfileId: buyerProfileId,
    buyerName: buyerName,
    buyerPhone: buyerPhone,
    sellerProfileId: sellerProfileId,
    created: created,
    modified: modified,
    approvedAt: approvedAt,
    rejectedAt: rejectedAt,
    paymentProofUrl: paymentProofUrl ?? this.paymentProofUrl,
    winningBid: winningBid,
    depositTierDays: depositTierDays,
    depositAmount: depositAmount,
    depositPaidAt: depositPaidAt,
    orderItemBreakdown: orderItemBreakdown,
  );

  String get statusLabel => switch (status) {
    'pending' => localizedText(ar: 'في الانتظار', en: 'Pending'),
    'approved' => localizedText(ar: 'مقبول', en: 'Approved'),
    'rejected' => localizedText(ar: 'مرفوض', en: 'Rejected'),
    'cancelled' => localizedText(ar: 'ملغى', en: 'Canceled'),
    _ => status,
  };

  String get typeLabel => isAuction
      ? localizedText(ar: 'مزاد', en: 'Auction')
      : localizedText(ar: 'متجر', en: 'Store');

  String get categoryLabel {
    switch (assetCategory) {
      case 'bird':
        return localizedText(ar: 'حمام', en: 'Pigeon');
      case 'supply':
        return localizedText(ar: 'مستلزم', en: 'Supply');
      case 'accessory':
        return localizedText(ar: 'إكسسوار', en: 'Accessory');
      case 'feed':
        return localizedText(ar: 'علف', en: 'Feed');
      case 'supplement':
        return localizedText(ar: 'مكمل', en: 'Supplement');
      default:
        return assetCategory;
    }
  }
}
