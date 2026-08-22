part of 'loft_addition_requests_bloc.dart';

abstract class LoftAdditionRequestsEvent extends Equatable {
  const LoftAdditionRequestsEvent();
  @override
  List<Object?> get props => [];
}

/// `role`: null = both sent+incoming, `incoming` = requests the viewer owns,
/// `sent` = requests the viewer sent.
class LoftAdditionRequestsLoadRequested extends LoftAdditionRequestsEvent {
  final String? role;
  const LoftAdditionRequestsLoadRequested({this.role});
  @override
  List<Object?> get props => [role];
}

class LoftAdditionRequestCreateRequested extends LoftAdditionRequestsEvent {
  final String birdPublicId;
  const LoftAdditionRequestCreateRequested(this.birdPublicId);
  @override
  List<Object?> get props => [birdPublicId];
}

class LoftAdditionRequestApproveRequested extends LoftAdditionRequestsEvent {
  final int requestId;
  const LoftAdditionRequestApproveRequested(this.requestId);
  @override
  List<Object?> get props => [requestId];
}

class LoftAdditionRequestRejectRequested extends LoftAdditionRequestsEvent {
  final int requestId;
  final String? ownerNote;
  const LoftAdditionRequestRejectRequested(this.requestId, {this.ownerNote});
  @override
  List<Object?> get props => [requestId, ownerNote];
}
