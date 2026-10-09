// Throwaway demo entry point — boots straight to RaceResultsExportView with
// fake data, captures it as a PNG on Desktop, then exits. Not part of the
// real app; delete after use. Run with:
//   flutter run -d windows -t lib/main_demo_export.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/locale/locale_service.dart';
import 'features/races/model/race_model.dart';
import 'features/races/view/widgets/race_results_export_view.dart';
import 'l10n/app_localizations.dart';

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

List<RaceResultModel> _demoResults(int count) => List.generate(count, (i) {
  final rank = i + 1;
  return RaceResultModel(
    id: 1000 + i,
    rank: rank,
    competitorName: _names[i % _names.length],
    birdRingNumber: '19572-25-P${100 + i}-White-EGYPT',
    speed: 453.5376 - (i * 1.2345),
    arrivalDatetime: DateTime(2026, 2, 4, 9, 36, 36 + i).toIso8601String(),
  );
});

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
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _DemoApp());
}

class _DemoApp extends StatefulWidget {
  const _DemoApp();

  @override
  State<_DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<_DemoApp> {
  final _key = GlobalKey();
  String _status = 'Rendering…';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  Future<void> _capture() async {
    // A couple of extra frames so the svg/png assets finish decoding before
    // the boundary is captured.
    await Future.delayed(const Duration(milliseconds: 1200));
    final boundary =
        _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    final file = File('$_desktop/race_results_demo.png');
    await file.writeAsBytes(bytes, flush: true);
    if (!mounted) return;
    setState(() => _status = 'Saved ${bytes.length} bytes -> ${file.path}');
    // ignore: avoid_print
    print('DEMO_PNG_SAVED: ${file.path} (${bytes.length} bytes)');
    Future.delayed(const Duration(milliseconds: 400), () => exit(0));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: LocaleService.notifier.value,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        backgroundColor: Colors.grey.shade300,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 430,
                    child: RepaintBoundary(
                      key: _key,
                      child: RaceResultsExportView(
                        race: _demoRace,
                        results: _demoResults(12),
                        generatedAt: DateTime(2026, 2, 4, 10, 15),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_status),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
