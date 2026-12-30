import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../invite_campaign_model.dart';
import '../referral_model.dart';
import 'referrals_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class RealReferralsRemoteDataSource implements ReferralsRemoteDataSource {
  final DioClient _dio;

  RealReferralsRemoteDataSource(this._dio);

  @override
  Future<ReferralCodeModel> createOrGetCode() async {
    try {
      final response = await _dio.post(ApiConstants.referralCodes);
      return ReferralCodeModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في إنشاء كود الإحالة',
          en: 'Failed to generate referral code',
        ),
      );
    }
  }

  @override
  Future<void> redeemCode(String code) async {
    try {
      await _dio.post(ApiConstants.referralRedeem, data: {'code': code});
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        localizedText(
          ar: 'فشل في استخدام كود الإحالة',
          en: 'Failed to use referral code',
        ),
      );
    }
  }

  @override
  Future<String?> findInviterName(String code) async {
    final response = await _dio.get(
      ApiConstants.referralCodeLookup(Uri.encodeComponent(code)),
    );
    final data = response.data as Map<String, dynamic>;
    return data['valid'] == true ? data['inviter_name'] as String? : null;
  }

  @override
  Future<InviteCampaignModel?> getInviteCampaign() async {
    final response = await _dio.get(ApiConstants.referralCampaign);
    return InviteCampaignModel.tryParse(response.data as Map<String, dynamic>);
  }
}
