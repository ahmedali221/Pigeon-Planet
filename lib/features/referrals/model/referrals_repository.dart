import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'invite_campaign_model.dart';
import 'referral_model.dart';

abstract class ReferralsRepository {
  Future<Either<Failure, ReferralCodeModel>> createOrGetCode();
  Future<Either<Failure, void>> redeemCode(String code);

  /// Right(null) = the section is hidden for this profile.
  Future<Either<Failure, InviteCampaignModel?>> getInviteCampaign();
}
