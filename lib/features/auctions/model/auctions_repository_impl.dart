import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'asset_rating_model.dart';
import 'auction_entry_deposit_model.dart';
import 'deposit_proof_model.dart';
import 'auction_bird_model.dart';
import 'auction_comment_model.dart';
import 'auction_item_model.dart';
import 'auction_model.dart';
import 'auction_create_payload.dart';
import 'auctions_repository.dart';
import 'bid_model.dart';
import 'bird_summary_model.dart';
import 'datasources/auctions_remote_datasource.dart';
import 'seller_term_model.dart';

class AuctionsRepositoryImpl implements AuctionsRepository {
  final AuctionsRemoteDataSource _dataSource;

  const AuctionsRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, AuctionPageResult>> getAuctions({int page = 1}) =>
      _wrap(() => _dataSource.getAuctions(page: page));

  @override
  Future<Either<Failure, List<AuctionModel>>> getActiveAuctions() =>
      _wrap(() => _dataSource.getActiveAuctions());

  @override
  Future<Either<Failure, List<AuctionModel>>> getUpcomingAuctions() =>
      _wrap(() => _dataSource.getUpcomingAuctions());

  @override
  Future<Either<Failure, List<AuctionModel>>> getEndingSoon({int minutes = 60}) =>
      _wrap(() => _dataSource.getEndingSoon(minutes: minutes));

  @override
  Future<Either<Failure, List<AuctionModel>>> getMyAuctions({String? status}) =>
      _wrap(() => _dataSource.getMyAuctions(status: status));

  @override
  Future<Either<Failure, AuctionModel>> getAuctionDetail(int id) =>
      _wrap(() => _dataSource.getAuctionDetail(id));

  @override
  Future<Either<Failure, AuctionItemModel>> getAuctionItemDetail(int id) =>
      _wrap(() => _dataSource.getAuctionItemDetail(id));

  @override
  Future<Either<Failure, BidModel>> placeBid(
    int itemId,
    double amount, {
    String? bidMode,
  }) =>
      _wrap(() => _dataSource.placeBid(itemId, amount, bidMode: bidMode));

  @override
  Future<Either<Failure, List<BidModel>>> getBidsForItem(int itemId) =>
      _wrap(() => _dataSource.getBidsForItem(itemId));

  @override
  Future<Either<Failure, AuctionModel>> createAuction(AuctionCreatePayload payload) =>
      _wrap(() => _dataSource.createAuction(payload));

  @override
  Future<Either<Failure, void>> cancelAuction(int id) =>
      _wrap(() => _dataSource.cancelAuction(id));

  @override
  Future<Either<Failure, void>> closeAuction(int id) =>
      _wrap(() => _dataSource.closeAuction(id));

  @override
  Future<Either<Failure, AuctionModel>> updateAuction(
    int id, {
    String? title,
    String? description,
    String? tags,
    DateTime? startTime,
    DateTime? endTime,
  }) =>
      _wrap(() => _dataSource.updateAuction(
            id,
            title: title,
            description: description,
            tags: tags,
            startTime: startTime,
            endTime: endTime,
          ));

  @override
  Future<Either<Failure, AuctionModel>> reactivateAuction(
    int id, {
    required DateTime startTime,
    required DateTime endTime,
  }) =>
      _wrap(() => _dataSource.reactivateAuction(
            id,
            startTime: startTime,
            endTime: endTime,
          ));

  @override
  Future<Either<Failure, void>> deleteAuction(int id) =>
      _wrap(() => _dataSource.deleteAuction(id));

  @override
  Future<Either<Failure, BidPageResult>> getMyBids({int page = 1}) =>
      _wrap(() => _dataSource.getMyBids(page: page));

  @override
  Future<Either<Failure, List<BirdSummaryModel>>> getSellerBirds({
    bool mineOnly = false,
    bool availableForAuction = false,
    bool? isMarketListed,
  }) =>
      _wrap(() => _dataSource.getSellerBirds(
            mineOnly: mineOnly,
            availableForAuction: availableForAuction,
            isMarketListed: isMarketListed,
          ));

  @override
  Future<Either<Failure, List<AssetRatingModel>>> getAssetRatings(int assetId) =>
      _wrap(() => _dataSource.getAssetRatings(assetId));

