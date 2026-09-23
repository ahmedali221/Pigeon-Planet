import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_document_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_generated_certificate_model.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_report_template.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_review_node.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_review_result.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_style_parameter.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigrees_repository.dart';
import 'package:pigeon_planet/features/subscriptions/model/add_on_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/backup_snapshot_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';
import 'package:pigeon_planet/features/subscriptions/model/duration_plan_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/other_profile_subscription_status_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/pedigree_tier_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/quote_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/subscription_model.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/subscription_builder_bloc.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/subscription_builder_event.dart';
import 'package:pigeon_planet/features/subscriptions/viewmodel/subscription_builder_state.dart';

DurationPlanModel _duration({
  int id = 1,
  double price = 20,
  bool isTrial = false,
  int order = 1,
}) => DurationPlanModel(
  id: id,
  code: 'd$id',
  name: 'Duration $id',
  durationDays: 30,
  price: price.toString(),
  currency: 'EGP',
  isTrial: isTrial,
  order: order,
  isActive: true,
  created: '',
  modified: '',
);

PedigreeTierModel _tier({
  int id = 1,
  double price = 30,
  int? templateLimit = 2,
  bool isUnlimited = false,
  int order = 1,
}) => PedigreeTierModel(
  id: id,
  code: 't$id',
  name: 'Tier $id',
  templateLimit: templateLimit,
  birdQuota: 10,
  isUnlimited: isUnlimited,
  price: price.toString(),
  currency: 'EGP',
  order: order,
  isActive: true,
  created: '',
  modified: '',
);

AddOnModel _addon({int id = 1, double price = 5, int order = 1}) => AddOnModel(
  id: id,
  code: 'addon_$id',
  name: 'Addon $id',
  description: '',
  price: price.toString(),
  currency: 'EGP',
  order: order,
  isActive: true,
  created: '',
  modified: '',
);

/// Hand-rolled fake following this repo's established pattern (see
/// test/lucky_wheel_test.dart) since there is no mocktail/bloc_test here.
class _FakeSubscriptionsDataSource implements SubscriptionsRemoteDataSource {
  List<DurationPlanModel> durationPlans = [];
  List<PedigreeTierModel> pedigreeTiers = [];
  List<AddOnModel> addOns = [];

  /// Captures every call to [quote] so tests can assert the recalculation
  /// payload sent after a selection change (duration/tier/add-ons).
  final List<Map<String, dynamic>> quoteCalls = [];

  /// Quote price is derived from the request so tests can prove a changed
  /// selection produces a genuinely different quote, not a stale one.
  QuoteModel Function(Map<String, dynamic> request)? quoteBuilder;

  Map<String, dynamic>? lastCreateCall;
  SubscriptionModel? createResult;
  Object? createError;

  @override
  Future<List<DurationPlanModel>> fetchDurationPlans() async => durationPlans;

  @override
  Future<List<PedigreeTierModel>> fetchPedigreeTiers() async => pedigreeTiers;

  @override
  Future<List<AddOnModel>> fetchAddOns() async => addOns;

  @override
  Future<QuoteModel> quote({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
  }) async {
    final request = {
      'durationPlanId': durationPlanId,
      'pedigreeTierId': pedigreeTierId,
      'addonIds': addonIds,
      'templateIds': templateIds,
    };
    quoteCalls.add(request);
    if (quoteBuilder != null) return quoteBuilder!(request);
    return QuoteModel(
      durationPrice: '20',
      tierPrice: '30',
      addonsPrice: (addonIds.length * 5).toString(),
      totalPrice: (50 + addonIds.length * 5).toString(),
      currency: 'EGP',
      addonLines: const [],
    );
  }

  @override
  Future<SubscriptionModel?> fetchActiveSubscription() async => null;

  @override
  Future<List<SubscriptionModel>> fetchMySubscriptions() async => [];

  @override
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus() async =>
      OtherProfileSubscriptionStatusModel.none;

  @override
  Future<SubscriptionModel> createSubscription({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
    PlatformFile? proofFile,
    int? promotionGrantId,
  }) async {
    lastCreateCall = {
      'durationPlanId': durationPlanId,
      'pedigreeTierId': pedigreeTierId,
      'addonIds': addonIds,
      'templateIds': templateIds,
      'hasProofFile': proofFile != null,
    };
    if (createError != null) throw createError!;
    return createResult!;
  }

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
  Future<void> requestAddOn({
    required int addOnId,
    required String proofFilePath,
  }) => throw UnimplementedError();
}

