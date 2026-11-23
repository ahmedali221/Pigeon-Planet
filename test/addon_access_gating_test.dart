import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pigeon_planet/features/subscriptions/model/add_on_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/backup_snapshot_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';
import 'package:pigeon_planet/features/subscriptions/model/duration_plan_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/other_profile_subscription_status_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/pedigree_tier_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/quote_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/subscription_model.dart';
import 'package:pigeon_planet/features/subscriptions/services/addon_access.dart';

// `ensureAddonAccess`/`ensureBirdQuotaAccess` pull their datasource from the
// app's real `sl` (GetIt.instance) service locator rather than taking it as
// a constructor argument, and they need a real, mounted BuildContext to
// check `context.mounted` and (on the gated path) show a dialog. There is
// no way to unit test them without a widget host, so this test uses
// `testWidgets` purely as infrastructure to obtain that BuildContext — it
// never asserts on rendered UI, only on the functions' boolean return
// contract and on which datasource calls they made.

class _FakeSubscriptionsDataSource implements SubscriptionsRemoteDataSource {
  SubscriptionModel? active;
  List<AddOnModel> addOns = [];
  int fetchAddOnsCalls = 0;

  @override
  Future<SubscriptionModel?> fetchActiveSubscription() async => active;

  @override
  Future<List<AddOnModel>> fetchAddOns() async {
    fetchAddOnsCalls++;
    return addOns;
  }

  @override
  Future<List<DurationPlanModel>> fetchDurationPlans() => throw UnimplementedError();
  @override
  Future<List<PedigreeTierModel>> fetchPedigreeTiers() => throw UnimplementedError();
  @override
  Future<QuoteModel> quote({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
  }) => throw UnimplementedError();
  @override
  Future<List<SubscriptionModel>> fetchMySubscriptions() => throw UnimplementedError();
  @override
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus() =>
      throw UnimplementedError();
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
  Future<SubscriptionModel> cancelSubscription(int id, {String? reason}) =>
      throw UnimplementedError();
  @override
  Future<List<BackupSnapshotModel>> fetchBackups() => throw UnimplementedError();
  @override
  Future<BackupSnapshotModel> createBackup() => throw UnimplementedError();
  @override
  Future<Uint8List> exportExcel() => throw UnimplementedError();
  @override
  Future<void> requestAddOn({required int addOnId, required String proofFilePath, String? paymentMethod}) =>
      throw UnimplementedError();
}

SubscriptionModel _subscription({
  bool pedigreeUnlimited = false,
  int? remainingBirdQuota,
  List<Map<String, dynamic>> addOns = const [],
}) => SubscriptionModel.fromJson({
  'id': 1,
  'owner_id': 1,
  'owner_nickname': 'x',
  'duration_plan': {
    'id': 1, 'code': 'd1', 'name': 'D1', 'duration_days': 30, 'price': '20',
    'is_trial': false, 'order': 1, 'is_active': true, 'created': '', 'modified': '',
  },
  'pedigree_tier': {
    'id': 1, 'code': 't1', 'name': 'T1', 'template_limit': 5, 'bird_quota': 10,
    'is_template_unlimited': pedigreeUnlimited,
    'is_bird_unlimited': pedigreeUnlimited, 'price': '30', 'order': 1, 'is_active': true,
    'created': '', 'modified': '',
  },
  'add_ons': addOns,
  'duration_price': '20', 'tier_price': '30', 'addons_price': '0', 'total_price': '50',
  'is_trial': false, 'pedigree_unlimited': pedigreeUnlimited,
  'selected_template_ids': [], 'bird_quota_total': 10,
  'remaining_bird_quota': remainingBirdQuota, 'status': 'active', 'activated': true,
  'activated_at': null, 'expires_at': null, 'invalidated_at': null,
  'payment_proof': null, 'cancelled_reason': null, 'created': '', 'modified': '',
});

