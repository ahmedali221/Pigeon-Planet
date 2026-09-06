import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_medication_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_medications_repository.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_medications_cubit.dart';

PedigreeMedicationModel _med(int id, {String treatmentType = 'Vaccine'}) =>
    PedigreeMedicationModel(id: id, treatmentType: treatmentType);

class _FakePedigreeMedicationsRepository
    implements PedigreeMedicationsRepository {
  List<PedigreeMedicationModel> medications;
  Failure? listFailure;
  Failure? saveFailure;
  Failure? deleteFailure;
  int nextId = 100;

  _FakePedigreeMedicationsRepository({List<PedigreeMedicationModel>? medications})
      : medications = medications ?? [];

  @override
  Future<Either<Failure, List<PedigreeMedicationModel>>> list() async {
    if (listFailure != null) return Left(listFailure!);
    return Right(medications);
  }

  @override
  Future<Either<Failure, PedigreeMedicationModel>> createMedication(
    Map<String, dynamic> payload,
  ) async {
    if (saveFailure != null) return Left(saveFailure!);
    final created = PedigreeMedicationModel(
      id: nextId++,
      treatmentType: payload['treatment_type'] as String? ?? '',
      dosage: payload['dosage'] as String? ?? '',
    );
    medications = [...medications, created];
    return Right(created);
  }

  @override
  Future<Either<Failure, PedigreeMedicationModel>> updateMedication(
    int id,
    Map<String, dynamic> payload,
  ) async {
    if (saveFailure != null) return Left(saveFailure!);
    final updated = PedigreeMedicationModel(
      id: id,
      treatmentType: payload['treatment_type'] as String? ?? '',
      dosage: payload['dosage'] as String? ?? '',
    );
    medications = medications.map((m) => m.id == id ? updated : m).toList();
    return Right(updated);
  }

  @override
  Future<Either<Failure, Unit>> deleteMedication(int id) async {
    if (deleteFailure != null) return Left(deleteFailure!);
    medications = medications.where((m) => m.id != id).toList();
    return const Right(unit);
  }
}

void main() {
  group('PedigreeMedicationsCubit', () {
    test('load() populates the medication list', () async {
      final repo = _FakePedigreeMedicationsRepository(
        medications: [_med(1), _med(2)],
      );
      final cubit = PedigreeMedicationsCubit(repository: repo);

      await cubit.load();

      expect(cubit.state.status, PedigreeMedicationsStatus.loaded);
      expect(cubit.state.medications, hasLength(2));

      await cubit.close();
    });

    // Regression: save() used to be fire-and-forget. Callers (the add/edit
    // sheet) now must await the returned bool and only close on success.
    test('save() returns true and reloads the list on success', () async {
      final repo = _FakePedigreeMedicationsRepository(medications: [_med(1)]);
      final cubit = PedigreeMedicationsCubit(repository: repo);

      final ok = await cubit.save(
        payload: {'treatment_type': 'Antibiotic', 'dosage': '5ml'},
      );

      expect(ok, isTrue);
      expect(cubit.state.status, PedigreeMedicationsStatus.loaded);
      expect(cubit.state.medications, hasLength(2));
      expect(cubit.state.saveTick, 1);
      expect(cubit.state.errorMessage, isNull);

      await cubit.close();
    });

    test('save() returns false and surfaces the error without touching the list', () async {
      final repo = _FakePedigreeMedicationsRepository(medications: [_med(1)]);
      final cubit = PedigreeMedicationsCubit(repository: repo);
      await cubit.load();

      repo.saveFailure = const ValidationFailure('dosage is required');
      final ok = await cubit.save(payload: {'treatment_type': 'Antibiotic'});

      expect(ok, isFalse);
      expect(cubit.state.status, PedigreeMedicationsStatus.error);
      expect(cubit.state.errorMessage, 'dosage is required');
      // The list must stay untouched — no silent reload past a failure.
      expect(cubit.state.medications, hasLength(1));

      await cubit.close();
    });

    test('delete() returns true and removes the medication on success', () async {
      final repo = _FakePedigreeMedicationsRepository(
        medications: [_med(1), _med(2)],
      );
      final cubit = PedigreeMedicationsCubit(repository: repo);

      final ok = await cubit.delete(1);

      expect(ok, isTrue);
      expect(cubit.state.medications.map((m) => m.id), [2]);
      expect(cubit.state.saveTick, 1);

      await cubit.close();
    });

    test('delete() returns false and preserves the list on failure', () async {
      final repo = _FakePedigreeMedicationsRepository(medications: [_med(1)]);
      final cubit = PedigreeMedicationsCubit(repository: repo);
      await cubit.load();

      repo.deleteFailure = const ServerFailure('server down');
      final ok = await cubit.delete(1);

      expect(ok, isFalse);
      expect(cubit.state.status, PedigreeMedicationsStatus.error);
      expect(cubit.state.errorMessage, 'server down');
      // A failed delete must not have removed the item from local state.
      expect(cubit.state.medications, hasLength(1));

      await cubit.close();
    });
  });
}
