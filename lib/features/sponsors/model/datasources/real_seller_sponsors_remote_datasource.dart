import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../seller_sponsor_model.dart';
import 'seller_sponsors_remote_datasource.dart';

class RealSellerSponsorsRemoteDataSource
    implements SellerSponsorsRemoteDataSource {
  final DioClient _dio;

  RealSellerSponsorsRemoteDataSource(this._dio);

  @override
  Future<List<SellerSponsorModel>> getMySponsors() async {
    final response = await _dio.get(ApiConstants.mySponsors);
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
        .map((e) => SellerSponsorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SellerSponsorModel> showSponsor(int id) async {
    final response = await _dio.post(ApiConstants.showSponsor(id));
    return SellerSponsorModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SellerSponsorModel> hideSponsor(int id) async {
    final response = await _dio.post(ApiConstants.hideSponsor(id));
    return SellerSponsorModel.fromJson(response.data as Map<String, dynamic>);
  }
}
