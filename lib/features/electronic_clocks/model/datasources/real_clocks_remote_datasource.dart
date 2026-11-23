import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../agent_request_model.dart';
import '../electronic_clock_model.dart';
import 'clocks_remote_datasource.dart';

class RealClocksRemoteDataSource implements ClocksRemoteDataSource {
  final DioClient _dio;

  RealClocksRemoteDataSource(this._dio);

  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final List<dynamic> items;
    if (data is Map && data.containsKey('results')) {
      items = data['results'] as List<dynamic>? ?? [];
    } else if (data is List) {
      items = data;
    } else {
      items = [];
    }
    return items.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<ElectronicClockModel>> getClocks({
    String? search,
    bool inStockOnly = false,
  }) async {
    final params = <String, dynamic>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (inStockOnly) params['in_stock'] = 'true';
    final response = await _dio.get(ApiConstants.clocks, queryParameters: params);
    return _parseList(response.data, ElectronicClockModel.fromJson);
  }

  @override
  Future<ElectronicClockModel> getClockDetail(int id) async {
    final response = await _dio.get(ApiConstants.clockDetail(id));
    return ElectronicClockModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<ClockAgentModel>> getAgents() async {
    final response = await _dio.get(ApiConstants.clockAgents);
    return _parseList(response.data, ClockAgentModel.fromJson);
  }

  @override
  Future<ClockOrderModel> placeOrder({
    required int clockId,
    required int quantity,
    String note = '',
    int? promotionGrantId,
    int? paymentMethodId,
    String? proofUrl,
    String paymentNote = '',
  }) async {
    // Order + chosen payment method + proof go in one atomic call, so an
    // order is never created before the buyer picks how to pay.
    final response = await _dio.post(
      ApiConstants.clockOrders,
      data: {
        'clock': clockId,
        'quantity': quantity,
        if (note.isNotEmpty) 'buyer_note': note,
        'promotion_grant_id': ?promotionGrantId,
        'payment_method': ?paymentMethodId,
        'payment_proof': ?proofUrl,
        if (paymentNote.isNotEmpty) 'payment_note': paymentNote,
      },
    );
    return ClockOrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ClockOrderModel> submitPaymentProof({
    required int orderId,
    required String proofUrl,
    required int paymentMethodId,
    String note = '',
  }) async {
    final response = await _dio.post(
      ApiConstants.clockOrderPay(orderId),
      data: {
        'payment_proof': proofUrl,
        'payment_method': paymentMethodId,
        if (note.isNotEmpty) 'note': note,
      },
    );
    return ClockOrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<ClockOrderModel>> getMyOrders() async {
    final response = await _dio.get(ApiConstants.clockOrders);
    return _parseList(response.data, ClockOrderModel.fromJson);
  }

  @override
  Future<List<AgentConditionModel>> getAgentConditions() async {
    final response = await _dio.get(ApiConstants.agentConditions);
    return _parseList(response.data, AgentConditionModel.fromJson);
  }

  @override
  Future<List<AvailableGovernorate>> getAvailableGovernorates() async {
    final response = await _dio.get(ApiConstants.availableGovernorates);
    final data = response.data;
    final list = data is List ? data : (data['results'] as List? ?? []);
    return list
        .map((e) => AvailableGovernorate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AgentRequestModel> submitAgentRequest({
    required String name,
    required String imageUrl,
    required String phone,
    required String whatsappNumber,
    required String email,
    required String country,
    required String clubName,
    required String description,
    required String governorate,
    required String documentUrl,
  }) async {
    final response = await _dio.post(
      ApiConstants.agentRequests,
      data: {
        'name': name,
        if (imageUrl.isNotEmpty) 'image_url': imageUrl,
        'phone': phone,
        if (whatsappNumber.isNotEmpty) 'whatsapp_number': whatsappNumber,
        if (email.isNotEmpty) 'email': email,
        if (country.isNotEmpty) 'country': country,
        if (clubName.isNotEmpty) 'club_name': clubName,
        'description': description,
        'governorate': governorate,
        'document_url': documentUrl,
      },
    );
    return AgentRequestModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<AgentRequestModel>> getMyAgentRequests() async {
    final response = await _dio.get(ApiConstants.agentRequests);
    return _parseList(response.data, AgentRequestModel.fromJson);
  }

  @override
  Future<AgentRequestModel> revokeAgentRequest(int id) async {
    final response = await _dio.post(ApiConstants.agentRequestRevoke(id));
    return AgentRequestModel.fromJson(response.data as Map<String, dynamic>);
  }
}
