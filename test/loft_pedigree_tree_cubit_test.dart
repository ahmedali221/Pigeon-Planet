import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_counts_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_birds_repository.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_tree_cubit.dart';

class _FakePedigreeBirdsRepository implements PedigreeBirdsRepository {
  List<PedigreeBirdModel> birds;
  Failure? listFailure;

  _FakePedigreeBirdsRepository(this.birds);

  @override
  Future<Either<Failure, PedigreeBirdCountsModel>> getBirdCounts() async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    if (listFailure != null) return Left(listFailure!);
    return Right(birds);
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> getBird(int id) async {
    final bird = birds.where((b) => b.id == id);
    if (bird.isEmpty) return const Left(NotFoundFailure());
    return Right(bird.first);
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
  Future<Either<Failure, Unit>> deleteBird(int id) async {
    birds = birds.where((b) => b.id != id).toList();
    return const Right(unit);
  }
}

PedigreeBirdModel _bird(
  int id, {
  required String ringNumber,
  int? father,
  int? mother,
  String? birthday,
}) =>
    PedigreeBirdModel(
      id: id,
      ringNumber: ringNumber,
      father: father,
      mother: mother,
      birthday: birthday,
    );

void main() {
  group('PedigreeTreeCubit', () {
    test('assembles a subject-rooted tree keyed by the FK father/mother chain', () async {
      final repo = _FakePedigreeBirdsRepository([
        _bird(1, ringNumber: 'SUBJECT', father: 2, mother: 3),
        _bird(2, ringNumber: 'FATHER'),
        _bird(3, ringNumber: 'MOTHER'),
      ]);
      final cubit = PedigreeTreeCubit(repo);

      await cubit.stream.firstWhere(
        (s) => s.status == PedigreeTreeStatus.ready,
      );

      final tree = cubit.state.trees['SUBJECT'];
      expect(tree, isNotNull);
      expect(tree!.nodes['']?.ringNumber, 'SUBJECT');
      expect(tree.nodes['f']?.ringNumber, 'FATHER');
      expect(tree.nodes['m']?.ringNumber, 'MOTHER');

      await cubit.close();
    });

    test('every bird — not just unreferenced roots — gets its own lookup tree', () async {
      final repo = _FakePedigreeBirdsRepository([
        _bird(1, ringNumber: 'SUBJECT', father: 2),
        _bird(2, ringNumber: 'FATHER'), // also referenced as a parent above
      ]);
      final cubit = PedigreeTreeCubit(repo);

      await cubit.stream.firstWhere(
        (s) => s.status == PedigreeTreeStatus.ready,
      );

      // FATHER is referenced as a parent but must still be independently
      // look-up-able as its own subject tree (e.g. from its detail page).
      expect(cubit.state.trees.containsKey('FATHER'), isTrue);
      expect(cubit.state.trees['FATHER']!.nodes['']?.ringNumber, 'FATHER');

      await cubit.close();
    });

    test('a load failure surfaces an error status', () async {
      final repo = _FakePedigreeBirdsRepository([])
        ..listFailure = const ServerFailure('down');
      final cubit = PedigreeTreeCubit(repo);

      await cubit.stream.firstWhere(
        (s) => s.status == PedigreeTreeStatus.error,
      );

      expect(cubit.state.errorMessage, 'down');

      await cubit.close();
    });

    test('deleteTree removes every bird in the tree via the repository', () async {
      final repo = _FakePedigreeBirdsRepository([
        _bird(1, ringNumber: 'SUBJECT', father: 2),
        _bird(2, ringNumber: 'FATHER'),
      ]);
      final cubit = PedigreeTreeCubit(repo);
      await cubit.stream.firstWhere(
        (s) => s.status == PedigreeTreeStatus.ready,
      );

      await cubit.deleteTree('SUBJECT');

      expect(cubit.state.status, PedigreeTreeStatus.ready);
      expect(repo.birds, isEmpty);
      expect(cubit.state.trees.containsKey('SUBJECT'), isFalse);

      await cubit.close();
    });
  });
}
