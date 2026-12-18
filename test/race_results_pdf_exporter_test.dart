import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/utils/file_bytes_exporter.dart';
import 'package:pigeon_planet/features/races/model/race_model.dart';
import 'package:pigeon_planet/features/races/view/race_results_pdf_exporter.dart';

// Client report (f1A29): exporting ~200 selected results froze the app and
// saved a 0-byte PDF. The page assembly now runs in a background isolate and
// empty output is rejected instead of saved.
void main() {
  testWidgets('multi-page export yields a real PDF with one page per chunk', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final results = [
      for (var i = 1; i <= 40; i++)
        RaceResultModel(
          id: i,
          rank: i,
          competitorName: 'ابوضيف $i',
          birdRingNumber: 'EG26-4974-$i',
          distanceKm: 109.393,
          speed: 1512.47 - i,
          arrivalDatetime: '2026-04-25T07:30',
          basketNumber: 66,
          country: 'مصر',
          clubName: 'اسيوط',
          points: 100,
        ),
    ];
    await tester.runAsync(() async {
      final bytes = await RaceResultsPdfExporter.build(
        context: ctx,
        raceType: 'CLUB',
        title: 'نتائج',
        includeRaceColumn: true,
        results: results,
        generatedAt: DateTime(2026, 12, 18),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      // 40 rows = 16 + 20 + 4 -> three pages.
      final text = String.fromCharCodes(bytes);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 3);
    });
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('empty bytes are refused instead of saved as a 0-byte file', () {
    expect(
      () => FileBytesExporter.saveAs(
        Uint8List(0),
        suggestedFileName: 'x',
        extension: 'pdf',
      ),
      throwsStateError,
    );
  });
}
