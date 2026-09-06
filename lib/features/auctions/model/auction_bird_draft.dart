import 'dart:io';

class AuctionBirdRaceRecordDraft {
  final String raceName;
  final DateTime raceDate;
  final double? distanceKm;
  final int rank;

  const AuctionBirdRaceRecordDraft({
    required this.raceName,
    required this.raceDate,
    this.distanceKm,
    required this.rank,
  });

  Map<String, dynamic> toJson() => {
        'race_name': raceName,
        'race_date':
            '${raceDate.year.toString().padLeft(4, '0')}-${raceDate.month.toString().padLeft(2, '0')}-${raceDate.day.toString().padLeft(2, '0')}',
        if (distanceKm != null) 'distance_km': distanceKm,
        'rank': rank,
      };
}

class AuctionBirdDraft {
  final String name;
  final String ringNumber;
  final String gender;
  final String colour;
  final String breed;
  final String notes;
  final String classification;
  final String approximatePrice;
  final List<AuctionBirdRaceRecordDraft> raceRecords;
  final List<File> localImageFiles;
  final String? localVideoPath;

  const AuctionBirdDraft({
    required this.name,
    required this.ringNumber,
    required this.gender,
    required this.colour,
    required this.breed,
    required this.notes,
    this.classification = '',
    this.approximatePrice = '',
    this.raceRecords = const [],
    required this.localImageFiles,
    this.localVideoPath,
  });
}
