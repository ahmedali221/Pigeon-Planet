// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/widgets/seller_follow_button.dart';
import '../../../../core/widgets/shell_scaffold.dart';
import '../../../../features/auctions/model/auction_model.dart';
import '../../../../features/auctions/view/pages/auction_detail_page.dart';
import '../../../../features/auth/viewmodel/auth_bloc.dart';
import '../../../../features/cart/viewmodel/cart_bloc.dart';
import '../../../../features/chat/view/pages/chat_room_page.dart';
import '../../../../features/chat/viewmodel/chat_bloc.dart';
import '../../../../features/feed/model/feed_repository.dart';
import '../../../../features/feed/view/pages/seller_followers_page.dart';
import '../../../../features/feed/viewmodel/feed_bloc.dart';
import '../../../../features/market/model/product_model.dart';
import '../../../../features/market/view/pages/product_detail_page.dart';
import '../../../../features/market/viewmodel/market_bloc.dart';
import '../../../../features/rooms/viewmodel/room_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/seller_model.dart';

class BreederProfilePage extends StatelessWidget {
  final SellerModel seller;

  const BreederProfilePage({super.key, required this.seller});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RoomBloc>(
      create: (_) => sl<RoomBloc>()..add(RoomContentStarted(seller.id)),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: CustomScrollView(
          slivers: [
            // ── Hero app bar ──────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              leading: ShellBackButton(
                color: Colors.white,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              actions: [
                Builder(
                  builder: (context) {
                    final authState = context.read<AuthBloc>().state;
                    final isOwnRoom =
                        authState is AuthSuccess &&
                        authState.user.isSeller &&
                        authState.user.profileId == seller.id;

                    if (isOwnRoom) {
                      return PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert_rounded,
                          color: Colors.white,
                        ),
                        onSelected: (value) {
                          if (value == 'followers') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SellerFollowersPage(sellerId: seller.id),
                              ),
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'followers',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.people_alt_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  AppLocalizations.of(context).manageFollowers,
                                  style: TextStyle(color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }

                    return BlocBuilder<FeedBloc, FeedState>(
                      buildWhen: (p, c) =>
                          p.blockedProfileIds.contains(seller.id) !=
                          c.blockedProfileIds.contains(seller.id),
                      builder: (context, state) {
                        final isBlocked = state.blockedProfileIds.contains(
                          seller.id,
                        );
                        return PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: Colors.white,
                          ),
                          onSelected: (value) {
                            if (value == 'block') {
                              context.read<FeedBloc>().add(
                                FeedBlockRequested(seller.id),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).sellerBlockedSuccess,
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else if (value == 'unblock') {
                              context.read<FeedBloc>().add(
                                FeedUnblockRequested(seller.id),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).sellerUnblockedSuccess,
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: isBlocked ? 'unblock' : 'block',
                              child: Row(
                                children: [
                                  Icon(
                                    isBlocked
                                        ? Icons.lock_open_rounded
                                        : Icons.block_rounded,
                                    size: 18,
                                    color: isBlocked
                                        ? AppColors.primary
                                        : AppColors.error,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    isBlocked
                                        ? AppLocalizations.of(
                                            context,
                                          ).unblockSeller
                                        : AppLocalizations.of(
                                            context,
                                          ).blockSeller,
                                    style: TextStyle(
                                      color: isBlocked
                                          ? AppColors.primary
                                          : AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1B5E20), AppColors.primary],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -30,
                      left: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -20,
                      right: -20,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 44),
                          Container(
                            padding: EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: AppColors.primaryLight,
                              backgroundImage:
                                  (seller.avatarUrl != null &&
                                      seller.avatarUrl!.isNotEmpty)
                                  ? NetworkImage(seller.avatarUrl!)
                                        as ImageProvider
                                  : null,
                              onBackgroundImageError:
                                  (seller.avatarUrl != null &&
                                      seller.avatarUrl!.isNotEmpty)
                                  ? (_, _) {}
                                  : null,
                              child:
                                  (seller.avatarUrl == null ||
                                      seller.avatarUrl!.isEmpty)
                                  ? Text(
                                      seller.nickname.isNotEmpty
                                          ? seller.nickname[0].toUpperCase()
                                          : localizedText(ar: 'م', en: 'M'),
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            seller.nickname,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (seller.username.isNotEmpty) ...[
                            SizedBox(height: 2),
                            Text(
                              '@${seller.username}',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                          SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: Colors.white70,
                              ),
                              SizedBox(width: 3),
                              Text(
                                seller.country.isNotEmpty
                                    ? seller.country
                                    : AppLocalizations.of(context).unspecified,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Stats bar ───────────────────────────────────────────────
                  Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatCell(
                          value: seller.ratingsCount.toString(),
                          label: AppLocalizations.of(context).ratingLabel,
                          icon: Icons.star_rounded,
                          iconColor: Colors.amber,
                        ),
                        _divider(),
                        BlocBuilder<RoomBloc, RoomState>(
                          buildWhen: (p, c) =>
                              p.activeAuctions.length !=
                              c.activeAuctions.length,
                          builder: (context, state) => _StatCell(
                            value: state.activeAuctions.length.toString(),
                            label: AppLocalizations.of(context).activeAuction,
                            icon: Icons.gavel_rounded,
                            iconColor: AppColors.primary,
                          ),
                        ),
                        _divider(),
                        _StatCell(
                          value: seller.avgRating.toStringAsFixed(1),
                          label: AppLocalizations.of(context).averageRating,
                          icon: Icons.grade_rounded,
                          iconColor: Colors.orange,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12),

                  // ── Follow button ────────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _FollowButton(
                      sellerId: seller.id,
                      sellerName: seller.nickname,
                    ),
                  ),

                  SizedBox(height: 10),

                  // ── Chat button (customers only) ─────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _ChatButton(
                      sellerId: seller.id,
                      sellerNickname: seller.nickname,
                    ),
                  ),

                  SizedBox(height: 16),

                  // ── About section ────────────────────────────────────────────
                  _SectionCard(
                    title: AppLocalizations.of(context).aboutBreeder,
                    icon: Icons.info_outline_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          seller.description.isNotEmpty
                              ? seller.description
                              : (seller.country.isNotEmpty
                                    ? AppLocalizations.of(
                                        context,
                                      ).mrbyMhtrfMn(seller.country)
                                    : AppLocalizations.of(
                                        context,
                                      ).noAdditionalInfo),
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Tag(label: AppLocalizations.of(context).hmamZajl),
                            _Tag(label: AppLocalizations.of(context).mrbyMhtrf),
                            _Tag(label: AppLocalizations.of(context).auction5),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12),

                  // ── Room content: active auctions / products / fixed-price / other rooms ──
                  _RoomContentSection(seller: seller),

                  SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: AppColors.border);
}

// ── Follow button ─────────────────────────────────────────────────────────────
class _FollowButton extends StatelessWidget {
  final int sellerId;
  final String sellerName;
  const _FollowButton({required this.sellerId, required this.sellerName});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedBloc, FeedState>(
      buildWhen: (p, c) =>
          p.followedSellerIds.contains(sellerId) !=
              c.followedSellerIds.contains(sellerId) ||
          p.blockedProfileIds.contains(sellerId) !=
              c.blockedProfileIds.contains(sellerId),
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: SellerFollowButton(
            isFollowing: state.followedSellerIds.contains(sellerId),
            isBlocked: state.blockedProfileIds.contains(sellerId),
            sellerName: sellerName,
            size: SellerFollowButtonSize.full,
            onFollow: () =>
                context.read<FeedBloc>().add(FeedFollowRequested(sellerId)),
            onUnfollow: () =>
                context.read<FeedBloc>().add(FeedUnfollowRequested(sellerId)),
          ),
        );
      },
    );
  }
}

// ── Chat button ───────────────────────────────────────────────────────────────
class _ChatButton extends StatelessWidget {
  final int sellerId;
  final String sellerNickname;

  const _ChatButton({required this.sellerId, required this.sellerNickname});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final isSeller = authState is AuthSuccess && authState.user.isSeller;
    if (isSeller) return SizedBox.shrink();

    final isFollowing = context.select<FeedBloc, bool>(
      (bloc) => bloc.state.followedSellerIds.contains(sellerId),
    );

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: isFollowing
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (_) =>
                            sl<ChatBloc>()
                              ..add(ChatStarted(profileType: 'Customer')),
                        child: ChatRoomPage(
                          receiverProfileId: sellerId,
                          partnerNickname: sellerNickname,
                        ),
                      ),
                    ),
                  )
                : () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context).mustFollowFirst,
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
            icon: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 20,
              color: isFollowing ? AppColors.primary : AppColors.textHint,
            ),
            label: Text(
              AppLocalizations.of(context).contactSeller,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isFollowing ? AppColors.primary : AppColors.textHint,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: isFollowing
                  ? AppColors.primary
                  : AppColors.textHint,
              side: BorderSide(
                color: isFollowing ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        if (!isFollowing)
          Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              AppLocalizations.of(context).followSellerToContact,
              style: TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ),
      ],
    );
  }
}

