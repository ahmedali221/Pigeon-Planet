import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import 'agent_request_model.dart';
import 'electronic_clock_model.dart';

abstract class ClocksRepository {
  Future<Either<Failure, List<ElectronicClockModel>>> getClocks({
    String? search,
    bool inStockOnly,
  });
  Future<Either<Failure, ElectronicClockModel>> getClockDetail(int id);
  Future<Either<Failure, List<ClockAgentModel>>> getAgents();
  Future<Either<Failure, ClockOrderModel>> placeOrder({
    required int clockId,
    required int quantity,
    String note,
    int? promotionGrantId,
    int? paymentMethodId,
    String? proofUrl,
    String paymentNote,
  });
  Future<Either<Failure, ClockOrderModel>> submitPaymentProof({
    required int orderId,
    required String proofUrl,
    required int paymentMethodId,
    String note,
  });
  Future<Either<Failure, List<ClockOrderModel>>> getMyOrders();

  // Agent request flow
  Future<Either<Failure, List<AgentConditionModel>>> getAgentConditions();
  Future<Either<Failure, List<AvailableGovernorate>>> getAvailableGovernorates();
  Future<Either<Failure, AgentRequestModel>> submitAgentRequest({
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
  Future<Either<Failure, List<AgentRequestModel>>> getMyAgentRequests();
  Future<Either<Failure, AgentRequestModel>> revokeAgentRequest(int id);
}
