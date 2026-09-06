import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/insights/model/insights_repository.dart';
import 'package:pigeon_planet/features/insights/model/loft_overview_insights_model.dart';
import 'package:pigeon_planet/features/insights/model/seller_insights_model.dart';
import 'package:pigeon_planet/features/insights/viewmodel/loft_overview_cubit.dart';

class _FakeInsightsRepository implements InsightsRepository {
  Either<Failure, LoftOverviewInsightsModel>? nextOverviewResult;

  @override
  Future<Either<Failure, LoftOverviewInsightsModel>> getLoftOverview() async {
    return nextOverviewResult ??
        const Right(
          LoftOverviewInsightsModel(subscribersCount: 0, totalBirdsCount: 0),
        );
  }

  @override
  Future<Either<Failure, SellerInsightsModel>> getSellerInsights() {
    throw UnimplementedError('not used by LoftOverviewCubit');
  }
}

void main() {
  group('LoftOverviewCubit', () {
    test('load() populates real subscriber/bird counts', () async {
      final repo = _FakeInsightsRepository()
        ..nextOverviewResult = const Right(
          LoftOverviewInsightsModel(subscribersCount: 12, totalBirdsCount: 340),
        );
      final cubit = LoftOverviewCubit(repository: repo);

      await cubit.load();

      expect(cubit.state.status, LoftOverviewStatus.loaded);
      expect(cubit.state.overview?.subscribersCount, 12);
      expect(cubit.state.overview?.totalBirdsCount, 340);

      await cubit.close();
    });

    // Regression: a failed fetch must never be presented the same way as a
    // real "0 subscribers / 0 birds" loaded response — the stats bar's
    // hasError/onRetry affordance depends on `status` alone carrying that
    // distinction, not on `overview` being null.
    test('a failed fetch produces a distinct error status, not a false zero state', () async {
      final repo = _FakeInsightsRepository()
        ..nextOverviewResult = const Left(ServerFailure('network down'));
      final cubit = LoftOverviewCubit(repository: repo);

      await cubit.load();

      expect(cubit.state.status, LoftOverviewStatus.error);
      expect(cubit.state.status, isNot(LoftOverviewStatus.loaded));
      // Never fabricate a zero overview on failure — UI must key off status.
      expect(cubit.state.overview, isNull);

      await cubit.close();
    });

    test('a retry failure keeps the error status but preserves the last good overview', () async {
      final repo = _FakeInsightsRepository()
        ..nextOverviewResult = const Right(
          LoftOverviewInsightsModel(subscribersCount: 5, totalBirdsCount: 50),
        );
      final cubit = LoftOverviewCubit(repository: repo);
      await cubit.load();
      expect(cubit.state.status, LoftOverviewStatus.loaded);

      repo.nextOverviewResult = const Left(NetworkFailure('offline'));
      await cubit.load();

      expect(cubit.state.status, LoftOverviewStatus.error);
      // Previous successful data is retained across a failed retry, but the
      // status is still what callers must branch on for the error UI.
      expect(cubit.state.overview?.subscribersCount, 5);

      await cubit.close();
    });
  });
}
