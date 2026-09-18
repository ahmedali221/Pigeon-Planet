// Shared hand-rolled fakes for auctions bloc tests (seller side).
//
// Not a test file itself (doesn't end in `_test.dart`) so `flutter test`
// won't try to run it directly — it's imported by the actual *_test.dart
// files below. Follows the same hand-rolled-fake pattern used in
// test/lucky_wheel_test.dart (this repo has no mocktail/mockito/bloc_test).
import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/auctions/model/asset_rating_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_comment_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_create_payload.dart';
import 'package:pigeon_planet/features/auctions/model/auction_item_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_raffle_win_model.dart';
import 'package:pigeon_planet/features/auctions/model/bid_model.dart';
import 'package:pigeon_planet/features/auctions/model/bird_summary_model.dart';
import 'package:pigeon_planet/features/auctions/model/datasources/auctions_remote_datasource.dart';
import 'package:pigeon_planet/features/auctions/model/deposit_proof_model.dart';
import 'package:pigeon_planet/features/auctions/model/seller_term_model.dart';
import 'package:pigeon_planet/features/favorites/model/favorite_model.dart';
import 'package:pigeon_planet/features/favorites/model/favorites_repository.dart';
import 'package:pigeon_planet/features/races/model/race_model.dart';
import 'package:pigeon_planet/features/races/model/races_repository.dart';

/// Hand-rolled fake implementing the full [AuctionsRemoteDataSource]
/// interface. Every method not explicitly wired up by a test throws
/// [UnimplementedError] so an unexpected call fails loudly instead of
/// silently returning a meaningless default.
class FakeAuctionsRemoteDataSource implements AuctionsRemoteDataSource {
  // ── Configurable return values / behavior ─────────────────────────────
  List<AuctionModel> myAuctions = const [];
  AuctionModel? auctionDetail;
  AuctionItemModel? itemDetail;
  /// Overrides [itemDetail] when set — lets a test change what
  /// getAuctionItemDetail returns between calls (e.g. before/after a
  /// deposit-proof approve/reject reload).
  AuctionItemModel Function(int id)? itemDetailProvider;
  List<BidModel> itemBids = const [];
  AuctionModel? createdAuction;
  Object? createAuctionError;
  AuctionRaffleWinModel? raffleWin;
  List<SellerTermModel> sellerTerms = const [];
  SellerTermModel? createdTerm;
  List<AuctionBirdModel> auctionBirds = const [];
  AuctionBirdModel? createdBird;
  DepositProofModel? approvedDepositProof;
  DepositProofModel? rejectedDepositProof;
  Object? approveDepositError;

  // ── Call capture ────────────────────────────────────────────────────
  AuctionCreatePayload? lastCreatePayload;
  final List<int> deletedAuctionBirdIds = [];
  int cancelAuctionCallCount = 0;
  int? lastCancelledAuctionId;
  int closeAuctionCallCount = 0;
  int? lastClosedAuctionId;
  int challengeBidderCallCount = 0;
  int? lastChallengeTargetBidId;
  int pickRivalCallCount = 0;
  int? lastRivalTargetBidId;
  int fulfillRaffleCallCount = 0;
  int approveDepositCallCount = 0;
  int? lastApprovedProofId;
  int rejectDepositCallCount = 0;
  int? lastRejectedProofId;
  String? lastRejectReason;

  @override
  Future<AuctionModel> createAuction(AuctionCreatePayload payload) async {
    lastCreatePayload = payload;
    if (createAuctionError != null) throw createAuctionError!;
    return createdAuction!;
  }

  @override
  Future<void> deleteAuctionBird(int id) async {
    deletedAuctionBirdIds.add(id);
  }

  @override
  Future<List<AuctionModel>> getMyAuctions({String? status}) async =>
      myAuctions;

  @override
  Future<AuctionModel> getAuctionDetail(int id) async => auctionDetail!;

  @override
  Future<AuctionItemModel> getAuctionItemDetail(int id) async =>
      itemDetailProvider != null ? itemDetailProvider!(id) : itemDetail!;

  @override
  Future<List<BidModel>> getBidsForItem(int itemId) async => itemBids;

  @override
  Future<void> cancelAuction(int id) async {
    cancelAuctionCallCount++;
    lastCancelledAuctionId = id;
  }

  @override
  Future<void> closeAuction(int id) async {
    closeAuctionCallCount++;
    lastClosedAuctionId = id;
  }

  @override
  Future<AuctionRaffleWinModel> fulfillRaffle(int auctionId) async {
    fulfillRaffleCallCount++;
    return raffleWin!;
  }

  @override
  Future<void> challengeBidder(int itemId, int targetBidId) async {
    challengeBidderCallCount++;
    lastChallengeTargetBidId = targetBidId;
  }

  @override
  Future<void> pickRival(int itemId, int targetBidId) async {
    pickRivalCallCount++;
    lastRivalTargetBidId = targetBidId;
  }

