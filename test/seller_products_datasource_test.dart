import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/constants/api_constants.dart';
import 'package:pigeon_planet/core/network/dio_client.dart';
import 'package:pigeon_planet/features/seller_products/model/datasources/real_seller_products_datasource.dart';

/// Serves [perCategory] items per endpoint, 20 per page, and 404s past the
/// last page like DRF's PageNumberPagination.
class _FakeDio implements DioClient {
  _FakeDio(this.perCategory);

  final Map<String, int> perCategory;
  final requests = <String>[];

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final page = queryParameters!['page'] as int;
    requests.add('$path?page=$page');
    final total = perCategory[path] ?? 0;
    final start = (page - 1) * 20;
    if (page > 1 && start >= total) {
      throw DioException(requestOptions: RequestOptions(path: path));
    }
    final end = (start + 20).clamp(0, total);
    return Response(
      requestOptions: RequestOptions(path: path),
      data: {
        'count': total,
        'next': end < total ? 'next' : null,
        'results': [
          for (var i = start; i < end; i++)
            {'id': i, 'title': '$path $i', 'price': '1.00', 'currency': 'EGP'},
        ],
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('loads every page of each category independently', () async {
    final dio = _FakeDio({
      ApiConstants.supplies: 45,
      ApiConstants.feeds: 3,
      ApiConstants.supplements: 20,
    });
    final products = await RealSellerProductsDataSource(dio)
        .getProducts(profileId: 49);

    expect(products.where((p) => p.category == 'supplies').length, 45);
    expect(products.where((p) => p.category == 'feeds').length, 3);
    expect(products.where((p) => p.category == 'supplements').length, 20);
    expect(products.length, 68);
    // feeds has one page, so it must never be asked for page 2.
    expect(dio.requests, isNot(contains('${ApiConstants.feeds}?page=2')));
  });

  test('category filter only queries that category', () async {
    final dio = _FakeDio({ApiConstants.supplies: 21});
    final products = await RealSellerProductsDataSource(dio)
        .getProducts(profileId: 49, category: 'supplies');

    expect(products.length, 21);
    expect(dio.requests, [
      '${ApiConstants.supplies}?page=1',
      '${ApiConstants.supplies}?page=2',
    ]);
  });
}
