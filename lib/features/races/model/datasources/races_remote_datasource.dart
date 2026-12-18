import '../race_model.dart';

abstract class RacesRemoteDataSource {
  Future<RacePage> getRaces({
    int page,
    String? raceType,
    String? seasonYear,
    String? stationName,
  });
  Future<RaceModel> getRaceDetail(int raceId);
  Future<RaceResultPage> getRaceResults(
    int raceId, {
    int page,
    String? competitorName,
  });
  Future<RaceResultPage> searchResults({
    String? q,
    String? birdRingNumber,
    String? competitorName,
    int? raceId,
    // Scopes the search to one race type — always sent by the CLUB/OLR
    // filter tabs so a broad/empty search on one tab can't surface the
    // other type's results.
    String? raceType,
    String? clubName,
    String? country,
    String? seasonYear,
    String? stationName,
    String? rank,
    String? pointName,
    // OLR-only: per-result station/season (a single OLR race/upload can span
    // several stations and legs), distinct from seasonYear/stationName above
    // which target the parent race's own season_year/station_name.
    String? resultStationName,
    String? resultSeason,
    int page,
  });
  // Scopes dropdown options to one race type — always sent by the CLUB/OLR
  // filter tabs so each tab's dropdowns are aggregated only from races of
  // that same type (mirrors the race_type scoping on searchResults above).
  //
  // [picks] are the dropdown values the user already chose (backend filter
  // names such as result_season / point_name); every list in the answer is
  // narrowed by the picks of the OTHER dropdowns.
  Future<RaceFilterOptions> getFilterOptions({
    String? raceType,
    Map<String, String> picks = const {},
  });
}
