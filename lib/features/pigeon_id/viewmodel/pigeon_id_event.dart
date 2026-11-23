part of 'pigeon_id_bloc.dart';

abstract class PigeonIdEvent extends Equatable {
  const PigeonIdEvent();
  @override
  List<Object?> get props => [];
}

class PigeonIdRingNumberChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdRingNumberChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdNameChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdNameChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdDescriptionChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdDescriptionChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdGenderChanged extends PigeonIdEvent {
  final PigeonGender gender;
  const PigeonIdGenderChanged(this.gender);
  @override
  List<Object?> get props => [gender];
}

class PigeonIdPhotoAdded extends PigeonIdEvent {
  final String path;
  const PigeonIdPhotoAdded(this.path);
  @override
  List<Object?> get props => [path];
}

class PigeonIdPhotoRemoved extends PigeonIdEvent {
  final int index;
  const PigeonIdPhotoRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

class PigeonIdVideoRecorded extends PigeonIdEvent {
  final String path;
  const PigeonIdVideoRecorded(this.path);
  @override
  List<Object?> get props => [path];
}

class PigeonIdRaceResultAdded extends PigeonIdEvent {
  final String result;
  const PigeonIdRaceResultAdded(this.result);
  @override
  List<Object?> get props => [result];
}

class PigeonIdRaceResultRemoved extends PigeonIdEvent {
  final int index;
  const PigeonIdRaceResultRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

class PigeonIdSubmitted extends PigeonIdEvent {
  const PigeonIdSubmitted();
}

class PigeonIdLoadedForEdit extends PigeonIdEvent {
  final PigeonModel pigeon;
  const PigeonIdLoadedForEdit(this.pigeon);
  @override
  List<Object?> get props => [pigeon];
}

class PigeonIdDeleteRequested extends PigeonIdEvent {
  final int id;
  const PigeonIdDeleteRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class PigeonIdStatusChanged extends PigeonIdEvent {
  final String status;
  const PigeonIdStatusChanged(this.status);
  @override
  List<Object?> get props => [status];
}

class PigeonIdMarketListedChanged extends PigeonIdEvent {
  final bool value;
  const PigeonIdMarketListedChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdPriceChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdPriceChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdColourChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdColourChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdApproximatePriceChanged extends PigeonIdEvent {
  final String value;
  const PigeonIdApproximatePriceChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class PigeonIdPaymentMethodsChanged extends PigeonIdEvent {
  final Map<String, String> value;
  const PigeonIdPaymentMethodsChanged(this.value);
  @override
  List<Object?> get props => [value];
}

/// Lists an already-saved bird in the fixed-price market.
class PigeonIdPublishRequested extends PigeonIdEvent {
  const PigeonIdPublishRequested();
}
