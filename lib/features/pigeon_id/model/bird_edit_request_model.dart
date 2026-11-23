import 'package:equatable/equatable.dart';

enum BirdEditRequestStatus { pending, approved, rejected, cancelled }

/// A seller's admin-reviewed change request on a market-listed bird.
class BirdEditRequestModel extends Equatable {
  final int id;
  final BirdEditRequestStatus status;
  final String rejectionReason;
  final DateTime? created;

  const BirdEditRequestModel({
    required this.id,
    required this.status,
    this.rejectionReason = '',
    this.created,
  });

  bool get isPending => status == BirdEditRequestStatus.pending;
  bool get isRejected => status == BirdEditRequestStatus.rejected;

  factory BirdEditRequestModel.fromJson(Map<String, dynamic> json) {
    final status = BirdEditRequestStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => BirdEditRequestStatus.pending,
    );
    return BirdEditRequestModel(
      id: (json['id'] as num).toInt(),
      status: status,
      rejectionReason: json['rejection_reason'] as String? ?? '',
      created: DateTime.tryParse(json['created'] as String? ?? ''),
    );
  }

  @override
  List<Object?> get props => [id, status, rejectionReason, created];
}
