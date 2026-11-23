import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/subscriptions/model/add_on_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/backup_snapshot_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/duration_plan_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/pedigree_tier_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/quote_model.dart';
import 'package:pigeon_planet/features/subscriptions/model/subscription_model.dart';

void main() {
  group('DurationPlanModel.fromJson', () {
    test('parses all backend fields', () {
      final plan = DurationPlanModel.fromJson({
        'id': 1,
        'code': 'monthly',
        'name': 'Monthly',
        'duration_days': 30,
        'price': '49.99',
        'currency': 'SAR',
        'is_trial': false,
        'order': 2,
        'is_active': true,
        'created': '2026-01-01T00:00:00Z',
        'modified': '2026-01-02T00:00:00Z',
      });

      expect(plan.id, 1);
      expect(plan.code, 'monthly');
      expect(plan.durationDays, 30);
      expect(plan.priceValue, 49.99);
      expect(plan.currency, 'SAR');
      expect(plan.isTrial, isFalse);
      expect(plan.order, 2);
      expect(plan.isActive, isTrue);
    });

    test('defaults missing/malformed fields safely', () {
      final plan = DurationPlanModel.fromJson(const {});
      expect(plan.id, 0);
      expect(plan.priceValue, 0);
      expect(plan.currency, 'EGP');
      expect(plan.isTrial, isFalse);
      // is_active defaults to true when absent (backend-omitted == active).
      expect(plan.isActive, isTrue);
    });
  });

  group('PedigreeTierModel.fromJson', () {
    test('parses a capped tier', () {
      final tier = PedigreeTierModel.fromJson({
        'id': 5,
        'code': 'basic',
        'name': 'Basic',
        'template_limit': 3,
        'is_template_unlimited': false,
        'bird_quota': 10,
        'is_bird_unlimited': false,
        'price': '19.00',
        'currency': 'AED',
        'order': 1,
        'is_active': true,
        'created': '',
        'modified': '',
      });

      expect(tier.templateLimit, 3);
      expect(tier.isTemplateUnlimited, isFalse);
      expect(tier.birdQuota, 10);
      expect(tier.isBirdUnlimited, isFalse);
      expect(tier.priceValue, 19.0);
      expect(tier.currency, 'AED');
    });

    test('parses an unlimited tier with null limits', () {
      final tier = PedigreeTierModel.fromJson({
        'id': 6,
        'code': 'pro',
        'name': 'Pro',
        'template_limit': null,
        'is_template_unlimited': true,
        'bird_quota': null,
        'is_bird_unlimited': true,
        'price': '99.00',
        'order': 2,
        'is_active': true,
        'created': '',
        'modified': '',
      });

      expect(tier.templateLimit, isNull);
      expect(tier.isTemplateUnlimited, isTrue);
      expect(tier.birdQuota, isNull);
      expect(tier.isBirdUnlimited, isTrue);
    });

    test('parses a tier with unlimited templates but a capped bird quota', () {
      final tier = PedigreeTierModel.fromJson({
        'id': 7,
        'code': 'templates-only',
        'name': 'Templates only',
        'template_limit': null,
        'is_template_unlimited': true,
        'bird_quota': 15,
        'is_bird_unlimited': false,
        'price': '49.00',
        'order': 3,
        'is_active': true,
        'created': '',
        'modified': '',
      });

      expect(tier.templateLimit, isNull);
      expect(tier.isTemplateUnlimited, isTrue);
      expect(tier.birdQuota, 15);
      expect(tier.isBirdUnlimited, isFalse);
    });
  });

  group('AddOnModel.fromJson', () {
    test('parses fields and trims description', () {
      final addOn = AddOnModel.fromJson({
        'id': 9,
        'code': AddOnCodes.aiScan,
        'name': 'AI scan',
        'description': '  scans documents  ',
        'price': '5.50',
        'currency': 'KWD',
        'order': 1,
        'is_active': true,
        'created': '',
        'modified': '',
      });

      expect(addOn.code, 'ai_scan');
      expect(addOn.description, 'scans documents');
      expect(addOn.priceValue, 5.5);
      expect(addOn.currency, 'KWD');
    });
  });

  group('AddOnLineModel.fromJson', () {
    test('parses the billed-line shape (no description/order)', () {
      final line = AddOnLineModel.fromJson({
        'id': 3,
        'code': AddOnCodes.cloudBackup,
        'name': 'Cloud backup',
        'price': '10',
      });

      expect(line.code, 'cloud_backup');
      expect(line.priceValue, 10.0);
    });
  });

  group('QuoteModel.fromJson', () {
    test('parses the stateless price breakdown', () {
      final quote = QuoteModel.fromJson({
        'duration_price': '20.00',
        'tier_price': '30.00',
        'addons_price': '5.00',
        'total_price': '55.00',
        'currency': 'QAR',
        'addon_lines': [
          {
            'id': 1,
            'code': AddOnCodes.export,
            'name': 'Export',
            'price': '5.00',
          },
        ],
      });

      expect(quote.durationPriceValue, 20.0);
      expect(quote.tierPriceValue, 30.0);
      expect(quote.addonsPriceValue, 5.0);
      expect(quote.totalPriceValue, 55.0);
      expect(quote.currency, 'QAR');
      expect(quote.addonLines, hasLength(1));
      expect(quote.addonLines.single.code, 'export');
    });

    test('defaults to zero prices and an empty addon list when absent', () {
      final quote = QuoteModel.fromJson(const {});
      expect(quote.totalPriceValue, 0);
      expect(quote.currency, 'EGP');
      expect(quote.addonLines, isEmpty);
    });
  });

  group('SubscriptionModel.fromJson', () {
    Map<String, dynamic> baseJson({
      bool pedigreeUnlimited = false,
      int? remainingBirdQuota = 5,
      List<int> selectedTemplateIds = const [101],
      List<Map<String, dynamic>> addOns = const [],
      String status = 'active',
    }) => {
      'id': 42,
      'owner_id': 7,
      'owner_nickname': 'loft_seven',
      'duration_plan': {
        'id': 1,
        'code': 'monthly',
        'name': 'Monthly',
        'duration_days': 30,
        'price': '20.00',
        'currency': 'USD',
        'is_trial': false,
        'order': 1,
        'is_active': true,
        'created': '',
        'modified': '',
      },
      'pedigree_tier': {
        'id': 2,
        'code': 'basic',
        'name': 'Basic',
        'template_limit': 3,
        'bird_quota': 10,
        'is_unlimited': pedigreeUnlimited,
        'price': '30.00',
        'currency': 'USD',
        'order': 1,
        'is_active': true,
        'created': '',
        'modified': '',
      },
      'add_ons': addOns,
      'duration_price': '20.00',
      'tier_price': '30.00',
      'addons_price': '0.00',
      'total_price': '50.00',
      'currency': 'USD',
      'is_trial': false,
      'pedigree_unlimited': pedigreeUnlimited,
      'selected_template_ids': selectedTemplateIds,
      'bird_quota_total': 10,
      'remaining_bird_quota': remainingBirdQuota,
      'status': status,
      'activated': true,
      'activated_at': '2026-01-01T00:00:00Z',
      'expires_at': '2026-02-01T00:00:00Z',
      'invalidated_at': null,
      'payment_proof': null,
      'cancelled_reason': null,
      'created': '2026-01-01T00:00:00Z',
      'modified': '2026-01-01T00:00:00Z',
    };

    test('parses nested duration_plan/pedigree_tier/add_ons and totals', () {
      final sub = SubscriptionModel.fromJson(
        baseJson(
          addOns: [
            {
              'id': 1,
              'code': AddOnCodes.cloudBackup,
              'name': 'Cloud backup',
              'price': '10',
            },
          ],
        ),
      );

      expect(sub.id, 42);
      expect(sub.ownerId, 7);
      expect(sub.durationPlan.code, 'monthly');
      expect(sub.pedigreeTier.code, 'basic');
      expect(sub.addOns, hasLength(1));
      expect(sub.totalPriceValue, 50.0);
      expect(sub.currency, 'USD');
      expect(sub.activatedAt, DateTime.tryParse('2026-01-01T00:00:00Z'));
      expect(sub.expiresAt, DateTime.tryParse('2026-02-01T00:00:00Z'));
      expect(sub.invalidatedAt, isNull);
    });

    test('status getters reflect the backend status string', () {
      expect(SubscriptionModel.fromJson(baseJson(status: 'pending')).isPending, isTrue);
      expect(SubscriptionModel.fromJson(baseJson(status: 'active')).isActiveStatus, isTrue);
      expect(SubscriptionModel.fromJson(baseJson(status: 'expired')).isExpired, isTrue);
      expect(SubscriptionModel.fromJson(baseJson(status: 'cancelled')).isCancelled, isTrue);
    });

    test('hasAddon matches by code, not id or name', () {
      final sub = SubscriptionModel.fromJson(
        baseJson(
          addOns: [
            {
              'id': 1,
              'code': AddOnCodes.aiScan,
              'name': 'AI scan',
              'price': '5',
            },
          ],
        ),
      );
      expect(sub.hasAddon(AddOnCodes.aiScan), isTrue);
      expect(sub.hasAddon(AddOnCodes.cloudBackup), isFalse);
    });

    group('hasUnlimitedBirdQuota', () {
      test('pedigree_unlimited (template access) does not imply unlimited bird quota', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(pedigreeUnlimited: true, remainingBirdQuota: 0),
        );
        expect(sub.hasUnlimitedBirdQuota, isFalse);
      });

      test('true when remaining_bird_quota is null (server did not cap it)', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(remainingBirdQuota: null),
        );
        expect(sub.hasUnlimitedBirdQuota, isTrue);
      });

      test('false when capped and remaining_bird_quota is a finite number', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(remainingBirdQuota: 3),
        );
        expect(sub.hasUnlimitedBirdQuota, isFalse);
      });

      test('exhausted quota (0 remaining, capped tier) is not unlimited', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(remainingBirdQuota: 0),
        );
        expect(sub.hasUnlimitedBirdQuota, isFalse);
        expect(sub.remainingBirdQuota, 0);
      });
    });

    group('allowsTemplate', () {
      test('unlimited tier allows any pdf id', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(pedigreeUnlimited: true, selectedTemplateIds: const []),
        );
        expect(sub.allowsTemplate(999), isTrue);
      });

      test('capped tier only allows selected template ids', () {
        final sub = SubscriptionModel.fromJson(
          baseJson(selectedTemplateIds: const [101, 202]),
        );
        expect(sub.allowsTemplate(101), isTrue);
        expect(sub.allowsTemplate(303), isFalse);
      });
    });
  });

  group('BackupSnapshotModel.fromJson', () {
    test('parses fields and status getters', () {
      final backup = BackupSnapshotModel.fromJson({
        'id': 1,
        'status': 'ready',
        'trigger': 'manual',
        'file_url': 'https://example.com/backup.zip',
        'file_size_bytes': 2048,
        'bird_count': 12,
        'document_count': 4,
        'error_message': null,
        'requested_at': '2026-01-01T00:00:00Z',
        'completed_at': '2026-01-01T00:05:00Z',
      });

      expect(backup.isReady, isTrue);
      expect(backup.isPending, isFalse);
      expect(backup.isProcessing, isFalse);
      expect(backup.isFailed, isFalse);
      expect(backup.fileSizeBytes, 2048);
    });

    test('failed status exposes the error message', () {
      final backup = BackupSnapshotModel.fromJson({
        'id': 2,
        'status': 'failed',
        'trigger': 'manual',
        'error_message': 'Storage quota exceeded',
      });

      expect(backup.isFailed, isTrue);
      expect(backup.errorMessage, 'Storage quota exceeded');
      expect(backup.fileUrl, isNull);
    });
  });
}
