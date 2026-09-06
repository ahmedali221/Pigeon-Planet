part of 'room_bloc.dart';

abstract class RoomEvent extends Equatable {
  const RoomEvent();
  @override
  List<Object?> get props => [];
}

/// Loads a specific room's content — [sellerId] is that room's
/// SellerProfile id, not the seller's user id.
class RoomContentStarted extends RoomEvent {
  final int sellerId;
  const RoomContentStarted(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

class RoomTabChanged extends RoomEvent {
  final RoomContentTab tab;
  const RoomTabChanged(this.tab);
  @override
  List<Object?> get props => [tab];
}
