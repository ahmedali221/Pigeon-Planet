import 'package:equatable/equatable.dart';

import '../model/seller_follower_model.dart';

enum SellerFollowersStatus { initial, loading, loaded, error }

class SellerFollowersState extends Equatable {
  final SellerFollowersStatus status;
  final List<SellerFollowerModel> followers;
  final Set<int> removingFollowerIds;
  final String? errorMessage;
  final String? actionError;

  const SellerFollowersState({
    this.status = SellerFollowersStatus.initial,
    this.followers = const [],
    this.removingFollowerIds = const {},
    this.errorMessage,
    this.actionError,
  });

  SellerFollowersState copyWith({
    SellerFollowersStatus? status,
    List<SellerFollowerModel>? followers,
    Set<int>? removingFollowerIds,
    String? errorMessage,
    String? actionError,
    bool clearActionError = false,
  }) =>
      SellerFollowersState(
        status: status ?? this.status,
        followers: followers ?? this.followers,
        removingFollowerIds: removingFollowerIds ?? this.removingFollowerIds,
        errorMessage: errorMessage ?? this.errorMessage,
        actionError: clearActionError ? null : (actionError ?? this.actionError),
      );

  @override
  List<Object?> get props => [
        status,
        followers,
        removingFollowerIds,
        errorMessage,
        actionError,
      ];
}
