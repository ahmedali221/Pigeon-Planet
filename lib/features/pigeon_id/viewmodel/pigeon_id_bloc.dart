import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../shared/widgets/payment_methods_editor.dart';
import '../model/pigeon_model.dart';
import '../model/pigeon_repository.dart';

part 'pigeon_id_event.dart';
part 'pigeon_id_state.dart';

class PigeonIdBloc extends Bloc<PigeonIdEvent, PigeonIdState> {
  final PigeonRepository _repository;
  final void Function(PigeonModel)? onBirdSaved;

  /// When true, [PigeonIdSubmitted] skips the backend save and immediately
  /// reports back the local [PigeonModel] (with null id and local file paths).
  /// Used by the auction wizard so uploads are deferred to final submission.
  final bool draftMode;

  PigeonIdBloc({
    required PigeonRepository repository,
    this.onBirdSaved,
    this.draftMode = false,
  })  : _repository = repository,
        super(const PigeonIdState(status: PigeonIdStatus.editing)) {
    on<PigeonIdRingNumberChanged>(_onRingNumberChanged);
    on<PigeonIdNameChanged>(_onNameChanged);
    on<PigeonIdDescriptionChanged>(_onDescriptionChanged);
    on<PigeonIdGenderChanged>(_onGenderChanged);
    on<PigeonIdPhotoAdded>(_onPhotoAdded);
    on<PigeonIdPhotoRemoved>(_onPhotoRemoved);
    on<PigeonIdVideoRecorded>(_onVideoRecorded);
    on<PigeonIdRaceResultAdded>(_onRaceResultAdded);
    on<PigeonIdRaceResultRemoved>(_onRaceResultRemoved);
    on<PigeonIdPriceChanged>(_onPriceChanged);
    on<PigeonIdApproximatePriceChanged>(_onApproximatePriceChanged);
    on<PigeonIdColourChanged>(_onColourChanged);
    on<PigeonIdSubmitted>(_onSubmitted);
    on<PigeonIdLoadedForEdit>(_onLoadedForEdit);
    on<PigeonIdDeleteRequested>(_onDeleteRequested);
    on<PigeonIdStatusChanged>(_onStatusChanged);
    on<PigeonIdMarketListedChanged>(_onMarketListedChanged);
    on<PigeonIdPaymentMethodsChanged>(_onPaymentMethodsChanged);
    on<PigeonIdPublishRequested>(_onPublishRequested);
  }

