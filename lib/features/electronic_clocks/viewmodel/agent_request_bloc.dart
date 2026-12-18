import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/agent_request_model.dart';
import '../model/clocks_repository.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class AgentRequestEvent extends Equatable {
  const AgentRequestEvent();
  @override
  List<Object?> get props => [];
}

class AgentRequestInitialized extends AgentRequestEvent {
  const AgentRequestInitialized();
}

class AgentRequestSubmitted extends AgentRequestEvent {
  final String name;
  final String imageUrl;
  final String phone;
  final String whatsappNumber;
  final String email;
  final String country;
  final String clubName;
  final String description;
  final String governorate;
  final String documentUrl;

  const AgentRequestSubmitted({
    required this.name,
    required this.imageUrl,
    required this.phone,
    required this.whatsappNumber,
    required this.email,
    required this.country,
    required this.clubName,
    required this.description,
    required this.governorate,
    required this.documentUrl,
  });

  @override
  List<Object?> get props => [
    name,
    imageUrl,
    phone,
    whatsappNumber,
    email,
    country,
    clubName,
    description,
    governorate,
    documentUrl,
  ];
}

class MyAgentRequestsLoaded extends AgentRequestEvent {
  const MyAgentRequestsLoaded();
}

class AgentRequestRevoked extends AgentRequestEvent {
  final int id;
  const AgentRequestRevoked(this.id);

  @override
  List<Object?> get props => [id];
}

// ── State ─────────────────────────────────────────────────────────────────────

enum AgentRequestSubmitStatus { idle, loading, success, error }

class AgentRequestState extends Equatable {
  final List<AgentConditionModel> conditions;
  final bool loadingInit;

  final AgentRequestSubmitStatus submitStatus;
  final List<AgentRequestModel> myRequests;
  final bool myRequestsLoading;
  final String? errorMessage;
  final int? revokingRequestId;
  final AgentRequestSubmitStatus revokeStatus;

  const AgentRequestState({
    this.conditions = const [],
    this.loadingInit = false,
    this.submitStatus = AgentRequestSubmitStatus.idle,
    this.myRequests = const [],
    this.myRequestsLoading = false,
    this.errorMessage,
    this.revokingRequestId,
    this.revokeStatus = AgentRequestSubmitStatus.idle,
  });

  /// The user's pending or approved request, if any. Backend rejects a new
  /// submission while one exists, so the form is replaced by a status view.
  AgentRequestModel? get activeRequest {
    for (final r in myRequests) {
      if (r.isPending || r.isApproved) return r;
    }
    return null;
  }

  /// Every pending or approved request of the user. An agent can hold several
  /// territories, so the status view lists all of them, not just the first.
  List<AgentRequestModel> get activeRequests => [
    for (final r in myRequests)
      if (r.isPending || r.isApproved) r,
  ];

  AgentRequestState copyWith({
    List<AgentConditionModel>? conditions,
    bool? loadingInit,
    AgentRequestSubmitStatus? submitStatus,
    List<AgentRequestModel>? myRequests,
    bool? myRequestsLoading,
    String? errorMessage,
    bool clearError = false,
    int? revokingRequestId,
    AgentRequestSubmitStatus? revokeStatus,
    bool clearRevokingRequestId = false,
  }) => AgentRequestState(
    conditions: conditions ?? this.conditions,
    loadingInit: loadingInit ?? this.loadingInit,
    submitStatus: submitStatus ?? this.submitStatus,
    myRequests: myRequests ?? this.myRequests,
    myRequestsLoading: myRequestsLoading ?? this.myRequestsLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    revokingRequestId: clearRevokingRequestId
        ? null
        : (revokingRequestId ?? this.revokingRequestId),
    revokeStatus: revokeStatus ?? this.revokeStatus,
  );

  @override
  List<Object?> get props => [
    conditions,
    loadingInit,
    submitStatus,
    myRequests,
    myRequestsLoading,
    errorMessage,
    revokingRequestId,
    revokeStatus,
  ];
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class AgentRequestBloc extends Bloc<AgentRequestEvent, AgentRequestState> {
  final ClocksRepository _repository;

  AgentRequestBloc(this._repository) : super(const AgentRequestState()) {
    on<AgentRequestInitialized>(_onInitialized);
    on<AgentRequestSubmitted>(_onSubmitted);
    on<MyAgentRequestsLoaded>(_onMyRequestsLoaded);
    on<AgentRequestRevoked>(_onRevoked);
  }

  Future<void> _onInitialized(
    AgentRequestInitialized event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(state.copyWith(loadingInit: true, clearError: true));
    // My requests are loaded up front so the page can block a second
    // submission when one is already pending or approved.
    final (condResult, myResult) = await (
      _repository.getAgentConditions(),
      _repository.getMyAgentRequests(),
    ).wait;
    emit(
      state.copyWith(
        loadingInit: false,
        conditions: condResult.fold((_) => state.conditions, (v) => v),
        myRequests: myResult.fold((_) => state.myRequests, (v) => v),
        errorMessage: condResult.isLeft()
            ? localizedText(
                ar: 'تعذّر تحميل البيانات',
                en: 'Unable to load data',
              )
            : null,
      ),
    );
  }

  Future<void> _onSubmitted(
    AgentRequestSubmitted event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: AgentRequestSubmitStatus.loading,
        clearError: true,
      ),
    );
    final result = await _repository.submitAgentRequest(
      name: event.name,
      imageUrl: event.imageUrl,
      phone: event.phone,
      whatsappNumber: event.whatsappNumber,
      email: event.email,
      country: event.country,
      clubName: event.clubName,
      description: event.description,
      governorate: event.governorate,
      documentUrl: event.documentUrl,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: AgentRequestSubmitStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) =>
          emit(state.copyWith(submitStatus: AgentRequestSubmitStatus.success)),
    );
  }

  Future<void> _onMyRequestsLoaded(
    MyAgentRequestsLoaded event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(state.copyWith(myRequestsLoading: true));
    final result = await _repository.getMyAgentRequests();
    result.fold(
      (_) => emit(state.copyWith(myRequestsLoading: false)),
      (requests) =>
          emit(state.copyWith(myRequestsLoading: false, myRequests: requests)),
    );
  }

  Future<void> _onRevoked(
    AgentRequestRevoked event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(
      state.copyWith(
        revokingRequestId: event.id,
        revokeStatus: AgentRequestSubmitStatus.loading,
        clearError: true,
      ),
    );
    final result = await _repository.revokeAgentRequest(event.id);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          revokeStatus: AgentRequestSubmitStatus.error,
          errorMessage: failure.message,
          clearRevokingRequestId: true,
        ),
      ),
      (updated) async {
        final refreshed = await _repository.getMyAgentRequests();
        emit(
          state.copyWith(
            revokeStatus: AgentRequestSubmitStatus.success,
            clearRevokingRequestId: true,
            myRequests: refreshed.fold(
              (_) => state.myRequests
                  .map((r) => r.id == updated.id ? updated : r)
                  .toList(),
              (v) => v,
            ),
          ),
        );
      },
    );
  }
}
