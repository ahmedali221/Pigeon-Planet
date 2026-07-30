import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/datasources/lucky_wheel_datasource.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/lucky_wheel_current_model.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/lucky_wheel_segment_model.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/lucky_wheel_spin_history_model.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/wheel_spin_result_model.dart';
import 'package:pigeon_planet/features/lucky_wheel/viewmodel/lucky_wheel_bloc.dart';

class _FakeLuckyWheelDataSource implements LuckyWheelDataSource {
  _FakeLuckyWheelDataSource(this.current, this.result);

  final LuckyWheelCurrentModel current;
  final WheelSpinResultModel result;
  List<int>? submittedSegmentIds;

  @override
  Future<LuckyWheelCurrentModel> fetchCurrent() async => current;

  @override
  Future<WheelSpinResultModel> spin({
    required String idempotencyKey,
    required List<int> segmentIds,
  }) async {
    submittedSegmentIds = segmentIds;
    return result;
  }

  @override
  Future<({bool hasMore, List<LuckyWheelSpinHistoryModel> spins})>
  fetchSpinHistory({int page = 1}) async =>
      (hasMore: false, spins: const <LuckyWheelSpinHistoryModel>[]);
}

void main() {
  test('wheel segment parses the backend-configured weight', () {
    final segment = LuckyWheelSegmentModel.fromJson({
      'id': 3,
      'label': '50 coins',
      'description': '',
      'prize_type': 'pp_coins',
      'weight': 17,
      'points_amount': 50,
    });

    expect(segment.weight, 17);
  });

  test('bloc preserves weighted odds and completes a seller spin', () async {
    const segment = LuckyWheelSegmentModel(
      id: 11,
      label: 'Seller reward',
      description: '',
      prizeType: 'pp_coins',
      weight: 9,
      pointsAmount: 30,
    );
    const current = LuckyWheelCurrentModel(
      eligible: true,
      remainingAttempts: 1,
      segments: [segment],
      activeGrants: [],
      userPromotionGrants: [],
    );
    const result = WheelSpinResultModel(
      spinId: 7,
      remainingAttempts: 0,
      prize: {
        'id': 11,
        'label': 'Seller reward',
        'prize_type': 'pp_coins',
        'points_amount': 30,
      },
      awarded: true,
      balances: {'points': 30},
      winnerIndex: 0,
    );
    final datasource = _FakeLuckyWheelDataSource(current, result);
    final bloc = LuckyWheelBloc(datasource: datasource);

    bloc.add(const LuckyWheelLoadRequested(isSeller: true));
    await bloc.stream.firstWhere(
      (state) => state.status == LuckyWheelStatus.ready,
    );

    expect(bloc.state.isSeller, isTrue);
    expect(bloc.state.prizes.single.weight, 9);

    bloc.add(const LuckyWheelSpinRequested());
    await bloc.stream.firstWhere((state) => state.spinResult != null);

    expect(datasource.submittedSegmentIds, [11]);
    expect(bloc.state.spinResult?.prizeId, 11);
    expect(bloc.state.current?.remainingAttempts, 0);
    expect(bloc.state.hasSpun, isTrue);

    await bloc.close();
  });
}
