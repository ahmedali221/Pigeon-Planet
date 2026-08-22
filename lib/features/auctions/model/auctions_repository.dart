import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/error/failures.dart';
import 'asset_rating_model.dart';
import 'auction_entry_deposit_model.dart';
import 'deposit_proof_model.dart';
import 'auction_bird_model.dart';
import 'auction_comment_model.dart';
import 'auction_item_model.dart';
import 'auction_model.dart';
import 'auction_create_payload.dart';
import 'bid_model.dart';
import 'bird_summary_model.dart';
import 'datasources/auctions_remote_datasource.dart';
import 'seller_term_model.dart';

abstract class AuctionsRepository {
  Future<Either<Failure, AuctionPageResult>> getAuctions({int page = 1});
  Future<Either<Failure, List<AuctionModel>>> getActiveAuctions();
  Future<Either<Failure, List<AuctionModel>>> getUpcomingAuctions();
  Future<Either<Failure, List<AuctionModel>>> getEndingSoon({int minutes = 60});
  Future<Either<Failure, List<AuctionModel>>> getMyAuctions({String? status});
  Future<Either<Failure, AuctionModel>> getAuctionDetail(int id);
  Future<Either<Failure, AuctionItemModel>> getAuctionItemDetail(int id);
  Future<Either<Failure, BidModel>> placeBid(
    int itemId,
    double amount, {
    String? bidMode,
  });
  Future<Either<Failure, List<BidModel>>> getBidsForItem(int itemId);
  Future<Either<Failure, AuctionModel>> createAuction(AuctionCreatePayload payload);
  Future<Either<Failure, void>> cancelAuction(int id);
  Future<Either<Failure, void>> closeAuction(int id);
  Future<Either<Failure, AuctionModel>> updateAuction(
    int id, {
    String? title,
    String? description,
    String? tags,
    DateTime? startTime,
    DateTime? endTime,
  });
  Future<Either<Failure, AuctionModel>> reactivateAuction(
    int id, {
    required DateTime startTime,
    required DateTime endTime,
  });
  Future<Either<Failure, void>> deleteAuction(int id);
  Future<Either<Failure, BidPageResult>> getMyBids({int page = 1});
  Future<Either<Failure, List<BirdSummaryModel>>> getSellerBirds({
    bool mineOnly = false,
    bool availableForAuction = false,
    bool? isMarketListed,
  });
  Future<Either<Failure, List<AssetRatingModel>>> getAssetRatings(int assetId);

  // ── Auction Birds ─────────────────────────────────────────────────────────
  Future<Either<Failure, AuctionBirdModel>> createAuctionBird(Map<String, dynamic> data);
  Future<Either<Failure, List<AuctionBirdModel>>> getAuctionBirds();
  Future<Either<Failure, AuctionBirdModel>> updateAuctionBird(int id, Map<String, dynamic> data);
  Future<Either<Failure, void>> deleteAuctionBird(int id);

  // ── Seller Terms ──────────────────────────────────────────────────────────
  Future<Either<Failure, List<SellerTermModel>>> getSellerTerms();
  Future<Either<Failure, SellerTermModel>> createSellerTerm(String title, String body);
  Future<Either<Failure, SellerTermModel>> updateSellerTerm(int id, String title, String body);
  Future<Either<Failure, void>> deleteSellerTerm(int id);

  // ── Item Discussion ───────────────────────────────────────────────────────
  Future<Either<Failure, List<AuctionCommentModel>>> getItemComments(int itemId);
  Future<Either<Failure, AuctionCommentModel>> postItemComment(
    int itemId,
    String body, {
    int? parentId,
  });
  Future<Either<Failure, void>> deleteItemComment(int commentId);

  // ── Post-win: wins & deposits (عربون) ─────────────────────────────────────
  Future<Either<Failure, List<AuctionItemModel>>> getMyWins();
  Future<Either<Failure, DepositProofModel>> submitDepositProof({
    required int itemId,
    required int tierDays,
    required String paymentMethod,
    required PlatformFile proofFile,
  });
  Future<Either<Failure, DepositProofModel>> approveDepositProof(int proofId);
  Future<Either<Failure, DepositProofModel>> rejectDepositProof(int proofId, {String? reason});

  // ── Pre-bid entry deposit (عربون الدخول) — independent from DepositProof ──
  Future<Either<Failure, AuctionEntryDepositModel>> submitEntryDeposit({
    required int auctionId,
    required String paymentMethod,
    required PlatformFile proofFile,
  });
  Future<Either<Failure, List<AuctionEntryDepositModel>>> getEntryDeposits({int? auctionId});
  Future<Either<Failure, AuctionEntryDepositModel>> approveEntryDeposit(int id);
  Future<Either<Failure, AuctionEntryDepositModel>> rejectEntryDeposit(int id, {String? reason});
  Future<Either<Failure, AuctionEntryDepositModel>> markEntryDepositRefunded(int id);
}
