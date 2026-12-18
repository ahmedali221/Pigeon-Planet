import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/invite_campaign_model.dart';
import '../model/referral_model.dart';
import '../model/referrals_repository.dart';

class InviteCampaignState extends Equatable {
  /// Null while loading, when hidden by the manager, or when the call failed.
  final InviteCampaignModel? campaign;
  final ReferralCodeModel? code;
  final bool creatingCode;
  final String? errorMessage;

  const InviteCampaignState({
    this.campaign,
    this.code,
    this.creatingCode = false,
    this.errorMessage,
  });

  InviteCampaignState copyWith({
    InviteCampaignModel? campaign,
    bool clearCampaign = false,
    ReferralCodeModel? code,
    bool? creatingCode,
    String? errorMessage,
    bool clearError = false,
  }) => InviteCampaignState(
    campaign: clearCampaign ? null : (campaign ?? this.campaign),
    code: code ?? this.code,
    creatingCode: creatingCode ?? this.creatingCode,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );

  @override
  List<Object?> get props => [campaign, code, creatingCode, errorMessage];
}

class InviteCampaignCubit extends Cubit<InviteCampaignState> {
  final ReferralsRepository _repository;

  InviteCampaignCubit({required ReferralsRepository repository})
    : _repository = repository,
      super(const InviteCampaignState());

  Future<void> load() async {
    final result = await _repository.getInviteCampaign();
    if (isClosed) return;
    result.fold(
      // A failed load only hides the section; it is a promo, not core flow.
      (_) => emit(state.copyWith(clearCampaign: true)),
      (campaign) => campaign == null
          ? emit(state.copyWith(clearCampaign: true))
          : emit(state.copyWith(campaign: campaign)),
    );
  }

  /// Creates the share code on first use, then reuses it for this session.
  Future<ReferralCodeModel?> ensureCode() async {
    final existing = state.code;
    if (existing != null) return existing;
    if (state.creatingCode) return null;
    emit(state.copyWith(creatingCode: true, clearError: true));
    final result = await _repository.createOrGetCode();
    if (isClosed) return null;
    return result.fold(
      (f) {
        emit(state.copyWith(creatingCode: false, errorMessage: f.message));
        return null;
      },
      (code) {
        emit(state.copyWith(creatingCode: false, code: code));
        return code;
      },
    );
  }
}
