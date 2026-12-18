import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../popup_ad_model.dart';
import 'app_ads_remote_datasource.dart';

class RealAppAdsRemoteDataSource implements AppAdsRemoteDataSource {
  final DioClient _dio;

  const RealAppAdsRemoteDataSource(this._dio);

  List<dynamic> _items(dynamic data) => data is List
      ? data
      : (data is Map ? (data['results'] as List<dynamic>? ?? []) : const []);

  @override
  Future<List<String>> fetchTickerMessages() async {
    final response = await _dio.get(ApiConstants.announcementsTicker);
    return _items(response.data)
        .map(
          (j) => (j as Map<String, dynamic>)['text']?.toString().trim() ?? '',
        )
        .where((text) => text.isNotEmpty)
        .toList();
  }

  @override
  Future<List<PopupAdModel>> fetchPopupAds(String screen) async {
    final response = await _dio.get(
      ApiConstants.announcementsPopups,
      queryParameters: {'screen': screen},
    );
    return _items(response.data)
        .map((j) => PopupAdModel.fromJson(j as Map<String, dynamic>))
        .where((ad) => ad.imageUrl.isNotEmpty)
        .toList();
  }
}