  // ── Auction Birds ─────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, AuctionBirdModel>> createAuctionBird(Map<String, dynamic> data) =>
      _wrap(() => _dataSource.createAuctionBird(data));

  @override
  Future<Either<Failure, List<AuctionBirdModel>>> getAuctionBirds() =>
      _wrap(() => _dataSource.getAuctionBirds());

  @override
  Future<Either<Failure, AuctionBirdModel>> updateAuctionBird(int id, Map<String, dynamic> data) =>
      _wrap(() => _dataSource.updateAuctionBird(id, data));

  @override
  Future<Either<Failure, void>> deleteAuctionBird(int id) =>
      _wrap(() => _dataSource.deleteAuctionBird(id));

  // ── Seller Terms ──────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<SellerTermModel>>> getSellerTerms() =>
      _wrap(() => _dataSource.getSellerTerms());

  @override
  Future<Either<Failure, SellerTermModel>> createSellerTerm(String title, String body) =>
      _wrap(() => _dataSource.createSellerTerm(title, body));

  @override
  Future<Either<Failure, SellerTermModel>> updateSellerTerm(int id, String title, String body) =>
      _wrap(() => _dataSource.updateSellerTerm(id, title, body));

  @override
  Future<Either<Failure, void>> deleteSellerTerm(int id) =>
      _wrap(() => _dataSource.deleteSellerTerm(id));

  // ── Item Discussion ───────────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<AuctionCommentModel>>> getItemComments(int itemId) =>
      _wrap(() => _dataSource.getItemComments(itemId));

  @override
  Future<Either<Failure, AuctionCommentModel>> postItemComment(
    int itemId,
    String body, {
    int? parentId,
  }) =>
      _wrap(() => _dataSource.postItemComment(itemId, body, parentId: parentId));

  @override
  Future<Either<Failure, void>> deleteItemComment(int commentId) =>
      _wrap(() => _dataSource.deleteItemComment(commentId));

  // ── Post-win: wins & deposits (عربون) ─────────────────────────────────────

  @override
  Future<Either<Failure, List<AuctionItemModel>>> getMyWins() =>
      _wrap(() => _dataSource.getMyWins());

  @override
  Future<Either<Failure, DepositProofModel>> submitDepositProof({
    required int itemId,
    required int tierDays,
    required String paymentMethod,
    required PlatformFile proofFile,
  }) =>
      _wrap(() => _dataSource.submitDepositProof(
            itemId: itemId,
            tierDays: tierDays,
            paymentMethod: paymentMethod,
            proofFile: proofFile,
          ));

  @override
  Future<Either<Failure, DepositProofModel>> approveDepositProof(int proofId) =>
      _wrap(() => _dataSource.approveDepositProof(proofId));

  @override
  Future<Either<Failure, DepositProofModel>> rejectDepositProof(int proofId, {String? reason}) =>
      _wrap(() => _dataSource.rejectDepositProof(proofId, reason: reason));

  // ── Pre-bid entry deposit (عربون الدخول) — independent from DepositProof ──

  @override
  Future<Either<Failure, AuctionEntryDepositModel>> submitEntryDeposit({
    required int auctionId,
    required String paymentMethod,
    required PlatformFile proofFile,
  }) =>
      _wrap(() => _dataSource.submitEntryDeposit(
            auctionId: auctionId,
            paymentMethod: paymentMethod,
            proofFile: proofFile,
          ));

  @override
  Future<Either<Failure, List<AuctionEntryDepositModel>>> getEntryDeposits(
          {int? auctionId}) =>
      _wrap(() => _dataSource.getEntryDeposits(auctionId: auctionId));

  @override
  Future<Either<Failure, AuctionEntryDepositModel>> approveEntryDeposit(int id) =>
      _wrap(() => _dataSource.approveEntryDeposit(id));

  @override
  Future<Either<Failure, AuctionEntryDepositModel>> rejectEntryDeposit(int id,
          {String? reason}) =>
      _wrap(() => _dataSource.rejectEntryDeposit(id, reason: reason));

  @override
  Future<Either<Failure, AuctionEntryDepositModel>> markEntryDepositRefunded(
          int id) =>
      _wrap(() => _dataSource.markEntryDepositRefunded(id));

  Future<Either<Failure, T>> _wrap<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    return ServerFailure(e.message);
  }
}
