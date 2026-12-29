import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pigeon_planet/core/error/error_message_resolver.dart';
import '../model/datasources/auction_boosts_remote_datasource.dart';
import 'auction_boost_event.dart';
import 'auction_boost_state.dart';

class AuctionBoostBloc extends Bloc<AuctionBoostEvent, AuctionBoostState> {
  final AuctionBoostsRemoteDataSource _datasource;

  AuctionBoostBloc({required AuctionBoostsRemoteDataSource datasource})
      : _datasource = datasource,
        super(const AuctionBoostState()) {
    on<AuctionBoostPlansLoadRequested>(_onLoad);
    on<AuctionBoostPurchaseSubmitted>(_onRequest);
  }

  Future<void> _onLoad(
    AuctionBoostPlansLoadRequested event,
    Emitter<AuctionBoostState> emit,
  ) async {
    emit(state.copyWith(status: AuctionBoostStatus.loading));
    try {
      final plans = await _datasource.fetchPlans();
      final purchases = await _datasource.fetchMyPurchases(
        auctionId: event.auctionId,
      );
      final pending = purchases.where((p) => p.isPending).firstOrNull;
      emit(
        state.copyWith(
          status: AuctionBoostStatus.loaded,
          plans: plans,
          pendingPurchase: pending,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuctionBoostStatus.error,
          errorMessage: resolveErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onRequest(
    AuctionBoostPurchaseSubmitted event,
    Emitter<AuctionBoostState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuctionBoostStatus.requesting,
        clearRequestError: true,
        requestSuccess: false,
      ),
    );
    try {
      final purchase = await _datasource.requestBoost(
        auctionId: event.auctionId,
        planId: event.planId,
        proofFile: event.proofFile,
        paymentMethod: event.paymentMethod,
        promotionGrantId: event.promotionGrantId,
      );
      emit(
        state.copyWith(
          status: AuctionBoostStatus.loaded,
          pendingPurchase: purchase,
          requestSuccess: true,
          clearRequestError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuctionBoostStatus.loaded,
          requestError: resolveErrorMessage(e),
          requestSuccess: false,
        ),
      );
    }
  }
}
