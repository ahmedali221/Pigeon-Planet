import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/sponsor_model.dart';
import '../model/sponsors_repository.dart';

part 'sponsors_event.dart';
part 'sponsors_state.dart';

class SponsorsBloc extends Bloc<SponsorsEvent, SponsorsState> {
  final SponsorsRepository _repository;

  SponsorsBloc({required SponsorsRepository repository})
      : _repository = repository,
        super(const SponsorsState()) {
    on<SponsorsListLoaded>(_onListLoaded);
  }

  Future<void> _onListLoaded(
    SponsorsListLoaded event,
    Emitter<SponsorsState> emit,
  ) async {
    emit(state.copyWith(status: SponsorsStatus.loading, clearError: true));
    final result = await _repository.getSponsors(sellerId: event.sellerId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: SponsorsStatus.error,
        errorMessage: failure.message,
      )),
      (sponsors) => emit(state.copyWith(
        status: SponsorsStatus.loaded,
        sponsors: sponsors,
      )),
    );
  }
}
