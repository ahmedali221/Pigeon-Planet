import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../di/injection.dart';
import '../services/referral_link_service.dart';
import '../widgets/shell_scaffold.dart';
import 'routes.dart';
import '../../features/auth/view/pages/account_type_page.dart';
import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/cart/viewmodel/cart_bloc.dart';
import '../../features/feed/viewmodel/feed_bloc.dart';
import '../../features/home/view/pages/home_page.dart';
import '../../features/auctions/view/pages/auctions_page.dart';
import '../../features/market/view/pages/market_page.dart';
import '../../features/rooms/view/pages/rooms_page.dart';
import '../../features/races/view/pages/races_page.dart';
import '../../features/electronic_clocks/view/pages/electronic_clocks_page.dart';
import '../../features/pedigrees/view/pages/pedigrees_page.dart';
import '../../features/splash/view/pages/splash_page.dart';

class AppRouter {
  /// Root navigator key — public so services created outside the widget
  /// tree (e.g. the local-notification tap handler) can push routes.
  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _homeKey = GlobalKey<NavigatorState>();
  static final _auctionsKey = GlobalKey<NavigatorState>();
  static final _marketKey = GlobalKey<NavigatorState>();
  static final _roomsKey = GlobalKey<NavigatorState>();
  static final _racesKey = GlobalKey<NavigatorState>();
  static final _clocksKey = GlobalKey<NavigatorState>();
  static final _pedigreesKey = GlobalKey<NavigatorState>();

  static final _refresh = _GoRouterRefreshStream(sl<AuthBloc>().stream);

  static final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.loading,
    refreshListenable: _refresh,
    redirect: (context, state) {
      final authState = sl<AuthBloc>().state;
      final loc = state.matchedLocation;

      // Invite link (App Link / Universal Link): remember the code, then run
      // the normal flow — sign-in first if needed. The shell opens the redeem
      // screen once the user is in (see ShellScaffold).
      final inviteCode = ReferralLinkService.codeFromUri(state.uri);
      if (inviteCode != null) {
        ReferralLinkService.capture(inviteCode);
        return AppRoutes.home;
      }

      if (authState is AuthLoading) {
        // If loading was triggered from the auth page (e.g. login button tap),
        // stay put — the login page renders its own button spinner.
        if (loc == AppRoutes.auth || loc == AppRoutes.loading) return null;
        return AppRoutes.loading;
      }

      final authed =
          authState is AuthSuccess ||
          authState is AuthSwitchingProfile ||
          authState is AuthProfileSwitchFailure;

      if (!authed) {
        return loc == AppRoutes.auth ? null : AppRoutes.auth;
      }

      if (loc == AppRoutes.loading || loc == AppRoutes.auth) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      // Animated splash while AuthBloc initialises.
      GoRoute(path: AppRoutes.loading, builder: (_, _) => const SplashPage()),

      // Never shown: the redirect above stores the code and moves on. The
      // route exists so the invite link matches instead of hitting the error page.
      GoRoute(
        path: AppRoutes.referralLink,
        builder: (_, _) => const SplashPage(),
      ),

      // ── Auth (unauthenticated entry point) ─────────────────────────────────
      GoRoute(path: AppRoutes.auth, builder: (_, _) => const AccountTypePage()),

      // ── Persistent shell with 5 bottom-nav tabs ────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Use BlocProvider.value for the CartBloc singleton so the provider
          // never closes it — closing a singleton would break any widget still
          // holding a reference to it (e.g. the drawer during animations).
          final cartBloc = sl<CartBloc>();
          // Only auto-load the cart for customers and only on first mount.
          // The builder runs on every tab-switch rebuild, so the status guard
          // prevents firing CartStarted on subsequent navigation events.
          final authState = context.read<AuthBloc>().state;
          final isCustomer =
              authState is AuthSuccess && authState.user.isCustomer;
          if (isCustomer &&
              !cartBloc.isClosed &&
              cartBloc.state.status == CartStatus.initial) {
            // Deferred so this warm-up doesn't compete with Home's own
            // initial data load (several concurrent calls) for network/CPU
            // right at app launch — the cart icon isn't tapped that instant.
            Future.delayed(const Duration(milliseconds: 1200), () {
              if (!cartBloc.isClosed &&
                  cartBloc.state.status == CartStatus.initial) {
                cartBloc.add(const CartStarted());
              }
            });
          }
          return MultiBlocProvider(
            providers: [
              BlocProvider<CartBloc>.value(value: cartBloc),
              BlocProvider<FeedBloc>(create: (_) => sl<FeedBloc>()),
            ],
            child: ShellScaffold(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeKey,
            routes: [
              GoRoute(path: AppRoutes.home, builder: (_, _) => HomePage()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _auctionsKey,
            routes: [
              GoRoute(
                path: AppRoutes.auctions,
                builder: (_, _) => AuctionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _marketKey,
            routes: [
              GoRoute(path: AppRoutes.market, builder: (_, _) => MarketPage()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _roomsKey,
            routes: [
              GoRoute(path: AppRoutes.rooms, builder: (_, _) => RoomsPage()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _racesKey,
            routes: [
              GoRoute(path: AppRoutes.races, builder: (_, _) => RacesPage()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _pedigreesKey,
            routes: [
              GoRoute(
                path: AppRoutes.pedigrees,
                builder: (_, _) => PedigreesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _clocksKey,
            routes: [
              GoRoute(
                path: AppRoutes.clocks,
                builder: (_, _) => const ElectronicClocksPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// Bridges a BLoC stream into a Listenable that go_router can watch.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
