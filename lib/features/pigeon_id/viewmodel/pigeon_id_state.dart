part of 'pigeon_id_bloc.dart';

enum PigeonIdStatus {
  initial,
  editing,
  submitting,
  submitted,
  updating,
  updated,
  deleting,
  deleted,
  error,
}

class PigeonIdState extends Equatable {
  final PigeonIdStatus status;
  final int? editingId;
  final String ringNumber;
  final String name;
  final String description;
  final PigeonGender gender;
  final List<String> photoPaths;
  final String? videoPath;
  final List<String> raceResults;
  final String? qrData;
  final String? errorMessage;
  final String price;
  final String approximatePrice;
  final String colour;
  final String birdStatus;
  final bool isMarketListed;
  final Map<String, String> paymentMethods;
  final PigeonModel? savedBird;

  const PigeonIdState({
    this.status = PigeonIdStatus.initial,
    this.editingId,
    this.ringNumber = '',
    this.name = '',
    this.description = '',
    this.gender = PigeonGender.male,
    this.photoPaths = const [],
    this.videoPath,
    this.raceResults = const [],
    this.qrData,
    this.errorMessage,
    this.price = '',
    this.approximatePrice = '',
    this.colour = '',
    this.birdStatus = 'available',
    this.isMarketListed = true,
    this.paymentMethods = const {},
    this.savedBird,
  });

  bool get canProceedToPhotos =>
      ringNumber.isNotEmpty && name.isNotEmpty && description.isNotEmpty;

  bool get canProceedToVideo => photoPaths.length >= 4;

  bool get isReadyToSubmit =>
      ringNumber.isNotEmpty &&
      name.isNotEmpty &&
      description.isNotEmpty &&
      (editingId != null || photoPaths.length >= 4);

  PigeonIdState copyWith({
    PigeonIdStatus? status,
    int? editingId,
    String? ringNumber,
    String? name,
    String? description,
    PigeonGender? gender,
    List<String>? photoPaths,
    String? videoPath,
    List<String>? raceResults,
    String? qrData,
    String? errorMessage,
    String? price,
    String? approximatePrice,
    String? colour,
    String? birdStatus,
    bool? isMarketListed,
    Map<String, String>? paymentMethods,
    PigeonModel? savedBird,
  }) =>
      PigeonIdState(
        status: status ?? this.status,
        editingId: editingId ?? this.editingId,
        ringNumber: ringNumber ?? this.ringNumber,
        name: name ?? this.name,
        description: description ?? this.description,
        gender: gender ?? this.gender,
        photoPaths: photoPaths ?? this.photoPaths,
        videoPath: videoPath ?? this.videoPath,
        raceResults: raceResults ?? this.raceResults,
        qrData: qrData ?? this.qrData,
        errorMessage: errorMessage ?? this.errorMessage,
        price: price ?? this.price,
        approximatePrice: approximatePrice ?? this.approximatePrice,
        colour: colour ?? this.colour,
        birdStatus: birdStatus ?? this.birdStatus,
        isMarketListed: isMarketListed ?? this.isMarketListed,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        savedBird: savedBird ?? this.savedBird,
      );

  @override
  List<Object?> get props => [
        status,
        editingId,
        ringNumber,
        name,
        description,
        gender,
        photoPaths,
        videoPath,
        raceResults,
        qrData,
        errorMessage,
        price,
        approximatePrice,
        colour,
        birdStatus,
        isMarketListed,
        paymentMethods,
        savedBird,
      ];
}
