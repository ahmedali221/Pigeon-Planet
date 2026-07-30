import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/support/view/widgets/support_lock_dialog.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

void main() {
  testWidgets('locked seller action offers a contact support route', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSupportLockDialog(
                context,
                message: AppLocalizations.of(
                  context,
                ).marketBirdLockedAfterListingNote,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Contact support to make changes'), findsOneWidget);
    expect(find.text('Contact Us'), findsOneWidget);
    expect(
      find.text(
        'This bird is listed in the marketplace — editing and deleting are only available through our support team.',
      ),
      findsOneWidget,
    );
  });
}
