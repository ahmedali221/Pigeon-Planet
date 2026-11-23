import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_counts_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_birds_repository.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_birthday_chain_validator.dart';

class _FakePedigreeBirdsRepository implements PedigreeBirdsRepository {
  final Map<int, PedigreeBirdModel> birdsById;

  _FakePedigreeBirdsRepository(this.birdsById);

  @override
  Future<Either<Failure, PedigreeBirdCountsModel>> getBirdCounts() async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeBirdModel>> getBird(int id) async {
    final bird = birdsById[id];
    if (bird == null) return const Left(NotFoundFailure());
    return Right(bird);
  }

  @override
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    final father = filters?['father'] as int?;
    final mother = filters?['mother'] as int?;
    return Right(
      birdsById.values
          .where((b) => (father != null && b.father == father) ||
              (mother != null && b.mother == mother))
          .toList(),
    );
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> createBird(
    Map<String, dynamic> payload,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeBirdModel>> updateBird(
    int id,
    Map<String, dynamic> payload,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> deleteBird(int id) => throw UnimplementedError();
}

PedigreeBirdModel _bird(
  int id, {
  String? birthday,
  int? father,
  int? mother,
}) =>
    PedigreeBirdModel(
      id: id,
      ringNumber: 'EG-$id',
      birthday: birthday,
      father: father,
      mother: mother,
    );

void main() {
  group('PedigreeBirthdayChainValidator.collectAncestorBirthdays', () {
    test('walks the full grandparent chain, not just direct parents', () async {
      // 1 (subject) -> father 2 -> grandfather 4
      //             -> mother 3
      final repo = _FakePedigreeBirdsRepository({
        2: _bird(2, birthday: '2018-01-01', father: 4),
        3: _bird(3, birthday: '2019-01-01'),
        4: _bird(4, birthday: '2010-01-01'),
      });
      final validator = PedigreeBirthdayChainValidator(repo);

      final birthdays = await validator.collectAncestorBirthdays(2, 3);

      expect(
        birthdays,
        containsAll(['2018-01-01', '2019-01-01', '2010-01-01']),
      );
    });

    test('cycle guard stops on a self-referencing chain', () async {
      final repo = _FakePedigreeBirdsRepository({
        2: _bird(2, birthday: '2018-01-01', father: 2),
      });
      final validator = PedigreeBirthdayChainValidator(repo);

      final birthdays = await validator.collectAncestorBirthdays(2, null);

      expect(birthdays, ['2018-01-01']);
    });
  });

  group('PedigreeBirthdayChainValidator.collectDescendantBirthdays', () {
    test('walks children and grandchildren that reference the bird as a parent', () async {
      // subject 1 -> child 2 (father=1) -> grandchild 3 (mother=2)
      final repo = _FakePedigreeBirdsRepository({
        2: _bird(2, birthday: '2022-01-01', father: 1),
        3: _bird(3, birthday: '2024-01-01', mother: 2),
      });
      final validator = PedigreeBirthdayChainValidator(repo);

      final birthdays = await validator.collectDescendantBirthdays(1);

      expect(birthdays, containsAll(['2022-01-01', '2024-01-01']));
    });
  });

  group('conflict rules (pure)', () {
    test('a birthday on or before an ancestor birthday conflicts', () {
      expect(
        PedigreeBirthdayChainValidator.ancestorBirthdayConflicts(
          '2018-01-01',
          ['2018-01-01'],
        ),
        isTrue,
      );
      expect(
        PedigreeBirthdayChainValidator.ancestorBirthdayConflicts(
          '2017-01-01',
          ['2018-01-01'],
        ),
        isTrue,
      );
    });

    test('a birthday strictly after every ancestor birthday does not conflict', () {
      expect(
        PedigreeBirthdayChainValidator.ancestorBirthdayConflicts(
          '2019-01-01',
          ['2018-01-01', '2010-01-01'],
        ),
        isFalse,
      );
    });

    test('a birthday on or after a descendant birthday conflicts', () {
      expect(
        PedigreeBirthdayChainValidator.descendantBirthdayConflicts(
          '2024-01-01',
          ['2024-01-01'],
        ),
        isTrue,
      );
      expect(
        PedigreeBirthdayChainValidator.descendantBirthdayConflicts(
          '2025-01-01',
          ['2024-01-01'],
        ),
        isTrue,
      );
    });

    test('a birthday strictly before every descendant birthday does not conflict', () {
      expect(
        PedigreeBirthdayChainValidator.descendantBirthdayConflicts(
          '2020-01-01',
          ['2022-01-01', '2024-01-01'],
        ),
        isFalse,
      );
    });
  });
}
