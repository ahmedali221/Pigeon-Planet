import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/widgets/addon_required_dialog.dart';
import '../../pedigrees/model/datasources/pedigrees_remote_datasource.dart';
import '../model/add_on_model.dart';
import '../model/datasources/subscriptions_remote_datasource.dart';
import '../view/pages/request_addon_page.dart';
import '../view/pages/subscription_builder_page.dart';

/// Checks whether the current profile's active subscription includes
/// [addOnCode], and if not, prompts the right next step — request just
/// this add-on if a subscription already exists, or build a whole new one
/// if it doesn't. Returns true only when the add-on is already active, so
/// callers can gate their own action on the result.
Future<bool> ensureAddonAccess(
  BuildContext context, {
  required String addOnCode,
  required String bodyAr,
  required String bodyEn,
}) async {
  final datasource = sl<SubscriptionsRemoteDataSource>();
  final active = await datasource.fetchActiveSubscription();
  if (active != null && active.hasAddon(addOnCode)) return true;
  if (!context.mounted) return false;

  if (active == null) {
    AddonRequiredDialog.show(
      context,
      bodyAr: bodyAr,
      bodyEn: bodyEn,
      onRequest: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SubscriptionBuilderPage()),
        );
      },
    );
    return false;
  }

  AddOnModel? addOn;
  try {
    final addOns = await datasource.fetchAddOns();
    for (final candidate in addOns) {
      if (candidate.code == addOnCode) {
        addOn = candidate;
        break;
      }
    }
  } catch (_) {
    addOn = null;
  }
  if (!context.mounted) return false;

  AddonRequiredDialog.show(
    context,
    bodyAr: bodyAr,
    bodyEn: bodyEn,
    onRequest: () {
      if (addOn == null) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RequestAddonPage(addOn: addOn!)),
      );
    },
  );
  return false;
}

/// Checks whether the current profile's active subscription still has
/// pedigree-bird quota available (manual add or smart-scan) *before*
/// opening the add-bird form, and if not, prompts a direct path to
/// subscribe/upgrade — mirrors [ensureAddonAccess]'s proactive pattern so
/// the user doesn't fill out the whole form only to hit a backend
/// rejection. Bird quota is a base subscription-tier field (not an
/// add-on), so on exhaustion this always routes to the subscription
/// builder rather than [RequestAddonPage]. Returns true when quota (or an
/// unlimited tier) is available — OR when an active free-upload credit
/// (Lucky Wheel / welcome-prize / points-prize win) covers it, re-checked
/// live server-side via `hasBirdUploadAccess()` (mirrors the AI-scan gate's
/// `hasAiScanAccess()` pattern) so a credit claimed seconds ago is honored
/// immediately instead of showing a false paywall.
Future<bool> ensureBirdQuotaAccess(BuildContext context) async {
  final datasource = sl<SubscriptionsRemoteDataSource>();
  final active = await datasource.fetchActiveSubscription();
  if (!context.mounted) return false;

  if (active != null &&
      (active.hasUnlimitedBirdQuota || (active.remainingBirdQuota ?? 0) > 0)) {
    return true;
  }

  try {
    if (await sl<PedigreesRemoteDataSource>().hasBirdUploadAccess()) {
      return true;
    }
  } catch (_) {
    // Network/parsing hiccup while checking — fall through to the normal
    // paywall prompt; the backend still enforces the real gate on create.
  }
  if (!context.mounted) return false;

  AddonRequiredDialog.show(
    context,
    titleAr: 'لا يوجد رصيد كافٍ لإضافة طائر',
    titleEn: 'Not enough bird quota',
    bodyAr: active == null
        ? 'تحتاج إلى اشتراك فعّال لإضافة طائر بيدجري إلى لوفتك. يمكنك الاشتراك الآن.'
        : 'لقد استنفدت عدد الطيور المسموح بإضافتها في باقتك الحالية. '
              'يمكنك تجديد أو ترقية باقتك.',
    bodyEn: active == null
        ? 'You need an active subscription to add a pedigree bird to your '
              'loft. You can subscribe now.'
        : "You've used up your current package's bird quota. You can renew "
              'or upgrade your subscription.',
    actionLabelAr: active == null ? 'اشترك الآن' : 'ترقية الباقة',
    actionLabelEn: active == null ? 'Subscribe now' : 'Upgrade package',
    onRequest: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionBuilderPage()),
      );
    },
  );
  return false;
}
