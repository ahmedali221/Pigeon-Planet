import '../user_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String phoneNumber,
    required String password,
  });

  /// Read-only guest session (App Store guideline 5.1.1(v)).
  Future<UserModel> loginAsGuest();

  Future<UserModel> registerPersonal({
    required String phoneNumber,
    required String password,
    required String country,
    required String username,
    String? loftName,
    String? avatarPath,
    String? referralCode,
  });

  Future<UserModel> registerProvider({
    required String phoneNumber,
    required String password,
    required String country,
    required String username,
    required String loftName,
    required String currency,
    String? avatarPath,
    String? referralCode,
  });

  Future<void> resendOtp({required String phoneNumber});

  Future<UserModel> switchProfile(String newProfile);

  Future<UserModel> switchProfileById(int profileId);

  Future<void> createSellerProfile({String? loftName, String? currency});

  Future<List<int>> fetchMySellerProfileIds();

  Future<UserModel?> getStoredUser();

  Future<void> logout();
}

// ─────────────────────────────────────────────
// Demo / Mock implementation — kept for OTP mock
// ─────────────────────────────────────────────
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  static const _fakeDelay = Duration(milliseconds: 1200);

  @override
  Future<UserModel> loginAsGuest() async {
    await Future.delayed(_fakeDelay);
    return const UserModel(
      id: 0,
      phoneNumber: '',
      profileType: 'Customer',
      accessToken: 'demo_guest_access',
      refreshToken: 'demo_guest_refresh',
      isGuest: true,
    );
  }

  @override
  Future<UserModel> login({
    required String phoneNumber,
    required String password,
  }) async {
    await Future.delayed(_fakeDelay);
    if (phoneNumber.length >= 9 && password.length >= 6) {
      return UserModel(
        id: 1,
        phoneNumber: phoneNumber,
        profileType: 'Customer',
        accessToken: 'demo_access_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken: 'demo_refresh_${DateTime.now().millisecondsSinceEpoch}',
      );
    }
    throw DemoException(
      localizedText(
        ar: 'رقم الهاتف أو كلمة المرور غير صحيحة',
        en: 'Incorrect phone number or password',
      ),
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
    await Future.delayed(_fakeDelay);
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch,
      phoneNumber: phoneNumber,
      profileType: 'Customer',
      accessToken: 'demo_access_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'demo_refresh_${DateTime.now().millisecondsSinceEpoch}',
    );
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
    await Future.delayed(_fakeDelay);
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch,
      phoneNumber: phoneNumber,
      profileType: 'Seller',
      accessToken: 'demo_access_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'demo_refresh_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<void> resendOtp({required String phoneNumber}) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserModel> switchProfile(String newProfile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return UserModel(
      id: 1,
      phoneNumber: '+201234567890',
      profileType: newProfile,
      accessToken: 'demo_access_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'demo_refresh_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<UserModel> switchProfileById(int profileId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return UserModel(
      id: 1,
      phoneNumber: '+201234567890',
      profileType: 'Seller',
      accessToken: 'demo_access_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'demo_refresh_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<void> createSellerProfile({
    String? loftName,
    String? currency,
  }) async {}

  @override
  Future<List<int>> fetchMySellerProfileIds() async => [];

  @override
  Future<UserModel?> getStoredUser() async => null;

  @override
  Future<void> logout() async {}
}

class DemoException implements Exception {
  final String message;
  const DemoException(this.message);
  @override
  String toString() => message;
}
