import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../model/comment_model.dart';
import '../../model/rating_model.dart';
import '../../model/ratings_repository.dart';
import '../../viewmodel/ratings_bloc.dart';

import '../../../../l10n/app_localizations.dart';
/// What is being rated. [sellerProducts] is the read-only aggregate of every
/// rating left on any product a seller owns (the seller's own view).
enum RatingTargetType { asset, seller, customer, sellerProducts }

/// Target-specific wording so the rater always knows WHO/WHAT they rate —
/// a seller rating a buyer must never read it as rating their own product.
extension _RatingTargetLabels on RatingTargetType {
  String rateTitle(AppLocalizations l) => switch (this) {
        RatingTargetType.asset ||
        RatingTargetType.sellerProducts =>
          l.rateProductTitle,
        RatingTargetType.seller => l.rateSellerTitle,
        RatingTargetType.customer => l.rateBuyerTitle,
      };

  String commentTitle(AppLocalizations l) => switch (this) {
        RatingTargetType.asset ||
        RatingTargetType.sellerProducts =>
          l.commentOnProductTitle,
        RatingTargetType.seller => l.commentOnSellerTitle,
        RatingTargetType.customer => l.commentOnBuyerTitle,
      };
}

/// Opens the "rate this buyer" sheet for a seller, standalone — used from a
/// specific completed-transaction page (order item / finished auction),
/// not embedded inside a [RatingsSection]. Owns its own success/error
/// feedback since there's no parent section listening for it here.
void showCustomerRatingSheet(BuildContext context, {required int customerId}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => RatingsBloc(repository: sl<RatingsRepository>()),
      child: BlocListener<RatingsBloc, RatingsState>(
        listenWhen: (p, c) =>
            (c.submitSuccess && !p.submitSuccess) ||
            (c.submitError != null && c.submitError != p.submitError),
        listener: (sheetContext, state) {
          if (state.submitSuccess) {
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(sheetContext).showSnackBar(
              SnackBar(
                content:
                    Text(AppLocalizations.of(sheetContext).ratingSubmittedSuccess),
                backgroundColor: AppColors.success,
              ),
            );
          } else if (state.submitError != null) {
            ScaffoldMessenger.of(sheetContext).showSnackBar(
              SnackBar(
                content: Text(state.submitError!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: _RatingBottomSheet(
          targetType: RatingTargetType.customer,
          targetId: customerId,
        ),
      ),
    ),
  );
}

class RatingsSection extends StatelessWidget {
  final RatingTargetType targetType;
  final int targetId;

  /// Guards the "Rate" button. Pass true only for the profile type allowed
  /// to rate this target: customer profiles for [RatingTargetType.asset]/
  /// [RatingTargetType.seller], seller profiles for
  /// [RatingTargetType.customer] (the reverse "rate the buyer" direction).
  final bool canRate;

  /// Shows the "Comment" button. Forced off for
  /// [RatingTargetType.sellerProducts] (no single target to comment on).
  final bool canComment;

  const RatingsSection({
    super.key,
    required this.targetType,
    required this.targetId,
    this.canRate = false,
    this.canComment = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = RatingsBloc(repository: sl<RatingsRepository>());
        switch (targetType) {
          case RatingTargetType.asset:
            bloc.add(AssetRatingsLoadRequested(targetId));
          case RatingTargetType.seller:
            bloc.add(SellerRatingsLoadRequested(targetId));
          case RatingTargetType.customer:
            bloc.add(CustomerRatingsLoadRequested(targetId));
          case RatingTargetType.sellerProducts:
            bloc.add(SellerProductRatingsLoadRequested(targetId));
        }
        return bloc;
      },
      child: _RatingsSectionBody(
        targetType: targetType,
        targetId: targetId,
        canRate: canRate && targetType != RatingTargetType.sellerProducts,
        canComment:
            canComment && targetType != RatingTargetType.sellerProducts,
      ),
    );
  }
}

class _RatingsSectionBody extends StatelessWidget {
  final RatingTargetType targetType;
  final int targetId;
  final bool canRate;
  final bool canComment;

  const _RatingsSectionBody({
    required this.targetType,
    required this.targetId,
    required this.canRate,
    required this.canComment,
  });

  void _showRatingSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<RatingsBloc>(),
        child: _RatingBottomSheet(
          targetType: targetType,
          targetId: targetId,
        ),
      ),
    );
  }

  void _showCommentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<RatingsBloc>(),
        child: _CommentBottomSheet(
          targetType: targetType,
          targetId: targetId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentProfileId = authStateUser(context.watch<AuthBloc>().state)?.profileId;
    // Only asset/seller comments have a live, reachable "own comment"
    // delete path right now — a customer can delete their own comment on
    // an asset or a seller profile. A seller deleting a comment they left
    // on a customer's profile has no entry point yet (that flow still
    // needs its own page), so it's left out here.
    final canDeleteOwnComment =
        targetType == RatingTargetType.asset || targetType == RatingTargetType.seller;

    void deleteComment(CommentModel comment) {
      final bloc = context.read<RatingsBloc>();
      showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppLocalizations.of(context).deleteCommentConfirmTitle),
          content: Text(AppLocalizations.of(context).deleteCommentConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(AppLocalizations.of(context).delete),
            ),
          ],
        ),
      ).then((confirmed) {
        if (confirmed != true) return;
        switch (targetType) {
          case RatingTargetType.asset:
            bloc.add(AssetCommentDeleteRequested(comment.id));
          case RatingTargetType.seller:
            bloc.add(SellerCommentDeleteRequested(comment.id));
          case RatingTargetType.customer:
          case RatingTargetType.sellerProducts:
            break;
        }
      });
    }

    return BlocConsumer<RatingsBloc, RatingsState>(
      listenWhen: (p, c) =>
          (c.submitSuccess && !p.submitSuccess) ||
          (c.submitError != null && c.submitError != p.submitError) ||
          (c.deleteError != null && c.deleteError != p.deleteError),
      listener: (context, state) {
        if (state.submitSuccess) {
          if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).ratingSubmittedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.submitError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.submitError!),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state.deleteError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.deleteError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              avgStars: state.avgStars,
              ratingsCount: state.ratings.length,
              canRate: canRate,
              canComment: canComment,
              rateLabel: targetType.rateTitle(AppLocalizations.of(context)),
              onRate: () => _showRatingSheet(context),
              onComment: () => _showCommentSheet(context),
            ),
            if (state.loading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (state.ratings.isNotEmpty) ...[
                _SubHeading(AppLocalizations.of(context).reviews),
                ...state.ratings.map((r) => _RatingTile(
                      rating: r,
                      showAssetTitle:
                          targetType == RatingTargetType.sellerProducts,
                    )),
              ],
              if (state.comments.isNotEmpty) ...[
                _SubHeading(AppLocalizations.of(context).altalyqat),
                ...state.comments.map((c) => _CommentTile(
                      comment: c,
                      showAssetTitle:
                          targetType == RatingTargetType.sellerProducts,
                      canDelete: canDeleteOwnComment &&
                          currentProfileId != null &&
                          c.ownerId == currentProfileId,
                      deleting: state.deletingCommentId == c.id,
                      onDelete: () => deleteComment(c),
                    )),
              ],
              if (state.hasMore)
                _LoadMoreButton(
                  loading: state.loadingMore,
                  onTap: () {
                    switch (targetType) {
                      case RatingTargetType.asset:
                        context
                            .read<RatingsBloc>()
                            .add(AssetRatingsLoadMoreRequested(targetId));
                      case RatingTargetType.seller:
                        context
                            .read<RatingsBloc>()
                            .add(SellerRatingsLoadMoreRequested(targetId));
                      case RatingTargetType.customer:
                        context
                            .read<RatingsBloc>()
                            .add(CustomerRatingsLoadMoreRequested(targetId));
                      case RatingTargetType.sellerProducts:
                        context
                            .read<RatingsBloc>()
                            .add(SellerProductRatingsLoadMoreRequested(targetId));
                    }
                  },
                ),
              if (state.ratings.isEmpty && state.comments.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    AppLocalizations.of(context).migratedText203,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;

  const _LoadMoreButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: loading ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(color: AppColors.primary),
          visualDensity: VisualDensity.compact,
        ),
        child: loading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text('Ø¹Ø±Ø¶ Ø§Ù„Ù…Ø²ÙŠØ¯'),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final double avgStars;
  final int ratingsCount;
  final bool canRate;
  final bool canComment;
  final String rateLabel;
  final VoidCallback onRate;
  final VoidCallback onComment;

  const _SectionHeader({
    required this.avgStars,
    required this.ratingsCount,
    required this.canRate,
    required this.canComment,
    required this.rateLabel,
    required this.onRate,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.star_rounded, color: Colors.amber, size: 20),
          SizedBox(width: 4),
          Text(
            avgStars > 0 ? avgStars.toStringAsFixed(1) : '—',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.textPrimary),
          ),
          if (ratingsCount > 0) ...[
            SizedBox(width: 4),
            Text(
              '($ratingsCount)',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
          Spacer(),
          if (canRate)
            TextButton.icon(
              onPressed: onRate,
              icon: Icon(Icons.star_outline, size: 16),
              label: Text(rateLabel),
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact),
            ),
          if (canComment)
            TextButton.icon(
              onPressed: onComment,
              icon: Icon(Icons.chat_bubble_outline, size: 16),
              label: Text(AppLocalizations.of(context).commentLabel),
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact),
            ),
        ],
      ),
    );
  }
}

