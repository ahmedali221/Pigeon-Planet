part of 'loft_addition_requests_bloc.dart';

enum LoftAdditionRequestsStatus { initial, loading, loaded, error }

class LoftAdditionRequestsState extends Equatable {
  final LoftAdditionRequestsStatus status;
  final List<LoftAdditionRequestModel> requests;
  final String? errorMessage;
  final bool isCreating;
  final bool created;
  final String? createError;
  final int? decidingRequestId;
  final String? decisionError;

  const LoftAdditionRequestsState({
    this.status = LoftAdditionRequestsStatus.initial,
    this.requests = const [],
    this.errorMessage,
    this.isCreating = false,
    this.created = false,
    this.createError,
    this.decidingRequestId,
    this.decisionError,
  });

  LoftAdditionRequestsState copyWith({
    LoftAdditionRequestsStatus? status,
    List<LoftAdditionRequestModel>? requests,
    String? errorMessage,
    bool? isCreating,
    bool? created,
    String? createError,
    int? decidingRequestId,
    String? decisionError,
    bool clearError = false,
    bool clearCreateError = false,
    bool clearDecidingRequestId = false,
    bool clearDecisionError = false,
  }) => LoftAdditionRequestsState(
    status: status ?? this.status,
    requests: requests ?? this.requests,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    isCreating: isCreating ?? this.isCreating,
    created: created ?? this.created,
    createError: clearCreateError ? null : (createError ?? this.createError),
    decidingRequestId: clearDecidingRequestId
        ? null
        : (decidingRequestId ?? this.decidingRequestId),
    decisionError: clearDecisionError
        ? null
        : (decisionError ?? this.decisionError),
  );

  @override
  List<Object?> get props => [
    status,
    requests,
    errorMessage,
    isCreating,
    created,
    createError,
    decidingRequestId,
    decisionError,
  ];
}
