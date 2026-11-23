import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../add_on_model.dart';
import '../backup_snapshot_model.dart';
import '../duration_plan_model.dart';
import '../other_profile_subscription_status_model.dart';
import '../pedigree_tier_model.dart';
import '../quote_model.dart';
import '../subscription_model.dart';

/// Talks to `/api/subscriptions/...` — the "build-your-own" pedigree
/// subscription system (duration + tier + templates + add-ons).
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

  /// Whether the account's OTHER profile type (customer <-> seller) has an
  /// active pedigree package — informational only, used to tell the user
  /// "you already have a package, but on your other account" when the
  /// current profile itself has none.
  Future<OtherProfileSubscriptionStatusModel> fetchOtherProfileStatus();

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
    int? promotionGrantId,
    String? paymentMethod,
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

  /// Requests one more add-on on top of the profile's already-active
  /// subscription (reviewed by a manager) — separate from [createSubscription],
  /// which always builds/replaces the whole subscription. Requires an
  /// active subscription to attach to; the caller is expected to have
  /// checked that already.
  Future<void> requestAddOn({
    required int addOnId,
    required String proofFilePath,
    String? paymentMethod,
  });
}
