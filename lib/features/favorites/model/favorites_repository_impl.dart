import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/favorites_remote_datasource.dart';
import 'favorite_model.dart';
import 'favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesRemoteDataSource _dataSource;

  FavoritesRepositoryImpl(this._dataSource);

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
  Future<Either<Failure, List<FavoriteModel>>> getFavorites() async {
    try {
      return Right(await _dataSource.getFavorites());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, FavoriteModel>> addFavorite({
    int? assetId,
    int? auctionItemId,
  }) async {
    try {
      return Right(
        await _dataSource.addFavorite(
          assetId: assetId,
          auctionItemId: auctionItemId,
        ),
      );
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(int favoriteId) async {
    try {
      await _dataSource.removeFavorite(favoriteId);
      return const Right(null);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleFavorite({
    int? assetId,
    int? auctionItemId,
  }) async {
    try {
      return Right(
        await _dataSource.toggleFavorite(
          assetId: assetId,
          auctionItemId: auctionItemId,
        ),
      );
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
