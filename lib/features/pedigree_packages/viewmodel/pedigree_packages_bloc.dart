import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/datasources/pedigree_packages_remote_datasource.dart';
import '../model/pedigree_package_model.dart';
import 'pedigree_packages_event.dart';
import 'pedigree_packages_state.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PedigreePackagesBloc
    extends Bloc<PedigreePackagesEvent, PedigreePackagesState> {
  final PedigreePackagesRemoteDataSource _datasource;

  PedigreePackagesBloc({required PedigreePackagesRemoteDataSource datasource})
    : _datasource = datasource,
      super(const PedigreePackagesState()) {
    on<PedigreePackagesLoadRequested>(_onLoad);
    on<PedigreePackageRequestSubmitted>(_onRequest);
  }

  Future<void> _onLoad(
    PedigreePackagesLoadRequested event,
    Emitter<PedigreePackagesState> emit,
  ) async {
    emit(state.copyWith(status: PedigreePackagesStatus.loading));
    try {
      List<PedigreePackageModel>? packages;
      ActivePedigreePackageModel? activePackage;
      PendingPedigreePackageModel? pendingPackage;

      await Future.wait([
        _datasource.fetchPackages().then((v) => packages = v),
        _datasource.fetchActivePackage().then((v) => activePackage = v),
        _datasource.fetchPendingPackage().then((v) => pendingPackage = v),
      ]);

      emit(
        state.copyWith(
          status: PedigreePackagesStatus.loaded,
          packages: packages ?? [],
          activePackage: activePackage,
          clearActivePackage: activePackage == null,
          pendingPackage: pendingPackage,
          clearPendingPackage: pendingPackage == null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PedigreePackagesStatus.error,
          errorMessage: localizedText(
            ar: 'تعذر تحميل باقات النسب. تحقق من اتصالك وحاول مجدداً.',
            en: 'Unable to load pedigree packages. Check your connection and try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onRequest(
    PedigreePackageRequestSubmitted event,
    Emitter<PedigreePackagesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PedigreePackagesStatus.requesting,
        clearRequestError: true,
        requestSuccess: false,
      ),
    );
    try {
      await _datasource.requestPackage(
        event.packageId,
        proofFile: event.proofFile,
        usePoints: event.usePoints,
      );
      final pendingPackage = await _datasource.fetchPendingPackage();
      emit(
        state.copyWith(
          status: PedigreePackagesStatus.loaded,
          pendingPackage: pendingPackage,
          clearPendingPackage: pendingPackage == null,
          requestSuccess: true,
          clearRequestError: true,
        ),
      );
    } catch (e) {
      final msg = e.toString().isNotEmpty
          ? e.toString()
          : localizedText(
              ar: 'فشل تقديم الطلب. حاول مرة أخرى.',
              en: 'Request failed. Try again.',
            );
      emit(
        state.copyWith(
          status: PedigreePackagesStatus.loaded,
          requestError: msg,
          requestSuccess: false,
        ),
      );
    }
  }
}
