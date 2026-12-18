import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../home/model/seller_model.dart';
import '../feed_auction_item_model.dart';
import '../seller_block_model.dart';
import '../seller_follow_model.dart';
import '../seller_follower_model.dart';
import '../seller_package_follow_model.dart';
import 'feed_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

export 'feed_remote_datasource.dart' show SellerListResult;

class RealFeedRemoteDataSource implements FeedRemoteDataSource {
  final DioClient _dio;

  const RealFeedRemoteDataSource(this._dio);

  @override
  Future<void> followSeller(int sellerId) async {
    try {
      await _dio.post(ApiConstants.followSeller(sellerId));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل في متابعة البائع',
          en: 'Failed to follow seller',
        ),
      );
    }
  }

  @override
  Future<void> unfollowSeller(int sellerId) async {
    try {
      await _dio.post(ApiConstants.unfollowSeller(sellerId));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(ar: 'فشل في إلغاء المتابعة', en: 'Failed to unfollow'),
      );
    }
  }

  @override
  Future<void> followSellerPackage(int packageId) async {
    try {
      await _dio.post(ApiConstants.followSellerPackage(packageId));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في متابعة الباقة',
          en: 'Failed to proceed with the package',
        ),
      );
    }
  }

  @override
  Future<void> unfollowSellerPackage(int packageId) async {
    try {
      await _dio.post(ApiConstants.unfollowSellerPackage(packageId));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في إلغاء متابعة الباقة',
          en: 'Failed to unfollow the package',
        ),
      );
    }
  }

  @override
  Future<List<SellerPackageFollowModel>> getFollowingPackages() async {
    try {
      final response = await _dio.get(ApiConstants.followingPackages);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map(
            (e) => SellerPackageFollowModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل قائمة الباقات المتابعة',
          en: 'Failed to download package list. Continue',
        ),
      );
    }
  }

  @override
  Future<List<SellerFollowModel>> getFollowing() async {
    try {
      final response = await _dio.get(ApiConstants.following);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map((e) => SellerFollowModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل قائمة المتابعين',
          en: 'Failed to load follower list',
        ),
      );
    }
  }

  @override
  Future<List<SellerModel>> getSuggestions() async {
    try {
      final response = await _dio.get(
        ApiConstants.peopleYouMayKnow,
        queryParameters: {'limit': 20},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map((e) => SellerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل اقتراحات البائعين',
          en: 'Failed to load seller suggestions',
        ),
      );
    }
  }

  @override
  Future<List<SellerBlockModel>> getBlocks() async {
    try {
      final response = await _dio.get(ApiConstants.blocks);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map((e) => SellerBlockModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل قائمة المحظورين',
          en: 'Failed to load banned list',
        ),
      );
    }
  }

  @override
  Future<void> blockProfile(int profileId) async {
    try {
      await _dio.post(ApiConstants.blocks, data: {'profile_id': profileId});
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل في حظر الملف الشخصي',
          en: 'Failed to block profile',
        ),
      );
    }
  }

  @override
  Future<void> unblockProfile(int profileId) async {
    try {
      await _dio.delete(ApiConstants.unblock(profileId));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(ar: 'فشل في إلغاء الحظر', en: 'Failed to unblock'),
      );
    }
  }

  @override
  Future<SellerListResult> getSellersList(
    int page, {
    String search = '',
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.feedSellersList,
        queryParameters: {
          'page': page,
          'page_size': 20,
          if (search.isNotEmpty) 'search': search,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final list = (data['results'] as List<dynamic>? ?? []);
      return SellerListResult(
        sellers: list
            .map((e) => SellerModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        count: data['count'] as int? ?? 0,
        hasMore: data['next'] != null,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل قائمة المربّين',
          en: 'Failed to load breeder list',
        ),
      );
    }
  }

  @override
  Future<List<SellerModel>> getSellerRooms(int userId) async {
    try {
      final response = await _dio.get(
        ApiConstants.feedSellersList,
        queryParameters: {'user_id': userId},
      );
      final data = response.data as Map<String, dynamic>;
      final list = (data['results'] as List<dynamic>? ?? []);
      return list
          .map((e) => SellerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل غرف البائع الأخرى',
          en: 'Failed to load the seller\'s other rooms',
        ),
      );
    }
  }

  @override
  Future<List<SellerFollowerModel>> getSellerFollowers(int sellerId) async {
    try {
      final response = await _dio.get(ApiConstants.sellerFollowers(sellerId));
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map ? (data['results'] as List? ?? []) : []);
      return list
          .map(
            (e) => SellerFollowerModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل قائمة المتابعين',
          en: 'Failed to load followers list',
        ),
      );
    }
  }

  @override
  Future<void> removeSellerFollower(int sellerId, int followerId) async {
    try {
      await _dio.delete(ApiConstants.removeSellerFollower(sellerId, followerId));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل في إزالة المتابع',
          en: 'Failed to remove follower',
        ),
      );
    }
  }

  @override
  Future<FeedAuctionResult> getAuctionFeed({String? cursor}) async {
    try {
      final params = <String, dynamic>{'cursor': ?cursor};
      final response = await _dio.get(
        ApiConstants.feedAuctions,
        queryParameters: params.isEmpty ? null : params,
      );
      final data = response.data as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>? ?? [];
      final nextCursor = data['next_cursor'] as String?;
      final items = results
          .map((e) => FeedAuctionItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return FeedAuctionResult(items: items, nextCursor: nextCursor);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        localizedText(
          ar: 'فشل تحميل مزادات المتابعين',
          en: 'Follower auctions failed to load',
        ),
      );
    }
  }
}