class _SubHeading extends StatelessWidget {
  final String text;
  const _SubHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: AppColors.textSecondary),
      ),
    );
  }
}

class _RatingTile extends StatelessWidget {
  final RatingModel rating;

  /// Names the product each rating is on — used in the seller's aggregate
  /// "ratings on my products" list.
  final bool showAssetTitle;
  const _RatingTile({required this.rating, this.showAssetTitle = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.person, size: 18, color: AppColors.primary),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      rating.ownerNickname,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppColors.textPrimary),
                    ),
                    SizedBox(width: 8),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < rating.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 13,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
                if (showAssetTitle && (rating.assetTitle ?? '').isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    AppLocalizations.of(context).ratingOnProduct(rating.assetTitle!),
                    style: TextStyle(fontSize: 12, color: AppColors.primary),
                  ),
                ],
                if (rating.commentText != null && rating.commentText!.isNotEmpty) ...[
                  SizedBox(height: 3),
                  Text(
                    rating.commentText!,
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final CommentModel comment;
  final bool canDelete;
  final bool deleting;
  final bool showAssetTitle;
  final VoidCallback onDelete;

  const _CommentTile({
    required this.comment,
    this.showAssetTitle = false,
    this.canDelete = false,
    this.deleting = false,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.inputBg,
            child: Icon(Icons.person, size: 18, color: AppColors.textSecondary),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.ownerNickname,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.textPrimary),
                ),
                if (showAssetTitle && (comment.assetTitle ?? '').isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    AppLocalizations.of(context).ratingOnProduct(comment.assetTitle!),
                    style: TextStyle(fontSize: 12, color: AppColors.primary),
                  ),
                ],
                SizedBox(height: 3),
                Text(
                  comment.text,
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (canDelete)
            deleting
                ? Padding(
                    padding: EdgeInsets.all(8),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    onPressed: onDelete,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                  ),
        ],
      ),
    );
  }
}

