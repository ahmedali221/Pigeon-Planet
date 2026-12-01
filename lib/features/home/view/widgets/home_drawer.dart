import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/legal_links.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/locale/locale_service.dart';
import '../../../../features/auth/model/user_model.dart';
import '../../../../features/auth/viewmodel/auth_bloc.dart';
import '../../../../features/cart/view/pages/cart_page.dart';
import '../../../../features/cart/view/pages/orders_page.dart';
import '../../../../features/cart/view/pages/seller_orders_page.dart';
import '../../../../features/cart/viewmodel/cart_bloc.dart';
import '../../../../features/chat/view/pages/conversations_page.dart';
import '../../../../features/chat/viewmodel/chat_badge_cubit.dart';
import '../../../../features/chat/viewmodel/chat_bloc.dart';
import '../../../../features/complaints/view/pages/complaints_page.dart';
import '../../../../features/notifications/view/pages/notifications_page.dart';
import '../../../../features/payments/view/pages/payments_page.dart';
import '../../../../features/home/view/pages/points_history_page.dart';
import '../../../../features/sponsors/view/pages/my_sponsors_page.dart';
import '../../../../features/subscription/view/pages/packages_page.dart';
import '../../../../features/auctions/view/pages/seller_terms_page.dart';
import '../../../../features/auctions/viewmodel/auctions_bloc.dart';
import '../../../../features/transfers/view/pages/transfer_history_page.dart';
import '../../../../features/transfers/view/pages/loft_addition_requests_page.dart';
import '../../../../features/pigeon_id/view/pages/bird_qr_scanner_page.dart';
import '../../../home/viewmodel/home_bloc.dart';
import '../../../loyalty/view/pages/seller_badges_page.dart';
import '../../../profile/view/pages/profile_switcher_page.dart';
import '../../../support/view/pages/support_page.dart';
import '../../../advertise/view/pages/advertise_page.dart';

import '../../../../l10n/app_localizations.dart';

class HomeDrawer extends StatelessWidget {
  final UserModel? authUser;
  final bool isSeller;
  final int unreadCount;
  final String? sellerNickname;

  /// True when the active profile is still pending admin approval. While
  /// pending, only the `COMPLAINT` resource is allowed on the backend, so
  /// every seller/customer business tile is hidden here — kept: viewing
  /// notifications, contacting support, filing a complaint, switching
  /// language, and logging out (defense in depth; the backend permission
  /// layer is the real enforcement).
  final bool isPending;

  const HomeDrawer({
    super.key,
    required this.authUser,
    required this.isSeller,
    required this.unreadCount,
    this.sellerNickname,
    this.isPending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _DrawerHeader(
            authUser: authUser,
            isSeller: isSeller,
            sellerNickname: sellerNickname,
          ),
          Expanded(
            child: _DrawerMenuList(
              children: [
                _NotificationsTile(
                  unreadCount: unreadCount,
                  isSeller: isSeller,
                ),
                if (!isPending) _ConversationsTile(isSeller: isSeller),
                if (isSeller && !isPending) _PackageTile(),
                if (isSeller && !isPending) _MySponsorsTile(),
                if (isSeller && !isPending) _TransferOwnershipTile(),
                if (!isPending) const _ScanBirdQrTile(),
                if (!isPending) const _LoftAdditionRequestsTile(),
                if (isSeller && !isPending) _RoomsControlTile(),
                if (!isPending) _BadgesTile(isSeller: isSeller),
                const _SupportTile(),
                if (isPending) const _ComplaintsTile(),
                if (isSeller && !isPending) const _SellerTermsTile(),
                const _AdvertiseTile(),
                if (isSeller && !isPending) _SellerOrdersTile(),
                if (isSeller && !isPending) _SellerPaymentsTile(),
                if (!isSeller && !isPending) _CustomerOwnershipTile(),
                if (!isSeller && !isPending)
                  const _CustomerPointsHistoryTile(),
                if (!isSeller && !isPending) _CartTile(),
                if (!isSeller && !isPending) _OrdersTile(),
                if (!isSeller && !isPending) _CustomerPaymentsTile(),
                _LanguageTile(),
              ],
            ),
          ),
          Divider(height: 1),
          if (authUser?.isGuest ?? false)
            const _GuestSignInTile()
          else ...[
            _LogoutTile(),
            const _DeleteAccountTile(),
          ],
          const _DrawerFooter(),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// Wraps the drawer's tile list with a small floating down-arrow that
/// appears only while more tiles sit below the fold, so users know the
/// list scrolls. Tapping it animates to the bottom.
class _DrawerMenuList extends StatefulWidget {
  final List<Widget> children;

  const _DrawerMenuList({required this.children});

  @override
  State<_DrawerMenuList> createState() => _DrawerMenuListState();
}

class _DrawerMenuListState extends State<_DrawerMenuList> {
  final ScrollController _controller = ScrollController();
  bool _showScrollIcon = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateVisibility());
  }

  @override
  void dispose() {
    _controller.removeListener(_updateVisibility);
    _controller.dispose();
    super.dispose();
  }

  void _updateVisibility() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final canScroll = position.maxScrollExtent > 0;
    final atBottom = position.pixels >= position.maxScrollExtent - 8;
    final show = canScroll && !atBottom;
    if (show != _showScrollIcon) setState(() => _showScrollIcon = show);
  }

