import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'favorite_model.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, List<FavoriteModel>>> getFavorites();
  Future<Either<Failure, FavoriteModel>> addFavorite({
    int? assetId,
    int? auctionItemId,
  });
  Future<Either<Failure, void>> removeFavorite(int favoriteId);
  Future<Either<Failure, bool>> toggleFavorite({
    int? assetId,
    int? auctionItemId,
  });
}
