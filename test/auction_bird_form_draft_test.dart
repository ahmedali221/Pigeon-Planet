import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/di/injection.dart';
import 'package:pigeon_planet/core/network/dio_client.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_draft.dart';
import 'package:pigeon_planet/features/auctions/view/pages/auction_bird_form_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

void main() {
  setUpAll(() {
    if (!sl.isRegistered<DioClient>()) setupDependencies();
  });

  testWidgets('editing a draft pre-fills the bird fields', (tester) async {
    const draft = AuctionBirdDraft(
      name: 'Champion',
      ringNumber: 'EG-20-4040',
      gender: 'male',
      colour: 'Blue',
      breed: 'Racing',
      notes: 'Original notes',
      approximatePrice: '2500',
      classification: 'A',
      localImageFiles: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const AuctionBirdFormPage(initialDraft: draft),
      ),
    );

    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
    final controllers = fields.map((field) => field.controller?.text).toList();

    expect(controllers, containsAll(<String>[
      'Champion',
      'EG-20-4040',
      'Blue',
      'Racing',
      '2500',
      'Original notes',
    ]));
  });
}
