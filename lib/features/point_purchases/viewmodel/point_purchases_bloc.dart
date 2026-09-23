import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/datasources/point_purchases_remote_datasource.dart';
import '../model/point_package_model.dart';
import 'point_purchases_event.dart';
import 'point_purchases_state.dart';
import 'package:pigeon_planet/core/error/error_message_resolver.dart';

class PointPurchasesBloc
    extends Bloc<PointPurchasesEvent, PointPurchasesState> {
  final PointPurchasesRemoteDataSource _datasource;

  PointPurchasesBloc({required PointPurchasesRemoteDataSource datasource})
      : _datasource = datasource,
        super(const PointPurchasesState()) {
    on<PointPackagesLoadRequested>(_onLoad);
    on<PointPurchaseSubmitted>(_onRequest);
  }

  Future<void> _onLoad(
    PointPackagesLoadRequested event,
    Emitter<PointPurchasesState> emit,
  ) async {
    emit(state.copyWith(status: PointPurchasesStatus.loading));
    try {
      List<PointPackageModel>? packages;
      Map<String, String>? paymentMethods;
      List<PointPurchaseRequestModel>? pendingRequests;

      await Future.wait([
        _datasource.fetchPackages().then((v) => packages = v),
        _datasource.fetchPaymentMethods().then((v) => paymentMethods = v),
        _datasource.fetchMyRequests().then((v) => pendingRequests = v
            .where((r) => r.status == 'pending')
            .toList()),
      ]);

      emit(state.copyWith(
        status: PointPurchasesStatus.loaded,
        packages: packages ?? [],
        paymentMethods: paymentMethods ?? {},
        pendingRequests: pendingRequests ?? [],
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PointPurchasesStatus.error,
        errorMessage: resolveErrorMessage(e),
      ));
    }
  }

  Future<void> _onRequest(
    PointPurchaseSubmitted event,
    Emitter<PointPurchasesState> emit,
  ) async {
    emit(state.copyWith(
      status: PointPurchasesStatus.requesting,
      clearRequestError: true,
      requestSuccess: false,
    ));
    try {
      await _datasource.requestPurchase(
        event.packageId,
        proofFile: event.proofFile,
        buyerNote: event.buyerNote,
        paymentMethod: event.paymentMethod,
        promotionGrantId: event.promotionGrantId,
      );
      final pendingRequests = await _datasource
          .fetchMyRequests()
          .then((v) => v.where((r) => r.status == 'pending').toList());
      emit(state.copyWith(
        status: PointPurchasesStatus.loaded,
        pendingRequests: pendingRequests,
        requestSuccess: true,
        clearRequestError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PointPurchasesStatus.loaded,
        requestError: resolveErrorMessage(e),
        requestSuccess: false,
      ));
    }
  }
}
