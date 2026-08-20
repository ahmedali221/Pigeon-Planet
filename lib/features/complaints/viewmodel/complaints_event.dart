import 'package:equatable/equatable.dart';

abstract class ComplaintsEvent extends Equatable {
  const ComplaintsEvent();

  @override
  List<Object?> get props => [];
}

class ComplaintsLoadRequested extends ComplaintsEvent {
  const ComplaintsLoadRequested();
}

class ComplaintDetailRequested extends ComplaintsEvent {
  final int complaintId;

  const ComplaintDetailRequested(this.complaintId);

  @override
  List<Object?> get props => [complaintId];
}

class ComplaintCreateRequested extends ComplaintsEvent {
  /// Null for payment-request-free complaint types (e.g.
  /// `account_approval`) — omitted from the POST body entirely in that case.
  final int? paymentRequestId;
  final String title;
  final String description;
  final String complaintType;

  const ComplaintCreateRequested({
    this.paymentRequestId,
    required this.title,
    required this.description,
    required this.complaintType,
  });

  @override
  List<Object?> get props => [
    paymentRequestId,
    title,
    description,
    complaintType,
  ];
}

class ComplaintCancelRequested extends ComplaintsEvent {
  final int complaintId;

  const ComplaintCancelRequested(this.complaintId);

  @override
  List<Object?> get props => [complaintId];
}

class ComplaintReopenRequested extends ComplaintsEvent {
  final int complaintId;

  const ComplaintReopenRequested(this.complaintId);

  @override
  List<Object?> get props => [complaintId];
}
