import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../pedigree_medication_model.dart';
import 'pedigree_medications_remote_datasource.dart';

class RealPedigreeMedicationsRemoteDataSource
    implements PedigreeMedicationsRemoteDataSource {
  final DioClient _dio;

  const RealPedigreeMedicationsRemoteDataSource(this._dio);

  @override
  Future<List<PedigreeMedicationModel>> list() async {
    final medications = <PedigreeMedicationModel>[];
    int page = 1;
    while (true) {
      final response = await _dio.get(
        ApiConstants.pedigreeMedications,
        queryParameters: {'page': page},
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
      medications.addAll(
        results.map(
          (e) => PedigreeMedicationModel.fromJson(e as Map<String, dynamic>),
        ),
      );
      if (next == null || results.isEmpty) break;
      page += 1;
    }
    return medications;
  }

  @override
  Future<PedigreeMedicationModel> createMedication(
    Map<String, dynamic> payload,
  ) async {
    final response = await _dio.post(
      ApiConstants.pedigreeMedications,
      data: payload,
    );
    return PedigreeMedicationModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PedigreeMedicationModel> updateMedication(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final response = await _dio.patch(
      ApiConstants.pedigreeMedicationDetail(id),
      data: payload,
    );
    return PedigreeMedicationModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<void> deleteMedication(int id) async {
    await _dio.delete(ApiConstants.pedigreeMedicationDetail(id));
  }
}
