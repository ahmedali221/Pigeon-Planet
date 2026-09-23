import 'package:equatable/equatable.dart';

abstract class SellerFollowersEvent extends Equatable {
  const SellerFollowersEvent();
  @override
  List<Object?> get props => [];
}

class SellerFollowersRequested extends SellerFollowersEvent {
  final int sellerId;
  const SellerFollowersRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

class SellerFollowerRemoveRequested extends SellerFollowersEvent {
  final int sellerId;
  final int followerId;
  const SellerFollowerRemoveRequested({
    required this.sellerId,
    required this.followerId,
  });
  @override
  List<Object?> get props => [sellerId, followerId];
}
