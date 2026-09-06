import 'dart:io' show Platform;

import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/locale/locale_service.dart';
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
import 'core/services/push_notification_service.dart';
import 'core/widgets/app_error_handler.dart';
import 'core/locale/localized_text.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz_data.initializeTimeZones();
  // Requires android/app/google-services.json and/or
  // ios/Runner/GoogleService-Info.plist — see docs/FCM_SETUP.md.
  await Firebase.initializeApp();
  // Must be registered before runApp so a push can relaunch the app into
  // this handler while it's fully killed.
  FirebaseMessaging.onBackgroundMessage(pushNotificationBackgroundHandler);
  setupDependencies();
  await LocaleService.init();
  sl<AppLifecycleService>().start();
  await LocalNotificationService.initialize();
  await PermissionService.requestStartupPermissions();
  await LocalNotificationService.requestPermission();
  await sl<PushNotificationService>().initialize();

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
          (kIsWeb || Platform.isWindows || Platform.isMacOS || Platform.isLinux),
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
            // Scale all text relative to the 390-dp design baseline.
            // A base factor of 0.90 keeps fonts compact; the screen-width
            // ratio makes them responsive; the system scale respects
            // accessibility settings.
            builder: (context, child) {
              // Narrow dependency on purpose: MediaQuery.of(context) would
              // rebuild this whole subtree (every route/dialog in the
              // Overlay included) on ANY MediaQueryData change, e.g. the
              // keyboard showing/hiding. That previously tore down dialogs
              // mid-dismiss (disposed TextEditingController used by a
              // still-rebuilding TextField) and corrupted this MediaQuery's
              // own dependent tracking. sizeOf/textScalerOf only rebuild
              // when those specific aspects actually change.
              final size = MediaQuery.sizeOf(context);
              final systemScale = MediaQuery.textScalerOf(context).scale(1.0);
              final screenScale = (size.width / 390.0).clamp(0.82, 1.18);
              const baseReduction = 0.90;
              final combined = (systemScale * screenScale * baseReduction)
                  .clamp(0.70, 1.25);
              // Read the ambient data without MediaQuery.of(context) here —
              // that call would re-subscribe to every MediaQueryData field
              // (defeating the narrow sizeOf/textScalerOf reads above).
              final ambientData = context
                  .getInheritedWidgetOfExactType<MediaQuery>()!
                  .data;
              final scaled = MediaQuery(
                data: ambientData.copyWith(
                  textScaler: TextScaler.linear(combined),
                ),
                child: child!,
              );
              return DevicePreview.appBuilder(context, scaled);
            },
          );
        },
      ),
    );
  }
}