// ── Bottom sheets ────────────────────────────────────────────────────────────

class _RatingBottomSheet extends StatefulWidget {
  final RatingTargetType targetType;
  final int targetId;

  const _RatingBottomSheet({required this.targetType, required this.targetId});

  @override
  State<_RatingBottomSheet> createState() => _RatingBottomSheetState();
}

class _RatingBottomSheetState extends State<_RatingBottomSheet> {
  int _stars = 0;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_stars == 0) return;
    final commentText =
        _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim();
    switch (widget.targetType) {
      case RatingTargetType.asset:
        context.read<RatingsBloc>().add(AssetRatingSubmitted(
              assetId: widget.targetId,
              stars: _stars,
              commentText: commentText,
            ));
      case RatingTargetType.seller:
        context.read<RatingsBloc>().add(SellerRatingSubmitted(
              sellerId: widget.targetId,
              stars: _stars,
              commentText: commentText,
            ));
      case RatingTargetType.customer:
        context.read<RatingsBloc>().add(CustomerRatingSubmitted(
              customerId: widget.targetId,
              stars: _stars,
              commentText: commentText,
            ));
      case RatingTargetType.sellerProducts:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.targetType.rateTitle(AppLocalizations.of(context)),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              return GestureDetector(
                onTap: () => setState(() => _stars = i + 1),
                child: Icon(
                  i < _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 36,
                  color: Colors.amber,
                ),
              );
            }),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).addCommentHint,
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          SizedBox(height: 16),
          BlocBuilder<RatingsBloc, RatingsState>(
            buildWhen: (p, c) => p.submitting != c.submitting,
            builder: (context, state) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_stars == 0 || state.submitting)
                      ? null
                      : () => _submit(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: state.submitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(AppLocalizations.of(context).submitRatingBtn),
                ),
              );
            },
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _CommentBottomSheet extends StatefulWidget {
  final RatingTargetType targetType;
  final int targetId;

  const _CommentBottomSheet({required this.targetType, required this.targetId});

  @override
  State<_CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<_CommentBottomSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    switch (widget.targetType) {
      case RatingTargetType.asset:
        context.read<RatingsBloc>().add(
              AssetCommentSubmitted(assetId: widget.targetId, text: text),
            );
      case RatingTargetType.seller:
        context.read<RatingsBloc>().add(
              SellerCommentSubmitted(sellerId: widget.targetId, text: text),
            );
      case RatingTargetType.customer:
        context.read<RatingsBloc>().add(
              CustomerCommentSubmitted(customerId: widget.targetId, text: text),
            );
      case RatingTargetType.sellerProducts:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.targetType.commentTitle(AppLocalizations.of(context)),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).writeYourComment,
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          SizedBox(height: 16),
          BlocBuilder<RatingsBloc, RatingsState>(
            buildWhen: (p, c) => p.submitting != c.submitting,
            builder: (context, state) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: state.submitting ? null : () => _submit(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: state.submitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(AppLocalizations.of(context).submitCommentBtn),
                ),
              );
            },
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
