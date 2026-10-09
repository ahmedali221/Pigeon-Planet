import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/repositories/advertise_repository.dart';
import 'ad_request_detail_state.dart';

class AdRequestDetailCubit extends Cubit<AdRequestDetailState> {
  final AdvertiseRepository _repository;
  final int adRequestId;

  AdRequestDetailCubit({
    required AdvertiseRepository repository,
    required this.adRequestId,
  }) : _repository = repository,
       super(const AdRequestDetailState());

  Future<void> load() async {
    emit(state.copyWith(status: AdRequestDetailStatus.loading, clearError: true));
    final result = await _repository.fetchAdRequest(adRequestId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdRequestDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (adRequest) => emit(
        state.copyWith(status: AdRequestDetailStatus.loaded, adRequest: adRequest),
      ),
    );
  }

  Future<void> sendMessage(String body) async {
    emit(state.copyWith(status: AdRequestDetailStatus.sending, clearError: true));
    final result = await _repository.sendAdRequestMessage(
      adRequestId: adRequestId,
      body: body,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdRequestDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (adRequest) => emit(
        state.copyWith(status: AdRequestDetailStatus.loaded, adRequest: adRequest),
      ),
    );
  }
}
