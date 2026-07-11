import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/seller_sponsor_model.dart';
import '../model/seller_sponsors_repository.dart';

part 'seller_sponsors_event.dart';
part 'seller_sponsors_state.dart';

class SellerSponsorsBloc
    extends Bloc<SellerSponsorsEvent, SellerSponsorsState> {
  final SellerSponsorsRepository _repository;

  SellerSponsorsBloc({required SellerSponsorsRepository repository})
    : _repository = repository,
      super(const SellerSponsorsState()) {
    on<SellerSponsorsListLoaded>(_onListLoaded);
    on<SellerSponsorVisibilityToggled>(_onVisibilityToggled);
    on<SellerSponsorsBulkVisibilityChanged>(_onBulkVisibilityChanged);
  }

  Future<void> _onListLoaded(
    SellerSponsorsListLoaded event,
    Emitter<SellerSponsorsState> emit,
  ) async {
    emit(
      state.copyWith(status: SellerSponsorsStatus.loading, clearError: true),
    );
    final result = await _repository.getMySponsors();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SellerSponsorsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (sponsors) => emit(
        state.copyWith(status: SellerSponsorsStatus.loaded, sponsors: sponsors),
      ),
    );
  }

  Future<void> _onVisibilityToggled(
    SellerSponsorVisibilityToggled event,
    Emitter<SellerSponsorsState> emit,
  ) async {
    emit(
      state.copyWith(
        updatingIds: {...state.updatingIds, event.sponsorId},
        clearError: true,
      ),
    );
    final result = event.show
        ? await _repository.showSponsor(event.sponsorId)
        : await _repository.hideSponsor(event.sponsorId);
    final updatingIds = {...state.updatingIds}..remove(event.sponsorId);
    result.fold(
      (failure) => emit(
        state.copyWith(updatingIds: updatingIds, errorMessage: failure.message),
      ),
      (updated) => emit(
        state.copyWith(
          updatingIds: updatingIds,
          sponsors: [
            for (final sponsor in state.sponsors)
              if (sponsor.id == updated.id) updated else sponsor,
          ],
        ),
      ),
    );
  }

  Future<void> _onBulkVisibilityChanged(
    SellerSponsorsBulkVisibilityChanged event,
    Emitter<SellerSponsorsState> emit,
  ) async {
    final targets = state.sponsors
        .where((sponsor) => sponsor.isVisible != event.show)
        .map((sponsor) => sponsor.id)
        .toList();
    if (targets.isEmpty) return;

    emit(
      state.copyWith(
        updatingIds: {...state.updatingIds, ...targets},
        clearError: true,
      ),
    );

    final results = await Future.wait(
      targets.map(
        (id) => event.show
            ? _repository.showSponsor(id)
            : _repository.hideSponsor(id),
      ),
    );

    final updatingIds = {...state.updatingIds}..removeAll(targets);
    var sponsors = state.sponsors;
    String? firstError;
    for (final result in results) {
      result.fold(
        (failure) => firstError ??= failure.message,
        (updated) => sponsors = [
          for (final sponsor in sponsors)
            if (sponsor.id == updated.id) updated else sponsor,
        ],
      );
    }

    emit(
      state.copyWith(
        updatingIds: updatingIds,
        sponsors: sponsors,
        errorMessage: firstError,
      ),
    );
  }
}
