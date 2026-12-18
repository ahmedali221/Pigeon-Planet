import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'race_model.dart';

abstract class RacesRepository {
  Future<Either<Failure, RacePage>> getRaces({
    int page,
    String? raceType,
    String? seasonYear,
    String? stationName,
  });
  Future<Either<Failure, RaceModel>> getRaceDetail(int raceId);
  Future<Either<Failure, RaceResultPage>> getRaceResults(
    int raceId, {
    int page,
    String? competitorName,
  });
  Future<Either<Failure, RaceResultPage>> searchResults({
    String? q,
    String? birdRingNumber,
    String? competitorName,
    int? raceId,
    String? raceType,
    String? clubName,
    String? country,
    String? seasonYear,
    String? stationName,
    String? rank,
    String? pointName,
    String? resultStationName,
    String? resultSeason,
    int page,
  });
  Future<Either<Failure, RaceFilterOptions>> getFilterOptions({
    String? raceType,
    Map<String, String> picks = const {},
  });
}
