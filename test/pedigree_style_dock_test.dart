import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_report_background.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_style_parameter.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigrees_repository.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_card_style_sheet.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_style_dock.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_certificate_cubit.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';

class _FakeSubscriptions implements SubscriptionsRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _FakeRepository implements PedigreesRepository {
  _FakeRepository(this.catalogNames);

  final List<String> catalogNames;
  Map<String, String>? lastSavedStyle;
  String? saveError;

  @override
  Future<Either<Failure, Map<String, String>>> fetchBirdReportStyle(
    int birdId,
  ) async => const Right({});

  @override
  Future<Either<Failure, Map<int, Map<String, String>>>> fetchBirdCardStyles(
    List<int> birdIds,
  ) async => const Right({});

  @override
  Future<Either<Failure, PedigreeStyleCatalog>> fetchStyleParameters({
    required int shape,
    required int generation,
  }) async => Right(PedigreeStyleCatalog.fromParameterNames(catalogNames));

  @override
  Future<Either<Failure, PedigreeReportBackground>> fetchBirdReportBackground(
    int birdId,
  ) async => const Right(PedigreeReportBackground.none);

  @override
  Future<Either<Failure, Map<String, String>>> saveBirdReportStyle(
    int birdId,
    Map<String, String> style,
  ) async {
    lastSavedStyle = style;
    return Right(style);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const _colourAndWords = [
  'Farth_FatherNo_TextColor',
  'Father_Name_TextColor',
  'Father_Info_TextColor',
  'Father_Name_RichText',
  'Father_Info_RichText',
];

Future<(PedigreeCertificateCubit, _FakeRepository, List<PedigreeStyleTab>)>
_pump(
  WidgetTester tester, {
  List<String> names = _colourAndWords,
  String ring = 'EG 21-1000001',
  String name = 'Ricky Louise',
  String description = 'Winner 1st Club',
}) async {
  final repo = _FakeRepository(names);
  final cubit = PedigreeCertificateCubit(
    pedigreesRepository: repo,
    subscriptionsDataSource: _FakeSubscriptions(),
  );
  await cubit.loadStyleParameters(shape: 4, generation: 3, birdId: 7);
  final opened = <PedigreeStyleTab>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: PedigreeStyleDock(
            cubit: cubit,
            position: 'f',
            ring: ring,
            name: name,
            description: description,
            onOpen: opened.add,
          ),
        ),
      ),
    ),
  );
  return (cubit, repo, opened);
}

void main() {
  setUp(() => LocaleService.setLocale(const Locale('en')));
  tearDown(() => LocaleService.setLocale(const Locale('ar')));

  testWidgets('shows the targeted card and the three big buttons', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(const Key('style_dock')), findsOneWidget);
    expect(find.text('EG 21-1000001'), findsOneWidget);
    expect(find.text('Colors'), findsOneWidget);
    expect(find.text('Font'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
  });

  testWidgets('each button opens the style sheet on its own tab', (
    tester,
  ) async {
    final (_, _, opened) = await _pump(tester);

    await tester.tap(find.byKey(const Key('style_dock_colors')));
    await tester.tap(find.byKey(const Key('style_dock_font')));
    await tester.tap(find.byKey(const Key('style_dock_words')));

    expect(opened, [
      PedigreeStyleTab.colors,
      PedigreeStyleTab.font,
      PedigreeStyleTab.words,
    ]);
  });

  testWidgets('Words is disabled when the template has no rich text', (
    tester,
  ) async {
    final (_, _, opened) = await _pump(
      tester,
      names: const ['Father_Name_TextColor'],
    );

    await tester.tap(find.byKey(const Key('style_dock_words')));
    await tester.tap(find.byKey(const Key('style_dock_font')));

    expect(opened, [PedigreeStyleTab.font]);
  });

  testWidgets('Words is disabled when the card has no text to colour', (
    tester,
  ) async {
    // Ring is still there (so the card can be styled), name and description
    // are blank, and the ring has no rich text parameter on this template.
    final (_, _, opened) = await _pump(
      tester,
      name: '',
      description: '  ',
      names: const ['Father_Name_TextColor', 'Father_Info_RichText'],
    );

    await tester.tap(find.byKey(const Key('style_dock_words')));

    expect(opened, isEmpty);
  });

  testWidgets('a quick colour sets every text part of the card and saves it', (
    tester,
  ) async {
    final (cubit, repo, _) = await _pump(tester);

    await tester.tap(find.byKey(const Key('style_dock_swatch_D32F2F')));
    await tester.pump();

    for (final key in [
      'Farth_FatherNo_TextColor',
      'Father_Name_TextColor',
      'Father_Info_TextColor',
    ]) {
      expect(cubit.state.styleValues[key], '#D32F2F');
      expect(repo.lastSavedStyle![key], '#D32F2F');
    }
    // Words are a different parameter: the quick colour never touches them.
    expect(
      cubit.state.styleValues.keys.any((k) => k.endsWith('RichText')),
      isFalse,
    );
  });

  testWidgets('the default swatch clears the colours again', (tester) async {
    final (cubit, repo, _) = await _pump(tester);
    await tester.tap(find.byKey(const Key('style_dock_swatch_D32F2F')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('style_dock_swatch_default')));
    await tester.pump();

    expect(
      cubit.state.styleValues.keys.where((k) => k.endsWith('TextColor')),
      isEmpty,
    );
    expect(repo.lastSavedStyle, isEmpty);
  });

  testWidgets('a card with no ring number cannot be styled yet', (
    tester,
  ) async {
    final (cubit, repo, opened) = await _pump(tester, ring: '');

    await tester.tap(find.byKey(const Key('style_dock_colors')));
    await tester.tap(find.byKey(const Key('style_dock_swatch_D32F2F')));
    await tester.pump();

    expect(opened, isEmpty);
    expect(cubit.state.styleValues, isEmpty);
    expect(repo.lastSavedStyle, isNull);
    expect(find.textContaining('no ring number'), findsOneWidget);
  });
}
