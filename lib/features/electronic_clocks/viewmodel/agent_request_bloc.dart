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
        name, imageUrl, phone, whatsappNumber, email,
        country, clubName, description, governorate, documentUrl,
      ];
}

class MyAgentRequestsLoaded extends AgentRequestEvent {
  const MyAgentRequestsLoaded();
}

// ── State ─────────────────────────────────────────────────────────────────────

enum AgentRequestSubmitStatus { idle, loading, success, error }

class AgentRequestState extends Equatable {
  final List<AgentConditionModel> conditions;
  final List<AvailableGovernorate> governorates;
  final bool loadingInit;

  final AgentRequestSubmitStatus submitStatus;
  final List<AgentRequestModel> myRequests;
  final bool myRequestsLoading;
  final String? errorMessage;

  const AgentRequestState({
    this.conditions = const [],
    this.governorates = const [],
    this.loadingInit = false,
    this.submitStatus = AgentRequestSubmitStatus.idle,
    this.myRequests = const [],
    this.myRequestsLoading = false,
    this.errorMessage,
  });

  AgentRequestState copyWith({
    List<AgentConditionModel>? conditions,
    List<AvailableGovernorate>? governorates,
    bool? loadingInit,
    AgentRequestSubmitStatus? submitStatus,
    List<AgentRequestModel>? myRequests,
    bool? myRequestsLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      AgentRequestState(
        conditions: conditions ?? this.conditions,
        governorates: governorates ?? this.governorates,
        loadingInit: loadingInit ?? this.loadingInit,
        submitStatus: submitStatus ?? this.submitStatus,
        myRequests: myRequests ?? this.myRequests,
        myRequestsLoading: myRequestsLoading ?? this.myRequestsLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [
        conditions, governorates, loadingInit,
        submitStatus, myRequests, myRequestsLoading, errorMessage,
      ];
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class AgentRequestBloc extends Bloc<AgentRequestEvent, AgentRequestState> {
  final ClocksRepository _repository;

  AgentRequestBloc(this._repository) : super(const AgentRequestState()) {
    on<AgentRequestInitialized>(_onInitialized);
    on<AgentRequestSubmitted>(_onSubmitted);
    on<MyAgentRequestsLoaded>(_onMyRequestsLoaded);
  }

  Future<void> _onInitialized(
    AgentRequestInitialized event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(state.copyWith(loadingInit: true, clearError: true));
    final condResult = await _repository.getAgentConditions();
    final govResult = await _repository.getAvailableGovernorates();
    emit(state.copyWith(
      loadingInit: false,
      conditions: condResult.fold((_) => state.conditions, (v) => v),
      governorates: govResult.fold((_) => state.governorates, (v) => v),
      errorMessage: condResult.isLeft() ? localizedText(ar: 'تعذّر تحميل البيانات', en: 'Unable to load data') : null,
    ));
  }

  Future<void> _onSubmitted(
    AgentRequestSubmitted event,
    Emitter<AgentRequestState> emit,
  ) async {
    emit(state.copyWith(
      submitStatus: AgentRequestSubmitStatus.loading,
      clearError: true,
    ));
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
      (failure) => emit(state.copyWith(
        submitStatus: AgentRequestSubmitStatus.error,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(
        submitStatus: AgentRequestSubmitStatus.success,
      )),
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
      (requests) => emit(state.copyWith(
        myRequestsLoading: false,
        myRequests: requests,
      )),
    );
  }
}
