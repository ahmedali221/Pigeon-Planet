import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/races/model/race_model.dart';
import 'package:pigeon_planet/features/races/model/races_repository.dart';
import 'package:pigeon_planet/features/races/viewmodel/races_bloc.dart';

/// Only the filter-options call is exercised; every other call is unused.
class _FakeRacesRepository implements RacesRepository {
  final calls = <Map<String, String>>[];
  final _pending = <Completer<Either<Failure, RaceFilterOptions>>>[];

  Completer<Either<Failure, RaceFilterOptions>> get lastCompleter =>
      _pending.last;

  @override
  Future<Either<Failure, RaceFilterOptions>> getFilterOptions({
    String? raceType,
    Map<String, String> picks = const {},
  }) {
    calls.add(picks);
    final c = Completer<Either<Failure, RaceFilterOptions>>();
    _pending.add(c);
    return c.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RaceFilterOptions _options(List<String> points) => RaceFilterOptions(
  seasonYears: const [2025, 2024],
  stationNames: const [],
  countries: const [],
  clubNames: const [],
  pointNames: points,
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('RacesBloc filter narrowing', () {
    test('sends the picks and shows the narrowed lists', () async {
      final repo = _FakeRacesRepository();
      final bloc = RacesBloc(repository: repo);

      bloc.add(const RacesFilterOptionsNarrowed({'result_season': '2024'}));
      await _settle();
      expect(repo.calls.single, {'result_season': '2024'});

      repo.lastCompleter.complete(Right(_options(['Point A'])));
      await _settle();

      expect(bloc.state.filterOptions.pointNames, ['Point A']);
      expect(bloc.state.filterOptionsStatus, RacesFilterOptionsStatus.loaded);
      await bloc.close();
    });

    test('an older answer never replaces a newer one', () async {
      final repo = _FakeRacesRepository();
      final bloc = RacesBloc(repository: repo);

      bloc.add(const RacesFilterOptionsNarrowed({'result_season': '2024'}));
      await _settle();
      final first = repo.lastCompleter;
      bloc.add(const RacesFilterOptionsNarrowed({'result_season': '2025'}));
      await _settle();
      final second = repo.lastCompleter;

      second.complete(Right(_options(['Point B'])));
      await _settle();
      first.complete(Right(_options(['Point A'])));
      await _settle();

      expect(bloc.state.filterOptions.pointNames, ['Point B']);
      await bloc.close();
    });

    test('a failed refresh keeps the lists the user already has', () async {
      final repo = _FakeRacesRepository();
      final bloc = RacesBloc(repository: repo);

      bloc.add(const RacesFilterOptionsNarrowed({'result_season': '2024'}));
      await _settle();
      repo.lastCompleter.complete(Right(_options(['Point A'])));
      await _settle();

      bloc.add(const RacesFilterOptionsNarrowed({'point_name': 'Point A'}));
      await _settle();
      repo.lastCompleter.complete(const Left(ServerFailure()));
      await _settle();

      expect(bloc.state.filterOptions.pointNames, ['Point A']);
      expect(bloc.state.filterOptionsStatus, RacesFilterOptionsStatus.loaded);
      await bloc.close();
    });

    test('empty picks ask for the full lists again', () async {
      final repo = _FakeRacesRepository();
      final bloc = RacesBloc(repository: repo);

      bloc.add(const RacesFilterOptionsNarrowed({}));
      await _settle();

      expect(repo.calls.single, isEmpty);
      await bloc.close();
    });
  });
}
