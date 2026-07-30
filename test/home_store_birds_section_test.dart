import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/home/view/widgets/home_store_birds_section.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

void main() {
  testWidgets('seller birds section exposes a working View All action', (
    tester,
  ) async {
    var viewAllTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: HomeStoreBirdsSection(
            birds: const [],
            isSellerView: true,
            onViewAll: () => viewAllTapped = true,
          ),
        ),
      ),
    );

    expect(find.text('View All'), findsOneWidget);

    await tester.tap(find.text('View All'));

    expect(viewAllTapped, isTrue);
  });

  testWidgets('gender filter follows locale changes', (tester) async {
    Widget buildSection(Locale locale) {
      return MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: HomeStoreBirdsSection(birds: [], isSellerView: true),
        ),
      );
    }

    await tester.pumpWidget(buildSection(const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);

    await tester.pumpWidget(buildSection(const Locale('ar')));
    await tester.pumpAndSettle();
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('All'), findsNothing);

    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    expect(find.text('ذكر'), findsOneWidget);
    expect(find.text('أنثى'), findsOneWidget);
    expect(find.text('غير محدد'), findsOneWidget);
  });
}