// ── Stat cell ─────────────────────────────────────────────────────────────────
class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;

  const _StatCell({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

// ── Section card ──────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: 6),
                Icon(icon, size: 16, color: AppColors.primary),
                Spacer(),
                ?trailing,
              ],
            ),
            SizedBox(height: 4),
            Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Room content: whole section (tabs + body), owns the other-rooms fetch ──
class _RoomContentSection extends StatefulWidget {
  final SellerModel seller;
  const _RoomContentSection({required this.seller});

  @override
  State<_RoomContentSection> createState() => _RoomContentSectionState();
}

class _RoomContentSectionState extends State<_RoomContentSection> {
  late final Future<List<SellerModel>> _otherRoomsFuture;

  @override
  void initState() {
    super.initState();
    _otherRoomsFuture = sl<FeedRepository>()
        .getSellerRooms(widget.seller.userId)
        .then(
          (result) => result.fold(
            (_) => <SellerModel>[],
            (rooms) =>
                rooms.where((room) => room.id != widget.seller.id).toList(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SellerModel>>(
      future: _otherRoomsFuture,
      builder: (context, snapshot) {
        final otherRooms = snapshot.data ?? const <SellerModel>[];
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _RoomContentTabs(otherRoomsCount: otherRooms.length),
            ),
            SizedBox(height: 10),
            _RoomContentBody(otherRooms: otherRooms),
          ],
        );
      },
    );
  }
}

