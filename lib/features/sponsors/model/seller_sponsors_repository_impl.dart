import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/seller_sponsors_remote_datasource.dart';
import 'seller_sponsor_model.dart';
import 'seller_sponsors_repository.dart';

class SellerSponsorsRepositoryImpl implements SellerSponsorsRepository {
  final SellerSponsorsRemoteDataSource _dataSource;

  SellerSponsorsRepositoryImpl(this._dataSource);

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
  Future<Either<Failure, List<SellerSponsorModel>>> getMySponsors() async {
    try {
      return Right(await _dataSource.getMySponsors());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, SellerSponsorModel>> showSponsor(int id) async {
    try {
      return Right(await _dataSource.showSponsor(id));
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, SellerSponsorModel>> hideSponsor(int id) async {
    try {
      return Right(await _dataSource.hideSponsor(id));
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
