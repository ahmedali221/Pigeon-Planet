class PointPackageModel {
  final int id;
  final String name;
  final int points;
  final String price;
  final bool isActive;

  const PointPackageModel({
    required this.id,
    required this.name,
    required this.points,
    required this.price,
    required this.isActive,
  });

  factory PointPackageModel.fromJson(Map<String, dynamic> j) => PointPackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: j['name'] as String? ?? '',
        points: (j['points'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        isActive: j['is_active'] as bool? ?? true,
      );
}

class PointPurchaseRequestModel {
  final int id;
  final String packageName;
  final int points;
  final String price;
  final String paymentProofUrl;
  final String status;
  final String statusDisplay;
  final String? rejectionReason;
  final String createdAt;

  const PointPurchaseRequestModel({
    required this.id,
    required this.packageName,
    required this.points,
    required this.price,
    required this.paymentProofUrl,
    required this.status,
    required this.statusDisplay,
    this.rejectionReason,
    required this.createdAt,
  });

  factory PointPurchaseRequestModel.fromJson(Map<String, dynamic> j) =>
      PointPurchaseRequestModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        packageName: (j['package'] as Map?)?['name'] as String? ?? '',
        points: (j['points'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        paymentProofUrl: j['payment_proof'] as String? ?? '',
        status: j['status'] as String? ?? '',
        statusDisplay: j['status_display'] as String? ?? '',
        rejectionReason: j['rejection_reason'] as String?,
        createdAt: j['created'] as String? ?? '',
      );
}
