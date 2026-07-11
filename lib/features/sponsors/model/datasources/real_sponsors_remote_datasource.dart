import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../sponsor_model.dart';
import 'sponsors_remote_datasource.dart';

class RealSponsorsRemoteDataSource implements SponsorsRemoteDataSource {
  final DioClient _dio;

  RealSponsorsRemoteDataSource(this._dio);

  @override
  Future<List<SponsorModel>> getSponsors({int? sellerId}) async {
    final response = await _dio.get(
      ApiConstants.sponsors,
      queryParameters: sellerId != null ? {'seller_id': sellerId} : null,
    );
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
        .map((e) => SponsorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
