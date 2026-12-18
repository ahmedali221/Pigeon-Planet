import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_report_background.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_style_parameter.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigrees_repository.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_certificate_cubit.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';

class _FakeSubscriptions implements SubscriptionsRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _FakeRepository implements PedigreesRepository {
  PedigreeReportBackground stored = const PedigreeReportBackground(
    url: 'https://x/bg.jpg',
    opacityPercent: 60,
  );
  Map<String, String> savedStyle = {'Farth_FatherNo_NameFontSize': '12'};
  Map<String, String>? lastSavedStyle;
  bool failUpload = false;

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
  }) async => Right(PedigreeStyleCatalog.empty);

  @override
  Future<Either<Failure, PedigreeReportBackground>> fetchBirdReportBackground(
    int birdId,
  ) async => Right(stored);

  @override
  Future<Either<Failure, PedigreeReportBackground>> uploadBirdReportBackground(
    int birdId,
    XFile file,
  ) async {
    if (failUpload) return const Left(ServerFailure());
    stored = PedigreeReportBackground(url: 'https://x/new.jpg');
    return Right(stored);
  }

  @override
  Future<Either<Failure, PedigreeReportBackground>> deleteBirdReportBackground(
    int birdId,
  ) async {
    stored = PedigreeReportBackground.none;
    return Right(stored);
  }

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

PedigreeCertificateCubit _cubit(_FakeRepository repo) =>
    PedigreeCertificateCubit(
      pedigreesRepository: repo,
      subscriptionsDataSource: _FakeSubscriptions(),
    );

void main() {
  group('PedigreeReportBackground.fromJson', () {
    test('reads url and opacity', () {
      final bg = PedigreeReportBackground.fromJson({
        'url': 'https://x/a.jpg?v=1',
        'opacity_percent': 35,
      });
      expect(bg.hasImage, isTrue);
      expect(bg.opacityPercent, 35);
    });

    test('missing image and junk input fall back to none/100', () {
      expect(
        PedigreeReportBackground.fromJson({'url': null}).hasImage,
        isFalse,
      );
      expect(PedigreeReportBackground.fromJson('oops'), isNot(null));
      expect(PedigreeReportBackground.fromJson('oops').opacityPercent, 100);
      expect(
        PedigreeReportBackground.fromJson({
          'url': 'u',
          'opacity_percent': 250,
        }).opacityPercent,
        100,
      );
    });
  });

  group('PedigreeCertificateCubit background', () {
    test('loads the saved background with the style parameters', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.loadStyleParameters(shape: 4, generation: 3, birdId: 7);
      expect(cubit.state.background.url, 'https://x/bg.jpg');
      expect(cubit.state.background.opacityPercent, 60);
      await cubit.close();
    });

    test('upload replaces the background; failure keeps the old one', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.loadStyleParameters(shape: 4, generation: 3, birdId: 7);

      repo.failUpload = true;
      expect(await cubit.uploadBackground(XFile('/tmp/a.png')), isNotNull);
      expect(cubit.state.background.url, 'https://x/bg.jpg');
      expect(cubit.state.backgroundBusy, isFalse);

      repo.failUpload = false;
      expect(await cubit.uploadBackground(XFile('/tmp/a.png')), isNull);
      expect(cubit.state.background.url, 'https://x/new.jpg');
      await cubit.close();
    });

    test('remove clears the image and its opacity value', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.loadStyleParameters(shape: 4, generation: 3, birdId: 7);
      cubit.updateStyleValue(kPedigreeBackgroundOpacityKey, '40');

      expect(await cubit.removeBackground(), isNull);

      expect(cubit.state.background.hasImage, isFalse);
      expect(
        cubit.state.styleValues.containsKey(kPedigreeBackgroundOpacityKey),
        isFalse,
      );
      await cubit.close();
    });

    test('without a subject bird nothing is uploaded', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);
      await cubit.loadStyleParameters(shape: 4, generation: 3);
      expect(await cubit.uploadBackground(XFile('/tmp/a.png')), isNull);
      expect(cubit.state.background.hasImage, isFalse);
      await cubit.close();
    });

    test(
      'saveBackgroundOpacity merges only the opacity into saved style',
      () async {
        final repo = _FakeRepository()
          ..savedStyle = {
            'Farth_FatherNo_NameFontSize': '12',
            kPedigreeBackgroundOpacityKey: '90',
          };
        final cubit = _cubit(repo);
        await cubit.bindSubject(birdId: 7);
        cubit.updateStyleValue(kPedigreeBackgroundOpacityKey, '45');

        expect(await cubit.saveBackgroundOpacity(), isNull);

        expect(repo.lastSavedStyle, {
          'Farth_FatherNo_NameFontSize': '12',
          kPedigreeBackgroundOpacityKey: '45',
        });
        await cubit.close();
      },
    );

    test(
      'saveBackgroundOpacity drops the saved opacity when cleared',
      () async {
        final repo = _FakeRepository()
          ..savedStyle = {
            'Farth_FatherNo_NameFontSize': '12',
            kPedigreeBackgroundOpacityKey: '90',
          };
        final cubit = _cubit(repo);
        await cubit.bindSubject(birdId: 7);

        expect(await cubit.saveBackgroundOpacity(), isNull);

        expect(repo.lastSavedStyle, {'Farth_FatherNo_NameFontSize': '12'});
        await cubit.close();
      },
    );

    test('bindSubject loads the background and keeps initial values', () async {
      final repo = _FakeRepository();
      final cubit = _cubit(repo);

      await cubit.bindSubject(
        birdId: 7,
        initialValues: {kPedigreeBackgroundOpacityKey: '30'},
      );

      expect(cubit.state.background.url, 'https://x/bg.jpg');
      expect(cubit.state.styleValues[kPedigreeBackgroundOpacityKey], '30');
      expect(await cubit.uploadBackground(XFile('/tmp/a.png')), isNull);
      expect(cubit.state.background.url, 'https://x/new.jpg');
      await cubit.close();
    });
  });
}