// ── Room content: category chips ────────────────────────────────────────────
class _RoomContentTabs extends StatelessWidget {
  final int otherRoomsCount;
  const _RoomContentTabs({required this.otherRoomsCount});

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (
        RoomContentTab.activeAuctions,
        AppLocalizations.of(context).activeAuctions,
      ),
      (RoomContentTab.products, AppLocalizations.of(context).products),
      (
        RoomContentTab.fixedPriceBirds,
        AppLocalizations.of(context).fixedPriceBirds,
      ),
      if (otherRoomsCount > 0)
        (RoomContentTab.otherRooms, AppLocalizations.of(context).otherRoomsTab),
    ];
    return BlocBuilder<RoomBloc, RoomState>(
      buildWhen: (p, c) => p.selectedTab != c.selectedTab,
      builder: (context, state) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: tabs
            .map(
              (tab) => _RoomTabChip(
                label: tab.$2,
                tab: tab.$1,
                selected: state.selectedTab == tab.$1,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _RoomTabChip extends StatelessWidget {
  final String label;
  final RoomContentTab tab;
  final bool selected;

  const _RoomTabChip({
    required this.label,
    required this.tab,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<RoomBloc>().add(RoomTabChanged(tab)),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ── Room content: body ───────────────────────────────────────────────────────
class _RoomContentBody extends StatelessWidget {
  final List<SellerModel> otherRooms;
  const _RoomContentBody({required this.otherRooms});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, state) {
        if (state.loading) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        switch (state.selectedTab) {
          case RoomContentTab.activeAuctions:
            if (state.activeAuctions.isEmpty) {
              return _EmptyRoomSection(
                message: AppLocalizations.of(context).noActiveAuctions,
              );
            }
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: state.activeAuctions
                    .map((auction) => _RoomAuctionTile(auction: auction))
                    .toList(),
              ),
            );
          case RoomContentTab.products:
            return _RoomProductGrid(
              products: state.products,
              emptyMessage: AppLocalizations.of(context).noProducts,
            );
          case RoomContentTab.fixedPriceBirds:
            return _RoomProductGrid(
              products: state.fixedPriceBirds,
              emptyMessage: AppLocalizations.of(context).noProducts,
            );
          case RoomContentTab.otherRooms:
            if (otherRooms.isEmpty) {
              return _EmptyRoomSection(
                message: localizedText(
                  ar: 'لا توجد غرف أخرى لهذا البائع',
                  en: 'No other rooms for this seller',
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: otherRooms
                    .map((room) => _OtherRoomTile(room: room))
                    .toList(),
              ),
            );
        }
      },
    );
  }
}

class _EmptyRoomSection extends StatelessWidget {
  final String message;
  const _EmptyRoomSection({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(fontSize: 13, color: AppColors.textHint),
        ),
      ),
    );
  }
}

