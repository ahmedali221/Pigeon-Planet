// Throwaway generator — produces demo PDF/PNG samples on the developer's
// Desktop for manual review. Not part of the real test suite; delete after use.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pigeon_planet/features/races/model/race_model.dart';
import 'package:pigeon_planet/features/races/model/race_results_pdf_builder.dart';
import 'package:pigeon_planet/features/races/view/widgets/race_results_export_view.dart';

const _desktop = r'C:\Users\Ahmed Ali\Desktop';

final _names = [
  'أحمد رمضان أبو كوز',
  'Almuhairi Loft',
  'عبد الله الدافوقي & علي بريقع',
  'دكتور محمد ربيع أبو كوز 3',
  'Khaled Al Mansouri',
  'سعيد غانم',
  'Falcon Wings Loft',
  'محمود عبد العزيز',
  'Sultan Racing Pigeons',
  'ياسر السيد',
];

List<RaceResultModel> _demoResults(int count) {
  return List.generate(count, (i) {
    final rank = i + 1;
    return RaceResultModel(
      id: 1000 + i,
      rank: rank,
      competitorName: _names[i % _names.length],
      birdRingNumber: '19572-25-P${(100 + i)}-White-EGYPT',
      speed: 453.5376 - (i * 1.2345),
      arrivalDatetime: DateTime(2026, 2, 4, 9, 36, 36 + i).toIso8601String(),
      country: i.isEven ? 'EGYPT' : 'UAE',
      clubName: 'Pyramids International OLR',
    );
  });
}

final _demoRace = RaceModel(
  id: 1,
  title: 'Training 2 (3 KM) 4-2-2026',
  raceType: 'OLR',
  seasonYear: 2026,
  stationName: 'Pyramids International OLR',
  weatherCondition: 'Clear, light wind',
  totalBirds: 3021,
  competitorsCount: 180,
  plannedDistanceKm: 3.0,
  coordinateX: '30.0444',
  coordinateY: '31.2357',
  notes: 'Demo data generated for review — not a real race.',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('generate demo PDF (multi-page) on Desktop', (tester) async {
    await tester.runAsync(() async {
      // 60 rows comfortably overflows one A4 page at the current row
      // height/header size, producing 2+ pages to demonstrate pagination.
      final results = _demoResults(60);
      final bytes = await RaceResultsPdfBuilder.build(
        race: _demoRace,
        results: results,
        generatedAt: DateTime(2026, 2, 4, 10, 15),
      );
      final file = File('$_desktop/race_results_demo.pdf');
      await file.writeAsBytes(bytes, flush: true);
      // ignore: avoid_print
      print('Wrote ${bytes.length} bytes -> ${file.path}');
    });
  });

  testWidgets('generate demo PNG on Desktop', (tester) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final key = GlobalKey();
    final results = _demoResults(12);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: RaceResultsExportView(
              race: _demoRace,
              results: results,
              generatedAt: DateTime(2026, 2, 4, 10, 15),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      final file = File('$_desktop/race_results_demo.png');
      await file.writeAsBytes(bytes, flush: true);
      // ignore: avoid_print
      print('Wrote ${bytes.length} bytes -> ${file.path}');
    });
  });
}