  void _onRingNumberChanged(
      PigeonIdRingNumberChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(ringNumber: event.value));
  }

  void _onNameChanged(
      PigeonIdNameChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(name: event.value));
  }

  void _onDescriptionChanged(
      PigeonIdDescriptionChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(description: event.value));
  }

  void _onGenderChanged(
      PigeonIdGenderChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(gender: event.gender));
  }

  void _onPhotoAdded(PigeonIdPhotoAdded event, Emitter<PigeonIdState> emit) {
    if (state.photoPaths.length >= 8) return;
    emit(state.copyWith(photoPaths: [...state.photoPaths, event.path]));
  }

  void _onPhotoRemoved(
      PigeonIdPhotoRemoved event, Emitter<PigeonIdState> emit) {
    final updated = List<String>.from(state.photoPaths)
      ..removeAt(event.index);
    emit(state.copyWith(photoPaths: updated));
  }

  void _onVideoRecorded(
      PigeonIdVideoRecorded event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(videoPath: event.path));
  }

  void _onRaceResultAdded(
      PigeonIdRaceResultAdded event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(raceResults: [...state.raceResults, event.result]));
  }

  void _onRaceResultRemoved(
      PigeonIdRaceResultRemoved event, Emitter<PigeonIdState> emit) {
    final updated = List<String>.from(state.raceResults)
      ..removeAt(event.index);
    emit(state.copyWith(raceResults: updated));
  }

  void _onPriceChanged(
      PigeonIdPriceChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(price: event.value));
  }

  void _onColourChanged(
      PigeonIdColourChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(colour: event.value));
  }

  void _onApproximatePriceChanged(
      PigeonIdApproximatePriceChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(approximatePrice: event.value));
  }

  void _onStatusChanged(
      PigeonIdStatusChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(birdStatus: event.status));
  }

  void _onMarketListedChanged(
      PigeonIdMarketListedChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(isMarketListed: event.value));
  }

  void _onPaymentMethodsChanged(
      PigeonIdPaymentMethodsChanged event, Emitter<PigeonIdState> emit) {
    emit(state.copyWith(paymentMethods: event.value));
  }

  Future<void> _onSubmitted(
      PigeonIdSubmitted event, Emitter<PigeonIdState> emit) async {
    if (!state.isReadyToSubmit) return;

    final pigeon = PigeonModel(
      id: state.editingId,
      ringNumber: state.ringNumber,
      name: state.name,
      breed: state.colour,
      gender: state.gender,
      price: double.tryParse(state.price) ?? 0.0,
      approximatePrice: double.tryParse(state.approximatePrice),
      description: state.description,
      isMarketListed: state.isMarketListed,
      paymentMethods: nonEmptyPaymentMethods(state.paymentMethods),
      status: state.birdStatus,
      photoPaths: state.photoPaths,
      videoPath: state.videoPath,
    );

    if (state.requiresEditApproval) {
      emit(state.copyWith(status: PigeonIdStatus.updating));
      final result =
          await _repository.submitEditRequest(state.editingId!, pigeon);
      result.fold(
        (f) => emit(state.copyWith(
          status: PigeonIdStatus.error,
          errorMessage: f.message,
        )),
        (_) => emit(state.copyWith(
          status: PigeonIdStatus.editRequestSubmitted,
        )),
      );
    } else if (state.editingId != null) {
      emit(state.copyWith(status: PigeonIdStatus.updating));
      final result = await _repository.updateBird(state.editingId!, pigeon);
      result.fold(
        (f) => emit(state.copyWith(
          status: PigeonIdStatus.error,
          errorMessage: f.message,
        )),
        (updated) => emit(state.copyWith(
          status: PigeonIdStatus.updated,
          savedBird: updated,
        )),
      );
    } else if (draftMode) {
      // Draft mode: skip backend save, return local pigeon so the caller can
      // batch-upload everything when the auction is finally submitted.
      emit(state.copyWith(status: PigeonIdStatus.submitted, savedBird: pigeon));
    } else {
      emit(state.copyWith(status: PigeonIdStatus.submitting));
      final result = await _repository.saveBird(pigeon);
      result.fold(
        (f) => emit(state.copyWith(
          status: PigeonIdStatus.error,
          errorMessage: f.message,
        )),
        (saved) => emit(state.copyWith(
          status: PigeonIdStatus.submitted,
          savedBird: saved,
        )),
      );
    }
  }

  void _onLoadedForEdit(
      PigeonIdLoadedForEdit event, Emitter<PigeonIdState> emit) {
    final p = event.pigeon;
    emit(PigeonIdState(
      status: PigeonIdStatus.editing,
      editingId: p.id,
      ringNumber: p.ringNumber,
      name: p.name,
      description: p.description,
      gender: p.gender,
      colour: p.breed,
      photoPaths: p.photoPaths,
      videoPath: p.videoPath,
      price: p.price > 0 ? p.price.toStringAsFixed(0) : '',
      approximatePrice: p.approximatePrice != null
          ? p.approximatePrice!.toStringAsFixed(0)
          : '',
      birdStatus: p.status,
      isMarketListed: p.isMarketListed,
      paymentMethods: p.paymentMethods,
      savedBird: p,
    ));
  }

  Future<void> _onPublishRequested(
      PigeonIdPublishRequested event, Emitter<PigeonIdState> emit) async {
    final bird = state.savedBird;
    if (bird?.id == null) return;
    emit(state.copyWith(status: PigeonIdStatus.publishing));
    final result = await _repository.updateBird(
      bird!.id!,
      bird.copyWith(isMarketListed: true),
    );
    result.fold(
      (f) => emit(state.copyWith(
        status: PigeonIdStatus.error,
        errorMessage: f.message,
      )),
      (updated) => emit(state.copyWith(
        status: PigeonIdStatus.published,
        isMarketListed: true,
        savedBird: updated,
      )),
    );
  }

  Future<void> _onDeleteRequested(
      PigeonIdDeleteRequested event, Emitter<PigeonIdState> emit) async {
    emit(state.copyWith(status: PigeonIdStatus.deleting));
    final result = await _repository.deleteBird(event.id);
    result.fold(
      (f) => emit(state.copyWith(
        status: f is ValidationFailure || f is ForbiddenFailure
            ? PigeonIdStatus.deleteBlocked
            : PigeonIdStatus.error,
        errorMessage: f.message,
      )),
      (_) => emit(state.copyWith(status: PigeonIdStatus.deleted)),
    );
  }
}
