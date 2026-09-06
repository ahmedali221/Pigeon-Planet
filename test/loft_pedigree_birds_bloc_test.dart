import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_birds_repository.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_birds_bloc.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_birds_event.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_birds_state.dart';

PedigreeBirdModel _bird(int id, {String ringNumber = 'EG-1', String name = ''}) =>
    PedigreeBirdModel(id: id, ringNumber: ringNumber, name: name);

class _FakePedigreeBirdsRepository implements PedigreeBirdsRepository {
  List<PedigreeBirdModel> birds;
  Failure? listFailure;
  Failure? saveFailure;
  Failure? deleteFailure;
  Map<String, dynamic>? lastListFilters;
  int nextId;

  _FakePedigreeBirdsRepository({List<PedigreeBirdModel>? birds, this.nextId = 100})
      : birds = birds ?? [];

  @override
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    lastListFilters = filters;
    if (listFailure != null) return Left(listFailure!);
    var result = birds;
    final father = filters?['father'];
    if (father != null) {
      result = result.where((b) => b.father == father).toList();
    }
    final mother = filters?['mother'];
    if (mother != null) {
      result = result.where((b) => b.mother == mother).toList();
    }
    return Right(result);
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> getBird(int id) async {
    final bird = birds.where((b) => b.id == id).cast<PedigreeBirdModel?>().firstWhere(
          (b) => true,
          orElse: () => null,
        );
    if (bird == null) return const Left(NotFoundFailure());
    return Right(bird);
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> createBird(
    Map<String, dynamic> payload,
  ) async {
    if (saveFailure != null) return Left(saveFailure!);
    final created = PedigreeBirdModel(
      id: nextId++,
      ringNumber: payload['ring_number'] as String? ?? '',
      name: payload['name'] as String? ?? '',
    );
    birds = [...birds, created];
    return Right(created);
  }

  @override
  Future<Either<Failure, PedigreeBirdModel>> updateBird(
    int id,
    Map<String, dynamic> payload,
  ) async {
    if (saveFailure != null) return Left(saveFailure!);
    final updated = PedigreeBirdModel(
      id: id,
      ringNumber: payload['ring_number'] as String? ?? '',
      name: payload['name'] as String? ?? '',
    );
    birds = birds.map((b) => b.id == id ? updated : b).toList();
    return Right(updated);
  }

  @override
  Future<Either<Failure, Unit>> deleteBird(int id) async {
    if (deleteFailure != null) return Left(deleteFailure!);
    birds = birds.where((b) => b.id != id).toList();
    return const Right(unit);
  }
}

void main() {
  group('PedigreeBirdsBloc', () {
    test('loads the bird list and applies server-side filters', () async {
      final repo = _FakePedigreeBirdsRepository(
        birds: [_bird(1, ringNumber: 'EG-1'), _bird(2, ringNumber: 'DE-2')],
      );
      final bloc = PedigreeBirdsBloc(repository: repo);

      bloc.add(const PedigreeBirdsRequested(ringNumber: 'EG-1', sex: 'male'));
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.loaded,
      );

      expect(bloc.state.birds, hasLength(2)); // fake ignores ring filtering
      expect(repo.lastListFilters?['ring_number'], 'EG-1');
      expect(repo.lastListFilters?['sex'], 'male');
      expect(repo.lastListFilters?['ordering'], '-created');
      expect(bloc.state.hasActiveFilters, isTrue);

      await bloc.close();
    });

    test('a failed load surfaces a distinct error state', () async {
      final repo = _FakePedigreeBirdsRepository()
        ..listFailure = const ServerFailure('boom');
      final bloc = PedigreeBirdsBloc(repository: repo);

      bloc.add(const PedigreeBirdsRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.error,
      );

      expect(bloc.state.status, PedigreeBirdsStatus.error);
      expect(bloc.state.errorMessage, 'boom');
      expect(bloc.state.birds, isEmpty);

      await bloc.close();
    });

    test('creating a bird reloads the list and records the saved bird', () async {
      final repo = _FakePedigreeBirdsRepository(birds: [_bird(1)]);
      final bloc = PedigreeBirdsBloc(repository: repo);

      bloc.add(
        const PedigreeBirdSaveRequested(
          payload: {'ring_number': 'EG-NEW', 'name': 'New bird'},
        ),
      );
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.loaded && s.saveTick == 1,
      );

      expect(bloc.state.birds, hasLength(2));
      expect(bloc.state.lastSavedBird?.ringNumber, 'EG-NEW');

      await bloc.close();
    });

    test('a failed save surfaces the failure without bumping saveTick', () async {
      final repo = _FakePedigreeBirdsRepository(birds: [_bird(1)])
        ..saveFailure = const ValidationFailure('ring number already used');
      final bloc = PedigreeBirdsBloc(repository: repo);

      bloc.add(
        const PedigreeBirdSaveRequested(payload: {'ring_number': 'DUP'}),
      );
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.error,
      );

      expect(bloc.state.errorMessage, 'ring number already used');
      expect(bloc.state.saveTick, 0);

      await bloc.close();
    });

    test('deleting a bird removes it and reloads', () async {
      final repo = _FakePedigreeBirdsRepository(
        birds: [_bird(1), _bird(2)],
      );
      final bloc = PedigreeBirdsBloc(repository: repo);

      bloc.add(const PedigreeBirdDeleteRequested(1));
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.loaded && s.saveTick == 1,
      );

      expect(bloc.state.birds.map((b) => b.id), [2]);

      await bloc.close();
    });
  });
}
