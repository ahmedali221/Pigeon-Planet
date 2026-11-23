import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../pedigree_bird_counts_model.dart';
import '../pedigree_bird_model.dart';
import 'pedigree_birds_remote_datasource.dart';

class RealPedigreeBirdsRemoteDataSource
    implements PedigreeBirdsRemoteDataSource {
  final DioClient _dio;

  const RealPedigreeBirdsRemoteDataSource(this._dio);

  @override
  Future<List<PedigreeBirdModel>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    final birds = <PedigreeBirdModel>[];
    int page = 1;
    while (true) {
      final response = await _dio.get(
        ApiConstants.pedigreeBirds,
        // Backend caps page_size at 500 (default 20). Fewer round trips
        // matters most on the Loft page, which loads every bird.
        queryParameters: {...?filters, 'page': page, 'page_size': 500},
      );
      final data = response.data;
      final List<dynamic> results;
      String? next;
      if (data is Map) {
        results = (data['results'] as List<dynamic>?) ?? const [];
        next = data['next'] as String?;
      } else {
        results = data as List<dynamic>;
        next = null;
      }
      birds.addAll(
        results.map(
          (e) => PedigreeBirdModel.fromJson(e as Map<String, dynamic>),
        ),
      );
      if (next == null || results.isEmpty) break;
      page += 1;
    }
    return birds;
  }

  @override
  Future<PedigreeBirdCountsModel> getBirdCounts() async {
    final response = await _dio.get(ApiConstants.pedigreeBirdCounts);
    return PedigreeBirdCountsModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PedigreeBirdModel> getBird(int id) async {
    final response = await _dio.get(ApiConstants.pedigreeBirdDetail(id));
    return PedigreeBirdModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PedigreeBirdModel> createBird(Map<String, dynamic> payload) async {
    final response = await _dio.post(ApiConstants.pedigreeBirds, data: payload);
    return PedigreeBirdModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PedigreeBirdModel> updateBird(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final response = await _dio.patch(
      ApiConstants.pedigreeBirdDetail(id),
      data: payload,
    );
    return PedigreeBirdModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBird(int id) async {
    await _dio.delete(ApiConstants.pedigreeBirdDetail(id));
  }
}
