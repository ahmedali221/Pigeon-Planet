import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_document_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigrees_repository.dart';
import 'package:pigeon_planet/features/pedigrees/view/pages/pedigree_review_editor_page.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigrees_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class _UnusedPedigreesRepository implements PedigreesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const _document = PedigreeDocumentModel(
  id: 1,
  status: 'processed',
  extractedBoxes: [
    {
      'box_id': 'b1',
      'bbox': {'x0': 0.1, 'y0': 0.1, 'x1': 0.9, 'y1': 0.3},
      'lines': ['EG-2026-001', 'Champion', 'Race results'],
      'ocr_error': '',
    },
  ],
);

void main() {
  testWidgets('review editor renders at phone width without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider(
          create: (_) =>
              PedigreesBloc(repository: _UnusedPedigreesRepository()),
          child: const PedigreeReviewEditorPage(document: _document),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    // The certificate image panel and the tree canvas both pan/zoom via
    // InteractiveViewer instead of an outer scroll view.
    expect(find.byType(InteractiveViewer), findsWidgets);

    // The subject node's box (b1) carries this ring number — confirms the
    // scanned data reached the tree canvas.
    expect(find.text('EG-2026-001'), findsOneWidget);

    // Tapping a tree node opens its edit sheet with the ring/name/description
    // fields (fields live in a modal sheet now, not inline in the canvas).
    await tester.tap(find.text('EG-2026-001'));
    await tester.pumpAndSettle();

    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields, isNotEmpty);
    expect(
      fields.every(
        (field) => field.decoration?.labelText?.trim().isNotEmpty == true,
      ),
      isTrue,
    );

    expect(tester.takeException(), isNull);
  });
}
