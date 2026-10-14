import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../profile_model.dart';
import 'profile_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealProfileRemoteDataSource implements ProfileRemoteDataSource {
  final DioClient _dio;
  const RealProfileRemoteDataSource(this._dio);

  @override
  Future<ProfileModel> getProfile(String profileType) async {
    final endpoint = profileType == 'Seller'
        ? ApiConstants.mySellers
        : ApiConstants.myCustomers;
    final response = await _dio.get(endpoint);
    final data = response.data;
    List<dynamic> results;
    if (data is Map && data.containsKey('results')) {
      results = data['results'] as List<dynamic>;
    } else if (data is List) {
      results = data;
    } else {
      results = [];
    }
    if (results.isEmpty) {
      throw Exception(
        localizedText(
          ar: 'لم يتم العثور على الملف الشخصي',
          en: 'Profile not found',
        ),
      );
    }
    // Sellers can own multiple profiles ("rooms"); the backend orders this
    // list newest-first, which is NOT the same as the currently active one
    // (e.g. a brand-new pending room would otherwise shadow an already
    // activated, currently-active room). Pick the one flagged active by the
    // backend, falling back to the first entry only if none is marked so.
    final activeJson = results
        .cast<Map<String, dynamic>>()
        .firstWhere(
          (json) => json['is_active'] == true,
          orElse: () => results.first as Map<String, dynamic>,
        );
    return ProfileModel.fromJson(activeJson);
  }

  @override
  Future<List<ProfileModel>> fetchAllSellerProfiles() async {
    final response = await _dio.get(ApiConstants.mySellers);
    final data = response.data;
    final List list;
    if (data is Map && data.containsKey('results')) {
      list = data['results'] as List;
    } else if (data is List) {
      list = data;
    } else {
      return [];
    }
    return list
        .map((e) => ProfileModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ProfileModel>> fetchAllLoftAccounts() async {
    // Customer profile(s) first, then every seller room — both endpoints
    // are already scoped server-side to `user=request.user`, so this is
    // just the union of two lists the account can already see, not a new
    // cross-account query.
    final results = await Future.wait([
      _fetchProfileList(ApiConstants.myCustomers),
      _fetchProfileList(ApiConstants.mySellers),
    ]);
    return [...results[0], ...results[1]];
  }

  /// Shared list-parsing for the mobile/customers and mobile/sellers list
  /// endpoints — both return either a bare array or a paginated
  /// `{"results": [...]}` envelope.
  Future<List<ProfileModel>> _fetchProfileList(String endpoint) async {
    final response = await _dio.get(endpoint);
    final data = response.data;
    final List list;
    if (data is Map && data.containsKey('results')) {
      list = data['results'] as List;
    } else if (data is List) {
      list = data;
    } else {
      return [];
    }
    return list
        .map((e) => ProfileModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> createRoom({
    required String nickname,
    required String country,
    required String currency,
  }) async {
    await _dio.post(
      ApiConstants.mySellers,
      data: {'nickname': nickname, 'country': country, 'currency': currency},
    );
  }

  @override
  Future<ProfileModel> updateProfile(ProfileModel profile) async {
    final endpoint = profile.isSeller
        ? ApiConstants.sellerDetail(profile.id)
        : ApiConstants.customerDetail(profile.id);

    // loft_name is only accepted by the backend within the 60-day
    // self-edit window (see loft_name_editable) — sending it past that
    // point is safe, the backend rejects it with a clear error instead of
    // silently dropping it.
    final body = profile.isSeller
        ? {
            'nickname': profile.nickname ?? '',
            'loft_name': profile.loftName ?? '',
            'description': profile.description ?? '',
            'country': profile.country,
            'currency': profile.currency,
            'national_id': profile.nationalId ?? '',
            'address': profile.address ?? '',
            'city': profile.city ?? '',
          }
        : {
            'loft_name': profile.loftName ?? '',
            'country': profile.country,
            'currency': profile.currency,
            'national_id': profile.nationalId ?? '',
            'address': profile.address ?? '',
            'city': profile.city ?? '',
          };

    final response = await _dio.patch(endpoint, data: body);
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteProfile(ProfileModel profile) async {
    final endpoint = profile.isSeller
        ? ApiConstants.sellerDetail(profile.id)
        : ApiConstants.customerDetail(profile.id);
    await _dio.delete(endpoint);
  }

  @override
  Future<ProfileModel> uploadProfilePhoto({
    required int profileId,
    required String profileType,
    required String filePath,
  }) async {
    final endpoint = profileType == 'Seller'
        ? ApiConstants.sellerAvatar(profileId)
        : ApiConstants.customerAvatar(profileId);

    final avatarUrl = await CloudinaryService.uploadAvatar(
      filePath,
      '${profileType.toLowerCase()}_$profileId',
    );
    if (avatarUrl == null) {
      throw Exception(
        localizedText(
          ar: 'فشل رفع صورة الملف الشخصي',
          en: 'Failed to upload avatar',
        ),
      );
    }

    final response = await _dio.patch(endpoint, data: {'avatar': avatarUrl});
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<String> updatePhoneNumber(String phoneNumber) async {
    final response = await _dio.patch(
      ApiConstants.changePhone,
      data: {'phone_number': phoneNumber},
    );
    return response.data['phone_number'] as String;
  }
}
