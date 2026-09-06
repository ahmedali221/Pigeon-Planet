import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../datasources/advertise_remote_datasource.dart';
import 'advertise_repository.dart';

class AdvertiseRepositoryImpl implements AdvertiseRepository {
  final AdvertiseRemoteDataSource _dataSource;

  const AdvertiseRepositoryImpl(this._dataSource);

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    return ServerFailure(e.message);
  }

  @override
  Future<Either<Failure, void>> submitInquiry({
    required String title,
    required String description,
  }) async {
    try {
      await _dataSource.submitInquiry(title: title, description: description);
      return const Right(null);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