  @override
  Future<List<SellerTermModel>> getSellerTerms() async => sellerTerms;

  @override
  Future<SellerTermModel> createSellerTerm(String title, String body) async =>
      createdTerm!;

  @override
  Future<List<AuctionBirdModel>> getAuctionBirds() async => auctionBirds;

  @override
  Future<AuctionBirdModel> createAuctionBird(Map<String, dynamic> data) async =>
      createdBird!;

  // ── Everything else: unused by these tests ─────────────────────────────

  @override
  Future<AuctionPageResult> getAuctions({int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<AuctionModel>> getActiveAuctions({int maxPages = 20}) =>
      throw UnimplementedError();

  @override
  Future<List<AuctionModel>> getRoomAuctions({
    required int ownerId,
    String? status,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<AuctionModel>> getUpcomingAuctions({int maxPages = 20}) =>
      throw UnimplementedError();

  @override
  Future<List<AuctionModel>> getEndingSoon({int minutes = 60}) =>
      throw UnimplementedError();

  @override
  Future<BidModel> placeBid(int itemId, double amount, {String? bidMode}) =>
      throw UnimplementedError();

  @override
  Future<int> getFreeAuctionCreditCount() => throw UnimplementedError();

  @override
  Future<AuctionModel> updateAuction(
    int id, {
    String? title,
    String? description,
    String? tags,
    DateTime? startTime,
    DateTime? endTime,
  }) =>
      throw UnimplementedError();

  @override
  Future<AuctionModel> reactivateAuction(
    int id, {
    required DateTime startTime,
    required DateTime endTime,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> deleteAuction(int id) => throw UnimplementedError();

  @override
  Future<BidPageResult> getMyBids({int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<BirdSummaryModel>> getSellerBirds({
    bool mineOnly = false,
    bool availableForAuction = false,
    bool? isMarketListed,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<AssetRatingModel>> getAssetRatings(int assetId) =>
      throw UnimplementedError();

  @override
  Future<AuctionBirdModel> updateAuctionBird(
    int id,
    Map<String, dynamic> data,
  ) =>
      throw UnimplementedError();

  @override
  Future<SellerTermModel> updateSellerTerm(
    int id,
    String title,
    String body,
  ) =>
      throw UnimplementedError();

  @override
  Future<void> deleteSellerTerm(int id) => throw UnimplementedError();

  @override
  Future<List<AuctionCommentModel>> getItemComments(int itemId) =>
      throw UnimplementedError();

  @override
  Future<AuctionCommentModel> postItemComment(
    int itemId,
    String body, {
    int? parentId,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> deleteItemComment(int commentId) => throw UnimplementedError();

  @override
  Future<List<AuctionItemModel>> getMyWins() => throw UnimplementedError();

  @override
  Future<DepositProofModel> submitDepositProof({
    required int itemId,
    required int tierDays,
    required String paymentMethod,
    required PlatformFile proofFile,
  }) =>
      throw UnimplementedError();

  @override
  Future<DepositProofModel> approveDepositProof(int proofId) async {
    approveDepositCallCount++;
    lastApprovedProofId = proofId;
    if (approveDepositError != null) throw approveDepositError!;
    return approvedDepositProof!;
  }

  @override
  Future<DepositProofModel> rejectDepositProof(
    int proofId, {
    String? reason,
  }) async {
    rejectDepositCallCount++;
    lastRejectedProofId = proofId;
    lastRejectReason = reason;
    return rejectedDepositProof!;
  }
}

/// Minimal fake — none of the seller flows under test touch races, except
/// the racing-auction-type path which these tests deliberately avoid.
class FakeRacesRepository implements RacesRepository {
  @override
  Future<Either<Failure, RacePage>> getRaces({
    int page = 1,
    String? raceType,
    String? seasonYear,
    String? stationName,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, RaceModel>> getRaceDetail(int raceId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, RaceResultPage>> getRaceResults(
    int raceId, {
    int page = 1,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, RaceResultPage>> searchResults({
    String? q,
    String? birdRingNumber,
    String? competitorName,
    int? raceId,
    String? raceType,
    String? clubName,
    String? country,
    String? seasonYear,
    String? stationName,
    String? rank,
    String? pointName,
    String? resultStationName,
    String? resultSeason,
    int page = 1,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, RaceFilterOptions>> getFilterOptions({
    String? raceType,
  }) =>
      throw UnimplementedError();
}

/// Minimal fake — no seller-side auction flow under test touches favorites.
class FakeFavoritesRepository implements FavoritesRepository {
  @override
  Future<Either<Failure, List<FavoriteModel>>> getFavorites() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, FavoriteModel>> addFavorite({
    int? assetId,
    int? auctionItemId,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> removeFavorite(int favoriteId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, bool>> toggleFavorite({
    int? assetId,
    int? auctionItemId,
  }) =>
      throw UnimplementedError();
}
