import 'package:equatable/equatable.dart';

import '../model/auction_boost_models.dart';

enum AuctionBoostStatus { initial, loading, loaded, requesting, error }

class AuctionBoostState extends Equatable {
  final AuctionBoostStatus status;
  final List<BoostPlanModel> plans;
  final AuctionBoostPurchaseModel? pendingPurchase;
  final String? errorMessage;
  final String? requestError;
  final bool requestSuccess;

  const AuctionBoostState({
    this.status = AuctionBoostStatus.initial,
    this.plans = const [],
    this.pendingPurchase,
    this.errorMessage,
    this.requestError,
    this.requestSuccess = false,
  });

  AuctionBoostState copyWith({
    AuctionBoostStatus? status,
    List<BoostPlanModel>? plans,
    AuctionBoostPurchaseModel? pendingPurchase,
    String? errorMessage,
    String? requestError,
    bool clearRequestError = false,
    bool? requestSuccess,
  }) {
    return AuctionBoostState(
      status: status ?? this.status,
      plans: plans ?? this.plans,
      pendingPurchase: pendingPurchase ?? this.pendingPurchase,
      errorMessage: errorMessage ?? this.errorMessage,
      requestError:
          clearRequestError ? null : (requestError ?? this.requestError),
      requestSuccess: requestSuccess ?? this.requestSuccess,
    );
  }

  @override
  List<Object?> get props => [
        status,
        plans,
        pendingPurchase,
        errorMessage,
        requestError,
        requestSuccess,
      ];
}
