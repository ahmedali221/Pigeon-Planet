import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/repositories/advertise_repository.dart';
import 'advertise_state.dart';

class AdvertiseCubit extends Cubit<AdvertiseState> {
  final AdvertiseRepository _repository;

  AdvertiseCubit({required AdvertiseRepository repository})
    : _repository = repository,
      super(const AdvertiseState());

  Future<void> submitInquiry({
    required String title,
    required String description,
  }) async {
    emit(state.copyWith(status: AdvertiseStatus.submitting, clearError: true));
    final result = await _repository.submitInquiry(
      title: title,
      description: description,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdvertiseStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: AdvertiseStatus.submitted)),
    );
  }

  void reset() => emit(const AdvertiseState());
}
