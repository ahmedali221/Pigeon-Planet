import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/loft_addition_request_model.dart';
import '../model/transfers_repository.dart';

part 'loft_addition_requests_event.dart';
part 'loft_addition_requests_state.dart';

class LoftAdditionRequestsBloc
    extends Bloc<LoftAdditionRequestsEvent, LoftAdditionRequestsState> {
  final TransfersRepository _repository;

  LoftAdditionRequestsBloc({required TransfersRepository repository})
    : _repository = repository,
      super(const LoftAdditionRequestsState()) {
    on<LoftAdditionRequestsLoadRequested>(_onLoad);
    on<LoftAdditionRequestCreateRequested>(_onCreate);
    on<LoftAdditionRequestApproveRequested>(_onApprove);
    on<LoftAdditionRequestRejectRequested>(_onReject);
  }

  Future<void> _onLoad(
    LoftAdditionRequestsLoadRequested event,
    Emitter<LoftAdditionRequestsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoftAdditionRequestsStatus.loading,
        clearError: true,
      ),
    );
    final result = await _repository.getLoftAdditionRequests(role: event.role);
    result.fold(
      (f) => emit(
        state.copyWith(
          status: LoftAdditionRequestsStatus.error,
          errorMessage: f.message,
        ),
      ),
      (requests) => emit(
        state.copyWith(
          status: LoftAdditionRequestsStatus.loaded,
          requests: requests,
        ),
      ),
    );
  }

  Future<void> _onCreate(
    LoftAdditionRequestCreateRequested event,
    Emitter<LoftAdditionRequestsState> emit,
  ) async {
    emit(
      state.copyWith(isCreating: true, clearCreateError: true, created: false),
    );
    final result = await _repository.createLoftAdditionRequest(
      event.birdPublicId,
    );
    result.fold(
      (f) => emit(state.copyWith(isCreating: false, createError: f.message)),
      (request) => emit(
        state.copyWith(
          isCreating: false,
          created: true,
          requests: [request, ...state.requests],
        ),
      ),
    );
  }

  Future<void> _onApprove(
    LoftAdditionRequestApproveRequested event,
    Emitter<LoftAdditionRequestsState> emit,
  ) async {
    emit(
      state.copyWith(
        decidingRequestId: event.requestId,
        clearDecisionError: true,
      ),
    );
    final result = await _repository.approveLoftAdditionRequest(
      event.requestId,
    );
    result.fold(
      (f) => emit(
        state.copyWith(
          clearDecidingRequestId: true,
          decisionError: f.message,
        ),
      ),
      (updated) => emit(
        state.copyWith(
          clearDecidingRequestId: true,
          requests: _replaced(state.requests, updated),
        ),
      ),
    );
  }

  Future<void> _onReject(
    LoftAdditionRequestRejectRequested event,
    Emitter<LoftAdditionRequestsState> emit,
  ) async {
    emit(
      state.copyWith(
        decidingRequestId: event.requestId,
        clearDecisionError: true,
      ),
    );
    final result = await _repository.rejectLoftAdditionRequest(
      event.requestId,
      ownerNote: event.ownerNote,
    );
    result.fold(
      (f) => emit(
        state.copyWith(
          clearDecidingRequestId: true,
          decisionError: f.message,
        ),
      ),
      (updated) => emit(
        state.copyWith(
          clearDecidingRequestId: true,
          requests: _replaced(state.requests, updated),
        ),
      ),
    );
  }

  List<LoftAdditionRequestModel> _replaced(
    List<LoftAdditionRequestModel> requests,
    LoftAdditionRequestModel updated,
  ) => requests.map((r) => r.id == updated.id ? updated : r).toList();
}
