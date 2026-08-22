part of 'races_bloc.dart';

enum RacesStatus { initial, loading, loaded, searchResults, error }

enum RacesDetailStatus { initial, loading, loaded, error }

enum RacesFilterOptionsStatus { initial, loading, loaded, error }

enum RaceType { club, olr }

class RacesState extends Equatable {
  final RacesStatus status;
  final RacesDetailStatus detailStatus;
  final List<RaceModel> races;
  final List<RaceResultModel> globalSearchResults;
  final bool resultSearchHasMore;
  final int resultSearchCurrentPage;
  final bool resultSearchLoadingMore;
  final RaceModel? selectedRace;
  final List<RaceResultModel> detailResults;
  final bool detailResultsHasMore;
  final int detailResultsCurrentPage;
  final bool detailResultsLoadingMore;
  final String searchQuery;
  final String resultSearchQuery;
  // ── Active race type ──────────────────────────────────────────────────────
  final RaceType raceType;
  // ── Club race filters ─────────────────────────────────────────────────────
  final String countryFilter;
  final String clubFilter;
  final String seasonYearFilter;
  // ── OLR race filters ──────────────────────────────────────────────────────
  final String pointNameFilter;
  final String stationNameFilter;
  final String rankFilter;
  final String birdNumberFilter;
  // ── competitorName covers "Competitor Name" (Club) + "Hobbyist Name" (OLR)
  final String competitorNameFilter;
  // ── Per-result station/season (a single OLR race/upload can span several
  // stations and legs), distinct from stationNameFilter/seasonYearFilter
  // above which target the parent race's own station_name/season_year.
  final String resultStationNameFilter;
  final String resultSeasonFilter;
  // ── Filter options loaded from backend ───────────────────────────────────
  final RaceFilterOptions filterOptions;
  final RacesFilterOptionsStatus filterOptionsStatus;
  // ── Errors / pagination ───────────────────────────────────────────────────
  final String? errorMessage;
  final String? detailErrorMessage;
  final int currentPage;
  final bool hasMore;
  final bool loadingMore;

  const RacesState({
    this.status = RacesStatus.initial,
    this.detailStatus = RacesDetailStatus.initial,
    this.races = const [],
    this.globalSearchResults = const [],
    this.resultSearchHasMore = false,
    this.resultSearchCurrentPage = 1,
    this.resultSearchLoadingMore = false,
    this.selectedRace,
    this.detailResults = const [],
    this.detailResultsHasMore = false,
    this.detailResultsCurrentPage = 1,
    this.detailResultsLoadingMore = false,
    this.searchQuery = '',
    this.resultSearchQuery = '',
    this.raceType = RaceType.club,
    this.countryFilter = '',
    this.clubFilter = '',
    this.seasonYearFilter = '',
    this.pointNameFilter = '',
    this.stationNameFilter = '',
    this.rankFilter = '',
    this.birdNumberFilter = '',
    this.competitorNameFilter = '',
    this.resultStationNameFilter = '',
    this.resultSeasonFilter = '',
    this.filterOptions = RaceFilterOptions.empty,
    this.filterOptionsStatus = RacesFilterOptionsStatus.initial,
    this.errorMessage,
    this.detailErrorMessage,
    this.currentPage = 1,
    this.hasMore = false,
    this.loadingMore = false,
  });

  bool get hasActiveFilters {
    if (raceType == RaceType.club) {
      return countryFilter.isNotEmpty ||
          clubFilter.isNotEmpty ||
          seasonYearFilter.isNotEmpty;
    }
    return pointNameFilter.isNotEmpty ||
        stationNameFilter.isNotEmpty ||
        competitorNameFilter.isNotEmpty ||
        seasonYearFilter.isNotEmpty ||
        rankFilter.isNotEmpty ||
        birdNumberFilter.isNotEmpty ||
        resultStationNameFilter.isNotEmpty ||
        resultSeasonFilter.isNotEmpty;
  }

