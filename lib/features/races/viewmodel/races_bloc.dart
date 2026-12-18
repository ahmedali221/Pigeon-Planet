import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/race_model.dart';
import '../model/races_repository.dart';

part 'races_event.dart';
part 'races_state.dart';

class RacesBloc extends Bloc<RacesEvent, RacesState> {
  final RacesRepository _repository;

  RacesBloc({required RacesRepository repository})
    : _repository = repository,
      super(const RacesState()) {
    on<RacesStarted>(_onStarted);
    on<RacesRefreshRequested>(_onStarted);
    on<RacesTypeChanged>(_onTypeChanged);
    on<RacesSearchChanged>(_onSearchChanged);
    on<RacesFilterChanged>(_onFilterChanged);
    on<RacesFilterSearchRequested>(_onFilterSearch);
    on<RacesFilterOptionsRequested>(_onFilterOptionsRequested);
    on<RacesFilterOptionsNarrowed>(_onFilterOptionsNarrowed);
    on<RacesGlobalResultsReplaced>(_onGlobalResultsReplaced);
    on<RaceDetailRequested>(_onDetailRequested);
    on<RaceDetailResultsLoadMoreRequested>(_onDetailResultsLoadMore);
    on<RaceResultSearchChanged>(_onResultSearchChanged);
    on<RaceResultSearchLoadMoreRequested>(_onResultSearchLoadMore);
    on<RacesLoadMoreRequested>(_onLoadMore);
  }

  Future<void> _onStarted(RacesEvent event, Emitter<RacesState> emit) async {
    emit(
      state.copyWith(
        status: RacesStatus.initial,
        globalSearchResults: [],
        clearError: true,
      ),
    );
  }

  Future<void> _onTypeChanged(
    RacesTypeChanged event,
    Emitter<RacesState> emit,
  ) async {
    // A narrowing answer still in flight belongs to the tab being left.
    _narrowRequestId++;
    emit(
      state.copyWith(
        raceType: event.raceType,
        status: RacesStatus.initial,
        globalSearchResults: [],
        countryFilter: '',
        clubFilter: '',
        seasonYearFilter: '',
        pointNameFilter: '',
        stationNameFilter: '',
        competitorNameFilter: '',
        rankFilter: '',
        birdNumberFilter: '',
        resultSearchCurrentPage: 1,
        resultSearchHasMore: false,
        resultSearchLoadingMore: false,
        // Dropdown options must be re-fetched scoped to the newly active
        // type — otherwise the OLR tab would keep showing the CLUB tab's
        // aggregated options (or vice versa) since they were only ever
        // fetched once, on first load, for whatever tab was active then.
        filterOptions: RaceFilterOptions.empty,
        filterOptionsStatus: RacesFilterOptionsStatus.loading,
        clearError: true,
      ),
    );
    final result = await _repository.getFilterOptions(
      raceType: _raceTypeParam(event.raceType),
    );
    result.fold(
      (f) => emit(
        state.copyWith(filterOptionsStatus: RacesFilterOptionsStatus.error),
      ),
      (options) => emit(
        state.copyWith(
          filterOptions: options,
          filterOptionsStatus: RacesFilterOptionsStatus.loaded,
        ),
      ),
    );
  }

  // Only the newest narrowing answer may land: the user can pick again
  // before the previous request returns.
  int _narrowRequestId = 0;

  Future<void> _onFilterOptionsNarrowed(
    RacesFilterOptionsNarrowed event,
    Emitter<RacesState> emit,
  ) async {
    final requestId = ++_narrowRequestId;
    final result = await _repository.getFilterOptions(
      raceType: _raceTypeParam(state.raceType),
      picks: event.picks,
    );
    if (requestId != _narrowRequestId || isClosed) return;
    // A failed refresh keeps the lists the user already has: narrowing is a
    // convenience, so it must never disable the fields or show an error.
    result.fold(
      (_) {},
      (options) => emit(
        state.copyWith(
          filterOptions: options,
          filterOptionsStatus: RacesFilterOptionsStatus.loaded,
        ),
      ),
    );
  }

  Future<void> _onFilterOptionsRequested(
    RacesFilterOptionsRequested event,
    Emitter<RacesState> emit,
  ) async {
    if (state.filterOptionsStatus == RacesFilterOptionsStatus.loading ||
        state.filterOptionsStatus == RacesFilterOptionsStatus.loaded) {
      return;
    }
    emit(state.copyWith(filterOptionsStatus: RacesFilterOptionsStatus.loading));
    final result = await _repository.getFilterOptions(
      raceType: _raceTypeParam(state.raceType),
    );
    result.fold(
      (f) => emit(
        state.copyWith(filterOptionsStatus: RacesFilterOptionsStatus.error),
      ),
      (options) => emit(
        state.copyWith(
          filterOptions: options,
          filterOptionsStatus: RacesFilterOptionsStatus.loaded,
        ),
      ),
    );
  }

