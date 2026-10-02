import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/network/auction_item_socket_service.dart';
import '../../../../../core/widgets/seller_follow_button.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../chat/view/pages/chat_room_page.dart';
import '../../../chat/viewmodel/chat_bloc.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../../model/auction_comment_model.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/auctions_repository.dart';
import '../../model/auction_model.dart';

/// Discussion thread scoped to a single [AuctionItemModel] — every comment
/// posted here is tied to that item only, not the whole auction.
class AuctionChatSection extends StatefulWidget {
  final AuctionModel auction;
  final int itemId;
  final AuctionItemSocketService socketService;

  const AuctionChatSection({
    super.key,
    required this.auction,
    required this.itemId,
    required this.socketService,
  });

  @override
  State<AuctionChatSection> createState() => _AuctionChatSectionState();
}

class _AuctionChatSectionState extends State<AuctionChatSection>
    with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _composerFocusNode = FocusNode();
  final _composerKey = GlobalKey();
  final List<AuctionCommentModel> _comments = [];
  bool _loadingComments = false;
  bool _submittingComment = false;
  String? _commentError;
  int? _deletingCommentId;
  AuctionCommentModel? _replyingTo;
  StreamSubscription<Map<String, dynamic>>? _socketSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadComments();
    _socketSub = widget.socketService.messages.listen(_onSocketMessage);
  }

  @override
  void didUpdateWidget(covariant AuctionChatSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemId != widget.itemId) {
      _comments.clear();
      _replyingTo = null;
      _loadComments();
    }
  }

  void _onSocketMessage(Map<String, dynamic> message) {
    if (message['type'] != 'auction.comment') return;
    final commentJson = message['comment'];
    if (commentJson is! Map<String, dynamic>) return;
    final comment = AuctionCommentModel.fromJson(commentJson);
    if (_comments.any((c) => c.id == comment.id)) return;
    setState(() => _comments.add(comment));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _socketSub?.cancel();
    _composerFocusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;

    final view = View.of(context);
    if (view.viewInsets.bottom <= 0 || !_composerFocusNode.hasFocus) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final composerContext = _composerKey.currentContext;
      if (!mounted || !_composerFocusNode.hasFocus || composerContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        composerContext,
        alignment: 0.5,
        duration: Duration.zero,
      );
    });
  }

  bool get _isCustomer {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) return authState.user.isCustomer;
    if (authState is AuthSwitchingProfile) return authState.user.isCustomer;
    if (authState is AuthProfileSwitchFailure) return authState.user.isCustomer;
    return false;
  }

  bool get _isSeller {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) return authState.user.isSeller;
    if (authState is AuthSwitchingProfile) return authState.user.isSeller;
    if (authState is AuthProfileSwitchFailure) return authState.user.isSeller;
    return false;
  }

  bool get _canComment {
    final isClosed =
        widget.auction.isEnded ||
        widget.auction.status == 'cancelled' ||
        widget.auction.status == 'closed';
    return !isClosed;
  }

  Future<void> _loadComments() async {
    setState(() {
      _loadingComments = true;
      _commentError = null;
    });
    final result = await sl<AuctionsRepository>().getItemComments(
      widget.itemId,
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _loadingComments = false;
        _commentError = failure.message;
      }),
      (comments) => setState(() {
        _loadingComments = false;
        _comments
          ..clear()
          ..addAll(comments);
      }),
    );
  }

  Future<void> _addComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final replyTarget = _replyingTo;
    setState(() {
      _submittingComment = true;
      _commentError = null;
    });
    final result = await sl<AuctionsRepository>().postItemComment(
      widget.itemId,
      text,
      parentId: replyTarget?.id,
    );
    if (!mounted) return;
    await result.fold(
      (failure) async => setState(() {
        _submittingComment = false;
        _commentError = failure.message;
      }),
      (comment) async {
        _controller.clear();
        setState(() {
          _submittingComment = false;
          _replyingTo = null;
          // The socket broadcast for this same comment can arrive before
          // this HTTP response does (its `is_mine` is always false — the
          // broadcast has no per-viewer request context — so it renders
          // under the sender's nickname/type instead of "You"). Replace
          // that placeholder instead of appending a second tile for it.
          final idx = _comments.indexWhere((c) => c.id == comment.id);
          if (idx != -1) {
            _comments[idx] = comment;
          } else {
            _comments.add(comment);
          }
        });
      },
    );
  }

  void _startReply(AuctionCommentModel comment) {
    setState(() => _replyingTo = comment);
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  Future<void> _confirmDeleteComment(AuctionCommentModel comment) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deleteCommentTitle),
        content: Text(l.deleteCommentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.back),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l.delete,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _deleteComment(comment);
  }

  Future<void> _deleteComment(AuctionCommentModel comment) async {
    setState(() => _deletingCommentId = comment.id);
    final result = await sl<AuctionsRepository>().deleteItemComment(comment.id);
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _deletingCommentId = null;
        _commentError = failure.message;
      }),
      (_) => setState(() {
        _deletingCommentId = null;
        _comments.removeWhere((c) => c.id == comment.id);
        if (_replyingTo?.id == comment.id) _replyingTo = null;
      }),
    );
  }

  void _openChat(int sellerId, String sellerNickname) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) =>
              sl<ChatBloc>()..add(const ChatStarted(profileType: 'Customer')),
          child: ChatRoomPage(
            receiverProfileId: sellerId,
            partnerNickname: sellerNickname,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sellerId = widget.auction.sellerId;
    final canContactSeller =
        sellerId != null && !widget.auction.isOwner && _isCustomer;

    final auctionClosed = !_canComment;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.forum_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).discussion,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (auctionClosed)
                      Text(
                        AppLocalizations.of(context).auctionClosedLabel,
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (widget.auction.isOwner)
                _SmallPill(label: AppLocalizations.of(context).ownerPill),
            ],
          ),
          const SizedBox(height: 14),
          if (canContactSeller)
            BlocBuilder<FeedBloc, FeedState>(
              buildWhen: (p, c) =>
                  p.followedSellerIds.contains(sellerId) !=
                      c.followedSellerIds.contains(sellerId) ||
                  p.blockedProfileIds.contains(sellerId) !=
                      c.blockedProfileIds.contains(sellerId),
              builder: (context, feedState) {
                final isFollowing = feedState.followedSellerIds.contains(
                  sellerId,
                );
                final isBlocked = feedState.blockedProfileIds.contains(
                  sellerId,
                );
                return _SellerContactRow(
                  isFollowing: isFollowing,
                  isBlocked: isBlocked,
                  sellerName: widget.auction.sellerNickname,
                  onFollow: () => context.read<FeedBloc>().add(
                    FeedFollowRequested(sellerId),
                  ),
                  onUnfollow: () => context.read<FeedBloc>().add(
                    FeedUnfollowRequested(sellerId),
                  ),
                  onMessage: isFollowing && !isBlocked
                      ? () => _openChat(
                          sellerId,
                          widget.auction.sellerNickname.isNotEmpty
                              ? widget.auction.sellerNickname
                              : 'Seller',
                        )
                      : null,
                );
              },
            ),
          if (canContactSeller) const SizedBox(height: 12),
          if (!_canComment)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outlined, color: AppColors.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).auctionClosedComments,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_isCustomer || _isSeller) ...[
            if (_replyingTo != null) ...[
              _ReplyBanner(comment: _replyingTo!, onCancel: _cancelReply),
              const SizedBox(height: 8),
            ],
            Row(
              key: _composerKey,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _composerFocusNode,
                    scrollPadding: const EdgeInsets.only(bottom: 120),
                    enabled: _canComment,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context).writeComment,
                      filled: true,
                      fillColor: _canComment
                          ? AppColors.pageBackground
                          : AppColors.border.withValues(alpha: 0.2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.3),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 46,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: (!_canComment || _submittingComment)
                        ? null
                        : _addComment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.border.withValues(
                        alpha: 0.4,
                      ),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submittingComment
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (_commentError != null) ...[
            Text(
              _commentError!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
            const SizedBox(height: 8),
          ],
          if (_loadingComments)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (_comments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                AppLocalizations.of(context).noCommentsYet,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            )
          else
            ..._comments.map(
              (comment) => _CommentTile(
                comment: comment,
                canDelete: comment.isMine || widget.auction.isOwner,
                isDeleting: _deletingCommentId == comment.id,
                onDelete: () => _confirmDeleteComment(comment),
                onReply: _canComment && (_isCustomer || _isSeller)
                    ? () => _startReply(comment)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _SellerContactRow extends StatelessWidget {
  final bool isFollowing;
  final bool isBlocked;
  final String sellerName;
  final VoidCallback onFollow;
  final VoidCallback onUnfollow;
  final VoidCallback? onMessage;

  const _SellerContactRow({
    required this.isFollowing,
    required this.isBlocked,
    required this.sellerName,
    required this.onFollow,
    required this.onUnfollow,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 42,
              child: SellerFollowButton(
                isFollowing: isFollowing,
                isBlocked: isBlocked,
                sellerName: sellerName,
                onFollow: onFollow,
                onUnfollow: onUnfollow,
                size: SellerFollowButtonSize.full,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                onPressed: onMessage,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  isFollowing ? l.messageSeller : l.followFirst,
                  overflow: TextOverflow.ellipsis,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: onMessage != null
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.4),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.4,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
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

class _CommentTile extends StatelessWidget {
  final AuctionCommentModel comment;
  final bool canDelete;
  final bool isDeleting;
  final VoidCallback onDelete;
  final VoidCallback? onReply;

  const _CommentTile({
    required this.comment,
    required this.canDelete,
    required this.isDeleting,
    required this.onDelete,
    this.onReply,
  });

  static final _avatarColors = [
    AppColors.primary,
    AppColors.orange,
    AppColors.blue,
    AppColors.purple,
  ];

  Color get _avatarColor {
    if (comment.isAnnouncement) return AppColors.orange;
    final code = comment.senderNickname.isEmpty
        ? comment.senderType.hashCode
        : comment.senderNickname.hashCode;
    return _avatarColors[(code.abs()) % _avatarColors.length];
  }

  String get _initial {
    return comment.senderNickname.isNotEmpty
        ? comment.senderNickname[0].toUpperCase()
        : 'U';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: comment.isAnnouncement
            ? AppColors.orange.withValues(alpha: 0.06)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: comment.isAnnouncement
              ? AppColors.orange.withValues(alpha: 0.3)
              : AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _avatarColor,
                child: Text(
                  _initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            comment.isMine
                                ? l.youLabel
                                : (comment.senderNickname.isNotEmpty
                                      ? comment.senderNickname
                                      : comment.senderType),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (comment.isAnnouncement) ...[
                          const SizedBox(width: 6),
                          _SmallPill(label: l.officialAnnouncement),
                        ],
                      ],
                    ),
                    Text(
                      _formatTime(comment.createdAt, l),
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (canDelete)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: isDeleting
                      ? const Padding(
                          padding: EdgeInsets.all(6),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.error,
                          ),
                        )
                      : IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppColors.textHint,
                          ),
                          tooltip: l.delete,
                          onPressed: onDelete,
                        ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (comment.parent != null) ...[
            _QuotePreview(parent: comment.parent!),
            const SizedBox(height: 6),
          ],
          Text(
            comment.body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (onReply != null) ...[
            const SizedBox(height: 6),
            InkWell(
              onTap: onReply,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.reply_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l.replyAction,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime dt, AppLocalizations l) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inDays > 0) return l.daysAgo(diff.inDays);
    if (diff.inHours > 0) return l.hoursAgo(diff.inHours);
    if (diff.inMinutes > 0) return l.minutesAgo(diff.inMinutes);
    return l.now;
  }
}

/// Quoted snippet of the comment being replied to, shown inside the reply
/// tile itself so the thread stays readable without a separate detail view.
class _QuotePreview extends StatelessWidget {
  final AuctionCommentParentModel parent;

  const _QuotePreview({required this.parent});

  @override
  Widget build(BuildContext context) {
    final name = parent.senderNickname.isNotEmpty
        ? parent.senderNickname
        : parent.senderType;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(8),
        border: BorderDirectional(
          start: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.6),
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            parent.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner shown above the comment input while composing a reply — names the
/// target and lets the user back out before sending.
class _ReplyBanner extends StatelessWidget {
  final AuctionCommentModel comment;
  final VoidCallback onCancel;

  const _ReplyBanner({required this.comment, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = comment.isMine
        ? l.youLabel
        : (comment.senderNickname.isNotEmpty
              ? comment.senderNickname
              : comment.senderType);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(10),
        border: BorderDirectional(
          start: const BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.replyingTo(name),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  comment.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.close, size: 16, color: AppColors.textHint),
            tooltip: l.cancelReply,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _SmallPill extends StatelessWidget {
  final String label;

  const _SmallPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
