import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/subscriptions/model/add_on_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/backup_snapshot_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';
import 'package:pigeon_planet/features/subscriptions/model/duration_plan_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/other_profile_subscription_status_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/pedigree_tier_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/quote_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/subscription_model.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/my_subscription_bloc.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/my_subscription_event.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/my_subscription_state.dart';

SubscriptionModel _subscription({int id = 1, String status = 'active'}) =>
    SubscriptionModel.fromJson({
      'id': id,
      'owner_id': 1,
      'owner_nickname': 'x',
      'duration_plan': {
        'id': 1, 'code': 'd1', 'name': 'D1', 'duration_days': 30,
        'price': '20', 'is_trial': false, 'order': 1, 'is_active': true,
        'created': '', 'modified': '',
      },
      'pedigree_tier': {
        'id': 1, 'code': 't1', 'name': 'T1', 'template_limit': 5,
        'bird_quota': 10, 'is_template_unlimited': false,
        'is_bird_unlimited': false, 'price': '30',
        'order': 1, 'is_active': true, 'created': '', 'modified': '',
      },
      'add_ons': [],
      'duration_price': '20', 'tier_price': '30', 'addons_price': '0',
      'total_price': '50', 'is_trial': false, 'pedigree_unlimited': false,
      'selected_template_ids': [], 'bird_quota_total': 10,
      'remaining_bird_quota': 10, 'status': status, 'activated': status == 'active',
      'activated_at': null, 'expires_at': null, 'invalidated_at': null,
      'payment_proof': null, 'cancelled_reason': null, 'created': '', 'modified': '',
    });

class _FakeSubscriptionsDataSource implements SubscriptionsRemoteDataSource {
  SubscriptionModel? active;
  List<SubscriptionModel> mySubscriptions = [];
  bool throwOnLoad = false;
  OtherProfileSubscriptionStatusModel otherProfileStatus =
      OtherProfileSubscriptionStatusModel.none;
  int fetchOtherProfileStatusCalls = 0;

  int? lastCancelId;
  String? lastCancelReason;
  Object? cancelError;
  SubscriptionModel? cancelResult;

  Uint8List? exportBytesResult;
  Object? exportError;

  @override
  Future<SubscriptionModel?> fetchActiveSubscription() async {
    if (throwOnLoad) throw Exception('network down');
    return active;
  }

  @override
  Future<List<SubscriptionModel>> fetchMySubscriptions() async {
    if (throwOnLoad) throw Exception('network down');
    return mySubscriptions;
  }

  @override
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus() async {
    fetchOtherProfileStatusCalls++;
    return otherProfileStatus;
  }

  @override
  Future<SubscriptionModel> cancelSubscription(int id, {String? reason}) async {
    lastCancelId = id;
    lastCancelReason = reason;
    if (cancelError != null) throw cancelError!;
    return cancelResult ?? _subscription(id: id, status: 'cancelled');
  }

  @override
  Future<Uint8List> exportExcel() async {
    if (exportError != null) throw exportError!;
    return exportBytesResult ?? Uint8List(0);
  }

  @override
  Future<List<DurationPlanModel>> fetchDurationPlans() => throw UnimplementedError();
  @override
  Future<List<PedigreeTierModel>> fetchPedigreeTiers() => throw UnimplementedError();
  @override
  Future<List<AddOnModel>> fetchAddOns() => throw UnimplementedError();
  @override
  Future<QuoteModel> quote({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
  }) => throw UnimplementedError();
  @override
  Future<SubscriptionModel> createSubscription({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
    PlatformFile? proofFile,
    int? promotionGrantId,
    String? paymentMethod,
  }) => throw UnimplementedError();
  @override
  Future<List<BackupSnapshotModel>> fetchBackups() => throw UnimplementedError();
  @override
  Future<BackupSnapshotModel> createBackup() => throw UnimplementedError();
  @override
  Future<void> requestAddOn({required int addOnId, required String proofFilePath, String? paymentMethod}) =>
      throw UnimplementedError();
}

void main() {
  late _FakeSubscriptionsDataSource datasource;
  late MySubscriptionBloc bloc;

  setUp(() {
    datasource = _FakeSubscriptionsDataSource();
    bloc = MySubscriptionBloc(datasource: datasource);
  });

  tearDown(() => bloc.close());

  test('load finds the pending subscription among "my subscriptions"', () async {
    datasource.active = _subscription(id: 1, status: 'active');
    datasource.mySubscriptions = [
      _subscription(id: 1, status: 'active'),
      _subscription(id: 2, status: 'pending'),
      _subscription(id: 3, status: 'expired'),
    ];

    bloc.add(MySubscriptionLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == MySubscriptionStatus.loaded);

    expect(bloc.state.active!.id, 1);
    expect(bloc.state.pending!.id, 2);
  });

  test('load with no pending subscription leaves pending null', () async {
    datasource.active = _subscription(id: 1);
    datasource.mySubscriptions = [_subscription(id: 1, status: 'active')];

    bloc.add(MySubscriptionLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == MySubscriptionStatus.loaded);

    expect(bloc.state.pending, isNull);
  });

  test('load failure surfaces an error state', () async {
    datasource.throwOnLoad = true;

    bloc.add(MySubscriptionLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == MySubscriptionStatus.error);

    expect(bloc.state.errorMessage, isNotNull);
  });

  test('cancel sends the id and reason, then reloads active/pending', () async {
    datasource.active = _subscription(id: 5, status: 'pending');
    datasource.mySubscriptions = [_subscription(id: 5, status: 'pending')];
    // After cancelling, the pending one disappears from "my subscriptions".
    datasource.cancelResult = _subscription(id: 5, status: 'cancelled');

    bloc.add(MySubscriptionCancelRequested(5, reason: 'changed my mind'));

    await bloc.stream.firstWhere((s) => !s.cancelling);

    expect(datasource.lastCancelId, 5);
    expect(datasource.lastCancelReason, 'changed my mind');
  });

  test('cancel failure surfaces cancelError and stops cancelling', () async {
    datasource.cancelError = Exception('cannot cancel active');

    bloc.add(MySubscriptionCancelRequested(5));
    await bloc.stream.firstWhere((s) => s.cancelError != null);

    expect(bloc.state.cancelling, isFalse);
  });

  test('export success stores the returned bytes for the view to save/share', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    datasource.exportBytesResult = bytes;

    bloc.add(MySubscriptionExportRequested());
    await bloc.stream.firstWhere((s) => s.exportBytes != null);

    expect(bloc.state.exportBytes, bytes);
    expect(bloc.state.exporting, isFalse);
  });

  test('export failure (e.g. export add-on missing) surfaces exportError', () async {
    datasource.exportError = Exception('export add-on required');

    bloc.add(MySubscriptionExportRequested());
    await bloc.stream.firstWhere((s) => s.exportError != null);

    expect(bloc.state.exportBytes, isNull);
    expect(bloc.state.exporting, isFalse);
  });

  test('MySubscriptionExportHandled clears exportBytes after the view consumes them', () async {
    datasource.exportBytesResult = Uint8List.fromList([9]);
    bloc.add(MySubscriptionExportRequested());
    await bloc.stream.firstWhere((s) => s.exportBytes != null);

    bloc.add(MySubscriptionExportHandled());
    await bloc.stream.firstWhere((s) => s.exportBytes == null);

    expect(bloc.state.exportBytes, isNull);
  });
}
