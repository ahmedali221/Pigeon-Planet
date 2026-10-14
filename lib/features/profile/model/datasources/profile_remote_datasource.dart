import '../profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile(String profileType);
  Future<List<ProfileModel>> fetchAllSellerProfiles();

  /// Every profile linked to the signed-in account: the single Customer
  /// Loft (if any) followed by every Seller room (if any) — i.e. the full
  /// set of "Loft accounts" the inline switcher steps between, not just the
  /// seller rooms [fetchAllSellerProfiles] returns.
  Future<List<ProfileModel>> fetchAllLoftAccounts();
  Future<void> createRoom({
    required String nickname,
    required String country,
    required String currency,
  });
  Future<ProfileModel> updateProfile(ProfileModel profile);
  Future<void> deleteProfile(ProfileModel profile);
  Future<ProfileModel> uploadProfilePhoto({
    required int profileId,
    required String profileType,
    required String filePath,
  });
  Future<String> updatePhoneNumber(String phoneNumber);
}
