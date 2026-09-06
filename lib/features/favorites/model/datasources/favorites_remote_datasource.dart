import '../favorite_model.dart';

abstract class FavoritesRemoteDataSource {
  Future<List<FavoriteModel>> getFavorites();
  Future<FavoriteModel> addFavorite({int? assetId, int? auctionItemId});
  Future<void> removeFavorite(int favoriteId);

  /// Single round-trip toggle — caller doesn't need to know the favorite
  /// row id, just the target being favorited/unfavorited. Returns the new
  /// is_favorited state.
  Future<bool> toggleFavorite({int? assetId, int? auctionItemId});
}
