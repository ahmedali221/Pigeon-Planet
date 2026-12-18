import 'package:file_picker/file_picker.dart';

import '../asset_rating_model.dart';
import '../auction_bird_model.dart';
import '../auction_comment_model.dart';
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
  /// [maxPages] caps how many pages are walked — pass 1 for a homepage
  /// teaser section that only needs the first page, omit for screens that
  /// back a full list (defaults to the existing 20-page walk).
  Future<List<AuctionModel>> getActiveAuctions({int maxPages});
  /// One seller room's auctions — scopes the global auction list to a
  /// single SellerProfile (a "room"), e.g. for a customer browsing that
  /// room's listings specifically rather than the whole marketplace.
  Future<List<AuctionModel>> getRoomAuctions({
    required int ownerId,
    String? status,
  });
  Future<List<AuctionModel>> getUpcomingAuctions({int maxPages});
  Future<List<AuctionModel>> getEndingSoon({int minutes = 60});
  Future<List<AuctionModel>> getMyAuctions({String? status});
  Future<AuctionModel> getAuctionDetail(int id);
  Future<AuctionItemModel> getAuctionItemDetail(int id);
  Future<BidModel> placeBid(int itemId, double amount, {String? bidMode});
  Future<List<BidModel>> getBidsForItem(int itemId);
  Future<void> challengeBidder(int itemId, int targetBidId);
  Future<void> pickRival(int itemId, int targetBidId);
  Future<AuctionModel> createAuction(AuctionCreatePayload payload);
  /// How many Lucky-Wheel-granted free-auction credits the requesting
  /// seller currently has available to redeem instead of a package.
  Future<int> getFreeAuctionCreditCount();

  /// Seller's decision after an instant-auction winner never paid:
  /// `second_bidder`, `relist` or `archived`.
  Future<void> resolveUnpaidWin(int itemId, String action);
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
}
