import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import 'package:pigeon_planet/features/market/model/market_mock_data.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

void main() {
  tearDown(() => LocaleService.setLocale(const Locale('ar')));

  test('generated localizations load Arabic and English copy', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    expect(ar.appName, 'كوكب الحمام');
    expect(en.appName, 'Pigeon Planet');
    expect(ar.distanceInKm(25), '25 كم');
    expect(en.distanceInKm(25), '25 km');
  });

  test('data-layer text follows locale changes at runtime', () {
    LocaleService.setLocale(const Locale('ar'));
    expect(localizedText(ar: 'عربي', en: 'English'), 'عربي');
    expect(MarketMockData.categories.first.name, 'مستلزمات الحمام');

    LocaleService.setLocale(const Locale('en'));
    expect(localizedText(ar: 'عربي', en: 'English'), 'English');
    expect(MarketMockData.categories.first.name, 'Pigeon supplies');
  });
}
