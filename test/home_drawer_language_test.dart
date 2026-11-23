import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/core/widgets/responsive_media_query.dart';
import 'package:pigeon_planet/features/home/view/widgets/home_drawer.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleService.setLocale(const Locale('ar'));
  });

  testWidgets('drawer language switch closes drawer and updates locale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final messengerKey = GlobalKey<ScaffoldMessengerState>();
    final router = GoRouter(
      navigatorKey: GlobalKey<NavigatorState>(),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => navigationShell,
          branches: [
            StatefulShellBranch(
              navigatorKey: GlobalKey<NavigatorState>(),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => Scaffold(
                    key: scaffoldKey,
                    endDrawer: const HomeDrawer(
                      authUser: null,
                      isSeller: true,
                      unreadCount: 0,
                      isPending: true,
                    ),
                    body: const Text('Home'),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: GlobalKey<NavigatorState>(),
              routes: [
                GoRoute(
                  path: '/other',
                  builder: (context, state) => const Text('Other'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      DevicePreview(
        enabled: false,
        builder: (context) => ValueListenableBuilder<Locale>(
          valueListenable: LocaleService.notifier,
          builder: (context, locale, child) => MaterialApp.router(
            scaffoldMessengerKey: messengerKey,
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            locale: DevicePreview.locale(context) ?? locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
            builder: (context, child) => DevicePreview.appBuilder(
              context,
              ResponsiveMediaQuery(child: child!),
            ),
          ),
        ),
      ),
    );

    scaffoldKey.currentState!.openEndDrawer();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('اللغة'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('اللغة'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(LocaleService.notifier.value.languageCode, 'ar');
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(LocaleService.notifier.value.languageCode, 'en');
    expect(scaffoldKey.currentState!.isEndDrawerOpen, isFalse);

    scaffoldKey.currentState!.openEndDrawer();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Language'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Language'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(LocaleService.notifier.value.languageCode, 'ar');
    expect(scaffoldKey.currentState!.isEndDrawerOpen, isFalse);
  });
}
