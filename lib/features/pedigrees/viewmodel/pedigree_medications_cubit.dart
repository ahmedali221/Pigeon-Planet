import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/pedigree_medication_model.dart';
import '../model/pedigree_medications_repository.dart';

enum PedigreeMedicationsStatus { initial, loading, loaded, saving, error }

class PedigreeMedicationsState extends Equatable {
  final PedigreeMedicationsStatus status;
  final List<PedigreeMedicationModel> medications;
  final String? errorMessage;
  final int saveTick;

  const PedigreeMedicationsState({
    this.status = PedigreeMedicationsStatus.initial,
    this.medications = const [],
    this.errorMessage,
    this.saveTick = 0,
  });

  bool get isBusy =>
      status == PedigreeMedicationsStatus.loading ||
      status == PedigreeMedicationsStatus.saving;

  PedigreeMedicationsState copyWith({
    PedigreeMedicationsStatus? status,
    List<PedigreeMedicationModel>? medications,
    String? errorMessage,
    bool clearError = false,
    int? saveTick,
  }) {
    return PedigreeMedicationsState(
      status: status ?? this.status,
      medications: medications ?? this.medications,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      saveTick: saveTick ?? this.saveTick,
    );
  }

  @override
  List<Object?> get props => [status, medications, errorMessage, saveTick];
}

/// Treatment/medication history for the owner's loft as a whole, independent
/// of any single pedigree bird.
class PedigreeMedicationsCubit extends Cubit<PedigreeMedicationsState> {
  final PedigreeMedicationsRepository _repository;

  PedigreeMedicationsCubit({required PedigreeMedicationsRepository repository})
    : _repository = repository,
      super(const PedigreeMedicationsState());

  Future<void> load() async {
    emit(
      state.copyWith(
        status: PedigreeMedicationsStatus.loading,
        clearError: true,
      ),
    );
    final result = await _repository.list();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (medications) => emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.loaded,
          medications: medications,
        ),
      ),
    );
  }

  /// Returns whether the save actually succeeded — callers (the add/edit
  /// sheet) must await this and only close on `true`; on `false`,
  /// `state.errorMessage` holds a user-facing message so the failure is
  /// never silent, even after the list already has data.
  Future<bool> save({int? id, required Map<String, dynamic> payload}) async {
    emit(
      state.copyWith(
        status: PedigreeMedicationsStatus.saving,
        clearError: true,
      ),
    );
    final result = id == null
        ? await _repository.createMedication(payload)
        : await _repository.updateMedication(id, payload);

    final succeeded = result.fold((failure) {
      emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.error,
          errorMessage: failure.message,
        ),
      );
      return false;
    }, (_) => true);

    if (succeeded) await _reload();
    return succeeded;
  }

  /// Returns whether the delete actually succeeded — see `save` above.
  Future<bool> delete(int id) async {
    emit(
      state.copyWith(
        status: PedigreeMedicationsStatus.saving,
        clearError: true,
      ),
    );
    final result = await _repository.deleteMedication(id);
    final succeeded = result.fold((failure) {
      emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.error,
          errorMessage: failure.message,
        ),
      );
      return false;
    }, (_) => true);

    if (succeeded) await _reload();
    return succeeded;
  }

  Future<void> _reload() async {
    final reload = await _repository.list();
    reload.fold(
      (failure) => emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (medications) => emit(
        state.copyWith(
          status: PedigreeMedicationsStatus.loaded,
          medications: medications,
          saveTick: state.saveTick + 1,
        ),
      ),
    );
  }
}
