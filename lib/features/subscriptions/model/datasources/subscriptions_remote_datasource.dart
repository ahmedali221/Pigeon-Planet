import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../add_on_model.dart';
import '../backup_snapshot_model.dart';
import '../duration_plan_model.dart';
import '../pedigree_tier_model.dart';
import '../quote_model.dart';
import '../subscription_model.dart';

/// Talks to `/api/subscriptions/...` — the new "build-your-own" pedigree
/// subscription system (superseding the old flat pedigree-package catalog
/// for new purchases; see `features/pedigree_packages` for the legacy one).
abstract class SubscriptionsRemoteDataSource {
  Future<List<DurationPlanModel>> fetchDurationPlans();

  Future<List<PedigreeTierModel>> fetchPedigreeTiers();

  Future<List<AddOnModel>> fetchAddOns();

  /// Stateless authoritative price quote — no persistence. [templateIds]
  /// also gets validated server-side against the chosen tier's limit/trial
  /// rules, surfacing selection errors before the user reaches checkout.
  Future<QuoteModel> quote({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
  });

  /// The profile's current active entitlement, or `null` if none.
  Future<SubscriptionModel?> fetchActiveSubscription();

  /// The profile's own subscriptions (any status), for a history view.
  Future<List<SubscriptionModel>> fetchMySubscriptions();

  /// Creates a new subscription request. [proofFile] is required unless the
  /// chosen duration plan is a trial (`is_trial: true`), in which case it
  /// must be omitted and the subscription activates instantly server-side.
  /// [templateIds] are the external `pdf_id`s the customer picked for this
  /// tier (exactly one for a trial; up to the tier's limit otherwise; any
  /// number, including none, for an unlimited tier).
  Future<SubscriptionModel> createSubscription({
    required int durationPlanId,
    required int pedigreeTierId,
    required List<int> addonIds,
    required List<int> templateIds,
    PlatformFile? proofFile,
  });

  /// Cancels a still-pending own subscription request.
  Future<SubscriptionModel> cancelSubscription(int id, {String? reason});

  Future<List<BackupSnapshotModel>> fetchBackups();

  /// Requires the `cloud_backup` add-on active on the current subscription
  /// (enforced server-side; a 400 with an Arabic message otherwise).
  Future<BackupSnapshotModel> createBackup();

  /// Requires the `export` add-on active on the current subscription
  /// (enforced server-side; a 400 with an Arabic message otherwise).
  /// Returns the raw bytes of the generated `.xlsx` file.
  Future<Uint8List> exportExcel();
}
