import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../datasources/support_remote_datasource.dart';
import '../support_contact_model.dart';
import 'support_repository.dart';

class SupportRepositoryImpl implements SupportRepository {
  final SupportRemoteDataSource _dataSource;

  const SupportRepositoryImpl(this._dataSource);

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    return ServerFailure(e.message);
  }

  @override
  Future<Either<Failure, SupportContactModel>> fetchContact() async {
    try {
      return Right(await _dataSource.fetchContact());
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage(String body) async {
    try {
      await _dataSource.sendMessage(body);
      return const Right(null);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
