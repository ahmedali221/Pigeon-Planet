import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/pedigree_bird_counts_model.dart';
import '../model/pedigree_birds_repository.dart';

enum LoftBirdCountsStatus { initial, loading, loaded, error }

class LoftBirdCountsState extends Equatable {
  final LoftBirdCountsStatus status;
  final PedigreeBirdCountsModel? counts;
  final String? errorMessage;

  const LoftBirdCountsState({
    this.status = LoftBirdCountsStatus.initial,
    this.counts,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, counts, errorMessage];
}

/// Category tile counts for the Loft page, from one small counts request
/// instead of the full bird list.
class LoftBirdCountsCubit extends Cubit<LoftBirdCountsState> {
  final PedigreeBirdsRepository _repository;

  // Only the latest load may emit, so a load started under the previous
  // profile can never overwrite the counts of the new one.
  int _requestGeneration = 0;

  LoftBirdCountsCubit({required PedigreeBirdsRepository repository})
    : _repository = repository,
      super(const LoftBirdCountsState());

  /// [clear] drops the current counts while loading — used after a profile
  /// switch so the previous profile's numbers are never shown.
  Future<void> load({bool clear = false}) async {
    final generation = ++_requestGeneration;
    emit(
      LoftBirdCountsState(
        status: LoftBirdCountsStatus.loading,
        counts: clear ? null : state.counts,
      ),
    );
    final result = await _repository.getBirdCounts();
    if (isClosed || generation != _requestGeneration) return;
    result.fold(
      (failure) => emit(
        LoftBirdCountsState(
          status: LoftBirdCountsStatus.error,
          counts: state.counts,
          errorMessage: failure.message,
        ),
      ),
      (counts) => emit(
        LoftBirdCountsState(
          status: LoftBirdCountsStatus.loaded,
          counts: counts,
        ),
      ),
    );
  }
}
