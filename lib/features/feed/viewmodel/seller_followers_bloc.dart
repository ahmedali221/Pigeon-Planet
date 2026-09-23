import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/feed_repository.dart';
import 'seller_followers_event.dart';
import 'seller_followers_state.dart';

export 'seller_followers_event.dart';
export 'seller_followers_state.dart';

class SellerFollowersBloc extends Bloc<SellerFollowersEvent, SellerFollowersState> {
  final FeedRepository _repository;

  SellerFollowersBloc({required FeedRepository repository})
      : _repository = repository,
        super(const SellerFollowersState()) {
    on<SellerFollowersRequested>(_onRequested);
    on<SellerFollowerRemoveRequested>(_onRemoveRequested);
  }

  Future<void> _onRequested(
    SellerFollowersRequested event,
    Emitter<SellerFollowersState> emit,
  ) async {
    emit(state.copyWith(status: SellerFollowersStatus.loading, errorMessage: null));
    final result = await _repository.getSellerFollowers(event.sellerId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: SellerFollowersStatus.error,
        errorMessage: failure.message,
      )),
      (followers) => emit(state.copyWith(
        status: SellerFollowersStatus.loaded,
        followers: followers,
      )),
    );
  }

  Future<void> _onRemoveRequested(
    SellerFollowerRemoveRequested event,
    Emitter<SellerFollowersState> emit,
  ) async {
    final removing = Set<int>.from(state.removingFollowerIds)
      ..add(event.followerId);
    emit(state.copyWith(removingFollowerIds: removing, clearActionError: true));

    final result = await _repository.removeSellerFollower(
      event.sellerId,
      event.followerId,
    );
    final revert = Set<int>.from(state.removingFollowerIds)
      ..remove(event.followerId);
    result.fold(
      (failure) => emit(state.copyWith(
        removingFollowerIds: revert,
        actionError: failure.message,
      )),
      (_) {
        final followers = state.followers
            .where((f) => f.followerId != event.followerId)
            .toList();
        emit(state.copyWith(
          followers: followers,
          removingFollowerIds: revert,
        ));
      },
    );
  }
}
