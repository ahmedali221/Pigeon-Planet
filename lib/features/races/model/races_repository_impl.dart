import 'package:dartz/dartz.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/races_remote_datasource.dart';
import 'race_model.dart';
import 'races_repository.dart';

class RacesRepositoryImpl implements RacesRepository {
  final RacesRemoteDataSource _dataSource;

  const RacesRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, RacePage>> getRaces({
    int page = 1,
    String? raceType,
    String? seasonYear,
    String? stationName,
  }) async {
    try {
      final racePage = await _dataSource.getRaces(
        page: page,
        raceType: raceType,
        seasonYear: seasonYear,
        stationName: stationName,
      );
      return Right(racePage);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, RaceModel>> getRaceDetail(int raceId) async {
    try {
      final race = await _dataSource.getRaceDetail(raceId);
      return Right(race);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, RaceResultPage>> getRaceResults(
    int raceId, {
    int page = 1,
    String? competitorName,
  }) async {
    try {
      final resultPage = await _dataSource.getRaceResults(
        raceId,
        page: page,
        competitorName: competitorName,
      );
      return Right(resultPage);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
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
    int page = 1,
  }) async {
    try {
      final list = await _dataSource.searchResults(
        q: q,
        birdRingNumber: birdRingNumber,
        competitorName: competitorName,
        raceId: raceId,
        raceType: raceType,
        clubName: clubName,
        country: country,
        seasonYear: seasonYear,
        stationName: stationName,
        rank: rank,
        pointName: pointName,
        resultStationName: resultStationName,
        resultSeason: resultSeason,
        page: page,
      );
      return Right(list);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, RaceFilterOptions>> getFilterOptions({
    String? raceType,
    Map<String, String> picks = const {},
  }) async {
    try {
      final options = await _dataSource.getFilterOptions(
        raceType: raceType,
        picks: picks,
      );
      return Right(options);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    return ServerFailure(e.message);
  }
}
