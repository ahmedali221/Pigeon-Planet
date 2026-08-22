import 'package:file_picker/file_picker.dart';

import '../asset_rating_model.dart';
import '../auction_bird_model.dart';
import '../auction_comment_model.dart';
import '../auction_entry_deposit_model.dart';
import '../auction_item_model.dart';
import '../auction_model.dart';
import '../auction_create_payload.dart';
import '../bid_model.dart';
import '../bird_summary_model.dart';
import '../deposit_proof_model.dart';
import '../seller_term_model.dart';

typedef AuctionPageResult = ({List<AuctionModel> items, bool hasMore});
typedef BidPageResult = ({List<BidModel> items, bool hasMore});

abstract class AuctionsRemoteDataSource {
  Future<AuctionPageResult> getAuctions({int page = 1});
  Future<List<AuctionModel>> getActiveAuctions();
  Future<List<AuctionModel>> getUpcomingAuctions();
  Future<List<AuctionModel>> getEndingSoon({int minutes = 60});
  Future<List<AuctionModel>> getMyAuctions({String? status});
  Future<AuctionModel> getAuctionDetail(int id);
  Future<AuctionItemModel> getAuctionItemDetail(int id);
  Future<BidModel> placeBid(int itemId, double amount, {String? bidMode});
  Future<List<BidModel>> getBidsForItem(int itemId);
  Future<AuctionModel> createAuction(AuctionCreatePayload payload);
  Future<void> cancelAuction(int id);
  Future<void> closeAuction(int id);
  Future<AuctionModel> updateAuction(
    int id, {
    String? title,
    String? description,
    String? tags,
    DateTime? startTime,
    DateTime? endTime,
  });
  Future<AuctionModel> reactivateAuction(
    int id, {
    required DateTime startTime,
    required DateTime endTime,
  });
  Future<void> deleteAuction(int id);
  Future<BidPageResult> getMyBids({int page = 1});
  Future<List<BirdSummaryModel>> getSellerBirds({
    bool mineOnly = false,
    bool availableForAuction = false,
    bool? isMarketListed,
  });
  Future<List<AssetRatingModel>> getAssetRatings(int assetId);

  // ── Auction Birds ─────────────────────────────────────────────────────────
  Future<AuctionBirdModel> createAuctionBird(Map<String, dynamic> data);
  Future<List<AuctionBirdModel>> getAuctionBirds();
  Future<AuctionBirdModel> updateAuctionBird(int id, Map<String, dynamic> data);
  Future<void> deleteAuctionBird(int id);

  // ── Seller Terms ──────────────────────────────────────────────────────────
  Future<List<SellerTermModel>> getSellerTerms();
  Future<SellerTermModel> createSellerTerm(String title, String body);
  Future<SellerTermModel> updateSellerTerm(int id, String title, String body);
  Future<void> deleteSellerTerm(int id);

  // ── Item Discussion ───────────────────────────────────────────────────────
  Future<List<AuctionCommentModel>> getItemComments(int itemId);
  Future<AuctionCommentModel> postItemComment(
    int itemId,
    String body, {
    int? parentId,
  });
  Future<void> deleteItemComment(int commentId);

  // ── Post-win: wins & deposits (عربون) ─────────────────────────────────────
  Future<List<AuctionItemModel>> getMyWins();
  Future<DepositProofModel> submitDepositProof({
    required int itemId,
    required int tierDays,
    required String paymentMethod,
    required PlatformFile proofFile,
  });
  Future<DepositProofModel> approveDepositProof(int proofId);
  Future<DepositProofModel> rejectDepositProof(int proofId, {String? reason});

  // ── Pre-bid entry deposit (عربون الدخول) — independent from DepositProof ──
  Future<AuctionEntryDepositModel> submitEntryDeposit({
    required int auctionId,
    required String paymentMethod,
    required PlatformFile proofFile,
  });
  Future<List<AuctionEntryDepositModel>> getEntryDeposits({int? auctionId});
  Future<AuctionEntryDepositModel> approveEntryDeposit(int id);
  Future<AuctionEntryDepositModel> rejectEntryDeposit(int id, {String? reason});
  Future<AuctionEntryDepositModel> markEntryDepositRefunded(int id);
}
