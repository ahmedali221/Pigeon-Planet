import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/locale/localized_text.dart';
import '../seller_product_model.dart';
import 'seller_products_datasource.dart';

class RealSellerProductsDataSource implements SellerProductsDataSource {
  final DioClient _dio;

  const RealSellerProductsDataSource(this._dio);

  static const _categoryEndpoints = {
    'birds': ApiConstants.birds,
    'supplies': ApiConstants.supplies,
    'accessories': ApiConstants.accessories,
    'feeds': ApiConstants.feeds,
    'supplements': ApiConstants.supplements,
  };

  @override
  Future<int> getSellerProfileId() async {
    final response = await _dio.get(ApiConstants.mySellers);
    final data = response.data;

    List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else if (data is Map && data.containsKey('id')) {
      return data['id'] as int;
    } else {
      throw ServerException(
        localizedText(
          ar: 'تعذر تحديد ملف البائع',
          en: 'Could not resolve seller profile',
        ),
        'Could not resolve seller profile',
      );
    }

    if (items.isEmpty) {
      throw ServerException(
        localizedText(
          ar: 'تعذر تحديد ملف البائع',
          en: 'Could not resolve seller profile',
        ),
        'Could not resolve seller profile',
      );
    }

    // Prefer the profile the backend considers active
    final active = items.cast<Map<String, dynamic>>().firstWhere(
      (p) => p['is_active'] == true,
      orElse: () => items.first as Map<String, dynamic>,
    );
    return active['id'] as int;
  }

  @override
  Future<SellerProductsPageResult> getProducts({
    required int profileId,
    String? category,
    int page = 1,
  }) async {
    final categories = category != null
        ? [category]
        : _categoryEndpoints.keys.toList();
    final results = <SellerProductModel>[];
    bool hasMore = false;

    for (final cat in categories) {
      final endpoint = _categoryEndpoints[cat];
      if (endpoint == null) continue;

      final response = await _dio.get(
        endpoint,
        queryParameters: {'owner': profileId, 'page': page},
      );

      final data = response.data;
      List<dynamic> items;
      if (data is Map && data.containsKey('results')) {
        items = data['results'] as List<dynamic>? ?? [];
        if (data['next'] != null) hasMore = true;
      } else if (data is List) {
        items = data;
      } else {
        continue;
      }

      results.addAll(
        items.whereType<Map<String, dynamic>>().map(
          (e) => SellerProductModel.fromJson(e, cat),
        ),
      );
    }

    return (products: results, hasMore: hasMore);
  }

  @override
  Future<SellerProductModel> createProduct(
    String category,
    Map<String, dynamic> data,
  ) async {
    final endpoint = _categoryEndpoints[category];
    if (endpoint == null) {
      throw ServerException(
        localizedText(
          ar: 'فئة غير معروفة: $category',
          en: 'Unknown category: $category',
        ),
        'Unknown category: $category',
      );
    }
    final response = await _dio.post(endpoint, data: data);
    return SellerProductModel.fromJson(
      response.data as Map<String, dynamic>,
      category,
    );
  }

  @override
  Future<SellerProductModel> updateProduct(
    String category,
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch('/assets/$category/$id/', data: data);
    return SellerProductModel.fromJson(
      response.data as Map<String, dynamic>,
      category,
    );
  }

  @override
  Future<void> deleteProduct(String category, int id) async {
    await _dio.delete('/assets/$category/$id/');
  }
}
