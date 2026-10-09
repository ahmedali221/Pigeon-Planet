import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../ad_request_model.dart';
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
    required String description,
  }) async {
    try {
      await _dataSource.submitInquiry(description: description);
      return const Right(null);
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AdRequestModel>> fetchAdRequest(
    int adRequestId,
  ) async {
    try {
      return Right(await _dataSource.fetchAdRequest(adRequestId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AdRequestModel>> sendAdRequestMessage({
    required int adRequestId,
    required String body,
  }) async {
    try {
      return Right(
        await _dataSource.sendAdRequestMessage(
          adRequestId: adRequestId,
          body: body,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
