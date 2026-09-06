import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/insights_repository.dart';
import '../model/loft_overview_insights_model.dart';

enum LoftOverviewStatus { initial, loading, loaded, error }

class LoftOverviewState extends Equatable {
  final LoftOverviewStatus status;
  final LoftOverviewInsightsModel? overview;

  const LoftOverviewState({
    this.status = LoftOverviewStatus.initial,
    this.overview,
  });

  @override
  List<Object?> get props => [status, overview];
}

/// Drives the pedigree tab's stats bar (subscriber count + their birds).
/// Deliberately separate from [InsightsBloc]: that bloc's `getSellerInsights`
/// call is gated to a SELLER active profile on the backend and 403s for
/// customers, but the pedigree tab is shown to both roles.
class LoftOverviewCubit extends Cubit<LoftOverviewState> {
  final InsightsRepository _repository;

  LoftOverviewCubit({required InsightsRepository repository})
      : _repository = repository,
        super(const LoftOverviewState());

  Future<void> load() async {
    emit(LoftOverviewState(
      status: LoftOverviewStatus.loading,
      overview: state.overview,
    ));
    final result = await _repository.getLoftOverview();
    result.fold(
      (failure) => emit(LoftOverviewState(
        status: LoftOverviewStatus.error,
        overview: state.overview,
      )),
      (data) => emit(LoftOverviewState(
        status: LoftOverviewStatus.loaded,
        overview: data,
      )),
    );
  }
}
