import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../favorite_model.dart';
import 'favorites_remote_datasource.dart';

class RealFavoritesRemoteDataSource implements FavoritesRemoteDataSource {
  final DioClient _dio;

  RealFavoritesRemoteDataSource(this._dio);

  @override
  Future<List<FavoriteModel>> getFavorites() async {
    final response = await _dio.get(ApiConstants.favorites);
    final data = response.data;
    final List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else {
      items = [];
    }
    return items
        .map((e) => FavoriteModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FavoriteModel> addFavorite({int? assetId, int? auctionItemId}) async {
    final response = await _dio.post(
      ApiConstants.favorites,
      data: {
        'asset_id': ?assetId,
        'auction_item_id': ?auctionItemId,
      },
    );
    return FavoriteModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> removeFavorite(int favoriteId) async {
    await _dio.delete(ApiConstants.favoriteDetail(favoriteId));
  }

  @override
  Future<bool> toggleFavorite({int? assetId, int? auctionItemId}) async {
    final response = await _dio.post(
      '${ApiConstants.favorites}toggle/',
      data: {
        'asset_id': ?assetId,
        'auction_item_id': ?auctionItemId,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return data['is_favorited'] as bool? ?? false;
  }
}
