import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/widgets/startup_error_app.dart';

void main() {
  testWidgets('shows a visible message and retries instead of a blank screen', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(StartupErrorApp(onRetry: () => retries++));

    expect(find.text('تعذّر تشغيل التطبيق'), findsOneWidget);
    expect(find.text('The app could not start'), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    expect(retries, 1);
  });
}
