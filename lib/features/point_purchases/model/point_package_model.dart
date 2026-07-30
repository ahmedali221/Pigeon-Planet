import '../../../core/locale/backend_content_localizer.dart';

class PointPackageModel {
  final int id;
  final String _name;
  final String? nameAr;
  final String? nameEn;
  final int points;
  final String price;
  final bool isActive;

  const PointPackageModel({
    required this.id,
    required String name,
    this.nameAr,
    this.nameEn,
    required this.points,
    required this.price,
    required this.isActive,
  }) : _name = name;

  String get name => BackendContentLocalizer.pointPackageName(
    points: points,
    backendValue: _name,
    explicitArabic: nameAr,
    explicitEnglish: nameEn,
  );

  factory PointPackageModel.fromJson(Map<String, dynamic> j) =>
      PointPackageModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: j['name'] as String? ?? '',
        nameAr: BackendContentLocalizer.valueForLanguage(j, 'name', 'ar'),
        nameEn: BackendContentLocalizer.valueForLanguage(j, 'name', 'en'),
        points: (j['points'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        isActive: j['is_active'] as bool? ?? true,
      );
}

class PointPurchaseRequestModel {
  final int id;
  final String _packageName;
  final String? packageNameAr;
  final String? packageNameEn;
  final int points;
  final String price;
  final String paymentProofUrl;
  final String status;
  final String _statusDisplay;
  final String? rejectionReason;
  final String createdAt;

  const PointPurchaseRequestModel({
    required this.id,
    required String packageName,
    this.packageNameAr,
    this.packageNameEn,
    required this.points,
    required this.price,
    required this.paymentProofUrl,
    required this.status,
    required String statusDisplay,
    this.rejectionReason,
    required this.createdAt,
  }) : _packageName = packageName,
       _statusDisplay = statusDisplay;

  String get packageName => BackendContentLocalizer.pointPackageName(
    points: points,
    backendValue: _packageName,
    explicitArabic: packageNameAr,
    explicitEnglish: packageNameEn,
  );

  String get statusDisplay => BackendContentLocalizer.requestStatus(
    status,
    backendValue: _statusDisplay,
  );

  factory PointPurchaseRequestModel.fromJson(Map<String, dynamic> j) =>
      PointPurchaseRequestModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        packageName: (j['package'] as Map?)?['name'] as String? ?? '',
        packageNameAr: j['package'] is Map
            ? BackendContentLocalizer.valueForLanguage(
                Map<String, dynamic>.from(j['package'] as Map),
                'name',
                'ar',
              )
            : null,
        packageNameEn: j['package'] is Map
            ? BackendContentLocalizer.valueForLanguage(
                Map<String, dynamic>.from(j['package'] as Map),
                'name',
                'en',
              )
            : null,
        points: (j['points'] as num?)?.toInt() ?? 0,
        price: j['price']?.toString() ?? '0',
        paymentProofUrl: j['payment_proof'] as String? ?? '',
        status: j['status'] as String? ?? '',
        statusDisplay: j['status_display'] as String? ?? '',
        rejectionReason: j['rejection_reason'] as String?,
        createdAt: j['created'] as String? ?? '',
      );
}