  void _scrollToBottom() {
    _controller.animateTo(
      _controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        listTileTheme: const ListTileThemeData(
          dense: true,
          titleTextStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      child: Stack(
        children: [
          ListView(
            controller: _controller,
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: widget.children,
          ),
          if (_showScrollIcon)
            Positioned(
              bottom: 4,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _scrollToBottom,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  final UserModel? authUser;
  final bool isSeller;
  final String? sellerNickname;

  const _DrawerHeader({
    required this.authUser,
    required this.isSeller,
    this.sellerNickname,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 52, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), AppColors.primary],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person_rounded, color: Colors.white, size: 30),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSeller
                      ? (sellerNickname?.isNotEmpty == true
                            ? sellerNickname!
                            : AppLocalizations.of(context).sellerRole)
                      : (authUser?.isGuest ?? false)
                      ? AppLocalizations.of(context).guestName
                      : AppLocalizations.of(context).buyerRole,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isSeller)
                  Text(
                    AppLocalizations.of(context).sellerRole,
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                if ((authUser?.phoneNumber ?? '').isNotEmpty)
                  Text(
                    authUser!.phoneNumber,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsTile extends StatelessWidget {
  final int unreadCount;
  final bool isSeller;

  const _NotificationsTile({required this.unreadCount, required this.isSeller});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.notifications_outlined,
            color: AppColors.textPrimary,
            size: 24,
          ),
          if (unreadCount > 0)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(AppLocalizations.of(context).notifications),
      onTap: () async {
        Navigator.pop(context);
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NotificationsPage()),
        );
        if (context.mounted) {
          context.read<HomeBloc>().add(
            HomeRefreshRequested(isSeller: isSeller),
          );
        }
      },
    );
  }
}

class _ConversationsTile extends StatelessWidget {
  final bool isSeller;

  const _ConversationsTile({required this.isSeller});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBadgeCubit, int>(
      builder: (context, chatUnread) => ListTile(
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
            if (chatUnread > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      chatUnread > 99 ? '99+' : '$chatUnread',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(AppLocalizations.of(context).myConversations),
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => sl<ChatBloc>()
                  ..add(
                    ChatStarted(profileType: isSeller ? 'Seller' : 'Customer'),
                  ),
                child: ConversationsPage(),
              ),
            ),
          ).then((_) {
            if (context.mounted) sl<ChatBadgeCubit>().refresh();
          });
        },
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.workspace_premium_rounded,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).myPackage),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PackagesPage()),
        );
      },
    );
  }
}

class _MySponsorsTile extends StatelessWidget {
  const _MySponsorsTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.handshake_outlined,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).mySponsors),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MySponsorsPage()),
        );
      },
    );
  }
}

class _TransferOwnershipTile extends StatelessWidget {
  const _TransferOwnershipTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(
        Icons.swap_horiz_rounded,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(l.ownershipRecord),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TransferHistoryPage()),
        );
      },
    );
  }
}

class _ScanBirdQrTile extends StatelessWidget {
  const _ScanBirdQrTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.qr_code_scanner_rounded,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).scanBirdQrDrawerTile),
      onTap: () {
        Navigator.pop(context);
        BirdQrScannerPage.push(context);
      },
    );
  }
}