/// Pumps a minimal mounted widget and invokes [callback] with its
/// BuildContext, returning the callback's result once the resulting frame
/// (including any dialog transition) has settled.
Future<T> _withContext<T>(
  WidgetTester tester,
  Future<T> Function(BuildContext context) callback,
) async {
  late T result;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await callback(context);
          },
          child: const Text('go'),
        ),
      ),
    ),
  );
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  final sl = GetIt.instance;
  late _FakeSubscriptionsDataSource datasource;

  setUp(() {
    datasource = _FakeSubscriptionsDataSource();
    if (sl.isRegistered<SubscriptionsRemoteDataSource>()) {
      sl.unregister<SubscriptionsRemoteDataSource>();
    }
    sl.registerLazySingleton<SubscriptionsRemoteDataSource>(() => datasource);
  });

  tearDown(() {
    if (sl.isRegistered<SubscriptionsRemoteDataSource>()) {
      sl.unregister<SubscriptionsRemoteDataSource>();
    }
  });

  group('ensureAddonAccess', () {
    testWidgets('active subscription already has the add-on -> true, no dialog wiring needed', (
      tester,
    ) async {
      datasource.active = _subscription(
        addOns: [
          {'id': 1, 'code': AddOnCodes.aiScan, 'name': 'AI scan', 'price': '5'},
        ],
      );

      final result = await _withContext(
        tester,
        (context) => ensureAddonAccess(
          context,
          addOnCode: AddOnCodes.aiScan,
          bodyAr: 'body',
          bodyEn: 'body',
        ),
      );

      expect(result, isTrue);
      // Already-active path never needs the add-on catalog.
      expect(datasource.fetchAddOnsCalls, 0);
    });

    testWidgets('active subscription without the add-on -> false, looks up the add-on to offer', (
      tester,
    ) async {
      datasource.active = _subscription(); // no add-ons
      datasource.addOns = [
        AddOnModel(
          id: 2,
          code: AddOnCodes.aiScan,
          name: 'AI scan',
          description: '',
          price: '5',
          currency: 'EGP',
          order: 1,
          isActive: true,
          created: '',
          modified: '',
        ),
      ];

      final result = await _withContext(
        tester,
        (context) => ensureAddonAccess(
          context,
          addOnCode: AddOnCodes.aiScan,
          bodyAr: 'body',
          bodyEn: 'body',
        ),
      );

      expect(result, isFalse);
      expect(datasource.fetchAddOnsCalls, 1);
    });

    testWidgets('no active subscription -> false, routes straight to the builder (no add-on lookup)', (
      tester,
    ) async {
      datasource.active = null;

      final result = await _withContext(
        tester,
        (context) => ensureAddonAccess(
          context,
          addOnCode: AddOnCodes.cloudBackup,
          bodyAr: 'body',
          bodyEn: 'body',
        ),
      );

      expect(result, isFalse);
      expect(datasource.fetchAddOnsCalls, 0);
    });
  });

  group('ensureBirdQuotaAccess', () {
    testWidgets('unlimited bird quota (null remaining) -> true', (tester) async {
      datasource.active = _subscription(remainingBirdQuota: null);

      final result = await _withContext(tester, ensureBirdQuotaAccess);

      expect(result, isTrue);
    });

    testWidgets('unlimited templates but exhausted bird quota -> false', (tester) async {
      datasource.active = _subscription(pedigreeUnlimited: true, remainingBirdQuota: 0);

      final result = await _withContext(tester, ensureBirdQuotaAccess);

      expect(result, isFalse);
    });

    testWidgets('remaining quota above zero -> true', (tester) async {
      datasource.active = _subscription(remainingBirdQuota: 3);

      final result = await _withContext(tester, ensureBirdQuotaAccess);

      expect(result, isTrue);
    });

    testWidgets('exhausted quota (0 remaining, capped tier) -> false', (tester) async {
      datasource.active = _subscription(remainingBirdQuota: 0);

      final result = await _withContext(tester, ensureBirdQuotaAccess);

      expect(result, isFalse);
    });

    testWidgets('no active subscription -> false', (tester) async {
      datasource.active = null;

      final result = await _withContext(tester, ensureBirdQuotaAccess);

      expect(result, isFalse);
    });
  });
}
