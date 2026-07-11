import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/repositories/support_repository.dart';
import 'support_state.dart';

class SupportCubit extends Cubit<SupportState> {
  final SupportRepository _repository;

  SupportCubit({required SupportRepository repository})
      : _repository = repository,
        super(const SupportState());

  Future<void> loadContact() async {
    emit(state.copyWith(status: SupportStatus.loading, clearError: true));
    final result = await _repository.fetchContact();
    result.fold(
      (failure) => emit(state.copyWith(
        status: SupportStatus.error,
        errorMessage: failure.message,
      )),
      (contact) => emit(state.copyWith(
        status: SupportStatus.loaded,
        contact: contact,
      )),
    );
  }

  Future<void> sendMessage(String body) async {
    emit(state.copyWith(status: SupportStatus.submitting, clearError: true));
    final result = await _repository.sendMessage(body);
    result.fold(
      (failure) => emit(state.copyWith(
        status: SupportStatus.error,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(status: SupportStatus.submitted)),
    );
  }

  void resetSubmitted() {
    if (state.status == SupportStatus.submitted) {
      emit(state.copyWith(status: SupportStatus.loaded, clearError: true));
    }
  }
}
