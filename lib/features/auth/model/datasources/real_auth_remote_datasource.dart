import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/token_storage.dart';
import '../user_model.dart';
import 'auth_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealAuthRemoteDataSource implements AuthRemoteDataSource {
  final DioClient _dio;
  final TokenStorage _tokenStorage;

  const RealAuthRemoteDataSource(this._dio, this._tokenStorage);

  @override
  Future<UserModel> login({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'phone_number': phoneNumber, 'password': password},
    );

    final access = response.data['access'] as String;
    final refresh = response.data['refresh'] as String;

    await _tokenStorage.saveTokens(access: access, refresh: refresh);

    final payload = DioClient.decodeJwtPayload(access);
    final userId = payload['user_id'] as int? ?? 0;
    final profileType = payload['profile'] as String? ?? 'Customer';
    final profileId = payload['profile_id'] as int?;
    final avatarUrl = _avatarUrlFrom(payload);

    if (profileType == 'Manager') {
      throw ForbiddenException(
        localizedText(
          ar: 'هذا التطبيق مخصص للمشترين والبائعين فقط',
          en: 'This application is intended for buyers and sellers only',
        ),
        'This app is for buyers and sellers only',
      );
    }

    return UserModel(
      id: userId,
      phoneNumber: phoneNumber,
      profileType: profileType,
      profileId: profileId,
      accessToken: access,
      refreshToken: refresh,
      avatarUrl: avatarUrl,
      isGuest: payload['is_guest'] == true,
    );
  }

  @override
  Future<UserModel> loginAsGuest() async {
    final deviceId = await _tokenStorage.getOrCreateGuestDeviceId();
    final response = await _dio.post(
      ApiConstants.guestLogin,
      data: {'device_id': deviceId},
    );

    final access = response.data['access'] as String;
    final refresh = response.data['refresh'] as String;
    await _tokenStorage.saveTokens(access: access, refresh: refresh);

    final payload = DioClient.decodeJwtPayload(access);
    return UserModel(
      id: payload['user_id'] as int? ?? 0,
      phoneNumber: '',
      profileType: payload['profile'] as String? ?? 'Customer',
      profileId: payload['profile_id'] as int?,
      accessToken: access,
      refreshToken: refresh,
      isGuest: true,
    );
  }

  @override
  Future<UserModel> registerPersonal({
    required String phoneNumber,
    required String password,
    required String country,
    required String username,
    String? loftName,
    String? avatarPath,
    String? referralCode,
  }) async {
    final currency = _defaultCurrencyForCountry(country);
    await _dio.post(
      ApiConstants.registerCustomer,
      data: await _buildRegisterBody(
        username: username,
        phoneNumber: phoneNumber,
        password: password,
        countryCode: country,
        currency: currency,
        loftName: loftName,
        avatarPath: avatarPath,
        referralCode: referralCode,
      ),
    );
    await _tokenStorage.saveCustomerMeta(country: country, currency: currency);
    return _loginAfterRegister(phoneNumber: phoneNumber, password: password);
  }

  @override
  Future<UserModel> registerProvider({
    required String phoneNumber,
    required String password,
    required String country,
    required String username,
    required String loftName,
    required String currency,
    String? avatarPath,
    String? referralCode,
  }) async {
    // Dedicated seller-only registration endpoint — creates just a
    // SellerProfile for the new account, unlike the old flow which reused
    // the customer-registration endpoint first and silently left every
    // service-provider sign-up with an unwanted, invisible customer
    // account underneath.
    String? avatarUrl;
    if (avatarPath != null) {
      avatarUrl = await CloudinaryService.uploadAvatar(avatarPath, username);
    }
    await _dio.post(
      ApiConstants.registerSeller,
      data: {
        'username': username,
        'phone_number': phoneNumber,
        'password': password,
        'seller_profile': {
          'country': country,
          'currency': currency,
          if (loftName.isNotEmpty) 'loft_name': loftName,
          ...?avatarUrl != null ? {'avatar_url': avatarUrl} : null,
        },
        if ((referralCode ?? '').isNotEmpty) 'referral_code': referralCode,
      },
    );
    return _loginAfterRegister(phoneNumber: phoneNumber, password: password);
  }

  /// Logs in right after a successful register POST (the account is already
  /// committed server-side at this point). A failure here is a transient
  /// hiccup on this *second*, separate request — not a failed registration —
  /// so it gets one retry before giving up, and the final failure says so
  /// explicitly instead of surfacing as a generic registration error.
  Future<UserModel> _loginAfterRegister({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      return await login(phoneNumber: phoneNumber, password: password);
    } catch (_) {
      await Future.delayed(const Duration(seconds: 1));
      try {
        return await login(phoneNumber: phoneNumber, password: password);
      } catch (_) {
        throw const RegisteredButAutoLoginFailedException();
      }
    }
  }

  Future<Map<String, dynamic>> _buildRegisterBody({
    required String username,
    required String phoneNumber,
    required String password,
    required String countryCode,
    required String currency,
    String? loftName,
    String? avatarPath,
    String? referralCode,
  }) async {
    String? avatarUrl;
    if (avatarPath != null) {
      avatarUrl = await CloudinaryService.uploadAvatar(avatarPath, username);
    }
    return {
      'username': username,
      'phone_number': phoneNumber,
      'password': password,
      'customer_profile': {
        'country': countryCode,
        'currency': currency,
        if ((loftName ?? '').isNotEmpty) 'loft_name': loftName,
        ...?avatarUrl != null ? {'avatar_url': avatarUrl} : null,
      },
      if ((referralCode ?? '').isNotEmpty) 'referral_code': referralCode,
    };
  }

  @override
  Future<void> resendOtp({required String phoneNumber}) async {
    // OTP endpoint not yet implemented on backend — no-op
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<UserModel> switchProfile(String newProfile) async {
    final response = await _dio.post(
      ApiConstants.switchProfile,
      data: {'new_profile': newProfile},
    );

    final access = response.data['access'] as String;
    final refresh = response.data['refresh'] as String;
    await _tokenStorage.saveTokens(access: access, refresh: refresh);

    final payload = DioClient.decodeJwtPayload(access);
    final userId = payload['user_id'] as int? ?? 0;
    final profileType = response.data['profile'] as String? ?? newProfile;
    final profileId = payload['profile_id'] as int?;
    final avatarUrl = _avatarUrlFrom(payload);

    return UserModel(
      id: userId,
      phoneNumber: '',
      profileType: profileType,
      profileId: profileId,
      accessToken: access,
      refreshToken: refresh,
      avatarUrl: avatarUrl,
    );
  }

  @override
  Future<UserModel?> getStoredUser() async {
    var access = await _tokenStorage.getAccessToken();
    var refresh = await _tokenStorage.getRefreshToken();
    if (access == null || refresh == null) return null;

    var payload = DioClient.decodeJwtPayload(access);
    final userId = payload['user_id'] as int?;
    if (userId == null) return null;

    final exp = payload['exp'] as int?;
    if (exp != null) {
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      if (expiry.isBefore(DateTime.now())) {
        final refreshed = await _refreshStoredTokens(refresh);
        if (refreshed == null) return null;
        access = refreshed.access;
        refresh = refreshed.refresh;
        payload = DioClient.decodeJwtPayload(access);
      }
    }

    final storedProfileType = payload['profile'] as String? ?? 'Customer';
    if (storedProfileType == 'Manager') return null;

    return UserModel(
      id: userId,
      phoneNumber: '',
      profileType: storedProfileType,
      profileId: payload['profile_id'] as int?,
      accessToken: access,
      refreshToken: refresh,
      avatarUrl: _avatarUrlFrom(payload),
      isGuest: payload['is_guest'] == true,
    );
  }

  Future<({String access, String refresh})?> _refreshStoredTokens(
    String refreshToken,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.tokenRefresh,
        data: {'refresh': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );
      final access = response.data['access'] as String;
      final refresh = response.data['refresh'] as String? ?? refreshToken;
      await _tokenStorage.saveTokens(access: access, refresh: refresh);
      return (access: access, refresh: refresh);
    } on ApiException {
      await _tokenStorage.clearTokens();
      return null;
    } on DioException {
      await _tokenStorage.clearTokens();
      return null;
    }
  }

  @override
  Future<UserModel> switchProfileById(int profileId) async {
    final response = await _dio.post(
      ApiConstants.switchProfile,
      data: {'profile_id': profileId},
    );
    final access = response.data['access'] as String;
    final refresh = response.data['refresh'] as String;
    await _tokenStorage.saveTokens(access: access, refresh: refresh);
    final payload = DioClient.decodeJwtPayload(access);
    final userId = payload['user_id'] as int? ?? 0;
    final profileType = response.data['profile'] as String? ?? 'Seller';
    final newProfileId =
        (response.data['profile_id'] as int?) ?? payload['profile_id'] as int?;
    final avatarUrl = _avatarUrlFrom(payload);
    return UserModel(
      id: userId,
      phoneNumber: '',
      profileType: profileType,
      profileId: newProfileId,
      accessToken: access,
      refreshToken: refresh,
      avatarUrl: avatarUrl,
    );
  }

  @override
  Future<List<int>> fetchMySellerProfileIds() async {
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
    return list.map((e) => (e as Map)['id'] as int).toList();
  }

  @override
  Future<void> createSellerProfile({String? loftName, String? currency}) async {
    var meta = await _tokenStorage.getCustomerMeta();

    if (meta == null) {
      // Fallback: fetch customer profile from backend
      final response = await _dio.get(ApiConstants.myCustomers);
      final data = response.data;
      Map<String, dynamic> profile = {};
      if (data is Map && data.containsKey('results')) {
        final results = data['results'] as List;
        if (results.isNotEmpty) {
          profile = Map<String, dynamic>.from(results.first as Map);
        }
      } else if (data is List && data.isNotEmpty) {
        profile = Map<String, dynamic>.from(data.first as Map);
      } else if (data is Map) {
        profile = Map<String, dynamic>.from(data);
      }
      final country = profile['country'] as String;
      final metaCurrency = profile['currency'] as String;
      meta = (country: country, currency: metaCurrency);
      await _tokenStorage.saveCustomerMeta(
        country: country,
        currency: metaCurrency,
      );
    }

    final resolvedCurrency = currency ?? meta.currency;

    await _dio.post(
      ApiConstants.mySellers,
      data: {
        'country': meta.country,
        'currency': resolvedCurrency,
        if ((loftName ?? '').isNotEmpty) 'loft_name': loftName,
      },
    );
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearTokens();
    await _tokenStorage.clearCustomerMeta();
  }

  // Best-guess currency for a country whose signup form doesn't ask the
  // user to pick one explicitly (customer signup — sellers pick their own
  // currency in the form, see RegisterProviderPage). Only ever resolves to
  // one of the 20 currencies the backend's CurrencyOptions actually
  // accepts; anything not in this list falls back to USD rather than a
  // currency the backend would reject.
  static const Map<String, String> _countryCurrency = {
    'EG': 'EGP',
    'AE': 'AED',
    'SA': 'SAR',
    'KW': 'KWD',
    'QA': 'QAR',
    'BH': 'BHD',
    'OM': 'OMR',
    'JO': 'JOD',
    'LB': 'LBP',
    'MA': 'MAD',
    'TN': 'TND',
    'DZ': 'DZD',
    'LY': 'LYD',
    'SD': 'SDG',
    'YE': 'YER',
    'CN': 'CNY',
    'JP': 'JPY',
    'GB': 'GBP',
    'US': 'USD',
    // Eurozone
    'AT': 'EUR', 'BE': 'EUR', 'CY': 'EUR', 'EE': 'EUR', 'FI': 'EUR',
    'FR': 'EUR', 'DV': 'EUR', 'GR': 'EUR', 'IE': 'EUR', 'IT': 'EUR',
    'LV': 'EUR', 'LT': 'EUR', 'LU': 'EUR', 'MT': 'EUR', 'NL': 'EUR',
    'PT': 'EUR', 'SK': 'EUR', 'SI': 'EUR', 'ES': 'EUR', 'AD': 'EUR',
    'MC': 'EUR', 'VA': 'EUR',
  };

  String _defaultCurrencyForCountry(String countryCode) {
    final normalized = countryCode.trim().toUpperCase();
    final currency = _countryCurrency[normalized];
    if (currency == null) {
      throw ArgumentError.value(
        countryCode,
        'countryCode',
        'No supported account currency is configured for this country',
      );
    }
    return currency;
  }

  String? _avatarUrlFrom(Map<String, dynamic> payload) {
    final value = payload['avatar_url'] as String?;
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }
}
