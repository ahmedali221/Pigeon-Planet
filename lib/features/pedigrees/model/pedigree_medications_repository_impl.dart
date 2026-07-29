import 'package:dartz/dartz.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/pedigree_medications_remote_datasource.dart';
import 'pedigree_medication_model.dart';
import 'pedigree_medications_repository.dart';

class PedigreeMedicationsRepositoryImpl
    implements PedigreeMedicationsRepository {
  final PedigreeMedicationsRemoteDataSource _dataSource;

  const PedigreeMedicationsRepositoryImpl(this._dataSource);

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is ForbiddenException) return ForbiddenFailure(e.message);
    return ServerFailure(e.message);
  }

  @override
  Future<Either<Failure, List<PedigreeMedicationModel>>> list() async {
    try {
      return Right(await _dataSource.list());
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeMedicationModel>> createMedication(
    Map<String, dynamic> payload,
  ) async {
    try {
      return Right(await _dataSource.createMedication(payload));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeMedicationModel>> updateMedication(
    int id,
    Map<String, dynamic> payload,
  ) async {
    try {
      return Right(await _dataSource.updateMedication(id, payload));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteMedication(int id) async {
    try {
      await _dataSource.deleteMedication(id);
      return const Right(unit);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
