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
import 'package:pigeon_planet/features/subscriptions/viewmodel/backups_bloc.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/backups_event.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/backups_state.dart';

BackupSnapshotModel _backup({int id = 1, String status = 'ready'}) =>
    BackupSnapshotModel.fromJson({
      'id': id,
      'status': status,
      'trigger': 'manual',
      'file_url': status == 'ready' ? 'https://example.com/$id.zip' : null,
      'file_size_bytes': status == 'ready' ? 1024 : null,
      'bird_count': 5,
      'document_count': 2,
    });

class _FakeSubscriptionsDataSource implements SubscriptionsRemoteDataSource {
  List<BackupSnapshotModel> backups = [];
  bool throwOnFetch = false;
  Object? createError;
  int createBackupCalls = 0;

  @override
  Future<List<BackupSnapshotModel>> fetchBackups() async {
    if (throwOnFetch) throw Exception('network down');
    return backups;
  }

  @override
  Future<BackupSnapshotModel> createBackup() async {
    createBackupCalls++;
    if (createError != null) throw createError!;
    final created = _backup(id: backups.length + 1, status: 'processing');
    backups = [...backups, created];
    return created;
  }

  @override
  Future<SubscriptionModel?> fetchActiveSubscription() => throw UnimplementedError();
  @override
  Future<List<SubscriptionModel>> fetchMySubscriptions() => throw UnimplementedError();
  @override
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus() =>
      throw UnimplementedError();
  @override
  Future<SubscriptionModel> cancelSubscription(int id, {String? reason}) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> exportExcel() => throw UnimplementedError();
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
  Future<void> requestAddOn({required int addOnId, required String proofFilePath, String? paymentMethod}) =>
      throw UnimplementedError();
}

void main() {
  late _FakeSubscriptionsDataSource datasource;
  late BackupsBloc bloc;

  setUp(() {
    datasource = _FakeSubscriptionsDataSource();
    bloc = BackupsBloc(datasource: datasource);
  });

  tearDown(() => bloc.close());

  test('load populates backups on success', () async {
    datasource.backups = [_backup(id: 1), _backup(id: 2, status: 'failed')];

    bloc.add(BackupsLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == BackupsStatus.loaded);

    expect(bloc.state.backups, hasLength(2));
    expect(bloc.state.backups.last.isFailed, isTrue);
  });

  test('load failure surfaces an error state', () async {
    datasource.throwOnFetch = true;

    bloc.add(BackupsLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == BackupsStatus.error);

    expect(bloc.state.errorMessage, isNotNull);
  });

  test('create requests a new backup then refreshes the list', () async {
    datasource.backups = [_backup(id: 1)];

    bloc.add(BackupCreateRequested());
    await bloc.stream.firstWhere(
      (s) => !s.creating && s.status == BackupsStatus.loaded,
    );

    expect(datasource.createBackupCalls, 1);
    expect(bloc.state.backups, hasLength(2));
    expect(bloc.state.backups.last.isProcessing, isTrue);
  });

  test('create failure (e.g. cloud_backup add-on missing) surfaces createError', () async {
    datasource.createError = Exception('cloud_backup add-on required');

    bloc.add(BackupCreateRequested());
    await bloc.stream.firstWhere((s) => s.createError != null);

    expect(bloc.state.creating, isFalse);
    expect(bloc.state.backups, isEmpty);
  });
}
