import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/pedigree_birds_repository.dart';
import 'pedigree_birds_event.dart';
import 'pedigree_birds_state.dart';

/// Flat list of the profile's pedigree birds with server-side filtering
/// (name / ring number / function) and create-update-delete.
class PedigreeBirdsBloc extends Bloc<PedigreeBirdsEvent, PedigreeBirdsState> {
  final PedigreeBirdsRepository _repository;
  // False when the owning page shows no bird list (the Loft page only uses
  // this bloc to save from the add-bird form), so a save does not download
  // every bird again.
  final bool reloadListAfterSave;

  PedigreeBirdsBloc({
    required PedigreeBirdsRepository repository,
    this.reloadListAfterSave = true,
  }) : _repository = repository,
       super(const PedigreeBirdsState()) {
    on<PedigreeBirdsRequested>(_onRequested);
    on<PedigreeBirdSaveRequested>(_onSave);
    on<PedigreeBirdDeleteRequested>(_onDelete);
  }

  Map<String, dynamic> _filters(
    String name,
    String ring,
    String birdStatus,
    String colour,
    String search,
    String sex,
  ) {
    final map = <String, dynamic>{};
    if (name.trim().isNotEmpty) map['name'] = name.trim();
    if (ring.trim().isNotEmpty) map['ring_number'] = ring.trim();
    if (birdStatus.trim().isNotEmpty) map['status'] = birdStatus.trim();
    if (colour.trim().isNotEmpty) map['colour'] = colour.trim();
    if (search.trim().isNotEmpty) map['search'] = search.trim();
    if (sex.trim().isNotEmpty) map['sex'] = sex.trim();
    map['ordering'] = '-created';
    return map;
  }

  // Bumped on every list request. A large loft takes many sequential pages,
  // so a request started under the previous profile can finish after the
  // one started for the new profile — only the latest request may emit.
  int _requestGeneration = 0;

  Future<void> _onRequested(
    PedigreeBirdsRequested event,
    Emitter<PedigreeBirdsState> emit,
  ) async {
    final generation = ++_requestGeneration;
    emit(
      state.copyWith(
        status: PedigreeBirdsStatus.loading,
        nameFilter: event.name,
        ringFilter: event.ringNumber,
        statusFilter: event.status,
        colourFilter: event.colour,
        searchFilter: event.search,
        sexFilter: event.sex,
        clearError: true,
      ),
    );
    final result = await _repository.listAllBirds(
      filters: _filters(
        event.name,
        event.ringNumber,
        event.status,
        event.colour,
        event.search,
        event.sex,
      ),
    );
    if (generation != _requestGeneration) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PedigreeBirdsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (birds) => emit(
        state.copyWith(status: PedigreeBirdsStatus.loaded, birds: birds),
      ),
    );
  }

  Future<void> _onSave(
    PedigreeBirdSaveRequested event,
    Emitter<PedigreeBirdsState> emit,
  ) async {
    emit(state.copyWith(status: PedigreeBirdsStatus.saving, clearError: true));
    final result = event.id == null
        ? await _repository.createBird(event.payload)
        : await _repository.updateBird(event.id!, event.payload);

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: PedigreeBirdsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (savedBird) async {
        if (!reloadListAfterSave) {
          emit(
            state.copyWith(
              status: PedigreeBirdsStatus.loaded,
              saveTick: state.saveTick + 1,
              lastSavedBird: savedBird,
            ),
          );
          return;
        }
        // Reload with the current filters and signal success.
        final reload = await _repository.listAllBirds(
          filters: _filters(
            state.nameFilter,
            state.ringFilter,
            state.statusFilter,
            state.colourFilter,
            state.searchFilter,
            state.sexFilter,
          ),
        );
        reload.fold(
          (failure) => emit(
            state.copyWith(
              status: PedigreeBirdsStatus.error,
              errorMessage: failure.message,
            ),
          ),
          (birds) => emit(
            state.copyWith(
              status: PedigreeBirdsStatus.loaded,
              birds: birds,
              saveTick: state.saveTick + 1,
              lastSavedBird: savedBird,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    PedigreeBirdDeleteRequested event,
    Emitter<PedigreeBirdsState> emit,
  ) async {
    emit(state.copyWith(status: PedigreeBirdsStatus.saving, clearError: true));
    final result = await _repository.deleteBird(event.id);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: PedigreeBirdsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) async {
        final reload = await _repository.listAllBirds(
          filters: _filters(
            state.nameFilter,
            state.ringFilter,
            state.statusFilter,
            state.colourFilter,
            state.searchFilter,
            state.sexFilter,
          ),
        );
        reload.fold(
          (failure) => emit(
            state.copyWith(
              status: PedigreeBirdsStatus.error,
              errorMessage: failure.message,
            ),
          ),
          (birds) => emit(
            state.copyWith(
              status: PedigreeBirdsStatus.loaded,
              birds: birds,
              saveTick: state.saveTick + 1,
            ),
          ),
        );
      },
    );
  }
}
