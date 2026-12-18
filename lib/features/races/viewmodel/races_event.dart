part of 'races_bloc.dart';

abstract class RacesEvent extends Equatable {
  const RacesEvent();

  @override
  List<Object?> get props => [];
}

class RacesStarted extends RacesEvent {
  const RacesStarted();
}

class RacesRefreshRequested extends RacesEvent {
  const RacesRefreshRequested();
}

class RacesTypeChanged extends RacesEvent {
  final RaceType raceType;
  const RacesTypeChanged(this.raceType);

  @override
  List<Object?> get props => [raceType];
}

class RacesSearchChanged extends RacesEvent {
  final String query;
  const RacesSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class RacesFilterChanged extends RacesEvent {
  // Club filters
  final String country;
  final String club;
  final String seasonYear;
  // OLR filters
  final String pointName;
  final String stationName;
  final String rank;
  final String birdNumber;

  const RacesFilterChanged({
    this.country = '',
    this.club = '',
    this.seasonYear = '',
    this.pointName = '',
    this.stationName = '',
    this.rank = '',
    this.birdNumber = '',
  });

  @override
  List<Object?> get props => [
    country,
    club,
    seasonYear,
    pointName,
    stationName,
    rank,
    birdNumber,
  ];
}

class RaceDetailRequested extends RacesEvent {
  final int raceId;

  /// When set, only this competitor's rows are loaded (race opened from a
  /// by-name search) instead of the whole race.
  final String? competitorName;
  const RaceDetailRequested(this.raceId, {this.competitorName});

  @override
  List<Object?> get props => [raceId, competitorName];
}

class RaceDetailResultsLoadMoreRequested extends RacesEvent {
  final int raceId;
  final String? competitorName;
  const RaceDetailResultsLoadMoreRequested(this.raceId, {this.competitorName});

  @override
  List<Object?> get props => [raceId, competitorName];
}

class RaceResultSearchChanged extends RacesEvent {
  final String query;
  const RaceResultSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class RaceResultSearchLoadMoreRequested extends RacesEvent {
  const RaceResultSearchLoadMoreRequested();
}

class RacesLoadMoreRequested extends RacesEvent {
  const RacesLoadMoreRequested();
}

class RacesFilterSearchRequested extends RacesEvent {
  final String rank;
  final String country;
  final String clubName;

  /// Used for both "Competitor Name" (Club tab) and "Hobbyist Name" (OLR tab)
  /// — both map to competitor_name on the backend.
  final String competitorName;
  final String seasonYear;
  final String stationName;
  final String birdNumber;
  final String pointName;
  // OLR-only: per-result station/season (a single OLR race/upload can span
  // several stations and legs), distinct from seasonYear/stationName above
  // which target the parent race's own season_year/station_name.
  final String resultStationName;
  final String resultSeason;

  const RacesFilterSearchRequested({
    this.rank = '',
    this.country = '',
    this.clubName = '',
    this.competitorName = '',
    this.seasonYear = '',
    this.stationName = '',
    this.birdNumber = '',
    this.pointName = '',
    this.resultStationName = '',
    this.resultSeason = '',
  });

  @override
  List<Object?> get props => [
    rank,
    country,
    clubName,
    competitorName,
    seasonYear,
    stationName,
    birdNumber,
    pointName,
    resultStationName,
    resultSeason,
  ];
}

class RacesFilterOptionsRequested extends RacesEvent {
  const RacesFilterOptionsRequested();
}

/// Re-fetches the dropdown lists narrowed by what the user already picked
/// (season → point → station, season → station → country → club). Empty
/// [picks] restores the full lists.
class RacesFilterOptionsNarrowed extends RacesEvent {
  /// Backend filter name -> picked value, e.g. {'result_season': '2024'}.
  final Map<String, String> picks;
  const RacesFilterOptionsNarrowed(this.picks);

  @override
  List<Object?> get props => [picks];
}

/// Replaces the global search results list wholesale — used when "select
/// all" has walked every remaining page itself (see [_FilterScrollLayoutState]
/// in races_page.dart) and needs the full set reflected in state so it's
/// actually selectable/downloadable, not just a local widget-side list.
class RacesGlobalResultsReplaced extends RacesEvent {
  final List<RaceResultModel> results;
  const RacesGlobalResultsReplaced(this.results);

  @override
  List<Object?> get props => [results];
}
