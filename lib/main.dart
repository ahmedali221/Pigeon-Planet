import 'dart:io' show Platform;

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/widgets/guest_signup_dialog.dart';
import 'core/theme/app_theme.dart';
import 'core/locale/locale_service.dart';
import 'core/services/referral_link_service.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/viewmodel/auth_bloc.dart';
import 'features/chat/viewmodel/chat_badge_cubit.dart';
import 'features/notifications/viewmodel/app_notifications_cubit.dart';
import 'features/profile/viewmodel/display_name_cubit.dart';
import 'features/profile/viewmodel/account_activation_cubit.dart';
import 'core/currency/currency_cubit.dart';
import 'core/timezone/timezone_cubit.dart';

import 'core/network/dio_client.dart';
import 'core/services/app_lifecycle_service.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/permission_service.dart';
import 'core/widgets/app_error_handler.dart';
import 'core/widgets/responsive_media_query.dart';
import 'core/widgets/startup_error_app.dart';
import 'core/locale/localized_text.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    tz_data.initializeTimeZones();
    setupDependencies();
    await LocaleService.init();
    await ReferralLinkService.init();
  } catch (error, stack) {
    // Anything thrown here used to abort main() before runApp(): the user was
    // left on an empty launch screen with no frame and no way forward. Show a
    // visible message with a retry instead.
    debugPrint('Startup failed: $error\n$stack');
    runApp(
      StartupErrorApp(
        onRetry: () async {
          await sl.reset();
          main();
        },
      ),
    );
    return;
  }
  try {
    sl<AppLifecycleService>().start();
  } catch (error) {
    debugPrint('AppLifecycleService failed to start: $error');
  }
  // Device-tray notifications and native OS permission prompts have no web
  // implementation here (no service-worker registered for
  // awesome_notifications in web/index.html) — awaiting them unguarded hangs
  // main() forever on web, since runApp() below never gets a chance to run.
  if (!kIsWeb) {
    // Notifications are optional: a plugin failure or a slow OEM init must
    // never keep the first frame from being drawn, so it is guarded and
    // time-boxed (the init keeps running in the background if it is slow).
    try {
      await LocalNotificationService.initialize().timeout(
        const Duration(seconds: 5),
      );
    } catch (error) {
      debugPrint('Notification init skipped: $error');
    }
    // Ask for permissions only after the first frame is on screen. Awaiting
    // them before runApp() left nothing drawn behind the OS dialog (a black
    // window in dark mode), and if the activity was recreated or the user
    // left mid-dialog the request never completed, so the app stayed black.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await PermissionService.requestStartupPermissions();
        await LocalNotificationService.requestPermission();
      } catch (_) {
        // A failed startup prompt must never block the app; each feature
        // re-asks through PermissionService.ensure* when it needs access.
      }
    });
  }

  // Redirect to auth when a 401 is received from any API call. Explains the
  // logout instead of silently dropping the user back on the login screen.
  sl<DioClient>().onUnauthorized.listen((_) {
    AppErrorHandler.showMessage(
      localizedText(
        ar: 'انتهت صلاحية الجلسة، الرجاء تسجيل الدخول مرة أخرى',
        en: 'Your session has expired, please log in again',
      ),
    );
    sl<AuthBloc>().add(const AuthLogoutRequested());
  });

  // Guest (browse-only) session hit an account-only action.
  sl<DioClient>().onGuestRestricted.listen((_) => GuestSignupDialog.show());

  runApp(
    DevicePreview(
      // Device Preview simulates a device frame inside the real window —
      // useful on desktop/web where there's spare canvas to show it, but
      // on an actual phone it shrinks the app into a tiny virtual screen.
      // That starves dialogs (e.g. TimePickerDialog.input, which has a
      // hard-coded 216px minimum height) of layout space they'd never
      // lack on a real, full-size device, crashing with a non-normalized
      // BoxConstraints error. It also caches its own locale independently
      // of LocaleService, so leaving it enabled on mobile silently pins
      // MaterialApp.locale to the device's system locale and makes the
      // in-app language toggle a no-op for every AppLocalizations string.
      enabled:
          !kReleaseMode &&
          (kIsWeb ||
              Platform.isWindows ||
              Platform.isMacOS ||
              Platform.isLinux),
      builder: (context) => const PigeonPlanetApp(),
    ),
  );
}

class PigeonPlanetApp extends StatelessWidget {
  const PigeonPlanetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          lazy: false,
          create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<ChatBadgeCubit>(create: (_) => sl<ChatBadgeCubit>()),
        BlocProvider<AppNotificationsCubit>(
          lazy: false,
          create: (_) => sl<AppNotificationsCubit>(),
        ),
        BlocProvider<DisplayNameCubit>(create: (_) => sl<DisplayNameCubit>()),
        BlocProvider<AccountActivationCubit>(
          create: (_) => sl<AccountActivationCubit>(),
        ),
        BlocProvider<CurrencyCubit>(create: (_) => sl<CurrencyCubit>()),
        BlocProvider<TimezoneCubit>(create: (_) => sl<TimezoneCubit>()),
      ],
      child: ValueListenableBuilder<Locale>(
        valueListenable: LocaleService.notifier,
        builder: (_, locale, _) {
          return MaterialApp.router(
            scaffoldMessengerKey: AppErrorHandler.messengerKey,
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: DevicePreview.locale(context) ?? locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: AppRouter.router,
            // Keep the Navigator child stable while the inner MediaQuery
            // forwards keyboard metrics and applies the app's text scale.
            builder: (context, child) => DevicePreview.appBuilder(
              context,
              ResponsiveMediaQuery(child: child!),
            ),
          );
        },
      ),
    );
  }
}