class _LoftAdditionRequestsTile extends StatelessWidget {
  const _LoftAdditionRequestsTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.move_to_inbox_rounded,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).loftAdditionRequestsTitle),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoftAdditionRequestsPage()),
        );
      },
    );
  }
}

class _RoomsControlTile extends StatelessWidget {
  const _RoomsControlTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(
        Icons.meeting_room_rounded,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(l.migratedText114),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          ProfileSwitcherPage.route(context.read<AuthBloc>()),
        );
      },
    );
  }
}

class _SellerTermsTile extends StatelessWidget {
  const _SellerTermsTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(
        Icons.article_outlined,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(l.shrwtAlbaya),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => sl<AuctionsBloc>(),
              child: const SellerTermsPage(),
            ),
          ),
        ).then((_) {
          // Load terms on first open if not already loaded
        });
      },
    );
  }
}

class _BadgesTile extends StatelessWidget {
  final bool isSeller;

  const _BadgesTile({required this.isSeller});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.military_tech_rounded,
        color: AppColors.orange,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).myBadges),
      onTap: () async {
        Navigator.pop(context);
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SellerBadgesPage()),
        );
        // Buying a badge here spends points — refresh so the home balance
        // doesn't keep showing the stale pre-purchase total.
        if (context.mounted) {
          context.read<HomeBloc>().add(
            HomeRefreshRequested(isSeller: isSeller),
          );
        }
      },
    );
  }
}

class _SellerOrdersTile extends StatelessWidget {
  const _SellerOrdersTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.receipt_long_outlined,
        color: AppColors.textPrimary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).customerOrders),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<CartBloc>(),
              child: SellerOrdersPage(),
            ),
          ),
        );
      },
    );
  }
}

class _SellerPaymentsTile extends StatelessWidget {
  const _SellerPaymentsTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.payment_rounded,
        color: AppColors.textPrimary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).paymentRequests),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentsPage()),
        );
      },
    );
  }
}

class _CustomerOwnershipTile extends StatelessWidget {
  const _CustomerOwnershipTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(Icons.shield_rounded, color: AppColors.primary, size: 24),
      title: Text(l.ownershipRecord),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TransferHistoryPage()),
        );
      },
    );
  }
}

class _CustomerPointsHistoryTile extends StatelessWidget {
  const _CustomerPointsHistoryTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.monetization_on_outlined,
        color: AppColors.primary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).pointsHistoryTitle),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PointsHistoryPage()),
        );
      },
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) => ListTile(
        leading: Badge(
          isLabelVisible: cartState.itemsCount > 0,
          label: Text('${cartState.itemsCount}'),
          child: Icon(
            Icons.shopping_cart_outlined,
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
        title: Text(AppLocalizations.of(context).shoppingCart),
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<CartBloc>(),
                child: CartPage(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrdersTile extends StatelessWidget {
  const _OrdersTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.inventory_2_outlined,
        color: AppColors.textPrimary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).myOrders),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<CartBloc>(),
              child: OrdersPage(),
            ),
          ),
        );
      },
    );
  }
}

class _CustomerPaymentsTile extends StatelessWidget {
  const _CustomerPaymentsTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.payment_rounded,
        color: AppColors.textPrimary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).paymentRequests),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentsPage()),
        );
      },
    );
  }
}

class _SupportTile extends StatelessWidget {
  const _SupportTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.headset_mic_outlined,
        color: Color(0xFFC5A028),
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).contactUs),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SupportPage()),
        );
      },
    );
  }
}

class _AdvertiseTile extends StatelessWidget {
  const _AdvertiseTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.campaign_outlined,
        color: AppColors.advertiseGreen,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).advertiseDrawerTitle),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdvertisePage()),
        );
      },
    );
  }
}

