import '../invite_campaign_model.dart';
import '../referral_model.dart';

abstract class ReferralsRemoteDataSource {
  Future<ReferralCodeModel> createOrGetCode();
  Future<void> redeemCode(String code);
  Future<InviteCampaignModel?> getInviteCampaign();

  /// Name of whoever owns a usable invite code, or null when it is unusable.
  Future<String?> findInviterName(String code);
}
