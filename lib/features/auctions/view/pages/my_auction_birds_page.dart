import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_bird_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import 'auction_bird_form_page.dart';

/// Seller-only screen listing every auction bird the seller has created.
/// Each bird can be edited or deleted — the backend enforces that once the
/// auction it's listed in has started, only the support team may change it,
/// so a locked bird simply surfaces that error via snackbar on attempt.
class MyAuctionBirdsPage extends StatelessWidget {
  const MyAuctionBirdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuctionsBloc>()..add(const AuctionBirdsRequested()),
      child: const _MyAuctionBirdsView(),
    );
  }
}

class _MyAuctionBirdsView extends StatelessWidget {
  const _MyAuctionBirdsView();

  Future<void> _editBird(BuildContext context, AuctionBirdModel bird) async {
    final bloc = context.read<AuctionsBloc>();
    final result = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(
        builder: (_) => AuctionBirdFormPage(initial: bird),
      ),
    );
    if (result != null) {
      bloc.add(AuctionBirdUpdateRequested(id: bird.id, data: result));
    }
  }

  void _confirmDelete(BuildContext context, AuctionBirdModel bird) {
    final bloc = context.read<AuctionsBloc>();
    final l = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteBirdTitle),
        content: Text(l.deleteBirdConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.back),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              bloc.add(AuctionBirdDeleteRequested(bird.id));
            },
            child: Text(
              l.delete,
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocListener<AuctionsBloc, AuctionsState>(
      listenWhen: (p, c) =>
          (p.isManagingBird && !c.isManagingBird) ||
          (c.birdManageError != null && c.birdManageError != p.birdManageError),
      listener: (context, state) {
        if (!state.isManagingBird && state.birdManageError == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.birdUpdatedSuccess),
              backgroundColor: AppColors.primary,
            ),
          );
        } else if (state.birdManageError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.birdManageError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(title: l.myAuctionBirds, showCartAction: false),
        body: BlocBuilder<AuctionsBloc, AuctionsState>(
          builder: (context, state) {
            if (state.auctionBirdsLoading && state.auctionBirds.isEmpty) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state.auctionBirds.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.emoji_nature_outlined,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l.noAuctionBirdsYet,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async =>
                  context.read<AuctionsBloc>().add(const AuctionBirdsRequested()),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.auctionBirds.length,
                itemBuilder: (context, i) {
                  final bird = state.auctionBirds[i];
                  return _BirdTile(
                    bird: bird,
                    onEdit: () => _editBird(context, bird),
                    onDelete: () => _confirmDelete(context, bird),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BirdTile extends StatelessWidget {
  const _BirdTile({
    required this.bird,
    required this.onEdit,
    required this.onDelete,
  });

  final AuctionBirdModel bird;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 64,
              height: 64,
              child: bird.thumbnailUrl != null
                  ? Image.network(
                      bird.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.emoji_nature_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.primaryLight,
                      child: const Icon(
                        Icons.emoji_nature_outlined,
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bird.name.isNotEmpty ? bird.name : bird.ringNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  bird.ringNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(l.edit),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red.shade400),
                    const SizedBox(width: 8),
                    Text(l.delete, style: TextStyle(color: Colors.red.shade400)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
