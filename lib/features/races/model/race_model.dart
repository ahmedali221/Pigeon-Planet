// One raw clocking (timed arrival) for a bird. A RaceResult normally has
// exactly one, but carries more than one when the same ring number was
// recorded at more than one checkpoint in the same race — the backend
// merges those into a single RaceResultModel instead of rejecting the
// import, keeping every clocking here.
class RaceClockingModel {
  final int? rank;
  final String? competitorName;
  final String? birdRingNumber;
  final double? distanceKm;
  final double? speed;
  final String? arrivalDatetime;
  final int? basketNumber;
  final String? country;
  final String? clubName;
  final int? points;
  final String? resultLines1;
  final String? resultLines2;
  final String? pointName;
  final String? stationName;
  final int? season;
  final String? timeDifference;
  final int? returningBirdsCount;
  final int? participatingBirdsCount;

  const RaceClockingModel({
    this.rank,
    this.competitorName,
    this.birdRingNumber,
    this.distanceKm,
    this.speed,
    this.arrivalDatetime,
    this.basketNumber,
    this.country,
    this.clubName,
    this.points,
    this.resultLines1,
    this.resultLines2,
    this.pointName,
    this.stationName,
    this.season,
    this.timeDifference,
    this.returningBirdsCount,
    this.participatingBirdsCount,
  });

  factory RaceClockingModel.fromJson(Map<String, dynamic> json) {
    return RaceClockingModel(
      rank: json['rank'] as int?,
      competitorName: json['competitor_name'] as String?,
      birdRingNumber: json['bird_ring_number'] as String?,
      distanceKm: json['distance_km'] != null
          ? double.tryParse(json['distance_km'].toString())
          : null,
      speed: json['speed'] != null
          ? double.tryParse(json['speed'].toString())
          : null,
      arrivalDatetime: json['arrival_datetime'] as String?,
      basketNumber: json['basket_number'] as int?,
      country: json['country'] as String?,
      clubName: json['club_name'] as String?,
      points: json['points'] as int?,
      resultLines1: json['result_lines_1'] as String?,
      resultLines2: json['result_lines_2'] as String?,
      pointName: json['point_name'] as String?,
      stationName: json['station_name'] as String?,
      season: json['season'] as int?,
      timeDifference: json['time_difference'] as String?,
      returningBirdsCount: json['returning_birds_count'] as int?,
      participatingBirdsCount: json['participating_birds_count'] as int?,
    );
  }
}

class RaceResultModel {
  final int id;
  final int? raceId;
  final String? raceTitle;
  final int? raceSeasonYear;
  final String? raceStationName;
  // The server's own standing for this bird. When the import file carried
  // its own rank/المركز column, this IS that literal value (kept verbatim,
  // never recomputed) — only entries with no such column fall back to the
  // speed-derived order. See bulk_create_race_results on the backend.
  final int rank;
  final String competitorName;
  final String birdRingNumber;
  // CLUB-only (birds fly from different lofts to one release point, so
  // distance varies per competitor). Always null for OLR results — one-loft
  // racing tracks a single fixed distance on RaceModel.plannedDistanceKm.
  final double? distanceKm;
  final double speed;
  final String arrivalDatetime;
  final int? basketNumber;
  // Extended fields – club tab
  final String? country;
  final String? clubName;
  final int? points;
  final int? totalBirds;
  final String? resultLines1;
  final String? resultLines2;
  // Extended fields – OLR tab
  final String? pointName;
  final String? stationName;
  final int? season;
  final String? timeDifference;
  final int? returningBirdsCount;
  final int? participatingBirdsCount;
  // Every clocking recorded for this bird in this race — length 1 in the
  // common case, >1 when the same ring number was submitted more than once.
  final List<RaceClockingModel> clockings;
  final DateTime? created;
  final DateTime? modified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RaceResultModel({
    required this.id,
    this.raceId,
    this.raceTitle,
    this.raceSeasonYear,
    this.raceStationName,
    required this.rank,
    required this.competitorName,
    required this.birdRingNumber,
    this.distanceKm,
    required this.speed,
    required this.arrivalDatetime,
    this.basketNumber,
    this.country,
    this.clubName,
    this.points,
    this.totalBirds,
    this.resultLines1,
    this.resultLines2,
    this.pointName,
    this.stationName,
    this.season,
    this.timeDifference,
    this.returningBirdsCount,
    this.participatingBirdsCount,
    this.clockings = const [],
    this.created,
    this.modified,
    this.createdAt,
    this.updatedAt,
  });

