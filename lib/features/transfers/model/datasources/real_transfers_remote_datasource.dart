import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../home/model/seller_model.dart';
import '../loft_addition_request_model.dart';
import '../ownership_transfer_model.dart';
import 'transfers_remote_datasource.dart';

class RealTransfersRemoteDataSource implements TransfersRemoteDataSource {
  final DioClient _dio;

  const RealTransfersRemoteDataSource(this._dio);

  OwnershipTransferModel _parse(dynamic data) =>
      OwnershipTransferModel.fromJson(data as Map<String, dynamic>);

  List<OwnershipTransferModel> _parseList(dynamic data) {
    List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else {
      throw ServerException(
        localizedText(
          ar: 'تنسيق الاستجابة غير متوقع',
          en: 'Unexpected response format',
        ),
        'Unexpected response format',
      );
    }
    return items.map(_parse).toList();
  }

  @override
  Future<List<OwnershipTransferModel>> getTransfers({int? assetId}) async {
    final queryParams = assetId != null ? {'asset_id': assetId} : null;
    final response = await _dio.get(
      ApiConstants.transfers,
      queryParameters: queryParams,
    );
    return _parseList(response.data);
  }

  @override
  Future<OwnershipTransferModel> createTransfer({
    required int assetId,
    required int toProfileId,
    String? note,
  }) async {
    final response = await _dio.post(
      ApiConstants.transfers,
      data: {
        'asset_id': assetId,
        'to_profile_id': toProfileId,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    return _parse(response.data);
  }

  @override
  Future<List<SellerModel>> searchSellers(String query) async {
    final response = await _dio.get(
      ApiConstants.feedSellersList,
      queryParameters: {'search': query, 'page_size': 20},
    );
    final data = response.data;
    List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else {
      throw ServerException(
        localizedText(
          ar: 'تنسيق الاستجابة غير متوقع',
          en: 'Unexpected response format',
        ),
        'Unexpected response format',
      );
    }
    return items
        .map((e) => SellerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Loft addition requests ────────────────────────────────────────────

  @override
  Future<List<LoftAdditionRequestModel>> getLoftAdditionRequests({
    String? role,
    String? birdPublicId,
    String? status,
  }) async {
    final response = await _dio.get(
      ApiConstants.loftAdditionRequests,
      queryParameters: {
        if (role != null) 'role': role,
        if (birdPublicId != null) 'bird_public_id': birdPublicId,
        if (status != null) 'status': status,
      },
    );
    final data = response.data;
    List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else {
      throw ServerException(
        localizedText(
          ar: 'تنسيق الاستجابة غير متوقع',
          en: 'Unexpected response format',
        ),
        'Unexpected response format',
      );
    }
    return items
        .map(
          (e) =>
              LoftAdditionRequestModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<LoftAdditionRequestModel> createLoftAdditionRequest(
    String birdPublicId,
  ) async {
    final response = await _dio.post(
      ApiConstants.loftAdditionRequestCreate,
      data: {'bird_public_id': birdPublicId},
    );
    return LoftAdditionRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<LoftAdditionRequestModel> approveLoftAdditionRequest(int id) async {
    final response = await _dio.post(
      ApiConstants.approveLoftAdditionRequest(id),
    );
    return LoftAdditionRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<LoftAdditionRequestModel> rejectLoftAdditionRequest(
    int id, {
    String? ownerNote,
  }) async {
    final response = await _dio.post(
      ApiConstants.rejectLoftAdditionRequest(id),
      data: {if (ownerNote != null) 'owner_note': ownerNote},
    );
    return LoftAdditionRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