  String _raceTypeParam(RaceType raceType) =>
      raceType == RaceType.club ? 'CLUB' : 'OLR';

  Future<void> _onFilterSearch(
    RacesFilterSearchRequested event,
    Emitter<RacesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: RacesStatus.loading,
        clearError: true,
        countryFilter: event.country,
        clubFilter: event.clubName,
        seasonYearFilter: event.seasonYear,
        stationNameFilter: event.stationName,
        competitorNameFilter: event.competitorName,
        pointNameFilter: event.pointName,
        rankFilter: event.rank,
        birdNumberFilter: event.birdNumber,
        resultStationNameFilter: event.resultStationName,
        resultSeasonFilter: event.resultSeason,
        globalSearchResults: [],
        resultSearchCurrentPage: 1,
        resultSearchHasMore: false,
        resultSearchLoadingMore: false,
      ),
    );

    final result = await _repository.searchResults(
      raceType: state.raceType == RaceType.club ? 'CLUB' : 'OLR',
      birdRingNumber: _nullable(event.birdNumber),
      clubName: _nullable(event.clubName),
      country: _nullable(event.country),
      seasonYear: _nullable(event.seasonYear),
      stationName: _nullable(event.stationName),
      rank: _nullable(event.rank),
      pointName: _nullable(event.pointName),
      competitorName: _nullable(event.competitorName),
      resultStationName: _nullable(event.resultStationName),
      resultSeason: _nullable(event.resultSeason),
      page: 1,
    );
    result.fold(
      (f) => emit(
        state.copyWith(status: RacesStatus.error, errorMessage: f.message),
      ),
      (page) => emit(
        state.copyWith(
          status: RacesStatus.loaded,
          globalSearchResults: page.results,
          resultSearchHasMore: page.hasMore,
          resultSearchCurrentPage: 1,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    RacesLoadMoreRequested event,
    Emitter<RacesState> emit,
  ) async {
    if (!state.hasMore || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true));
    final nextPage = state.currentPage + 1;
    final result = await _repository.getRaces(
      page: nextPage,
      raceType: state.raceType == RaceType.club ? 'CLUB' : 'OLR',
      seasonYear: _nullable(state.seasonYearFilter),
      stationName: _nullable(state.stationNameFilter),
    );
    result.fold(
      (f) => emit(state.copyWith(loadingMore: false)),
      (page) => emit(
        state.copyWith(
          races: [...state.races, ...page.races],
          currentPage: nextPage,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onSearchChanged(
    RacesSearchChanged event,
    Emitter<RacesState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      add(const RacesFilterChanged());
      return;
    }
    emit(
      state.copyWith(
        status: RacesStatus.loading,
        searchQuery: query,
        clearError: true,
      ),
    );
    final result = await _repository.searchResults(q: query, page: 1);
    result.fold(
      (f) => emit(
        state.copyWith(status: RacesStatus.error, errorMessage: f.message),
      ),
      (results) => emit(
        state.copyWith(
          status: RacesStatus.searchResults,
          globalSearchResults: results.results,
          resultSearchHasMore: results.hasMore,
          resultSearchCurrentPage: 1,
          resultSearchLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onFilterChanged(
    RacesFilterChanged event,
    Emitter<RacesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: RacesStatus.loading,
        countryFilter: event.country,
        clubFilter: event.club,
        seasonYearFilter: event.seasonYear,
        pointNameFilter: event.pointName,
        stationNameFilter: event.stationName,
        rankFilter: event.rank,
        birdNumberFilter: event.birdNumber,
        searchQuery: '',
        currentPage: 1,
        hasMore: false,
        loadingMore: false,
        clearError: true,
      ),
    );
    final result = await _repository.getRaces(
      page: 1,
      raceType: state.raceType == RaceType.club ? 'CLUB' : 'OLR',
      seasonYear: _nullable(event.seasonYear),
      stationName: _nullable(event.stationName),
    );
    result.fold(
      (f) => emit(
        state.copyWith(status: RacesStatus.error, errorMessage: f.message),
      ),
      (page) => emit(
        state.copyWith(
          status: RacesStatus.loaded,
          races: page.races,
          currentPage: 1,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onDetailRequested(
    RaceDetailRequested event,
    Emitter<RacesState> emit,
  ) async {
    emit(
      state.copyWith(
        detailStatus: RacesDetailStatus.loading,
        clearDetailError: true,
        detailResults: const [],
        detailResultsHasMore: false,
        detailResultsCurrentPage: 1,
        detailResultsLoadingMore: false,
      ),
    );
    final result = await _repository.getRaceDetail(event.raceId);
    final resultsPage = await _repository.getRaceResults(
      event.raceId,
      page: 1,
      competitorName: event.competitorName,
    );
    result.fold(
      (f) => emit(
        state.copyWith(
          detailStatus: RacesDetailStatus.error,
          detailErrorMessage: f.message,
        ),
      ),
      (race) {
        final page = resultsPage.fold(
          (_) => RaceResultPage(
            results: event.competitorName == null
                ? race.results
                : race.results
                      .where(
                        (r) =>
                            r.competitorName.toLowerCase() ==
                            event.competitorName!.toLowerCase(),
                      )
                      .toList(),
            hasMore: false,
          ),
          (p) => p,
        );
        emit(
          state.copyWith(
            detailStatus: RacesDetailStatus.loaded,
            selectedRace: race,
            detailResults: page.results,
            detailResultsHasMore: page.hasMore,
            detailResultsCurrentPage: 1,
          ),
        );
      },
    );
  }

  Future<void> _onDetailResultsLoadMore(
    RaceDetailResultsLoadMoreRequested event,
    Emitter<RacesState> emit,
  ) async {
    if (!state.detailResultsHasMore || state.detailResultsLoadingMore) return;
    final nextPage = state.detailResultsCurrentPage + 1;
    emit(state.copyWith(detailResultsLoadingMore: true));
    final result = await _repository.getRaceResults(
      event.raceId,
      page: nextPage,
      competitorName: event.competitorName,
    );
    result.fold(
      (f) => emit(state.copyWith(detailResultsLoadingMore: false)),
      (page) => emit(
        state.copyWith(
          detailResults: [...state.detailResults, ...page.results],
          detailResultsHasMore: page.hasMore,
          detailResultsCurrentPage: nextPage,
          detailResultsLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onResultSearchChanged(
    RaceResultSearchChanged event,
    Emitter<RacesState> emit,
  ) async {
    final query = event.query.trim();
    emit(
      state.copyWith(
        resultSearchQuery: query,
        status: query.isEmpty ? RacesStatus.loaded : RacesStatus.loading,
        clearError: true,
      ),
    );
    if (query.isEmpty) {
      emit(
        state.copyWith(
          status: RacesStatus.loaded,
          globalSearchResults: [],
          resultSearchHasMore: false,
          resultSearchCurrentPage: 1,
          resultSearchLoadingMore: false,
        ),
      );
      return;
    }
    final result = await _repository.searchResults(q: query, page: 1);
    result.fold(
      (f) => emit(
        state.copyWith(status: RacesStatus.error, errorMessage: f.message),
      ),
      (results) => emit(
        state.copyWith(
          status: RacesStatus.searchResults,
          globalSearchResults: results.results,
          resultSearchHasMore: results.hasMore,
          resultSearchCurrentPage: 1,
          resultSearchLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onResultSearchLoadMore(
    RaceResultSearchLoadMoreRequested event,
    Emitter<RacesState> emit,
  ) async {
    if (!state.resultSearchHasMore || state.resultSearchLoadingMore) return;
    final nextPage = state.resultSearchCurrentPage + 1;
    emit(state.copyWith(resultSearchLoadingMore: true));
    final result = await _repository.searchResults(
      q: state.resultSearchQuery.isNotEmpty
          ? state.resultSearchQuery
          : state.searchQuery,
      raceType: state.raceType == RaceType.club ? 'CLUB' : 'OLR',
      birdRingNumber: _nullable(state.birdNumberFilter),
      clubName: _nullable(state.clubFilter),
      country: _nullable(state.countryFilter),
      seasonYear: _nullable(state.seasonYearFilter),
      stationName: _nullable(state.stationNameFilter),
      rank: _nullable(state.rankFilter),
      pointName: _nullable(state.pointNameFilter),
      competitorName: _nullable(state.competitorNameFilter),
      resultStationName: _nullable(state.resultStationNameFilter),
      resultSeason: _nullable(state.resultSeasonFilter),
      page: nextPage,
    );
    result.fold(
      (f) => emit(state.copyWith(resultSearchLoadingMore: false)),
      (page) => emit(
        state.copyWith(
          globalSearchResults: [...state.globalSearchResults, ...page.results],
          resultSearchHasMore: page.hasMore,
          resultSearchCurrentPage: nextPage,
          resultSearchLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onGlobalResultsReplaced(
    RacesGlobalResultsReplaced event,
    Emitter<RacesState> emit,
  ) async {
    emit(
      state.copyWith(
        globalSearchResults: event.results,
        resultSearchHasMore: false,
      ),
    );
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
