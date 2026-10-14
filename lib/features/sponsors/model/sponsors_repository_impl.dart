import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/sponsors_remote_datasource.dart';
import 'sponsor_model.dart';
import 'sponsors_repository.dart';

class SponsorsRepositoryImpl implements SponsorsRepository {
  final SponsorsRemoteDataSource _dataSource;

  SponsorsRepositoryImpl(this._dataSource);

  Failure _handleError(Object e) {
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is ApiException) return ServerFailure(e.message);
    if (e is DioException) {
      final inner = e.error;
      if (inner is NetworkException) return NetworkFailure(inner.message);
      if (inner is UnauthorizedException) return UnauthorizedFailure(inner.message);
      if (inner is ApiException) return ServerFailure(inner.message);
    }
    return const ServerFailure();
  }

  @override
  Future<Either<Failure, List<SponsorModel>>> getSponsors({int? sellerId}) async {
    try {
      return Right(await _dataSource.getSponsors(sellerId: sellerId));
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
