import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/seller_follower_model.dart';
import '../../viewmodel/seller_followers_bloc.dart';

class SellerFollowersPage extends StatelessWidget {
  final int sellerId;

  const SellerFollowersPage({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SellerFollowersBloc>(
      create: (_) =>
          sl<SellerFollowersBloc>()..add(SellerFollowersRequested(sellerId)),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: AppLocalizations.of(context).manageFollowers,
          showCartAction: false,
        ),
        body: BlocConsumer<SellerFollowersBloc, SellerFollowersState>(
          listenWhen: (p, c) => p.actionError != c.actionError,
          listener: (context, state) {
            if (state.actionError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.actionError!),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == SellerFollowersStatus.loading ||
                state.status == SellerFollowersStatus.initial) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state.status == SellerFollowersStatus.error) {
              return Center(
                child: Text(
                  state.errorMessage ??
                      AppLocalizations.of(context).errorOccurred,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }

            if (state.followers.isEmpty) {
              return Center(
                child: Text(
                  AppLocalizations.of(context).noFollowersYet,
                  style: TextStyle(fontSize: 14, color: AppColors.textHint),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.followers.length,
              itemBuilder: (context, i) => _FollowerTile(
                sellerId: sellerId,
                follower: state.followers[i],
                isRemoving: state.removingFollowerIds.contains(
                  state.followers[i].followerId,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FollowerTile extends StatelessWidget {
  final int sellerId;
  final SellerFollowerModel follower;
  final bool isRemoving;

  const _FollowerTile({
    required this.sellerId,
    required this.follower,
    required this.isRemoving,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            backgroundImage:
                (follower.avatarUrl != null && follower.avatarUrl!.isNotEmpty)
                ? NetworkImage(follower.avatarUrl!)
                : null,
            onBackgroundImageError:
                (follower.avatarUrl != null && follower.avatarUrl!.isNotEmpty)
                ? (_, _) {}
                : null,
            child: (follower.avatarUrl == null || follower.avatarUrl!.isEmpty)
                ? Icon(Icons.person_outline_rounded, color: AppColors.primary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  follower.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (follower.country.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    follower.country,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          isRemoving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  tooltip: AppLocalizations.of(context).removeFollower,
                  icon: Icon(
                    Icons.person_remove_outlined,
                    color: AppColors.error,
                  ),
                  onPressed: () => _confirmRemove(context),
                ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context) {
    final bloc = context.read<SellerFollowersBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).removeFollower),
        content: Text(
          AppLocalizations.of(context).removeFollowerConfirm(follower.username),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              bloc.add(
                SellerFollowerRemoveRequested(
                  sellerId: sellerId,
                  followerId: follower.followerId,
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context).remove,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