// ── Active-auction tile ───────────────────────────────────────────────────────
class _RoomAuctionTile extends StatelessWidget {
  final AuctionModel auction;
  const _RoomAuctionTile({required this.auction});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AuctionDetailPage(auctionId: auction.id),
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  if (auction.currentPrice != null)
                    DualPriceText(
                      auction.currentPrice!,
                      auction.currency,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  // Silent auctions mask current_price, but the starting
                  // price stays public (same value shown on the detail page).
                  else if (auction.items.isNotEmpty)
                    Row(
                      children: [
                        Text(
                          '${AppLocalizations.of(context).startingPriceLabel}: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Flexible(
                          child: DualPriceText(
                            auction.items.first.startingPrice,
                            auction.currency,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      AppLocalizations.of(context).silentPriceHiddenLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 64,
                height: 64,
                child:
                    auction.thumbnailUrl != null &&
                        auction.thumbnailUrl!.isNotEmpty
                    ? Image.network(
                        auction.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _auctionFallbackIcon(),
                      )
                    : _auctionFallbackIcon(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _auctionFallbackIcon() => Container(
    color: AppColors.primaryLight,
    child: Icon(Icons.flutter_dash, color: AppColors.primary, size: 28),
  );
}

// ── Product / fixed-price-bird grid ─────────────────────────────────────────
class _RoomProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final String emptyMessage;
  const _RoomProductGrid({required this.products, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return _EmptyRoomSection(message: emptyMessage);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, i) => _RoomProductTile(product: products[i]),
      ),
    );
  }
}

class _RoomProductTile extends StatelessWidget {
  final ProductModel product;
  const _RoomProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final cartBloc = context.read<CartBloc>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MultiBlocProvider(
              providers: [
                BlocProvider<MarketBloc>(
                  create: (_) =>
                      sl<MarketBloc>()..add(MarketProductOpened(product)),
                ),
                BlocProvider<CartBloc>.value(value: cartBloc),
              ],
              child: ProductDetailPage(),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
                child: SizedBox(
                  height: constraints.maxWidth * 0.72,
                  width: double.infinity,
                  child: product.thumbnailUrl != null
                      ? Image.network(
                          product.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackIcon(),
                        )
                      : _fallbackIcon(),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: Text(
                product.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: product.price > 0
                  ? DualPriceText(
                      product.price,
                      product.currency,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : Text(
                      '—',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon() => Container(
    color: AppColors.primaryLight,
    child: Icon(
      Icons.image_not_supported_outlined,
      color: AppColors.primary,
      size: 30,
    ),
  );
}

// ── Tag chip ──────────────────────────────────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Other-room tile (shown under the "Other rooms" tab) ─────────────────────
class _OtherRoomTile extends StatelessWidget {
  final SellerModel room;
  const _OtherRoomTile({required this.room});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BreederProfilePage(seller: room)),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryLight,
              backgroundImage:
                  (room.avatarUrl != null && room.avatarUrl!.isNotEmpty)
                  ? NetworkImage(room.avatarUrl!)
                  : null,
              onBackgroundImageError:
                  (room.avatarUrl != null && room.avatarUrl!.isNotEmpty)
                  ? (_, _) {}
                  : null,
              child: (room.avatarUrl == null || room.avatarUrl!.isEmpty)
                  ? Icon(Icons.storefront_outlined, color: AppColors.primary)
                  : null,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 13, color: Colors.amber),
                      SizedBox(width: 2),
                      Text(
                        room.avgRating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textHint,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
