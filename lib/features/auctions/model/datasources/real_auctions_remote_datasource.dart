import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../asset_rating_model.dart';
import '../auction_entry_deposit_model.dart';
import '../deposit_proof_model.dart';
import '../auction_bird_model.dart';
import '../auction_comment_model.dart';
import '../auction_item_model.dart';
import '../auction_model.dart';
import '../auction_create_payload.dart';
import '../bid_model.dart';
import '../bird_summary_model.dart';
import '../seller_term_model.dart';
import 'auctions_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealAuctionsRemoteDataSource implements AuctionsRemoteDataSource {
  final DioClient _dio;

  const RealAuctionsRemoteDataSource(this._dio);

  ({List<T> items, bool hasMore}) _parsePage<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (data == null) return (items: <T>[], hasMore: false);
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : <dynamic>[]);
    return (
      items: items.map((j) => fromJson(j as Map<String, dynamic>)).toList(),
      hasMore: data is Map && data['next'] != null,
    );
  }

  List<AuctionModel> _parseList(dynamic data) {
    return _parsePage(data, AuctionModel.fromJson).items;
  }

  /// The lifecycle endpoints (active/upcoming) back entire page sections, so
  /// they must return the full set — walk every page instead of just the
  /// first. Capped as a runaway guard (20 pages × 20 items = 400 auctions).
  Future<List<AuctionModel>> _fetchAllPages(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    const maxPages = 20;
    final all = <AuctionModel>[];
    for (var page = 1; page <= maxPages; page++) {
      final response = await _dio.get(
        path,
        queryParameters: {...?queryParameters, 'page': page},
      );
      final result = _parsePage(response.data, AuctionModel.fromJson);
      all.addAll(result.items);
      if (!result.hasMore) break;
    }
    return all;
  }

  @override
  Future<AuctionPageResult> getAuctions({int page = 1}) async {
    final response = await _dio.get(
      ApiConstants.auctions,
      queryParameters: {'page': page},
    );
    return _parsePage(response.data, AuctionModel.fromJson);
  }

  @override
  Future<List<AuctionModel>> getActiveAuctions() =>
      _fetchAllPages(ApiConstants.auctionsActive);

  @override
  Future<List<AuctionModel>> getUpcomingAuctions() =>
      _fetchAllPages(ApiConstants.auctionsUpcoming);

  @override
  Future<List<AuctionModel>> getEndingSoon({int minutes = 60}) async {
    final response = await _dio.get(
      ApiConstants.auctionsEndingSoon,
      queryParameters: {'minutes': minutes},
    );
    return _parseList(response.data);
  }

  @override
  Future<List<AuctionModel>> getMyAuctions({String? status}) async {
    final response = await _dio.get(
      ApiConstants.auctionsMyAuctions,
      queryParameters: status != null ? {'status': status} : null,
    );
    return _parseList(response.data);
  }

  @override
  Future<AuctionModel> getAuctionDetail(int id) async {
    final response = await _dio.get(ApiConstants.auctionDetail(id));
    return AuctionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuctionItemModel> getAuctionItemDetail(int id) async {
    final response = await _dio.get(ApiConstants.auctionItemDetail(id));
    return AuctionItemModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<BidModel> placeBid(int itemId, double amount, {String? bidMode}) async {
    final response = await _dio.post(
      ApiConstants.placeBid(itemId),
      data: {
        'amount': amount.toStringAsFixed(2),
        'bid_mode': ?bidMode,
      },
    );
    return BidModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<BidModel>> getBidsForItem(int itemId) async {
    final response = await _dio.get(
      ApiConstants.bids,
      queryParameters: {'item_id': itemId},
    );
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => BidModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AuctionModel> createAuction(AuctionCreatePayload payload) async {
    // Upload the cover image if the caller supplied a local path (not yet on Cloudinary).
    String? thumbnailUrl = payload.thumbnailUrl;
    if (thumbnailUrl == null && payload.thumbnailPath != null) {
      thumbnailUrl = await CloudinaryService.uploadAuctionThumbnail(
        payload.thumbnailPath!,
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    }

    final response = await _dio.post(
      ApiConstants.auctions,
      data: payload.copyWith(thumbnailUrl: thumbnailUrl).toJson(),
    );
    return AuctionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> cancelAuction(int id) async {
    await _dio.post(ApiConstants.auctionCancel(id), data: {});
  }

  @override
  Future<void> closeAuction(int id) async {
    await _dio.post(ApiConstants.auctionClose(id), data: {});
  }

  @override
  Future<AuctionModel> updateAuction(
    int id, {
    String? title,
    String? description,
    String? tags,
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    final data = <String, dynamic>{
      'title': ?title,
      'description': ?description,
      'tags': ?tags,
      if (startTime != null) 'start_time': startTime.toUtc().toIso8601String(),
      if (endTime != null) 'end_time': endTime.toUtc().toIso8601String(),
    };
    final response = await _dio.patch(ApiConstants.auctionDetail(id), data: data);
    return AuctionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuctionModel> reactivateAuction(
    int id, {
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final response = await _dio.post(
      ApiConstants.auctionReactivate(id),
      data: {
        'start_time': startTime.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
      },
    );
    return AuctionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAuction(int id) async {
    await _dio.delete(ApiConstants.auctionDetail(id));
  }

  @override
  Future<BidPageResult> getMyBids({int page = 1}) async {
    final response = await _dio.get(
      ApiConstants.myBids,
      queryParameters: {'page': page},
    );
    return _parsePage(response.data, BidModel.fromJson);
  }

  @override
  Future<List<BirdSummaryModel>> getSellerBirds({
    bool mineOnly = false,
    bool availableForAuction = false,
    bool? isMarketListed,
  }) async {
    final Map<String, String> params = {};
    if (mineOnly) params['mine'] = 'true';
    if (availableForAuction) params['available_for_auction'] = 'true';
    if (isMarketListed != null) params['is_market_listed'] = isMarketListed.toString();
    final response = await _dio.get(
      ApiConstants.birds,
      queryParameters: params.isEmpty ? null : params,
    );
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => BirdSummaryModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AssetRatingModel>> getAssetRatings(int assetId) async {
    final response = await _dio.get(
      ApiConstants.assetRatings,
      queryParameters: {'asset_id': assetId},
    );
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => AssetRatingModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  // ── Auction Birds ─────────────────────────────────────────────────────────

  @override
  Future<AuctionBirdModel> createAuctionBird(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.auctionBirds, data: data);
    return AuctionBirdModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<AuctionBirdModel>> getAuctionBirds() async {
    final response = await _dio.get(ApiConstants.auctionBirds);
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => AuctionBirdModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AuctionBirdModel> updateAuctionBird(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch(
      ApiConstants.auctionBirdDetail(id),
      data: data,
    );
    return AuctionBirdModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAuctionBird(int id) async {
    await _dio.delete(ApiConstants.auctionBirdDetail(id));
  }

  // ── Seller Terms ──────────────────────────────────────────────────────────

  @override
  Future<List<SellerTermModel>> getSellerTerms() async {
    final response = await _dio.get(ApiConstants.auctionTerms);
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => SellerTermModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SellerTermModel> createSellerTerm(String title, String body) async {
    final response = await _dio.post(
      ApiConstants.auctionTerms,
      data: {'title': title, 'body': body},
    );
    return SellerTermModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SellerTermModel> updateSellerTerm(int id, String title, String body) async {
    final response = await _dio.patch(
      ApiConstants.auctionTermDetail(id),
      data: {'title': title, 'body': body},
    );
    return SellerTermModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteSellerTerm(int id) async {
    await _dio.delete(ApiConstants.auctionTermDetail(id));
  }

  // ── Item Discussion ───────────────────────────────────────────────────────

  @override
  Future<List<AuctionCommentModel>> getItemComments(int itemId) async {
    final response = await _dio.get(
      ApiConstants.auctionItemComments,
      queryParameters: {'item_id': itemId},
    );
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => AuctionCommentModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AuctionCommentModel> postItemComment(
    int itemId,
    String body, {
    int? parentId,
  }) async {
    final response = await _dio.post(
      ApiConstants.auctionItemComments,
      data: {
        'item_id': itemId,
        'body': body,
        if (parentId != null) 'parent_id': parentId,
      },
    );
    return AuctionCommentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteItemComment(int commentId) async {
    await _dio.delete(ApiConstants.auctionItemCommentDetail(commentId));
  }

  // ── Post-win: wins & deposits (عربون) ─────────────────────────────────────

  @override
  Future<List<AuctionItemModel>> getMyWins() async {
    final response = await _dio.get(ApiConstants.myAuctionWins);
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) => AuctionItemModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<DepositProofModel> submitDepositProof({
    required int itemId,
    required int tierDays,
    required String paymentMethod,
    required PlatformFile proofFile,
  }) async {
    final proofUrl =
        await CloudinaryService.uploadPaymentProof(proofFile.path!);
    if (proofUrl == null) {
      throw ServerException(localizedText(ar: 'تعذر رفع إثبات الدفع. حاول مرة أخرى.', en: 'Unable to upload proof of payment. Try again.'));
    }
    final response = await _dio.post(
      ApiConstants.depositProofs,
      data: {
        'item_id': itemId,
        'tier_days': tierDays,
        'payment_method': paymentMethod,
        'proof_url': proofUrl,
      },
    );
    return DepositProofModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<DepositProofModel> approveDepositProof(int proofId) async {
    final response =
        await _dio.post(ApiConstants.approveDepositProof(proofId), data: {});
    return DepositProofModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<DepositProofModel> rejectDepositProof(int proofId,
      {String? reason}) async {
    final response = await _dio.post(
      ApiConstants.rejectDepositProof(proofId),
      data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
    return DepositProofModel.fromJson(response.data as Map<String, dynamic>);
  }

  // ── Pre-bid entry deposit (عربون الدخول) — independent from DepositProof ──

  @override
  Future<AuctionEntryDepositModel> submitEntryDeposit({
    required int auctionId,
    required String paymentMethod,
    required PlatformFile proofFile,
  }) async {
    final proofUrl =
        await CloudinaryService.uploadPaymentProof(proofFile.path!);
    if (proofUrl == null) {
      throw ServerException(localizedText(ar: 'تعذر رفع إثبات الدفع. حاول مرة أخرى.', en: 'Unable to upload proof of payment. Try again.'));
    }
    final response = await _dio.post(
      ApiConstants.entryDeposits,
      data: {
        'auction_id': auctionId,
        'payment_method': paymentMethod,
        'proof_url': proofUrl,
      },
    );
    return AuctionEntryDepositModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<List<AuctionEntryDepositModel>> getEntryDeposits(
      {int? auctionId}) async {
    final response = await _dio.get(
      ApiConstants.entryDeposits,
      queryParameters: {'auction_id': ?auctionId},
    );
    final data = response.data;
    if (data == null) return [];
    final items = data is Map
        ? (data['results'] as List<dynamic>? ?? [])
        : (data is List ? data : []);
    return items
        .map((j) =>
            AuctionEntryDepositModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AuctionEntryDepositModel> approveEntryDeposit(int id) async {
    final response =
        await _dio.post(ApiConstants.approveEntryDeposit(id), data: {});
    return AuctionEntryDepositModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<AuctionEntryDepositModel> rejectEntryDeposit(int id,
      {String? reason}) async {
    final response = await _dio.post(
      ApiConstants.rejectEntryDeposit(id),
      data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
    return AuctionEntryDepositModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<AuctionEntryDepositModel> markEntryDepositRefunded(int id) async {
    final response =
        await _dio.post(ApiConstants.markEntryDepositRefunded(id), data: {});
    return AuctionEntryDepositModel.fromJson(
        response.data as Map<String, dynamic>);
  }
}
