/// Post-win deposit (عربون) proof for conditional auctions.
class DepositProofModel {
  final int id;
  final int itemId;
  final int bidderId;
  final String bidderUsername;
  final String paymentMethod;
  final String proofUrl;
  final String status; // pending | approved | rejected
  final int? tierDays;
  final double? amount;
  final String rejectionReason;
  final DateTime? created;

  const DepositProofModel({
    required this.id,
    required this.itemId,
    required this.bidderId,
    this.bidderUsername = '',
    required this.paymentMethod,
    required this.proofUrl,
    required this.status,
    this.tierDays,
    this.amount,
    this.rejectionReason = '',
    this.created,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  factory DepositProofModel.fromJson(Map<String, dynamic> json) {
    final amountRaw = json['amount'];
    return DepositProofModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      itemId: (json['item'] as num?)?.toInt() ?? 0,
      bidderId: (json['bidder'] as num?)?.toInt() ?? 0,
      bidderUsername: json['bidder_username'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? '',
      proofUrl: json['proof_url'] as String? ?? '',
      status: json['status'] as String? ?? '',
      tierDays: (json['tier_days'] as num?)?.toInt(),
      amount: amountRaw != null ? double.tryParse(amountRaw.toString()) : null,
      rejectionReason: json['rejection_reason'] as String? ?? '',
      created: json['created'] != null
          ? DateTime.tryParse(json['created'].toString())
          : null,
    );
  }
}

/// A seller-enabled deposit tier: payment period in days + fixed percent.
class DepositTier {
  final int days;
  final int percent;

  const DepositTier({required this.days, required this.percent});

  factory DepositTier.fromJson(Map<String, dynamic> json) => DepositTier(
        days: (json['days'] as num?)?.toInt() ?? 0,
        percent: (json['percent'] as num?)?.toInt() ?? 0,
      );
}
