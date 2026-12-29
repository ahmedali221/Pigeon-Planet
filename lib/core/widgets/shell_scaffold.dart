import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/cart/viewmodel/cart_bloc.dart';
import '../../features/home/view/widgets/home_bottom_nav_bar.dart';
import '../../features/profile/viewmodel/account_activation_cubit.dart';
import '../../features/referrals/view/pages/referrals_page.dart';
import '../../features/referrals/viewmodel/referrals_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../di/injection.dart';
import '../router/app_router.dart';
import '../services/referral_link_service.dart';

class ShellScaffold extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const ShellScaffold({super.key, required this.navigationShell});

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> {
  static const _marketIndex = 2;

  // Branch indices each role's bottom nav actually shows (mirrors
  // HomeBottomNavBar's sellerItems/customerItems branchIndex lists). Loft
  // (5) is shared by both roles — on a role flip (e.g. the Loft-page account
  // switcher), the current tab stays put instead of bouncing to Home,
  // because the tab itself is still valid for the new role.
  static const _sellerBranchIndices = {0, 1, 4, 5, 6};
  static const _customerBranchIndices = {0, 1, 2, 3, 4, 5, 6};

  late final _ShellBackController _backController;

  @override
  void initState() {
    super.initState();
    _backController = _ShellBackController(widget.navigationShell);
    _backController.addListener(_onBackHistoryChanged);
    // An invite link may have arrived before sign-in or while the app runs.
    ReferralLinkService.pending.addListener(_openPendingInvite);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPendingInvite());
  }

  /// Opens the redeem screen with the invite code from a shared link.
  void _openPendingInvite() {
    if (!mounted || ReferralLinkService.pending.value == null) return;
    final code = ReferralLinkService.consume();
    final navigator = AppRouter.rootNavigatorKey.currentState;
    if (code == null || navigator == null) return;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<ReferralsBloc>(
          create: (_) => sl<ReferralsBloc>(),
          child: ReferralsPage(initialCode: code),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(ShellScaffold old) {
    super.didUpdateWidget(old);
    _backController.attach(widget.navigationShell);
    final isCustomer =
        context.read<AuthBloc>().state is AuthSuccess &&
        (context.read<AuthBloc>().state as AuthSuccess).user.isCustomer;
    if (isCustomer &&
        widget.navigationShell.currentIndex == _marketIndex &&
        old.navigationShell.currentIndex != _marketIndex) {
      context.read<CartBloc>().add(const CartStarted());
    }
  }

  @override
  void dispose() {
    ReferralLinkService.pending.removeListener(_openPendingInvite);
    _backController.removeListener(_onBackHistoryChanged);
    _backController.dispose();
    super.dispose();
  }

  void _onBackHistoryChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return _ShellBackScope(
      controller: _backController,
      child: PopScope(
        canPop: !_backController.canNavigateBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _backController.canNavigateBack) {
            _backController.goBackOrHome();
          }
        },
        child: BlocConsumer<AuthBloc, AuthState>(
          listenWhen: (prev, curr) {
            final prevSeller = prev is AuthSuccess && prev.user.isSeller;
            final currSeller = curr is AuthSuccess && curr.user.isSeller;
            return prevSeller != currSeller;
          },
          listener: (_, curr) {
            final isSeller = curr is AuthSuccess && curr.user.isSeller;
            final allowed = isSeller
                ? _sellerBranchIndices
                : _customerBranchIndices;
            if (!allowed.contains(widget.navigationShell.currentIndex)) {
              _backController.goBranch(0);
            }
          },
          buildWhen: (prev, curr) {
            final prevSeller = prev is AuthSuccess && prev.user.isSeller;
            final currSeller = curr is AuthSuccess && curr.user.isSeller;
            return prevSeller != currSeller;
          },
          builder: (ctx, authState) {
            final isSeller =
                authState is AuthSuccess && authState.user.isSeller;
            final isPending = ctx.watch<AccountActivationCubit>().state;
            final navMax = 6;
            return Scaffold(
              body: widget.navigationShell,
              bottomNavigationBar: HomeBottomNavBar(
                currentIndex: widget.navigationShell.currentIndex.clamp(
                  0,
                  navMax,
                ),
                onTap: (index) => _onTap(context, index),
                isSeller: isSeller,
                isPending: isPending,
              ),
            );
          },
        ),
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    final l = AppLocalizations.of(context);
    if (index >= 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.comingSoon),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _backController.goBranch(index);
  }
}

class _ShellBackScope extends InheritedNotifier<_ShellBackController> {
  const _ShellBackScope({
    required _ShellBackController controller,
    required super.child,
  }) : super(notifier: controller);

  static _ShellBackController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShellBackScope>()
        ?.notifier;
  }
}

class ShellBackButton extends StatelessWidget {
  final Color? color;
  final bool reserveSpace;
  final VoidCallback? onPressed;

  const ShellBackButton({
    super.key,
    this.color,
    this.reserveSpace = true,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final controller = _ShellBackScope.maybeOf(context);
    final canGoBack =
        (controller?.canNavigateBack ?? false) ||
        Navigator.of(context).canPop();

    if (!canGoBack) {
      return reserveSpace ? const SizedBox(width: 48) : const SizedBox.shrink();
    }

    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: const BackButtonIcon(),
      color: color,
      onPressed: () {
        if (onPressed != null) {
          onPressed!();
          return;
        }
        if (controller?.canNavigateBack ?? false) {
          controller!.goBackOrHome();
          return;
        }
        Navigator.of(context).maybePop();
      },
    );
  }
}

bool shellCanNavigateBack(BuildContext context) =>
    _ShellBackScope.maybeOf(context)?.canNavigateBack ?? false;

void shellGoBackOrHome(BuildContext context) {
  _ShellBackScope.maybeOf(context)?.goBackOrHome();
}

class _ShellBackController extends ChangeNotifier {
  static const _homeIndex = 0;

  _ShellBackController(this._navigationShell);

  StatefulNavigationShell _navigationShell;

  bool get isHome => _navigationShell.currentIndex == _homeIndex;
  bool get canNavigateBack => !isHome;

  void attach(StatefulNavigationShell navigationShell) {
    final previous = _navigationShell.currentIndex;
    _navigationShell = navigationShell;
    if (previous != navigationShell.currentIndex) {
      notifyListeners();
    }
  }

  void goBranch(int index) {
    final current = _navigationShell.currentIndex;
    _navigationShell.goBranch(index, initialLocation: index == current);
    if (index != current) {
      notifyListeners();
    }
  }

  void goHome() {
    if (isHome) return;
    _navigationShell.goBranch(_homeIndex);
    notifyListeners();
  }

  void goBackOrHome() {
    if (!canNavigateBack) return;
    goHome();
  }
}
