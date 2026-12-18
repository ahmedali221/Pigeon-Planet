import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/services/permission_service.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../complaints/view/pages/complaints_page.dart';
import '../../../payments/view/pages/payments_page.dart';
import '../../../pedigrees/view/pages/pedigrees_page.dart';
import '../../../feed/view/pages/following_page.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../../../home/model/datasources/points_remote_datasource.dart';
import '../../../loyalty/view/pages/seller_badges_page.dart';
import '../../../loyalty/view/widgets/badge_icon.dart';
import '../../../promotions/view/pages/cashback_history_page.dart';
import '../../../promotions/view/pages/promotions_offers_page.dart';
import '../../model/profile_model.dart';
import '../../viewmodel/profile_bloc.dart';
import 'edit_profile_page.dart';
import '../../../notifications/view/pages/notifications_page.dart';
import '../../../ratings/view/widgets/ratings_section.dart';

import '../../../../l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  final int unreadNotificationCount;
  const ProfilePage({super.key, this.unreadNotificationCount = 0});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (prev, curr) =>
          curr.status == ProfileStatus.deleted ||
          curr.status == ProfileStatus.photoUpdated ||
          (curr.status == ProfileStatus.error &&
              (prev.status == ProfileStatus.deleting ||
                  prev.status == ProfileStatus.photoUploading)),
      listener: (context, state) {
        if (state.status == ProfileStatus.deleted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).profileDeletedSuccess),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (state.status == ProfileStatus.photoUpdated) {
          final newUrl = state.profile?.avatarUrl;
          if (newUrl != null && newUrl.isNotEmpty) {
            NetworkImage(newUrl).evict();
            context.read<AuthBloc>().add(AuthAvatarUpdated(newUrl));
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText188),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (state.status == ProfileStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    AppLocalizations.of(context).errorOccurred,
              ),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.status == ProfileStatus.loading ||
            state.status == ProfileStatus.initial) {
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == ProfileStatus.error && state.profile == null) {
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: PPWAppBar(title: AppLocalizations.of(context).profile),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 48),
                  SizedBox(height: 12),
                  Text(
                    state.errorMessage ?? AppLocalizations.of(context).loading8,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<ProfileBloc>().add(
                      ProfileStarted(state.profile?.type ?? 'Customer'),
                    ),
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            ),
          );
        }
        final profile = state.profile!;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          body: CustomScrollView(
            slivers: [
              _ProfileHeader(),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _GreenAvatarHeader(
                      profile: profile,
                      isUploading: state.status == ProfileStatus.photoUploading,
                      onEditPhoto: () async {
                        final granted =
                            await PermissionService.ensureGalleryPermission(
                              context,
                            );
                        if (!granted || !context.mounted) return;
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );
                        if (picked == null || !context.mounted) return;
                        context.read<ProfileBloc>().add(
                          ProfilePhotoUpdateRequested(
                            profileId: profile.id,
                            profileType: profile.type,
                            filePath: picked.path,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: _GreenAvatarHeader.avatarRadius + 20),
                    _ProfileNameSection(profile: profile),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 16),
                          _RatingStatsCard(profile: profile),
                          SizedBox(height: 16),
                          if (profile.isSeller) ...[
                            _ListingStatsCard(profile: profile),
                            SizedBox(height: 16),
                            _ActiveBirdsBreakdownCard(profile: profile),
                            SizedBox(height: 16),
                          ],
                          _InfoCard(profile: profile),
                          SizedBox(height: 16),
                          _ProfileRatingsListCard(profile: profile),
                          // Ratings buyers leave on the seller's products
                          // land on the product, not the seller profile, so
                          // without this the seller never saw them.
                          if (profile.isSeller) ...[
                            SizedBox(height: 16),
                            _ProfileRatingsListCard(
                              profile: profile,
                              productsOnly: true,
                            ),
                          ],
                          SizedBox(height: 16),
                          if (!profile.isSeller &&
                              ((profile.levelDiscountPercent ?? 0) > 0 ||
                                  (profile.levelCashbackPercent ?? 0) > 0)) ...[
                            _BenefitsCard(profile: profile),
                            SizedBox(height: 16),
                          ],
                          _NotificationsNavTile(
                            unreadCount: unreadNotificationCount,
                          ),
                          SizedBox(height: 12),
                          _PaymentsNavTile(),
                          SizedBox(height: 12),
                          _ComplaintsNavTile(),
                          SizedBox(height: 12),
                          _BadgesPreviewCard(),
                          SizedBox(height: 12),
                          if (!profile.isSeller) ...[
                            _CashbackHistoryNavTile(),
                            SizedBox(height: 12),
                            _PromotionsOffersNavTile(),
                            SizedBox(height: 12),
                            _FollowingNavTile(),
                            SizedBox(height: 12),
                          ],
                          _PedigreesNavTile(),
                          SizedBox(height: 12),
                          _EditButton(profile: profile),
                          SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      title: Text(
        AppLocalizations.of(context).profile,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _GreenAvatarHeader extends StatefulWidget {
  final ProfileModel profile;
  final VoidCallback? onEditPhoto;
  final bool isUploading;
  const _GreenAvatarHeader({
    required this.profile,
    this.onEditPhoto,
    this.isUploading = false,
  });

  static const double barHeight = 130;
  static const double avatarRadius = 70;

  @override
  State<_GreenAvatarHeader> createState() => _GreenAvatarHeaderState();
}

class _GreenAvatarHeaderState extends State<_GreenAvatarHeader> {
  late Future<List<BadgeAwardModel>> _badgesFuture;

  static const double barHeight = _GreenAvatarHeader.barHeight;
  static const double avatarRadius = _GreenAvatarHeader.avatarRadius;

  // Badges orbit the full circumference of the avatar, evenly spaced.
  static const int _maxRingBadges = 8;
  static const double _ringIconSize = 30;

  @override
  void initState() {
    super.initState();
    _badgesFuture = sl<PointsRemoteDataSource>().fetchMyBadges();
  }

  List<Widget> _badgeRing(List<BadgeAwardModel> badges) {
    if (badges.isEmpty) return const [];
    final shown = badges.take(_maxRingBadges).toList();
    final count = shown.length;
    return List.generate(count, (i) {
      final angleDeg = count == 1 ? 270.0 : 360 * i / count;
      final angleRad = angleDeg * math.pi / 180;
      final cx = avatarRadius + avatarRadius * math.cos(angleRad);
      final cy = avatarRadius + avatarRadius * math.sin(angleRad);
      final badge = shown[i];
      return Positioned(
        left: cx - _ringIconSize / 2,
        top: cy - _ringIconSize / 2,
        child: Container(
          width: _ringIconSize,
          height: _ringIconSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: BadgeIcon(
            badgeType: badge.badgeType,
            iconUrl: badge.iconUrl,
            eligibleProfileType: badge.eligibleProfileType,
            size: _ringIconSize,
            color: AppColors.primary,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = widget.profile;
    final onEditPhoto = widget.onEditPhoto;
    final isUploading = widget.isUploading;
    final avatarUrl = profile.avatarUrl?.trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

    return SizedBox(
      height: barHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Green gradient bar — fills the full SizedBox height
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1B5E20), AppColors.primary],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
            ),
          ),
          // "تعديل الصورة" — bottom-start of green bar
          Positioned(
            bottom: 14,
            left: 16,
            child: GestureDetector(
              onTap: onEditPhoto,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    l.migratedText193,
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          // Avatar — center aligned at the bottom edge of the green bar,
          // extending below it (clipBehavior: Clip.none lets it overflow)
          Positioned(
            bottom: -avatarRadius,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      width: avatarRadius * 2,
                      height: avatarRadius * 2,
                      child: hasAvatar
                          ? Image.network(
                              avatarUrl,
                              key: ValueKey(avatarUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: Colors.white.withValues(alpha: 0.2),
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 74,
                                ),
                              ),
                            )
                          : Container(
                              color: Colors.white.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 74,
                              ),
                            ),
                    ),
                  ),
                ),
                // Uploading overlay — shown directly on the photo while a
                // new one is being saved (the only edit trigger is now the
                // "تعديل الصورة" text button above the avatar)
                if (isUploading)
                  Positioned.fill(
                    child: ClipOval(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                // Earned-badge ring — small badge avatars orbiting the
                // full circumference of the profile picture
                // The profile tab stays mounted when the user flips between
                // their customer/seller accounts, so refetch for the new one.
                BlocListener<AuthBloc, AuthState>(
                  listenWhen: (prev, curr) =>
                      prev is AuthSwitchingProfile && curr is AuthSuccess,
                  listener: (_, _) => setState(
                    () => _badgesFuture =
                        sl<PointsRemoteDataSource>().fetchMyBadges(),
                  ),
                  child: FutureBuilder<List<BadgeAwardModel>>(
                    future: _badgesFuture,
                    builder: (context, snapshot) => SizedBox(
                      width: avatarRadius * 2,
                      height: avatarRadius * 2,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: _badgeRing(snapshot.data ?? const []),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileNameSection extends StatelessWidget {
  final ProfileModel profile;
  const _ProfileNameSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final avg = profile.avgRating ?? 0.0;
    final ratingCount = profile.ratingsCount ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          Text(
            profile.displayName,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if ((profile.username ?? '').isNotEmpty) ...[
            SizedBox(height: 4),
            Text(
              '@${profile.username}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
          if (profile.isSeller && avg > 0) ...[
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  avg.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: 6),
                ...List.generate(5, (i) {
                  final filled = i < avg.floor();
                  final half = !filled && i < avg;
                  return Icon(
                    half
                        ? Icons.star_half_rounded
                        : (filled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded),
                    color: Colors.amber,
                    size: 17,
                  );
                }),
                SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context).reviewsCount(ratingCount),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StatusChip(
                label: profile.isActive
                    ? AppLocalizations.of(context).statusActive
                    : AppLocalizations.of(context).inactive,
                icon: profile.isActive
                    ? Icons.flash_on_rounded
                    : Icons.flash_off_rounded,
                color: profile.isActive ? Colors.green : Colors.grey,
              ),
              SizedBox(width: 10),
              _StatusChip(
                label: profile.isValid
                    ? AppLocalizations.of(context).salh
                    : AppLocalizations.of(context).ghyrSalh,
                icon: profile.isValid
                    ? Icons.verified_rounded
                    : Icons.cancel_outlined,
                color: profile.isValid ? Colors.blue : Colors.red,
              ),
            ],
          ),
          if ((profile.address ?? '').isNotEmpty) ...[
            SizedBox(height: 10),
            Text(
              profile.address!,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _StatusChip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final ProfileModel profile;
  const _InfoCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if ((profile.username ?? '').isNotEmpty) ...[
            _InfoRow(
              icon: Icons.alternate_email_rounded,
              label: AppLocalizations.of(context).username,
              value: profile.username!,
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if ((profile.phoneNumber ?? '').isNotEmpty) ...[
            _InfoRow(
              icon: Icons.phone_outlined,
              label: AppLocalizations.of(context).phoneNumber,
              value: profile.phoneNumber!,
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if ((profile.loftName ?? '').isNotEmpty) ...[
            _InfoRow(
              icon: Icons.home_work_outlined,
              label: AppLocalizations.of(context).sellerLoftNameLabel,
              value: profile.loftName!,
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if (!profile.isSeller) ...[
            _InfoRow(
              icon: Icons.account_balance_wallet_outlined,
              label: AppLocalizations.of(context).rsydAlkashbak,
              value: context.dualPriceString(
                profile.cashbackBalance ?? 0.0,
                profile.currency,
              ),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          _InfoRow(
            icon: Icons.flag_outlined,
            label: AppLocalizations.of(context).country,
            value: profile.countryName,
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          _InfoRow(
            icon: Icons.currency_exchange_outlined,
            label: AppLocalizations.of(context).alamla2,
            value: profile.currency,
          ),
          if (profile.created != null) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: AppLocalizations.of(context).no19,
              value:
                  '${profile.created!.year}-${profile.created!.month.toString().padLeft(2, '0')}-${profile.created!.day.toString().padLeft(2, '0')}',
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          Spacer(),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingStatsCard extends StatelessWidget {
  final ProfileModel profile;
  const _RatingStatsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final avg = profile.avgRating ?? 0.0;
    final count = profile.ratingsCount ?? 0;
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber, size: 26),
                  SizedBox(height: 8),
                  Text(
                    avg.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    l.averageRating,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: Column(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                  SizedBox(height: 8),
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    l.ratingsCount,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRatingsListCard extends StatelessWidget {
  final ProfileModel profile;

  /// Ratings on every product this seller owns instead of on the profile.
  final bool productsOnly;
  const _ProfileRatingsListCard({
    required this.profile,
    this.productsOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // Read-only here — canRate stays false since this is always the
      // logged-in user's own profile, and rating yourself makes no sense.
      // The seller-rates-buyer action lives on the order/auction detail
      // page instead, scoped to a specific completed transaction.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            productsOnly
                ? AppLocalizations.of(context).myProductsRatingsTitle
                : AppLocalizations.of(context).myRatingsTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          RatingsSection(
            targetType: productsOnly
                ? RatingTargetType.sellerProducts
                : profile.isSeller
                    ? RatingTargetType.seller
                    : RatingTargetType.customer,
            targetId: profile.id,
            canComment: false,
          ),
        ],
      ),
    );
  }
}

class _ListingStatsCard extends StatelessWidget {
  final ProfileModel profile;
  const _ListingStatsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _ListingStatColumn(
                icon: Icons.gavel_rounded,
                value: profile.activeAuctionsCount,
                label: AppLocalizations.of(context).activeAuctions,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: _ListingStatColumn(
                icon: Icons.storefront_outlined,
                value: profile.activeProductsCount,
                label: AppLocalizations.of(context).activeProductsStatLabel,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: _ListingStatColumn(
                icon: Icons.emoji_nature_outlined,
                value: profile.activeBirdsCount,
                label: AppLocalizations.of(context).activeBirdsStatLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingStatColumn extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  const _ListingStatColumn({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 26),
        SizedBox(height: 8),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ActiveBirdsBreakdownCard extends StatelessWidget {
  final ProfileModel profile;
  const _ActiveBirdsBreakdownCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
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
                AppLocalizations.of(context).activeBirdsBreakdownTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.emoji_nature_outlined,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
          SizedBox(height: 4),
          Divider(height: 20),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _ListingStatColumn(
                    icon: Icons.emoji_nature_outlined,
                    value: profile.activeBirdsCount,
                    label: AppLocalizations.of(context).totalBirdsStatLabel,
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1),
                Expanded(
                  child: _ListingStatColumn(
                    icon: Icons.storefront_outlined,
                    value: profile.activeMarketBirdsCount,
                    label: AppLocalizations.of(context).marketBirdsStatLabel,
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1),
                Expanded(
                  child: _ListingStatColumn(
                    icon: Icons.gavel_rounded,
                    value: profile.activeAuctionBirdsCount,
                    label: AppLocalizations.of(context).auctionBirdsStatLabel,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  final ProfileModel profile;
  const _BenefitsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final discount = profile.levelDiscountPercent ?? 0;
    final cashback = profile.levelCashbackPercent ?? 0;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (discount > 0)
            Expanded(
              child: _BenefitChip(
                label: AppLocalizations.of(context).khsmAlmstwa,
                value: '$discount%',
                color: AppColors.blue,
                icon: Icons.local_offer_outlined,
              ),
            ),
          if (discount > 0 && cashback > 0) SizedBox(width: 12),
          if (cashback > 0)
            Expanded(
              child: _BenefitChip(
                label: AppLocalizations.of(context).kashBakAlmstwa,
                value: '$cashback%',
                color: AppColors.primary,
                icon: Icons.account_balance_wallet_outlined,
              ),
            ),
        ],
      ),
    );
  }
}

class _BenefitChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _BenefitChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NotificationsNavTile extends StatelessWidget {
  final int unreadCount;
  const _NotificationsNavTile({this.unreadCount = 0});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NotificationsPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.orange,
                    size: 20,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                AppLocalizations.of(context).notifications,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentsNavTile extends StatelessWidget {
  const _PaymentsNavTile();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PaymentsPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.payment_rounded,
                color: AppColors.blue,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                AppLocalizations.of(context).paymentRequests,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplaintsNavTile extends StatelessWidget {
  const _ComplaintsNavTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ComplaintsPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.report_problem_outlined,
                color: AppColors.orange,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                l.complaints,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgesPreviewCard extends StatefulWidget {
  const _BadgesPreviewCard();

  @override
  State<_BadgesPreviewCard> createState() => _BadgesPreviewCardState();
}

class _BadgesPreviewCardState extends State<_BadgesPreviewCard> {
  late Future<List<BadgeAwardModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = sl<PointsRemoteDataSource>().fetchMyBadges();
  }

  void _reload() =>
      setState(() => _future = sl<PointsRemoteDataSource>().fetchMyBadges());

  @override
  Widget build(BuildContext context) {
    // The profile tab stays mounted when the user flips between their
    // customer/seller accounts, so refetch badges for the newly active one.
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          prev is AuthSwitchingProfile && curr is AuthSuccess,
      listener: (_, _) => _reload(),
      child: _buildCard(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<BadgeAwardModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _shell(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            ),
          );
        }
        final badges = snapshot.data ?? [];
        // A purchase made on the badges page changes what this card shows.
        void openBadges() => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BadgesPage()),
        ).then((_) {
          if (mounted) _reload();
        });
        return _shell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: openBadges,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.military_tech_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.myBadgesSection,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (badges.isNotEmpty) ...[
                      Text(
                        '${badges.length}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 6),
                    ],
                    Icon(
                      Icons.arrow_back_ios_rounded,
                      color: AppColors.textSecondary,
                      size: 14,
                    ),
                  ],
                ),
              ),
              if (badges.isEmpty) ...[
                SizedBox(height: 10),
                Text(
                  l10n.noBadgesYet,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ] else ...[
                SizedBox(height: 12),
                SizedBox(
                  height: 66,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: badges.length,
                    separatorBuilder: (context, index) => SizedBox(width: 14),
                    itemBuilder: (context, i) {
                      final badge = badges[i];
                      return SizedBox(
                        width: 52,
                        child: Column(
                          children: [
                            BadgeIcon(
                              badgeType: badge.badgeType,
                              iconUrl: badge.iconUrl,
                              eligibleProfileType: badge.eligibleProfileType,
                              size: 44,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 4),
                            Text(
                              badge.name.isEmpty ? badge.badgeType : badge.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _shell({required Widget child}) => Container(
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
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: child,
  );
}

class _PedigreesNavTile extends StatelessWidget {
  const _PedigreesNavTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PedigreesPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.purpleLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.description_rounded,
                color: AppColors.purple,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                l.shhadatAlnsb,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowingNavTile extends StatelessWidget {
  const _FollowingNavTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<FeedBloc>()..add(FeedStarted()),
            child: FollowingPage(),
          ),
        ),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                l.following,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _PromotionsOffersNavTile extends StatelessWidget {
  const _PromotionsOffersNavTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PromotionsOffersPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_offer_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                l.alarwdWaltkhfydat,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _CashbackHistoryNavTile extends StatelessWidget {
  const _CashbackHistoryNavTile();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CashbackHistoryPage()),
      ),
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                l.cashbackHistoryTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final ProfileModel profile;
  const _EditButton({required this.profile});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          final updated = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<ProfileBloc>(),
                child: EditProfilePage(),
              ),
            ),
          );
          if (updated == true && context.mounted) {
            final profileType =
                context.read<ProfileBloc>().state.profile?.type ?? 'Customer';
            context.read<ProfileBloc>().add(ProfileStarted(profileType));
          }
        },
        icon: Icon(Icons.edit_outlined, size: 18),
        label: Text(AppLocalizations.of(context).editProfile),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
