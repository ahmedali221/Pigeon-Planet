import 'package:equatable/equatable.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class OrderItemModel extends Equatable {
  final int id;
  final int? orderId;
  final int assetId;
  final String title;
  final String? assetCategory;
  final String? assetStatus;
  final List<String> assetMediaUrls;
  final double? assetPrice;
  final bool? isMarketListed;
  final int? assetCount;
  final Map<String, String> assetPaymentMethods;
  final int sellerId;
  final String sellerNickname;
  final int quantity;
  final double unitPrice;
  final String currency;
  final double grossTotal;
  final int? discountOfferId;
  final double discountAmount;
  final int? cashbackOfferId;
  final double cashbackRedeemedAmount;
  final double cashbackEarnedAmount;
  final double total;
  final String status;
  final int? paymentRequestId;
  final DateTime? created;
  final DateTime? modified;

  const OrderItemModel({
    required this.id,
    this.orderId,
    required this.assetId,
    required this.title,
    this.assetCategory,
    this.assetStatus,
    this.assetMediaUrls = const [],
    this.assetPrice,
    this.isMarketListed,
    this.assetCount,
    this.assetPaymentMethods = const {},
    required this.sellerId,
    required this.sellerNickname,
    required this.quantity,
    required this.unitPrice,
    required this.currency,
    required this.grossTotal,
    this.discountOfferId,
    required this.discountAmount,
    this.cashbackOfferId,
    required this.cashbackRedeemedAmount,
    required this.cashbackEarnedAmount,
    required this.total,
    required this.status,
    this.paymentRequestId,
    this.created,
    this.modified,
  });

  bool get hasDiscount => discountAmount > 0;
  bool get hasCashbackEarned => cashbackEarnedAmount > 0;
  bool get hasCashbackRedeemed => cashbackRedeemedAmount > 0;
  bool get isReadyForHandoff => status == 'ready_handoff';
  bool get isBird => assetCategory == 'bird';

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    // Backend sends two shapes depending on the endpoint:
    //   OrderItemSummarySerializer (checkout/order-summary): flat asset_id, title, seller_id, unit_price, total
    //   OrderItemSerializer (order-detail/seller-items): nested asset{}, int seller, unit_price_snapshot, total_price
    final asset = json['asset'] as Map<String, dynamic>?;
    final media = (asset?['media'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((m) => m['media_url'] as String? ?? '')
        .where((url) => url.isNotEmpty)
        .toList();
    return OrderItemModel(
      id: json['id'] as int,
      orderId: json['order'] as int?,
      assetId: json['asset_id'] as int? ?? asset?['id'] as int? ?? 0,
      title: json['title'] as String? ?? asset?['title'] as String? ?? '',
      assetCategory: asset?['category'] as String?,
      assetStatus: asset?['status'] as String?,
      assetMediaUrls: media,
      assetPrice: double.tryParse(asset?['price']?.toString() ?? ''),
      isMarketListed: asset?['is_market_listed'] as bool?,
      assetCount: asset?['count'] as int?,
      assetPaymentMethods: ((asset?['payment_methods'] ??
                  json['payment_methods']) as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
      sellerId: json['seller_id'] as int? ?? json['seller'] as int? ?? 0,
      sellerNickname: json['seller_nickname'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      unitPrice:
          double.tryParse(
            (json['unit_price'] ?? json['unit_price_snapshot'])?.toString() ??
                '',
          ) ??
          0.0,
      currency: json['currency'] as String,
      grossTotal: double.tryParse(json['gross_total']?.toString() ?? '') ?? 0.0,
      discountOfferId: json['discount_offer'] as int?,
      discountAmount:
          double.tryParse(json['discount_amount']?.toString() ?? '') ?? 0.0,
      cashbackOfferId: json['cashback_offer'] as int?,
      cashbackRedeemedAmount:
          double.tryParse(json['cashback_redeemed_amount']?.toString() ?? '') ??
          0.0,
      cashbackEarnedAmount:
          double.tryParse(json['cashback_earned_amount']?.toString() ?? '') ??
          0.0,
      total:
          double.tryParse(
            (json['total'] ?? json['total_price'])?.toString() ?? '',
          ) ??
          0.0,
      status: json['status'] as String? ?? 'pending_seller',
      paymentRequestId: json['payment_request_id'] as int?,
      created: DateTime.tryParse(json['created'] as String? ?? ''),
      modified: DateTime.tryParse(json['modified'] as String? ?? ''),
    );
  }

  String get statusLabel => statusLabelFor();

  /// [isSeller] phrases the waiting states from the seller's side — the
  /// seller IS the party being waited on, so "waiting for seller" reads wrong.
  String statusLabelFor({bool isSeller = false}) {
    if (isSeller) {
      switch (status) {
        case 'pending_seller':
          return localizedText(ar: 'بانتظار موافقتك', en: 'Awaiting your approval');
        case 'awaiting_payment_review':
          return localizedText(
            ar: 'بانتظار مراجعتك للدفع',
            en: 'Awaiting your payment review',
          );
      }
    }
    switch (status) {
      case 'approved':
        return localizedText(ar: 'تمت الموافقة', en: 'Approved');
      case 'rejected':
        return localizedText(ar: 'مرفوض', en: 'unacceptable');
      case 'pending_seller':
        return localizedText(ar: 'في انتظار البائع', en: 'Waiting for seller');
      case 'awaiting_payment_review':
        return localizedText(
          ar: 'بانتظار مراجعة الدفع',
          en: 'Waiting for payment review',
        );
      case 'ready_handoff':
        return localizedText(ar: 'جاهز للتسليم', en: 'Ready for delivery');
      case 'completed':
        return localizedText(ar: 'مكتمل', en: 'complete');
      case 'cancelled':
        return localizedText(ar: 'ملغى', en: 'Canceled');
      default:
        return status;
    }
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    assetId,
    title,
    assetCategory,
    assetStatus,
    assetMediaUrls,
    assetPrice,
    isMarketListed,
    assetCount,
    assetPaymentMethods,
    sellerId,
    sellerNickname,
    quantity,
    unitPrice,
    currency,
    grossTotal,
    discountOfferId,
    discountAmount,
    cashbackOfferId,
    cashbackRedeemedAmount,
    cashbackEarnedAmount,
    total,
    status,
    paymentRequestId,
    created,
    modified,
  ];
}
