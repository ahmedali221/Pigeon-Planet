import '../../../home/model/seller_model.dart';
import '../loft_addition_request_model.dart';
import '../ownership_transfer_model.dart';

abstract class TransfersRemoteDataSource {
  Future<List<OwnershipTransferModel>> getTransfers({int? assetId});
  Future<OwnershipTransferModel> createTransfer({
    required int assetId,
    required int toProfileId,
    String? note,
  });
  Future<List<SellerModel>> searchSellers(String query);

  Future<List<LoftAdditionRequestModel>> getLoftAdditionRequests({
    String? role,
    String? birdPublicId,
    String? status,
  });
  Future<LoftAdditionRequestModel> createLoftAdditionRequest(
    String birdPublicId,
  );
  Future<LoftAdditionRequestModel> approveLoftAdditionRequest(int id);
  Future<LoftAdditionRequestModel> rejectLoftAdditionRequest(
    int id, {
    String? ownerNote,
  });
}
