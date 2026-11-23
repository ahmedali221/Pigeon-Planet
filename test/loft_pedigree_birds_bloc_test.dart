import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_counts_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_bird_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_gender_counts.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_birds_repository.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/loft_bird_counts_cubit.dart';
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
  int nextId = 100;
  // When set, the next listAllBirds call waits on this before returning.
  Completer<void>? listGate;
  int listCalls = 0;
  PedigreeBirdCountsModel counts = const PedigreeBirdCountsModel(
    all: PedigreeGenderCounts.zero,
    statuses: {},
  );
  // When set, the next getBirdCounts call waits on this before returning.
  Completer<void>? countsGate;

  _FakePedigreeBirdsRepository({List<PedigreeBirdModel>? birds})
      : birds = birds ?? [];

  @override
  Future<Either<Failure, List<PedigreeBirdModel>>> listAllBirds({
    Map<String, dynamic>? filters,
  }) async {
    lastListFilters = filters;
    listCalls++;
    final gate = listGate;
    listGate = null;
    final snapshot = birds;
    if (gate != null) await gate.future;
    if (listFailure != null) return Left(listFailure!);
    var result = snapshot;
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
  Future<Either<Failure, PedigreeBirdCountsModel>> getBirdCounts() async {
    final gate = countsGate;
    countsGate = null;
    final snapshot = counts;
    if (gate != null) await gate.future;
    if (listFailure != null) return Left(listFailure!);
    return Right(snapshot);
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
    test('a slow older load cannot overwrite a newer one', () async {
      final repo = _FakePedigreeBirdsRepository(birds: [_bird(1), _bird(2)]);
      final bloc = PedigreeBirdsBloc(repository: repo);
      final slowGate = Completer<void>();

      // Old profile: slow load of 2 birds.
      repo.listGate = slowGate;
      bloc.add(const PedigreeBirdsRequested());
      await Future<void>.delayed(Duration.zero);

      // Profile switch: new load of 1 bird finishes first.
      repo.birds = [_bird(3)];
      bloc.add(const PedigreeBirdsRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.loaded,
      );
      expect(bloc.state.birds.map((b) => b.id), [3]);

      // The old load finishes late and must be ignored.
      slowGate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.birds.map((b) => b.id), [3]);

      await bloc.close();
    });

    test('save without list reload keeps the list untouched', () async {
      final repo = _FakePedigreeBirdsRepository(birds: [_bird(1)]);
      final bloc = PedigreeBirdsBloc(
        repository: repo,
        reloadListAfterSave: false,
      );

      bloc.add(
        const PedigreeBirdSaveRequested(payload: {'ring_number': 'EG-NEW'}),
      );
      await bloc.stream.firstWhere(
        (s) => s.status == PedigreeBirdsStatus.loaded && s.saveTick == 1,
      );

      expect(repo.listCalls, 0);
      expect(bloc.state.lastSavedBird?.ringNumber, 'EG-NEW');

      await bloc.close();
    });
  });

  group('LoftBirdCountsCubit', () {
    PedigreeBirdCountsModel countsOf(int all, int stock) =>
        PedigreeBirdCountsModel(
          all: PedigreeGenderCounts(male: all, female: 0, unknown: 0),
          statuses: {
            'stock': PedigreeGenderCounts(male: stock, female: 0, unknown: 0),
          },
        );

    test('loads counts', () async {
      final repo = _FakePedigreeBirdsRepository()..counts = countsOf(5, 5);
      final cubit = LoftBirdCountsCubit(repository: repo);

      await cubit.load();

      expect(cubit.state.status, LoftBirdCountsStatus.loaded);
      expect(cubit.state.counts?.all.total, 5);
      expect(cubit.state.counts?.forStatus('stock').total, 5);
      expect(cubit.state.counts?.forStatus('sold').total, 0);
      expect(repo.listCalls, 0);

      await cubit.close();
    });

    test('clear drops old counts and a slow older load is ignored', () async {
      final repo = _FakePedigreeBirdsRepository()..counts = countsOf(9, 9);
      final cubit = LoftBirdCountsCubit(repository: repo);
      await cubit.load();

      // Old profile: slow load.
      final slowGate = Completer<void>();
      repo.countsGate = slowGate;
      final slowLoad = cubit.load();
      await Future<void>.delayed(Duration.zero);

      // Profile switch: new load clears and finishes first.
      repo.counts = countsOf(2, 2);
      final newLoad = cubit.load(clear: true);
      expect(cubit.state.counts, isNull);
      await newLoad;
      expect(cubit.state.counts?.all.total, 2);

      slowGate.complete();
      await slowLoad;
      expect(cubit.state.counts?.all.total, 2);

      await cubit.close();
    });
  });
}
