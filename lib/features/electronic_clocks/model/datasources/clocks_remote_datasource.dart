import '../agent_request_model.dart';
import '../electronic_clock_model.dart';

abstract class ClocksRemoteDataSource {
  Future<List<ElectronicClockModel>> getClocks({String? search, bool inStockOnly});
  Future<ElectronicClockModel> getClockDetail(int id);
  Future<List<ClockAgentModel>> getAgents();
  Future<ClockOrderModel> placeOrder({
    required int clockId,
    required int quantity,
    String note,
    int? promotionGrantId,
    int? paymentMethodId,
    String? proofUrl,
    String paymentNote,
  });
  Future<ClockOrderModel> submitPaymentProof({
    required int orderId,
    required String proofUrl,
    required int paymentMethodId,
    String note,
  });
  Future<List<ClockOrderModel>> getMyOrders();

  // Agent request flow
  Future<List<AgentConditionModel>> getAgentConditions();
  Future<List<AvailableGovernorate>> getAvailableGovernorates();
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
  });
  Future<List<AgentRequestModel>> getMyAgentRequests();
  Future<AgentRequestModel> revokeAgentRequest(int id);
}