class _FakePedigreesRepository implements PedigreesRepository {
  List<PedigreeReportTemplate> templates = const [];
  bool throwFailure = false;

  @override
  Future<Either<Failure, List<PedigreeReportTemplate>>> fetchReportTemplates({
    bool forSubscription = false,
  }) async {
    if (throwFailure) return Left(ServerFailure('boom'));
    return Right(templates);
  }

  @override
  Future<Either<Failure, List<PedigreeDocumentModel>>> listDocuments({int? birdId}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeDocumentModel>> uploadDocument(
    XFile file, {
    int? birdId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeDocumentModel>> createTextDocument(
    String ringNumber, {
    String description = '',
    int? birdId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeDocumentModel>> getDocument(int id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeDocumentModel>> reviewDocument(
    int id, {
    required String ringNumber,
    required String description,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeReviewResult>> reviewPedigree(
    int id,
    List<PedigreeReviewNode> nodes,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, Uint8List>> generateReport(Map<String, dynamic> payload) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Uint8List>> previewReportTemplate({
    required int pdfId,
    int generationDepth = 4,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PedigreeStyleCatalog>> fetchStyleParameters({
    required int shape,
    required int generation,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, List<PedigreeGeneratedCertificateModel>>>
  fetchGeneratedCertificates({int? birdId}) => throw UnimplementedError();
}

void main() {
  late _FakeSubscriptionsDataSource datasource;
  late _FakePedigreesRepository pedigreesRepository;
  late SubscriptionBuilderBloc bloc;

  setUp(() {
    datasource = _FakeSubscriptionsDataSource();
    pedigreesRepository = _FakePedigreesRepository();
    bloc = SubscriptionBuilderBloc(
      datasource: datasource,
      pedigreesRepository: pedigreesRepository,
    );
  });

  tearDown(() => bloc.close());

  test('load sorts duration plans, tiers and add-ons by order', () async {
    datasource
      ..durationPlans = [_duration(id: 2, order: 2), _duration(id: 1, order: 1)]
      ..pedigreeTiers = [_tier(id: 2, order: 2), _tier(id: 1, order: 1)]
      ..addOns = [_addon(id: 2, order: 2), _addon(id: 1, order: 1)];

    bloc.add(BuilderLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

    expect(bloc.state.durationPlans.map((d) => d.id).toList(), [1, 2]);
    expect(bloc.state.pedigreeTiers.map((t) => t.id).toList(), [1, 2]);
    expect(bloc.state.addOns.map((a) => a.id).toList(), [1, 2]);
  });

  test('load surfaces an error state when a required fetch fails', () async {
    // fetchDurationPlans/fetchPedigreeTiers/fetchAddOns are backed by plain
    // fields here so force a failure via a throwing pedigrees repository
    // interfering isn't representative; instead exercise the real datasource
    // failure path by overriding fetchAddOns to throw.
    final throwingDatasource = _ThrowingAddOnsDataSource();
    final throwingBloc = SubscriptionBuilderBloc(
      datasource: throwingDatasource,
      pedigreesRepository: pedigreesRepository,
    );
    throwingBloc.add(BuilderLoadRequested());
    await throwingBloc.stream.firstWhere((s) => s.status == BuilderStatus.error);
    expect(throwingBloc.state.errorMessage, isNotNull);
    await throwingBloc.close();
  });

  test('a template-provider failure does not block the whole builder (best-effort)', () async {
    datasource
      ..durationPlans = [_duration()]
      ..pedigreeTiers = [_tier()]
      ..addOns = [_addon()];
    pedigreesRepository.throwFailure = true;

    bloc.add(BuilderLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

    expect(bloc.state.templates, isEmpty);
    expect(bloc.state.durationPlans, isNotEmpty);
  });

  group('selection', () {
    setUp(() {
      datasource
        ..durationPlans = [_duration(id: 1), _duration(id: 2, isTrial: true)]
        ..pedigreeTiers = [
          _tier(id: 1, templateLimit: 2),
          _tier(id: 2, isUnlimited: true, templateLimit: null),
        ]
        ..addOns = [_addon(id: 1), _addon(id: 2)];
    });

    test('toggling an add-on twice returns to the original selection', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderAddonToggled(1));
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.contains(1));
      expect(bloc.state.selectedAddons.single.id, 1);

      bloc.add(BuilderAddonToggled(1));
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.isEmpty);
      expect(bloc.state.selectedAddons, isEmpty);
    });

    test('runningTotal sums duration + tier + selected add-ons live', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderDurationSelected(1)); // price 20
      bloc.add(BuilderTierSelected(1)); // price 30
      bloc.add(BuilderAddonToggled(1)); // price 5
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.contains(1));

      expect(bloc.state.runningTotal, 55);
    });

    test('selecting a capped tier trims already-selected templates over its limit', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      // Pick the unlimited tier first and select 3 templates (allowed).
      bloc.add(BuilderTierSelected(2));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 2);
      bloc.add(BuilderTemplateToggled(1));
      bloc.add(BuilderTemplateToggled(2));
      bloc.add(BuilderTemplateToggled(3));
      await bloc.stream.firstWhere((s) => s.selectedTemplateIds.length == 3);

      // Switching to the capped tier (limit 2) should trim down to 2.
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);
      expect(bloc.state.selectedTemplateIds.length, 2);
    });

    test('template toggle respects the trial single-template rule', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderDurationSelected(2)); // trial
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);

      bloc.add(BuilderTemplateToggled(10));
      await bloc.stream.firstWhere((s) => s.selectedTemplateIds.contains(10));
      expect(bloc.state.selectedTemplateIds, {10});

      // Selecting a second template on a trial replaces the first, it
      // doesn't add to it.
      bloc.add(BuilderTemplateToggled(20));
      await bloc.stream.firstWhere((s) => s.selectedTemplateIds.contains(20));
      expect(bloc.state.selectedTemplateIds, {20});
    });

    test('template toggle refuses beyond a capped tier limit', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderDurationSelected(1)); // not a trial
      bloc.add(BuilderTierSelected(1)); // limit 2
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);

      bloc.add(BuilderTemplateToggled(1));
      bloc.add(BuilderTemplateToggled(2));
      await bloc.stream.firstWhere((s) => s.selectedTemplateIds.length == 2);

      bloc.add(BuilderTemplateToggled(3));
      // No further state change is expected — pump a microtask and assert
      // the selection stayed capped at 2.
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedTemplateIds.length, 2);
    });

