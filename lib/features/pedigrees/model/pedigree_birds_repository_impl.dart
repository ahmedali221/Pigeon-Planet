import 'package:dartz/dartz.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/pedigree_birds_remote_datasource.dart';
import 'pedigree_bird_counts_model.dart';
import 'pedigree_bird_model.dart';
import 'pedigree_birds_repository.dart';

class PedigreeBirdsRepositoryImpl implements PedigreeBirdsRepository {
  final PedigreeBirdsRemoteDataSource _dataSource;

  const PedigreeBirdsRepositoryImpl(this._dataSource);

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is ForbiddenException) return ForbiddenFailure(e.message);
    return ServerFailure(e.message);
  }

  @override
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    try {
      return Right(await _dataSource.listAllBirds(filters: filters));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeBirdCountsModel>> getBirdCounts() async {
    try {
      return Right(await _dataSource.getBirdCounts());
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> getBird(int id) async {
    try {
      return Right(await _dataSource.getBird(id));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> createBird(
    Map<String, dynamic> payload,
  ) async {
    try {
      return Right(await _dataSource.createBird(payload));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> updateBird(
    int id,
    Map<String, dynamic> payload,
  ) async {
    try {
      return Right(await _dataSource.updateBird(id, payload));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBird(int id) async {
    try {
      await _dataSource.deleteBird(id);
      return const Right(unit);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
