/// PRE-BID entry deposit (عربون الدخول) — gates bidding eligibility on an
/// auction. Independent from [DepositProofModel] (post-win deposit).
class AuctionEntryDepositModel {
  final int id;
  final int auctionId;
  final int bidderId;
  final String bidderUsername;
  final String paymentMethod;
  final String proofUrl;
  final String status; // pending | approved | rejected
  final double amount;
  final String rejectionReason;
  final bool isRefunded;
  final DateTime? refundedAt;
  final DateTime? created;

  const AuctionEntryDepositModel({
    required this.id,
    required this.auctionId,
    required this.bidderId,
    this.bidderUsername = '',
    required this.paymentMethod,
    required this.proofUrl,
    required this.status,
    required this.amount,
    this.rejectionReason = '',
    this.isRefunded = false,
    this.refundedAt,
    this.created,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  factory AuctionEntryDepositModel.fromJson(Map<String, dynamic> json) {
    return AuctionEntryDepositModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      auctionId: (json['auction'] as num?)?.toInt() ?? 0,
      bidderId: (json['bidder'] as num?)?.toInt() ?? 0,
      bidderUsername: json['bidder_username'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? '',
      proofUrl: json['proof_url'] as String? ?? '',
      status: json['status'] as String? ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
      rejectionReason: json['rejection_reason'] as String? ?? '',
      isRefunded: json['is_refunded'] as bool? ?? false,
      refundedAt: json['refunded_at'] != null
          ? DateTime.tryParse(json['refunded_at'].toString())
          : null,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'].toString())
          : null,
    );
  }
}