    test('canProceedFromTemplates mirrors the backend validation per tier/duration', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(2)); // unlimited
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 2);
      expect(bloc.state.canProceedFromTemplates, isTrue); // unlimited needs none

      bloc.add(BuilderTierSelected(1)); // capped, limit 2, none selected
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);
      expect(bloc.state.canProceedFromTemplates, isFalse);
    });
  });

  group('quote recalculation', () {
    setUp(() {
      datasource
        ..durationPlans = [_duration(id: 1)]
        ..pedigreeTiers = [_tier(id: 1, templateLimit: 5)]
        ..addOns = [_addon(id: 1), _addon(id: 2)];
    });

    test('sends the current duration/tier/add-on selection payload', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      bloc.add(BuilderAddonToggled(1));
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.contains(1));

      bloc.add(BuilderQuoteRequested());
      await bloc.stream.firstWhere((s) => s.quote != null);

      expect(datasource.quoteCalls, hasLength(1));
      expect(datasource.quoteCalls.single, {
        'durationPlanId': 1,
        'pedigreeTierId': 1,
        'addonIds': [1],
        'templateIds': <int>[],
      });
      expect(bloc.state.quote!.totalPriceValue, 55); // 50 + 1*5
    });

    test('toggling an add-on after a quote produces a different recalculated quote', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);
      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);

      bloc.add(BuilderQuoteRequested());
      await bloc.stream.firstWhere((s) => s.quote != null);
      final firstTotal = bloc.state.quote!.totalPriceValue;

      bloc.add(BuilderAddonToggled(1));
      bloc.add(BuilderAddonToggled(2));
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.length == 2);

      bloc.add(BuilderQuoteRequested());
      await bloc.stream.firstWhere(
        (s) => s.quote != null && s.quote!.totalPriceValue != firstTotal,
      );

      expect(datasource.quoteCalls.last['addonIds'], [1, 2]);
      expect(bloc.state.quote!.totalPriceValue, 60); // 50 + 2*5
      expect(bloc.state.quote!.totalPriceValue, isNot(firstTotal));
    });

    test('quote request is a no-op without a duration and tier selected', () async {
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);

      bloc.add(BuilderQuoteRequested());
      await Future<void>.delayed(Duration.zero);

      expect(datasource.quoteCalls, isEmpty);
      expect(bloc.state.quote, isNull);
    });

    test('a quote failure surfaces quoteError and clears quoteLoading', () async {
      datasource.quoteBuilder = (_) => throw Exception('quote failed');
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);
      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);

      bloc.add(BuilderQuoteRequested());
      await bloc.stream.firstWhere((s) => s.quoteError != null);

      expect(bloc.state.quoteLoading, isFalse);
      expect(bloc.state.quote, isNull);
    });
  });

  group('submit', () {
    setUp(() {
      datasource
        ..durationPlans = [_duration(id: 1)]
        ..pedigreeTiers = [_tier(id: 1, templateLimit: 5)]
        ..addOns = [_addon(id: 1)];
    });

    test('submits the current selection and emits the created subscription', () async {
      final created = SubscriptionModel.fromJson({
        'id': 100,
        'owner_id': 1,
        'owner_nickname': 'x',
        'duration_plan': {'id': 1, 'code': 'd1', 'name': 'D1', 'duration_days': 30, 'price': '20', 'is_trial': false, 'order': 1, 'is_active': true, 'created': '', 'modified': ''},
        'pedigree_tier': {'id': 1, 'code': 't1', 'name': 'T1', 'template_limit': 5, 'bird_quota': 10, 'is_unlimited': false, 'price': '30', 'order': 1, 'is_active': true, 'created': '', 'modified': ''},
        'add_ons': [],
        'duration_price': '20', 'tier_price': '30', 'addons_price': '0', 'total_price': '50',
        'is_trial': false, 'pedigree_unlimited': false, 'selected_template_ids': [],
        'bird_quota_total': 10, 'remaining_bird_quota': 10, 'status': 'pending', 'activated': false,
        'activated_at': null, 'expires_at': null, 'invalidated_at': null, 'payment_proof': null,
        'cancelled_reason': null, 'created': '', 'modified': '',
      });
      datasource.createResult = created;

      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);
      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      bloc.add(BuilderAddonToggled(1));
      await bloc.stream.firstWhere((s) => s.selectedAddonIds.contains(1));

      bloc.add(BuilderSubmitRequested());
      await bloc.stream.firstWhere((s) => s.createdSubscription != null);

      expect(datasource.lastCreateCall, {
        'durationPlanId': 1,
        'pedigreeTierId': 1,
        'addonIds': [1],
        'templateIds': <int>[],
        'hasProofFile': false,
      });
      expect(bloc.state.createdSubscription!.id, 100);
      expect(bloc.state.submitting, isFalse);
    });

    test('a submit failure surfaces submitError and does not set createdSubscription', () async {
      datasource.createError = Exception('rejected');
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);
      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);

      bloc.add(BuilderSubmitRequested());
      await bloc.stream.firstWhere((s) => s.submitError != null);

      expect(bloc.state.createdSubscription, isNull);
      expect(bloc.state.submitting, isFalse);
    });

    test('BuilderSubmitReset clears a previous submit result/error', () async {
      datasource.createError = Exception('rejected');
      bloc.add(BuilderLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == BuilderStatus.loaded);
      bloc.add(BuilderDurationSelected(1));
      bloc.add(BuilderTierSelected(1));
      await bloc.stream.firstWhere((s) => s.selectedPedigreeTierId == 1);
      bloc.add(BuilderSubmitRequested());
      await bloc.stream.firstWhere((s) => s.submitError != null);

      bloc.add(BuilderSubmitReset());
      await bloc.stream.firstWhere((s) => s.submitError == null);
      expect(bloc.state.submitError, isNull);
      expect(bloc.state.createdSubscription, isNull);
    });
  });
}

class _ThrowingAddOnsDataSource extends _FakeSubscriptionsDataSource {
  @override
  Future<List<AddOnModel>> fetchAddOns() async => throw Exception('network down');
}