class _ComplaintsTile extends StatelessWidget {
  const _ComplaintsTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.report_problem_outlined,
        color: AppColors.pending,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).complaints),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ComplaintsPage()),
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile();

  // Guards against a second toggle firing (e.g. rapid repeated taps) while
  // the previous one's post-frame pop hasn't landed yet — that overlap hits
  // the same Localizations/Directionality teardown race described below.
  static bool _isSwitching = false;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return ListTile(
      leading: Icon(
        Icons.language_rounded,
        color: AppColors.textPrimary,
        size: 24,
      ),
      title: Text(AppLocalizations.of(context).language),
      trailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Text(
          isAr ? 'EN' : 'ع',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      onTap: () {
        if (_isSwitching) return;
        // Popping the drawer first and toggling the locale after a fixed
        // delay used to race the drawer's own close animation: if any other
        // part of the tree (e.g. the home feed) was mid-rebuild when the
        // locale swap hit, Localizations/Directionality got torn down and
        // rebuilt while that close animation still held stale dependents,
        // crashing with "check that it really is our descendant".
        // Toggling first — while the drawer is still fully open and
        // settled — then closing it only after that rebuild has landed
        // avoids overlapping the two.
        _isSwitching = true;
        final navigator = Navigator.of(context);
        LocaleService.toggle();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (navigator.mounted) navigator.pop();
          _isSwitching = false;
        });
      },
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 24),
      title: Text(
        AppLocalizations.of(context).logout,
        style: TextStyle(color: Colors.red.shade400),
      ),
      onTap: () {
        final authBloc = context.read<AuthBloc>();
        final l10n = AppLocalizations.of(context);
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.logout),
            content: Text(l10n.logoutConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  authBloc.add(AuthLogoutRequested());
                },
                child: Text(
                  AppLocalizations.of(context).logout,
                  style: TextStyle(color: Colors.red.shade400),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Guest (browse-only) session: ends it and returns to the welcome screen
/// so the user can log in or create an account.
class _GuestSignInTile extends StatelessWidget {
  const _GuestSignInTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.login_rounded, color: AppColors.primary, size: 24),
      title: Text(
        AppLocalizations.of(context).guestSignUpOrLogin,
        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
      onTap: () {
        Navigator.pop(context);
        context.read<AuthBloc>().add(AuthLogoutRequested());
      },
    );
  }
}

/// Account deletion entry (App Store guideline 5.1.1(v) / Google Play account
/// deletion policy). Opens the public delete-account page, where the user
/// confirms with phone + password and the request reaches managers.
class _DeleteAccountTile extends StatelessWidget {
  const _DeleteAccountTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(Icons.person_remove_outlined, color: Colors.red.shade400, size: 24),
      title: Text(
        l10n.deleteAccount,
        style: TextStyle(color: Colors.red.shade400),
      ),
      onTap: () {
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteAccount),
            content: Text(l10n.deleteAccountConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () {
                  // Read the locale before the dialog route is popped.
                  LegalLinks.openDeleteAccount(ctx);
                  Navigator.pop(ctx);
                },
                child: Text(
                  l10n.deleteAccountContinue,
                  style: TextStyle(color: Colors.red.shade400),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Hotline + social links shown at the very bottom of the drawer.
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  static const _hotlineNumber = '01211267777';
  // WhatsApp requires an international number without the leading local zero.
  static const _whatsAppUrl = 'https://wa.me/201211267777';
  static const _facebookUrl =
      'https://www.facebook.com/profile.php?id=61576881787806';
  static const _instagramUrl = 'https://www.instagram.com/pigeonplanet.eg';

  Future<void> _launch(String url) async {
    // canLaunchUrl queries package visibility (PackageManager), which is
    // locked down on Android 11+ unless the scheme is declared in
    // AndroidManifest's <queries>. launchUrl itself doesn't need that
    // declaration to start the activity, so call it directly instead of
    // gating on canLaunchUrl (which was silently returning false here).
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _launch('tel:$_hotlineNumber'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.phone_in_talk_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${l.drawerHotlineLabel}: $_hotlineNumber',
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.drawerFollowUsTitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              _SocialLinkButton(
                icon: Icons.chat_rounded,
                label: l.whatsapp,
                onTap: () => _launch(_whatsAppUrl),
              ),
              _SocialLinkButton(
                icon: Icons.facebook_rounded,
                label: l.facebookLabel,
                onTap: () => _launch(_facebookUrl),
              ),
              _SocialLinkButton(
                icon: Icons.camera_alt_rounded,
                label: l.instagramLabel,
                onTap: () => _launch(_instagramUrl),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialLinkButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialLinkButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
