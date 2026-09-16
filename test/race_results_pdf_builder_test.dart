import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/races/model/race_model.dart';
import 'package:pigeon_planet/features/races/model/race_results_pdf_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const clubRace = RaceModel(
    id: 1,
    title: 'اسيوط تجمع شبابات',
    raceType: 'CLUB',
    seasonYear: 2026,
    stationName: 'اسيوط تجمع شبابات',
    weatherCondition: 'جيدة',
    totalBirds: 1920,
    competitorsCount: 12,
    plannedDistanceKm: null,
    coordinateX: '',
    coordinateY: '',
    notes: '',
  );

  const clubResults = [
    RaceResultModel(
      id: 1,
      rank: 1,
      competitorName: 'ابوضيف & ملاك & ابو حجاج',
      birdRingNumber: 'EG26-4974-C',
      distanceKm: 109.393,
      speed: 1512.47,
      arrivalDatetime: '2026-04-25T07:30',
      basketNumber: 66,
      country: 'مصر',
      clubName: 'اسيوط',
      points: 100,
    ),
  ];

  const olrRace = RaceModel(
    id: 2,
    title: 'Florida Pigeon Derby',
    raceType: 'OLR',
    seasonYear: 2020,
    stationName: '',
    weatherCondition: '',
    totalBirds: 1764,
    competitorsCount: 1,
    plannedDistanceKm: 500.0,
    coordinateX: '',
    coordinateY: '',
    notes: '',
  );

  const olrResults = [
    RaceResultModel(
      id: 2,
      rank: 1,
      competitorName: 'Wally Loft',
      birdRingNumber: '16398-AU20-JEDD',
      speed: 1588.093,
      arrivalDatetime: '2021-01-09T08:35',
      pointName: 'Florida Pigeon Derby',
      stationName: '102mile(s)',
      season: 2020,
      timeDifference: '0',
      returningBirdsCount: 1716,
      participatingBirdsCount: 1764,
    ),
  ];

  test('builds a non-empty PDF for a CLUB race', () async {
    final bytes = await RaceResultsPdfBuilder.build(
      race: clubRace,
      results: clubResults,
      generatedAt: DateTime(2026, 9, 13, 12, 30),
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('builds a non-empty PDF for an OLR race', () async {
    final bytes = await RaceResultsPdfBuilder.build(
      race: olrRace,
      results: olrResults,
      generatedAt: DateTime(2026, 9, 13, 12, 30),
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('builds a valid PDF with zero results', () async {
    final bytes = await RaceResultsPdfBuilder.build(
      race: clubRace,
      results: const [],
      generatedAt: DateTime(2026, 9, 13, 12, 30),
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