  factory RaceResultModel.fromJson(Map<String, dynamic> json) {
    final raceJson = json['race'] as Map<String, dynamic>?;
    return RaceResultModel(
      id: json['id'] as int,
      raceId: raceJson?['id'] as int? ?? json['race_id'] as int?,
      raceTitle: raceJson?['title'] as String?,
      raceSeasonYear: raceJson?['season_year'] as int?,
      raceStationName: raceJson?['station_name'] as String?,
      rank: json['rank'] as int,
      competitorName: json['competitor_name'] as String? ?? '',
      birdRingNumber: json['bird_ring_number'] as String? ?? '',
      distanceKm: json['distance_km'] != null
          ? double.tryParse(json['distance_km'].toString())
          : null,
      speed: double.tryParse(json['speed']?.toString() ?? '0') ?? 0.0,
      arrivalDatetime: json['arrival_datetime'] as String? ?? '',
      basketNumber: json['basket_number'] as int?,
      country: json['country'] as String? ?? raceJson?['country'] as String?,
      clubName:
          json['club_name'] as String? ?? raceJson?['club_name'] as String?,
      points: json['points'] as int?,
      totalBirds:
          json['total_birds'] as int? ?? raceJson?['total_birds'] as int?,
      resultLines1: json['result_lines_1'] as String?,
      resultLines2: json['result_lines_2'] as String?,
      pointName:
          json['point_name'] as String? ?? raceJson?['point_name'] as String?,
      stationName: json['station_name'] as String?,
      season: json['season'] as int?,
      timeDifference: json['time_difference'] as String?,
      returningBirdsCount: json['returning_birds_count'] as int?,
      participatingBirdsCount: json['participating_birds_count'] as int?,
      clockings: (json['clockings'] as List<dynamic>? ?? [])
          .map((e) => RaceClockingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      created: DateTime.tryParse(json['created'] as String? ?? ''),
      modified: DateTime.tryParse(json['modified'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}

class RaceModel {
  final int id;
  final String title;
  final String raceType;
  final int seasonYear;
  final String stationName;
  final String weatherCondition;
  final int totalBirds;
  final int competitorsCount;
  final double? plannedDistanceKm;
  final String coordinateX;
  final String coordinateY;
  final String notes;
  final List<RaceResultModel> results;
  final DateTime? created;
  final DateTime? modified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RaceModel({
    required this.id,
    required this.title,
    this.raceType = 'CLUB',
    required this.seasonYear,
    required this.stationName,
    required this.weatherCondition,
    required this.totalBirds,
    required this.competitorsCount,
    this.plannedDistanceKm,
    required this.coordinateX,
    required this.coordinateY,
    required this.notes,
    this.results = const [],
    this.created,
    this.modified,
    this.createdAt,
    this.updatedAt,
  });

  factory RaceModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>?;
    return RaceModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      raceType: json['race_type'] as String? ?? 'CLUB',
      seasonYear: json['season_year'] as int? ?? 0,
      stationName: json['station_name'] as String? ?? '',
      weatherCondition: json['weather_condition'] as String? ?? '',
      totalBirds: json['total_birds'] as int? ?? 0,
      competitorsCount: json['competitors_count'] as int? ?? 0,
      plannedDistanceKm: json['planned_distance_km'] != null
          ? double.tryParse(json['planned_distance_km'].toString())
          : null,
      coordinateX: json['coordinate_x'] as String? ?? '',
      coordinateY: json['coordinate_y'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      results:
          rawResults
              ?.map((e) => RaceResultModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      created: DateTime.tryParse(json['created'] as String? ?? ''),
      modified: DateTime.tryParse(json['modified'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}

class RacePage {
  final List<RaceModel> races;
  final bool hasMore;

  const RacePage({required this.races, required this.hasMore});
}

class RaceResultPage {
  final List<RaceResultModel> results;
  final bool hasMore;

  const RaceResultPage({required this.results, required this.hasMore});
}

class RaceFilterOptions {
  final List<int> seasonYears;
  final List<String> stationNames;
  final List<String> countries;
  final List<String> clubNames;
  final List<String> pointNames;
  final List<String> competitorNames;
  // OLR-only: per-result station/season (a single OLR race/upload can span
  // several stations and legs), distinct from the race-level lists above.
  final List<String> resultStationNames;
  final List<int> resultSeasons;

  const RaceFilterOptions({
    required this.seasonYears,
    required this.stationNames,
    required this.countries,
    required this.clubNames,
    required this.pointNames,
    this.competitorNames = const [],
    this.resultStationNames = const [],
    this.resultSeasons = const [],
  });

  factory RaceFilterOptions.fromJson(Map<String, dynamic> json) =>
      RaceFilterOptions(
        seasonYears: (json['season_years'] as List<dynamic>? ?? [])
            .map((e) => e as int)
            .toList(),
        stationNames: (json['station_names'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        countries: (json['countries'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        clubNames: (json['club_names'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        pointNames: (json['point_names'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        competitorNames: (json['competitor_names'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        resultStationNames:
            (json['result_station_names'] as List<dynamic>? ?? [])
                .map((e) => e as String)
                .toList(),
        resultSeasons: (json['result_seasons'] as List<dynamic>? ?? [])
            .map((e) => e as int)
            .toList(),
      );

  static const empty = RaceFilterOptions(
    seasonYears: [],
    stationNames: [],
    countries: [],
    clubNames: [],
    pointNames: [],
    competitorNames: [],
    resultStationNames: [],
    resultSeasons: [],
  );
}
