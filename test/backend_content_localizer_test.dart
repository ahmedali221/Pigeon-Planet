import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/home/model/datasources/points_remote_datasource.dart';
import 'package:pigeon_planet/features/lucky_wheel/model/lucky_wheel_segment_model.dart';
import 'package:pigeon_planet/features/point_purchases/model/point_package_model.dart';
import 'package:pigeon_planet/features/promotions/model/discount_offer_model.dart';
import 'package:pigeon_planet/features/promotions/model/cashback_transaction_model.dart';

void main() {
  tearDown(() => LocaleService.setLocale(const Locale('ar')));

  test('badge content follows locale using badge_type', () {
    final badge = BadgeCatalogItem.fromJson({
      'badge_type': 'CUSTOMER_PERFECT_TIMING',
      'name': 'توقيت مثالي',
      'description': 'فوز في آخر 5 دقيقة.',
      'criteria_type': 'manual',
      'criteria_type_display': 'يدوي',
      'criteria_value': {'window_minutes': 5},
    });

    LocaleService.setLocale(const Locale('en'));
    expect(badge.name, 'Perfect Timing');
    expect(badge.description, 'Won an auction in its final 5 minutes.');
    expect(badge.criteriaTypeDisplay, 'Achievement requirements');

    LocaleService.setLocale(const Locale('ar'));
    expect(badge.name, 'توقيت مثالي');
    expect(badge.description, 'فوز في آخر 5 دقيقة.');
    expect(badge.criteriaTypeDisplay, 'متطلبات الإنجاز');
  });

  test(
    'points reason uses reward metadata instead of Arabic persisted text',
    () {
      final transaction = PointTransactionModel.fromJson({
        'id': 1,
        'transaction_type': 'earn',
        'transaction_type_display': 'ربح نقاط',
        'points': 5,
        'balance_after': 10,
        'reason': 'مكافأة شارة: مقاتل اللحظة الأخيرة',
        'source_type': 'auctionitem',
        'metadata': {'reward_code': 'LAST_MINUTE_FIGHTER'},
        'created': '2026-07-29T00:00:00Z',
      });

      LocaleService.setLocale(const Locale('en'));
      expect(
        transaction.reason,
        'Reward for earning the Last Minute Fighter badge',
      );
      expect(transaction.transactionTypeDisplay, 'Points earned');

      LocaleService.setLocale(const Locale('ar'));
      expect(transaction.reason, 'مكافأة شارة: مقاتل اللحظة الأخيرة');
      expect(transaction.transactionTypeDisplay, 'ربح نقاط');
    },
  );

  test('Lucky Wheel fixed prize content follows locale', () {
    final segment = LuckyWheelSegmentModel.fromJson({
      'id': 2,
      'label': '١٠٠ عملة PP',
      'description': 'اربح ١٠٠ عملة PP!',
      'prize_type': 'pp_coins',
      'points_amount': 100,
    });

    LocaleService.setLocale(const Locale('en'));
    expect(segment.label, '100 PP Coins');
    expect(segment.description, 'Win 100 PP Coins!');

    LocaleService.setLocale(const Locale('ar'));
    expect(segment.label, '١٠٠ عملة PP');
    expect(segment.description, 'اربح ١٠٠ عملة PP!');
  });

  test('point package names map from their stable point tier', () {
    final package = PointPackageModel.fromJson({
      'id': 1,
      'name': 'باقة البداية',
      'points': 100,
      'price': '50.00',
    });

    LocaleService.setLocale(const Locale('en'));
    expect(package.name, 'Starter package');

    LocaleService.setLocale(const Locale('ar'));
    expect(package.name, 'باقة البداية');
  });

  test('explicit bilingual API fields override fixed fallbacks', () {
    final package = PointPackageModel.fromJson({
      'id': 7,
      'name': 'legacy',
      'name_ar': 'باقة خاصة',
      'name_en': 'Custom package',
      'points': 333,
      'price': '75.00',
    });

    LocaleService.setLocale(const Locale('en'));
    expect(package.name, 'Custom package');

    LocaleService.setLocale(const Locale('ar'));
    expect(package.name, 'باقة خاصة');
  });

  test('Arabic-only redeemable rewards have an English presentation', () {
    final offer = DiscountOfferModel.fromJson({
      'id': 9,
      'title': 'خصم لمحبي الحمام',
      'description': 'خصم خاص على جميع المنتجات',
      'value_type': 'percentage',
      'value': '15.00',
      'target_type': 'all',
      'trigger_type': 'manager_grant',
      'minimum_order_price': '0',
      'point_cost': 200,
      'is_active': true,
    });

    LocaleService.setLocale(const Locale('en'));
    expect(offer.title, '15% discount');
    expect(offer.description, 'Redeem your points for this discount offer.');
    expect(offer.displayTarget, 'All products');

    LocaleService.setLocale(const Locale('ar'));
    expect(offer.title, 'خصم لمحبي الحمام');
    expect(offer.description, 'خصم خاص على جميع المنتجات');
    expect(offer.displayTarget, 'جميع المنتجات');
  });

  test('cashback reward history type and fixed note follow locale', () {
    final transaction = CashbackTransactionModel.fromJson({
      'id': 3,
      'amount': '25.00',
      'transaction_type': 'earned',
      'note': 'Cashback earned for completed order item.',
      'created': '2026-07-29T00:00:00Z',
    });

    LocaleService.setLocale(const Locale('ar'));
    expect(transaction.typeLabel, 'مكتسب');
    expect(
      transaction.description,
      'تم اكتساب الكاش باك عند إتمام عنصر الطلب.',
    );

    LocaleService.setLocale(const Locale('en'));
    expect(transaction.typeLabel, 'Earned');
    expect(
      transaction.description,
      'Cashback earned for completed order item.',
    );
  });
}
