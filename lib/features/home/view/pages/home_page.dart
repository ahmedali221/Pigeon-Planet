import '../../../app_ads/view/widgets/popup_ad_host.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/pending_approval_banner.dart';
import '../../viewmodel/home_bloc.dart';
import '../widgets/home_account_row.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/points_system_modal.dart';
import '../widgets/home_drawer.dart';
import '../widgets/welcome_tape_bar.dart';
import 'customer_home_body.dart';
import 'seller_home_body.dart';
import '../../../auctions/model/auction_model.dart';
import '../../../auctions/view/pages/auction_type_select_page.dart';
import '../../../auctions/viewmodel/auctions_bloc.dart';
import '../../../cart/view/pages/cart_page.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../../complaints/view/pages/account_approval_complaint_page.dart';
import '../../../notifications/view/pages/notifications_page.dart';
import '../../../profile/view/pages/profile_page.dart';
import '../../../profile/viewmodel/profile_bloc.dart';

import '../../../pigeon_id/view/pages/pigeon_id_form_page.dart';
import '../../../pigeon_id/viewmodel/pigeon_id_bloc.dart';

import '../../../auth/view/pages/account_type_page.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../chat/viewmodel/chat_badge_cubit.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../../../lucky_wheel/view/pages/lucky_wheel_page.dart';
import '../../../seller_products/view/pages/seller_products_page.dart';
import '../../../subscription/view/pages/packages_page.dart';

