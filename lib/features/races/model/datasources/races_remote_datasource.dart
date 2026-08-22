import '../race_model.dart';

abstract class RacesRemoteDataSource {
  Future<RacePage> getRaces({int page, String? raceType, String? seasonYear, String? stationName});
  Future<RaceModel> getRaceDetail(int raceId);
  Future<RaceResultPage> getRaceResults(int raceId, {int page});
  Future<RaceResultPage> searchResults({
    String? q,
    String? birdRingNumber,
    String? competitorName,
    int? raceId,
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
  Future<RaceFilterOptions> getFilterOptions();
}
