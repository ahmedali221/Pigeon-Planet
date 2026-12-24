import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_card_style_fields.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_report_background.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_rich_text.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_style_parameter.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_text_style.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigrees_repository.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_card_style_sheet.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_certificate_cubit.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';

class _FakeSubscriptions implements SubscriptionsRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _FakeRepository implements PedigreesRepository {
  _FakeRepository(this.catalogNames, {this.savedStyle = const {}});

  final List<String> catalogNames;
  final Map<String, String> savedStyle;
  Map<String, String>? lastSavedStyle;

  @override
  Future<Either<Failure, Map<String, String>>> fetchBirdReportStyle(
    int birdId,
  ) async => Right(savedStyle);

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

const _fatherNames = [
  'Farth_FatherNo_TextColor',
  'Father_Name_TextColor',
  'Father_Info_TextColor',
  'Farth_FatherNo_RichText',
  'Father_Name_RichText',
  'Father_Info_RichText',
];

Future<PedigreeCertificateCubit> _open(
  WidgetTester tester, {
  required _FakeRepository repo,
  String ring = 'EG 21-1000001',
  String name = 'Ricky Louise',
  String description = 'Winner 1st Club',
  Map<String, String> initialValues = const {},
}) async {
  final cubit = PedigreeCertificateCubit(
    pedigreesRepository: repo,
    subscriptionsDataSource: _FakeSubscriptions(),
  );
  await cubit.loadStyleParameters(
    shape: 4,
    generation: 3,
    birdId: 7,
    initialValues: initialValues,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showPedigreeCardStyleSheet(
                context,
                cardContext: context,
                cubit: cubit,
                position: 'f',
                cardTitle: ring,
                ring: ring,
                name: name,
                description: description,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  setUp(() => LocaleService.setLocale(const Locale('en')));
  tearDown(() => LocaleService.setLocale(const Locale('ar')));

  group('richTextKeyForPart', () {
    test('maps the ring, name and description of the subject and parents', () {
      expect(
        richTextKeyForPart('', PedigreeTextPart.ring),
        'Farth_No_RichText',
      );
      expect(
        richTextKeyForPart('', PedigreeTextPart.name),
        'Esmah_Name_RichText',
      );
      expect(
        richTextKeyForPart('', PedigreeTextPart.info),
        'Esmah_FullNo_RichText',
      );
      expect(
        richTextKeyForPart('f', PedigreeTextPart.ring),
        'Farth_FatherNo_RichText',
      );
      expect(
        richTextKeyForPart('f', PedigreeTextPart.name),
        'Father_Name_RichText',
      );
      expect(
        richTextKeyForPart('M', PedigreeTextPart.info),
        'Mother_Info_RichText',
      );
    });

    test('maps the ring, name and description of an ancestor', () {
      expect(
        richTextKeyForPart('ff', PedigreeTextPart.ring),
        'Father1_NO_RichText',
      );
      expect(
        richTextKeyForPart('ff', PedigreeTextPart.name),
        'Father1_Name_RichText',
      );
      expect(
        richTextKeyForPart('ff', PedigreeTextPart.info),
        'Father1_RichText',
      );
    });

    test('a position the provider has no card for has no key', () {
      expect(richTextKeyForPart('zzz', PedigreeTextPart.name), isNull);
    });
  });

  group('Words tab', () {
    testWidgets('offers ring, name and description of the card', (
      tester,
    ) async {
      await _open(tester, repo: _FakeRepository(_fatherNames));
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rich_part_ring')), findsOneWidget);
      expect(find.byKey(const Key('rich_part_name')), findsOneWidget);
      expect(find.byKey(const Key('rich_part_info')), findsOneWidget);
      // Opens on the description, like before.
      expect(find.text('Winner'), findsOneWidget);
    });

    testWidgets('colouring a name word stores that name\'s own key', (
      tester,
    ) async {
      final cubit = await _open(tester, repo: _FakeRepository(_fatherNames));
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_part_name')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_swatch_D32F2F')));
      await tester.pump();

      final values = cubit.state.styleValues;
      expect(values.containsKey('Father_Info_RichText'), isFalse);
      final doc = PedigreeRichText.tryParse(
        values['Father_Name_RichText'],
        'Ricky Louise',
      )!;
      expect(doc.lines[0][0].color, '#D32F2F');
      expect(doc.lines[0][1].hasStyle, isFalse);
    });

    testWidgets('colouring a ring word stores the ring key', (tester) async {
      final cubit = await _open(tester, repo: _FakeRepository(_fatherNames));
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_part_ring')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_bold')));
      await tester.pump();

      final doc = PedigreeRichText.tryParse(
        cubit.state.styleValues['Farth_FatherNo_RichText'],
        'EG 21-1000001',
      )!;
      expect(doc.lines[0][0].bold, isTrue);
    });

    testWidgets('only the parts with text and a provider key are offered', (
      tester,
    ) async {
      await _open(
        tester,
        // The template has rich text for the name and description only.
        repo: _FakeRepository(const [
          'Father_Name_RichText',
          'Father_Info_RichText',
          'Father_Name_TextColor',
        ]),
        description: '   ',
      );
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();

      // Only the name is left, so there is nothing to pick between.
      expect(find.byKey(const Key('rich_part_ring')), findsNothing);
      expect(find.byKey(const Key('rich_part_info')), findsNothing);
      expect(find.byKey(const Key('rich_part_name')), findsNothing);
      expect(find.text('Ricky'), findsOneWidget);
    });

    testWidgets('no Words tab when the template has no rich text', (
      tester,
    ) async {
      await _open(
        tester,
        repo: _FakeRepository(const ['Father_Name_TextColor']),
      );
      expect(find.byKey(const Key('style_tab_words')), findsNothing);
    });

    testWidgets('Cancel restores every part\'s words', (tester) async {
      final seeded = PedigreeRichText.fromPlain(
        'Ricky Louise',
      ).withStyle({(0, 1)}, color: '#2E7D32').toJson();
      final cubit = await _open(
        tester,
        repo: _FakeRepository(_fatherNames),
        initialValues: {'Father_Name_RichText': seeded},
      );
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_part_name')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_reset')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_part_ring')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_swatch_D32F2F')));
      await tester.pump();
      expect(
        cubit.state.styleValues.containsKey('Father_Name_RichText'),
        isFalse,
      );
      expect(
        cubit.state.styleValues.containsKey('Farth_FatherNo_RichText'),
        isTrue,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(cubit.state.styleValues['Father_Name_RichText'], seeded);
      expect(
        cubit.state.styleValues.containsKey('Farth_FatherNo_RichText'),
        isFalse,
      );
    });

    testWidgets('Save keeps the words and stores them on the bird', (
      tester,
    ) async {
      final repo = _FakeRepository(_fatherNames);
      final cubit = await _open(tester, repo: repo);
      await tester.tap(find.byKey(const Key('style_tab_words')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_swatch_D32F2F')));
      await tester.pump();

      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(repo.lastSavedStyle!.containsKey('Father_Info_RichText'), isTrue);
      expect(
        cubit.state.styleValues.containsKey('Father_Info_RichText'),
        isTrue,
      );
    });
  });

  test(
    'a style saved with out-of-range numbers loads inside the limits',
    () async {
      final repo = _FakeRepository(
        _fatherNames,
        savedStyle: {
          'Farth_FatherNo_NameOffsetX': '-60',
          'Farth_FatherNo_InfoWordGap': '-4',
          'Farth_FatherNo_NameFontFamily': 'Cairo',
        },
      );
      final cubit = PedigreeCertificateCubit(
        pedigreesRepository: repo,
        subscriptionsDataSource: _FakeSubscriptions(),
      );

      await cubit.loadStyleParameters(shape: 4, generation: 3, birdId: 7);

      expect(cubit.state.styleValues, {
        'Farth_FatherNo_NameOffsetX': '-50',
        'Farth_FatherNo_InfoWordGap': '0',
        'Farth_FatherNo_NameFontFamily': 'Cairo',
      });
      await cubit.close();
    },
  );
}
