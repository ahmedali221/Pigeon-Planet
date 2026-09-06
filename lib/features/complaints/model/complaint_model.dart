import 'package:equatable/equatable.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class ComplaintModel extends Equatable {
  final int id;
  final int paymentRequestId;
  final String title;
  // 'post_sale' | 'payment_rejected' | 'other' | 'account_approval'
  // ('account_approval' has no payment_request_id — see [hasPaymentRequest]).
  final String complaintType;
  final String status; // 'open' | 'in_review' | 'resolved' | 'rejected' | 'cancelled'
  final String? description;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final DateTime? resolvedAt;
  final DateTime? cancelledAt;

  const ComplaintModel({
    required this.id,
    required this.paymentRequestId,
    required this.title,
    required this.complaintType,
    required this.status,
    this.description,
    this.adminNote,
    required this.createdAt,
    this.reviewedAt,
    this.resolvedAt,
    this.cancelledAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    // List/detail serializer returns payment_request_id as a flat int.
    // Fall back to nested or bare int for any variance.
    int paymentRequestId = json['payment_request_id'] as int? ?? 0;
    if (paymentRequestId == 0) {
      final pr = json['payment_request'];
      if (pr is int) {
        paymentRequestId = pr;
      } else if (pr is Map) {
        paymentRequestId = pr['id'] as int? ?? 0;
      }
    }

    return ComplaintModel(
      id: json['id'] as int,
      paymentRequestId: paymentRequestId,
      title: json['title'] as String? ?? localizedText(ar: 'شكوى #${json['id']}', en: 'Complaint #${json['id']}'),
      complaintType: json['complaint_type'] as String? ?? 'post_sale',
      status: json['status'] as String? ?? 'open',
      description: json['description'] as String?,
      adminNote: (json['admin_note'] as String?)?.isEmpty == true
          ? null
          : json['admin_note'] as String?,
      createdAt: (json['created'] ?? json['created_at']) != null
          ? DateTime.parse((json['created'] ?? json['created_at']) as String)
          : DateTime.now(),
      reviewedAt: DateTime.tryParse(json['reviewed_at'] as String? ?? ''),
      resolvedAt: DateTime.tryParse(json['resolved_at'] as String? ?? ''),
      cancelledAt: DateTime.tryParse(json['cancelled_at'] as String? ?? ''),
    );
  }

  ComplaintModel copyWith({String? status}) => ComplaintModel(
        id: id,
        paymentRequestId: paymentRequestId,
        title: title,
        complaintType: complaintType,
        status: status ?? this.status,
        description: description,
        adminNote: adminNote,
        createdAt: createdAt,
        reviewedAt: reviewedAt,
        resolvedAt: resolvedAt,
        cancelledAt: cancelledAt,
      );

  bool get isOpen => status == 'open';

  /// `account_approval` (and any future payment-request-free type) is
  /// submitted with no `payment_request_id` at all — the backend then
  /// omits/defaults it, which `fromJson` reads as `0`. Use this instead of
  /// checking `paymentRequestId` directly before displaying it.
  bool get hasPaymentRequest => paymentRequestId > 0;

  String get statusLabel => switch (status) {
        'open' => localizedText(ar: 'مفتوحة', en: 'open'),
        'in_review' => localizedText(ar: 'قيد المراجعة', en: 'Under review'),
        'resolved' => localizedText(ar: 'محلولة', en: 'Solved'),
        'rejected' => localizedText(ar: 'مرفوضة', en: 'Rejected'),
        'cancelled' => localizedText(ar: 'ملغاة', en: 'Canceled'),
        _ => status,
      };

  String get typeLabel => switch (complaintType) {
        'post_sale' => localizedText(ar: 'ما بعد البيع', en: 'After sales'),
        'payment_rejected' => localizedText(ar: 'دفع مرفوض', en: 'Payment rejected'),
        'other' => localizedText(ar: 'أخرى', en: 'Other'),
        'account_approval' =>
          localizedText(ar: 'تفعيل الحساب', en: 'Account approval'),
        'technical_support' =>
          localizedText(ar: 'دعم فني', en: 'Technical support'),
        _ => complaintType,
      };

  @override
  List<Object?> get props => [
        id,
        paymentRequestId,
        title,
        complaintType,
        status,
        description,
        adminNote,
        createdAt,
        reviewedAt,
        resolvedAt,
        cancelledAt,
      ];
}
