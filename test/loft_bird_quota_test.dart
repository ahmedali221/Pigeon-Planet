import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/subscriptions/model/subscription_model.dart';

// Regression coverage for the pedigree "add bird" quota gate
// (`ensureBirdQuotaAccess`, subscriptions/services/addon_access.dart) which
// reads `hasUnlimitedBirdQuota`/`remainingBirdQuota` off the active
// subscription before letting the add-bird form open. This exercises the
// pure model logic those two checks are built on: exhausted, available, and
// unlimited (both via the "unlimited tier" flag and via a null quota field).
SubscriptionModel _subscription({
  bool pedigreeUnlimited = false,
  int? remainingBirdQuota,
  int? birdQuotaTotal,
}) =>
    SubscriptionModel.fromJson({
      'pedigree_unlimited': pedigreeUnlimited,
      'remaining_bird_quota': remainingBirdQuota,
      'bird_quota_total': birdQuotaTotal,
      'status': 'active',
    });

void main() {
  group('SubscriptionModel bird quota', () {
    test('exhausted quota (0 remaining, capped tier) is not unlimited and has no quota left', () {
      final sub = _subscription(remainingBirdQuota: 0, birdQuotaTotal: 10);

      expect(sub.hasUnlimitedBirdQuota, isFalse);
      expect(sub.remainingBirdQuota, 0);
    });

    test('a capped tier with remaining quota reports quota available', () {
      final sub = _subscription(remainingBirdQuota: 3, birdQuotaTotal: 10);

      expect(sub.hasUnlimitedBirdQuota, isFalse);
      expect(sub.remainingBirdQuota, greaterThan(0));
    });

    test('pedigreeUnlimited flag reports unlimited quota regardless of remaining count', () {
      final sub = _subscription(pedigreeUnlimited: true, remainingBirdQuota: 0);

      expect(sub.hasUnlimitedBirdQuota, isTrue);
    });

    test('a null remaining_bird_quota (no cap tracked) also reports unlimited', () {
      final sub = _subscription(remainingBirdQuota: null);

      expect(sub.hasUnlimitedBirdQuota, isTrue);
    });
  });
}
