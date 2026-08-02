import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_certificate_template.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_tree_model.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_certificate.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_tree_canvas.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_tree_notes_board.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

const _notes = 'Internal tree-only note';
const _node = PedigreeNode(
  position: '',
  ringNumber: 'EG-2026-001',
  name: 'Test bird',
  notes: _notes,
);

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('pedigree tree board shows bird notes', (tester) async {
    await tester.pumpWidget(
      _app(
        const PedigreeTreeNotesBoard(tree: PedigreeTree(nodes: {'': _node})),
      ),
    );

    expect(find.text(_notes), findsOneWidget);
    expect(find.text('EG-2026-001 — Test bird'), findsOneWidget);
  });

  testWidgets('pedigree tree card excludes bird notes', (tester) async {
    // PedigreeTreeCanvasNode has no notes field at all — mirrors how
    // _TreeBody maps a PedigreeNode for rendering, notes deliberately
    // dropped.
    await tester.pumpWidget(
      _app(
        SizedBox(
          height: 400,
          child: PedigreeTreeCanvas(
            nodes: const {
              '': PedigreeTreeCanvasNode(
                ringNumber: 'EG-2026-001',
                name: 'Test bird',
              ),
            },
            maxGen: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(_notes), findsNothing);
  });

  testWidgets('printable pedigree certificate excludes bird notes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _app(
        const PedigreeCertificate(
          template: PedigreeCertificateTemplate.detailed,
          tree: PedigreeTree(nodes: {'': _node}),
          treeKey: 'EG-2026-001',
          owner: null,
          birdImage: null,
          titleColors: {'': Colors.green},
          maxGeneration: 0,
        ),
      ),
    );

    expect(find.text(_notes), findsNothing);
    expect(find.text('Test bird'), findsWidgets);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DefaultTextStyle && widget.style.fontFamily == 'Mada',
      ),
      findsOneWidget,
    );

    final title = tester.widget<Text>(find.text('Pedigree For Pigeon'));
    expect(title.style!.fontFamily, 'Mada');
    expect(title.style!.fontSize, 30);
    expect(title.style!.fontWeight, FontWeight.w900);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data == 'EG-2026-001' &&
            widget.style?.fontSize == 20 &&
            widget.style?.fontWeight == FontWeight.w900 &&
            widget.style?.color == const Color(0xFFB61616),
      ),
      findsOneWidget,
    );
  });

  testWidgets('deep printable pedigree keeps compact cards within bounds', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _app(
        const PedigreeCertificate(
          template: PedigreeCertificateTemplate.detailed,
          tree: PedigreeTree(
            nodes: {
              '': _node,
              'f': PedigreeNode(position: 'f', ringNumber: 'FATHER-RING'),
              'm': PedigreeNode(position: 'm', ringNumber: 'MOTHER-RING'),
              'ff': PedigreeNode(position: 'ff', ringNumber: 'GRANDFATHER-1'),
              'fm': PedigreeNode(position: 'fm', ringNumber: 'GRANDMOTHER-1'),
            },
          ),
          treeKey: 'EG-2026-001',
          owner: null,
          birdImage: null,
          titleColors: {'': Colors.green},
          maxGeneration: 6,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Pedigree For Pigeon'), findsOneWidget);

    final fatherCard = find.byKey(const ValueKey('pedigree-card-f'));
    final motherCard = find.byKey(const ValueKey('pedigree-card-m'));
    final paternalGrandfatherCard = find.byKey(
      const ValueKey('pedigree-card-ff'),
    );
    final paternalGrandmotherCard = find.byKey(
      const ValueKey('pedigree-card-fm'),
    );
    final parentGap =
        tester.getTopLeft(motherCard).dy - tester.getBottomLeft(fatherCard).dy;
    final grandparentGap =
        tester.getTopLeft(paternalGrandmotherCard).dy -
        tester.getBottomLeft(paternalGrandfatherCard).dy;
    expect(parentGap, closeTo(8, 0.1));
    expect(grandparentGap, closeTo(8, 0.1));

    final fatherCenter = tester.getCenter(fatherCard).dy;
    final paternalGrandfatherCenter = tester
        .getCenter(paternalGrandfatherCard)
        .dy;
    final paternalGrandmotherCenter = tester
        .getCenter(paternalGrandmotherCard)
        .dy;
    expect(
      fatherCenter,
      closeTo((paternalGrandfatherCenter + paternalGrandmotherCenter) / 2, 0.1),
    );
  });
}