  RacesState copyWith({
    RacesStatus? status,
    RacesDetailStatus? detailStatus,
    List<RaceModel>? races,
    List<RaceResultModel>? globalSearchResults,
    bool? resultSearchHasMore,
    int? resultSearchCurrentPage,
    bool? resultSearchLoadingMore,
    RaceModel? selectedRace,
    List<RaceResultModel>? detailResults,
    bool? detailResultsHasMore,
    int? detailResultsCurrentPage,
    bool? detailResultsLoadingMore,
    String? searchQuery,
    String? resultSearchQuery,
    RaceType? raceType,
    String? countryFilter,
    String? clubFilter,
    String? seasonYearFilter,
    String? pointNameFilter,
    String? stationNameFilter,
    String? rankFilter,
    String? birdNumberFilter,
    String? competitorNameFilter,
    String? resultStationNameFilter,
    String? resultSeasonFilter,
    RaceFilterOptions? filterOptions,
    RacesFilterOptionsStatus? filterOptionsStatus,
    String? errorMessage,
    String? detailErrorMessage,
    bool clearError = false,
    bool clearDetailError = false,
    bool clearSelectedRace = false,
    int? currentPage,
    bool? hasMore,
    bool? loadingMore,
  }) {
    return RacesState(
      status: status ?? this.status,
      detailStatus: detailStatus ?? this.detailStatus,
      races: races ?? this.races,
      globalSearchResults: globalSearchResults ?? this.globalSearchResults,
      resultSearchHasMore: resultSearchHasMore ?? this.resultSearchHasMore,
      resultSearchCurrentPage:
          resultSearchCurrentPage ?? this.resultSearchCurrentPage,
      resultSearchLoadingMore:
          resultSearchLoadingMore ?? this.resultSearchLoadingMore,
      selectedRace:
          clearSelectedRace ? null : (selectedRace ?? this.selectedRace),
      detailResults: detailResults ?? this.detailResults,
      detailResultsHasMore: detailResultsHasMore ?? this.detailResultsHasMore,
      detailResultsCurrentPage:
          detailResultsCurrentPage ?? this.detailResultsCurrentPage,
      detailResultsLoadingMore:
          detailResultsLoadingMore ?? this.detailResultsLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      resultSearchQuery: resultSearchQuery ?? this.resultSearchQuery,
      raceType: raceType ?? this.raceType,
      countryFilter: countryFilter ?? this.countryFilter,
      clubFilter: clubFilter ?? this.clubFilter,
      seasonYearFilter: seasonYearFilter ?? this.seasonYearFilter,
      pointNameFilter: pointNameFilter ?? this.pointNameFilter,
      stationNameFilter: stationNameFilter ?? this.stationNameFilter,
      rankFilter: rankFilter ?? this.rankFilter,
      birdNumberFilter: birdNumberFilter ?? this.birdNumberFilter,
      competitorNameFilter: competitorNameFilter ?? this.competitorNameFilter,
      resultStationNameFilter:
          resultStationNameFilter ?? this.resultStationNameFilter,
      resultSeasonFilter: resultSeasonFilter ?? this.resultSeasonFilter,
      filterOptions: filterOptions ?? this.filterOptions,
      filterOptionsStatus: filterOptionsStatus ?? this.filterOptionsStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      detailErrorMessage: clearDetailError
          ? null
          : (detailErrorMessage ?? this.detailErrorMessage),
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        detailStatus,
        races,
        globalSearchResults,
        resultSearchHasMore,
        resultSearchCurrentPage,
        resultSearchLoadingMore,
        selectedRace,
        detailResults,
        detailResultsHasMore,
        detailResultsCurrentPage,
        detailResultsLoadingMore,
        searchQuery,
        resultSearchQuery,
        raceType,
        countryFilter,
        clubFilter,
        seasonYearFilter,
        pointNameFilter,
        stationNameFilter,
        rankFilter,
        birdNumberFilter,
        competitorNameFilter,
        resultStationNameFilter,
        resultSeasonFilter,
        filterOptions,
        filterOptionsStatus,
        errorMessage,
        detailErrorMessage,
        currentPage,
        hasMore,
        loadingMore,
      ];
}