import '../../../referrals/view/widgets/invite_campaign_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/announcement_model.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authUser = authStateUser(context.read<AuthBloc>().state);
    final isSeller = authUser?.isSeller ?? false;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<HomeBloc>()..add(HomeStarted(isSeller: isSeller)),
        ),
        // Home's breeder cards only need follow/block state — not the
        // auction feed, suggestions, or followed packages that FeedStarted
        // would also fetch (5 endpoints down to 2). Screens pushed from
        // Home that need the rest (e.g. PeopleYouMayKnowPage) already
        // refresh their own data on mount.
        BlocProvider(
          create: (_) => sl<FeedBloc>()..add(FeedHomeEssentialsRequested()),
        ),
      ],
      child: _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // Coalesces bursts of near-simultaneous countdown expirations (e.g. an
  // upcoming auction going live and an ending one wrapping up at once) into
  // a single feed reload instead of firing one HomeRefreshRequested per card.
  Timer? _autoRefreshDebounce;

  @override
  void dispose() {
    _autoRefreshDebounce?.cancel();
    super.dispose();
  }

  /// Called by a Coming Soon/Ending Soon card the instant its live
  /// countdown hits zero, so the auction's on-screen status catches up with
  /// its now-changed backend state (upcoming → active, or active → ended)
  /// without the user having to pull-to-refresh manually.
  void _scheduleAutoRefresh(BuildContext context) {
    _autoRefreshDebounce?.cancel();
    _autoRefreshDebounce = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final authUser = authStateUser(context.read<AuthBloc>().state);
      context.read<HomeBloc>().add(
        HomeRefreshRequested(isSeller: authUser?.isSeller ?? false),
      );
    });
  }

  // ── Adapters: model → map for existing widgets ────────────────────────────

  List<Map<String, dynamic>> _toActiveAuctionMaps(
    List<AuctionModel> auctions,
    BuildContext context,
  ) {
    final l = AppLocalizations.of(context);
    return auctions.map((a) {
      final ring = a.items.isNotEmpty ? a.items.first.bird.ringNumber : a.title;
      final seconds = a.timeRemaining ?? 0;
      final days = seconds ~/ 86400;
      final hours = (seconds % 86400) ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      String timeLabel;
      if (days > 0) {
        timeLabel = l.timeLabelDaysHours(days, hours);
      } else if (hours > 0) {
        timeLabel = l.timeLabelHoursMinutes(hours, minutes);
      } else {
        timeLabel = l.timeLabelMinutes(minutes);
      }
      return {
        'id': a.id,
        'ring': ring,
        'type': localizedAuctionType(a.auctionType, l),
        'typeColor': 0xFF3E7B52,
        'breed': a.items.isNotEmpty ? a.items.first.bird.colour : '',
        'desc': a.description,
        'seller': a.sellerNickname,
        'price': a.currentPrice,
        'currency': a.currency,
        'timeLabel': timeLabel,
        'isFavorite': false,
        'color': 0xFF3E7B52,
        'seed': a.id,
        'thumbnailUrl': (a.thumbnailUrl?.isNotEmpty == true)
            ? a.thumbnailUrl
            : (a.items.isNotEmpty ? a.items.first.bird.thumbnailUrl : null),
      };
    }).toList();
  }

  static List<Map<String, dynamic>> _toEndingSoonMaps(
    List<AuctionModel> auctions,
  ) {
    return auctions.map((a) {
      final ring = a.items.isNotEmpty ? a.items.first.bird.ringNumber : a.title;
      return {
        'id': a.id,
        'name': a.title.isNotEmpty ? a.title : ring,
        'seller': a.sellerNickname,
        'price': a.currentPrice,
        'currency': a.currency,
        'views': '0',
        'rating': '0.0',
        // Raw end time — HomeAuctionsSection's card ticks its own live
        // countdown from this instead of a pre-baked, build-time-only string.
        'endTime': a.endTime,
        'origin': ring,
        'note': a.description,
        'color': 0xFF3E7B52,
        'thumbnailUrl': (a.thumbnailUrl?.isNotEmpty == true)
            ? a.thumbnailUrl
            : (a.items.isNotEmpty ? a.items.first.bird.thumbnailUrl : null),
      };
    }).toList();
  }

  static List<Map<String, dynamic>> _toAnnouncementBannerMaps(
    List<AnnouncementModel> announcements,
  ) {
    const colors = [0xFF2B5876, 0xFF1A3A2A, 0xFF4E342E, 0xFF3E7B52];
    return announcements.asMap().entries.map((entry) {
      final index = entry.key;
      final announcement = entry.value;
      return {
        'label': announcement.title,
        'sub': announcement.subtitle.isNotEmpty
            ? announcement.subtitle
            : announcement.details,
        'imageUrl': announcement.imageUrl,
        'isVideo': announcement.isVideo,
        'color': colors[index % colors.length],
      };
    }).toList();
  }

  void _showSellerAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 16),
              // Header: placeholder (right) | title (center) | X button (left)
              Row(
                children: [
                  SizedBox(width: 40),
                  Expanded(
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context).whatDoYouWantToAdd,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.grey.shade600,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _AddOptionTile(
                icon: Icons.gavel_rounded,
                color: AppColors.primary,
                title: AppLocalizations.of(context).addAuctionBirds,
                subtitle: AppLocalizations.of(context).startAuctionForBirds,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (_) => sl<AuctionsBloc>(),
                        child: const AuctionTypeSelectPage(),
                      ),
                    ),
                  );
                  if (context.mounted) {
                    final authUser = authStateUser(
                      context.read<AuthBloc>().state,
                    );
                    context.read<HomeBloc>().add(
                      HomeRefreshRequested(
                        isSeller: authUser?.isSeller ?? false,
                      ),
                    );
                  }
                },
              ),
              SizedBox(height: 12),
              _AddOptionTile(
                icon: Icons.sell_rounded,
                color: AppColors.orange,
                title: AppLocalizations.of(context).addFixedPriceBirds,
                subtitle: AppLocalizations.of(context).directSaleFixedPrice,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (_) => sl<PigeonIdBloc>(),
                        child: PigeonIdFormPage(),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 12),
              _AddOptionTile(
                icon: Icons.shopping_bag_rounded,
                color: Color(0xFF7B1FA2),
                title: AppLocalizations.of(context).addProducts,
                subtitle: AppLocalizations.of(context).productsSubtitle,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SellerProductsPage()),
                  );
                },
              ),
              SizedBox(height: 12),
              _AddOptionTile(
                icon: Icons.workspace_premium_rounded,
                color: AppColors.orange,
                title: AppLocalizations.of(context).manageSubscriptions,
                subtitle: AppLocalizations.of(
                  context,
                ).subscribeToCreateAuctions,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PackagesPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) {
        if (curr is AuthInitial) return true;
        if (curr is AuthProfileSwitchFailure) return true;
        if (curr is AuthSuccess && prev is AuthSwitchingProfile) return true;
        if (prev is AuthSuccess &&
            curr is AuthSuccess &&
            prev.user.profileType != curr.user.profileType) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        if (state is AuthInitial) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => AccountTypePage()),
            (_) => false,
          );
          return;
        }
        if (state is AuthProfileSwitchFailure) {
          final failure = state;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<AuthBloc>().add(AuthProfileSwitchFailureAcknowledged());
          return;
        }
        final authUser = authStateUser(state);
        context.read<HomeBloc>().add(
          HomeRefreshRequested(isSeller: authUser?.isSeller ?? false),
        );
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, homeState) {
          final activeAuctions = _toActiveAuctionMaps(
            homeState.activeAuctions,
            context,
          );
          final myAuctions = _toActiveAuctionMaps(
            homeState.myAuctions,
            context,
          );
          final endingSoon = _toEndingSoonMaps(homeState.endingSoonAuctions);
          final announcementBanners = _toAnnouncementBannerMaps(
            homeState.announcements,
          );

          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              final authUser = authStateUser(authState);
              final isSeller = authUser?.isSeller ?? false;
              final isProfileSwitching = authState is AuthSwitchingProfile;
              final currentPointsBalance =
                  homeState.pointsBalance ??
                  homeState.sellerSummary?.pointsBalance ??
                  0;

              return BlocBuilder<ChatBadgeCubit, int>(
                builder: (context, chatUnread) => Scaffold(
                  key: _scaffoldKey,
                  backgroundColor: AppColors.pageBackground,
                  endDrawer: HomeDrawer(
                    authUser: authUser,
                    isSeller: isSeller,
                    unreadCount: homeState.unreadNotificationCount,
                    sellerNickname: homeState.sellerSummary?.nickname,
                    isPending: homeState.isProfilePending,
                  ),
                  body: PopupAdHost(
                    screen: 'home',
                    child: SafeArea(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Column(
                              children: [
                                HomeTopBar(
                                  avatarUrl: authUser?.avatarUrl,
                                  unreadCount:
                                      homeState.unreadNotificationCount +
                                      chatUnread,
                                  showCart: !isSeller,
                                  showNotifications: true,
                                  onNotificationsPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => NotificationsPage(),
                                    ),
                                  ),
                                  onCartPressed: () {
                                    final cartBloc = context.read<CartBloc>();
                                    // Cart is loaded on demand here rather than
                                    // eagerly at Home mount — this is the only
                                    // moment it's actually needed.
                                    if (cartBloc.state.status ==
                                        CartStatus.initial) {
                                      cartBloc.add(const CartStarted());
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BlocProvider.value(
                                          value: cartBloc,
                                          child: CartPage(),
                                        ),
                                      ),
                                    );
                                  },
                                  onMenuPressed: () => _scaffoldKey.currentState
                                      ?.openEndDrawer(),
                                  onAvatarTap: () async {
                                    final profileType =
                                        (authUser?.isSeller ?? false)
                                        ? 'Seller'
                                        : 'Customer';
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BlocProvider(
                                          create: (_) => sl<ProfileBloc>()
                                            ..add(ProfileStarted(profileType)),
                                          child: ProfilePage(
                                            unreadNotificationCount: homeState
                                                .unreadNotificationCount,
                                          ),
                                        ),
                                      ),
                                    );
                                    // Profile hosts the badges preview, which
                                    // can spend points (badge purchase) — the
                                    // Home FAB/balance would otherwise keep
                                    // showing the pre-purchase total. Only the
                                    // points/summary can have changed here, so
                                    // a scoped refresh avoids re-fetching all
                                    // 7+ other homepage sections.
                                    if (context.mounted) {
                                      context.read<HomeBloc>().add(
                                        HomePointsRefreshRequested(
                                          isSeller: isSeller,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                HomeAccountRow(
                                  isServiceProvider: isSeller,
                                  isProfileSwitching: isProfileSwitching,
                                  onToggle: (wantSeller) {
                                    if (isProfileSwitching ||
                                        authUser == null) {
                                      return;
                                    }
                                    if (wantSeller && authUser.isSeller) return;
                                    if (!wantSeller && authUser.isCustomer) {
                                      return;
                                    }
                                    if (wantSeller) {
                                      context.read<AuthBloc>().add(
                                        AuthBecomeSellerRequested(),
                                      );
                                    } else {
                                      context.read<AuthBloc>().add(
                                        const AuthSwitchProfileRequested(
                                          newProfile: 'Customer',
                                        ),
                                      );
                                    }
                                  },
                                ),
                                const WelcomeTapeBar(),
                                Expanded(
                                  child: RefreshIndicator(
                                    onRefresh: () async {
                                      context.read<HomeBloc>().add(
                                        HomeRefreshRequested(
                                          isSeller: isSeller,
                                        ),
                                      );
                                    },
                                    child: SingleChildScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (homeState.isProfilePending)
                                            PendingApprovalBanner(
                                              message: localizedText(
                                                ar: 'حسابك قيد مراجعة الإدارة حاليًا. يمكنك تسجيل الدخول ومشاهدة الرئيسية، لكن الإجراءات الأخرى (كالمزايدة أو إضافة عناصر) لن تكون متاحة إلا بعد التفعيل. يمكنك تقديم شكوى إذا استغرق الأمر وقتًا طويلًا.',
                                                en: 'Your account is pending admin approval. You can log in and browse Home, but other actions (bidding, listing items, etc.) unlock after activation. You can submit a complaint if this is taking too long.',
                                              ),
                                              actionLabel: localizedText(
                                                ar: 'تقديم شكوى',
                                                en: 'Submit a complaint',
                                              ),
                                              onActionPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AccountApprovalComplaintPage(),
                                                ),
                                              ),
                                            ),
                                          InviteCampaignSection(
                                            key: ValueKey(
                                              isSeller
                                                  ? 'invite-seller'
                                                  : 'invite-customer',
                                            ),
                                          ),
                                          if (!isSeller)
                                            CustomerHomeBody(
                                              homeState: homeState,
                                              activeAuctions: activeAuctions,
                                              endingSoon: endingSoon,
                                              announcementBanners:
                                                  announcementBanners,
                                              onAuctionStatusChanged: () =>
                                                  _scheduleAutoRefresh(context),
                                            ),
                                          if (isSeller)
                                            SellerHomeBody(
                                              homeState: homeState,
                                              myAuctions: myAuctions,
                                              announcementBanners:
                                                  announcementBanners,
                                              activeProfileId:
                                                  authUser?.profileId,
                                            ),
                                          const SizedBox(height: 90),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Add button pinned at bottom center (sellers only,
                          // hidden while pending — every add flow it opens
                          // would just 403 on submit until the account is
                          // activated).
                          if (isSeller && !homeState.isProfilePending)
                            Positioned(
                              bottom: 16,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: FloatingActionButton(
                                  heroTag: 'fab_add',
                                  onPressed: () => _showSellerAddSheet(context),
                                  backgroundColor: AppColors.primary,
                                  shape: CircleBorder(),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ),
                          // Lucky wheel floating icon — left side (hidden
                          // while pending — backend blocks non-activated
                          // profiles from spinning anyway).
                          if (!homeState.isProfilePending)
                            Positioned(
                              bottom: 88,
                              left: 16,
                              child: _WheelFloatingIcon(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        LuckyWheelPage(isSeller: isSeller),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  floatingActionButton: FloatingActionButton(
                    heroTag: 'fab_points',
                    onPressed: () async {
                      await PointsSystemModal.show(
                        context,
                        pointsBalance: currentPointsBalance,
                        isSeller: isSeller,
                      );
                      // The modal (and any badge/offer redemption drilled
                      // into from it) can spend points — refresh so the
                      // FAB/home balance reflects the new total once closed.
                      // Scoped to points/summary only — nothing else on
                      // Home can change from this modal.
                      if (context.mounted) {
                        context.read<HomeBloc>().add(
                          HomePointsRefreshRequested(isSeller: isSeller),
                        );
                      }
                    },
                    backgroundColor: AppColors.primary,
                    shape: CircleBorder(),
                    child: Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.orangeLight,
                      size: 28,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddOptionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddOptionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
        ),
        child: Row(
          children: [
            // Icon box — solid color, rightmost in RTL
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),
            SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 4),
            // Chevron — leftmost in RTL
            Icon(
              Icons.chevron_left_rounded,
              color: color.withValues(alpha: 0.6),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Lucky Wheel floating icon ─────────────────────────────────────────────────

class _WheelFloatingIcon extends StatefulWidget {
  final VoidCallback onTap;

  const _WheelFloatingIcon({required this.onTap});

  @override
  State<_WheelFloatingIcon> createState() => _WheelFloatingIconState();
}

class _WheelFloatingIconState extends State<_WheelFloatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 1.0,
      end: 1.12,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFF6366F1).withValues(alpha: 0.45),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(child: Text('🎡', style: TextStyle(fontSize: 24))),
        ),
      ),
    );
  }
}
