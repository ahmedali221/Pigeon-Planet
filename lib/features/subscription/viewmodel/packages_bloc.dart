import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/datasources/subscription_packages_remote_datasource.dart';
import '../model/subscription_package_model.dart';
import 'packages_event.dart';
import 'packages_state.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PackagesBloc extends Bloc<PackagesEvent, PackagesState> {
  final SubscriptionPackagesRemoteDataSource _datasource;

  PackagesBloc({required SubscriptionPackagesRemoteDataSource datasource})
      : _datasource = datasource,
        super(const PackagesState()) {
    on<PackagesLoadRequested>(_onLoad);
    on<PackageRequestSubmitted>(_onRequest);
    on<PackageCancelRequested>(_onCancel);
  }

  Future<void> _onLoad(
    PackagesLoadRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(state.copyWith(status: PackagesStatus.loading));
    try {
      List<PackageModel>? packages;
      List<ActiveSellerPackageModel>? activePackages;
      PendingSellerPackageModel? pendingPackage;

      await Future.wait([
        _datasource.fetchPackages().then((v) => packages = v),
        _datasource.fetchActivePackages().then((v) => activePackages = v),
        _datasource.fetchPendingPackage().then((v) => pendingPackage = v),
      ]);

      emit(state.copyWith(
        status: PackagesStatus.loaded,
        packages: packages ?? [],
        activePackages: activePackages ?? [],
        pendingPackage: pendingPackage,
        clearPendingPackage: pendingPackage == null,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: PackagesStatus.error,
        errorMessage: localizedText(ar: 'تعذر تحميل الباقات. تحقق من اتصالك وحاول مجدداً.', en: 'Unable to download packages. Check your connection and try again.'),
      ));
    }
  }

  Future<void> _onCancel(
    PackageCancelRequested event,
    Emitter<PackagesState> emit,
  ) async {
    emit(state.copyWith(cancelling: true, clearCancelError: true));
    try {
      await _datasource.cancelPackage(event.packageId);
      emit(state.copyWith(
        cancelling: false,
        clearPendingPackage: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        cancelling: false,
        cancelError: localizedText(ar: 'تعذر إلغاء الطلب. حاول مرة أخرى.', en: 'The order could not be cancelled. Try again.'),
      ));
    }
  }

  Future<void> _onRequest(
    PackageRequestSubmitted event,
    Emitter<PackagesState> emit,
  ) async {
    emit(state.copyWith(
      status: PackagesStatus.requesting,
      clearRequestError: true,
      requestSuccess: false,
    ));
    try {
      await _datasource.requestPackage(
        event.packageId,
        proofFile: event.proofFile,
        usePoints: event.usePoints,
        promotionGrantId: event.promotionGrantId,
        paymentMethod: event.paymentMethod,
      );
      final pendingPackage = await _datasource.fetchPendingPackage();
      emit(state.copyWith(
        status: PackagesStatus.loaded,
        pendingPackage: pendingPackage,
        requestSuccess: true,
        clearRequestError: true,
      ));
    } catch (e) {
      final msg = e.toString().isNotEmpty ? e.toString() : localizedText(ar: 'فشل تقديم الطلب. حاول مرة أخرى.', en: 'Request failed. Try again.');
      emit(state.copyWith(
        status: PackagesStatus.loaded,
        requestError: msg,
        requestSuccess: false,
      ));
    }
  }
}
