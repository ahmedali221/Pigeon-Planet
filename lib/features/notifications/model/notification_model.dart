import 'package:pigeon_planet/core/locale/localized_text.dart';
enum NotificationType {
  chatMessageReceived,
  paymentRequestCreated,
  paymentRequestApproved,
  paymentRequestRejected,
  orderItemApproved,
  orderItemRejected,
  auctionWon,
  auctionOutbid,
  complaintCreated,
  complaintStatusUpdated,
  cashbackEarned,
  badgeAwarded,
  packageExpiringSoon,
  manualManagerNotification,
  auctionBidPlaced,
  orderItemPendingSeller,
  orderItemAutoCancelled,
  agentRequestApproved,
  agentRequestRejected,
  auctionEnded,
  depositProofSubmitted,
  depositProofApproved,
  depositProofRejected,
  auctionWinCancelled,
  auctionAwardedSecondBidder,
  auctionReopened,
  depositForfeited,
  entryDepositSubmitted,
  entryDepositApproved,
  entryDepositRejected,
  sellerPackageRequestApproved,
  sellerPackageRequestRejected,
  subscriptionRequestApproved,
  subscriptionRequestRejected,
  clockPaymentRequestApproved,
  clockPaymentRequestRejected,
  accountApproved,
  accountSuspended,
  accountRestored,
  balanceAdjusted,
  loftAdditionRequested,
  loftAdditionApproved,
  loftAdditionRejected,
  unknown,
}

class NotificationActorProfile {
  final int id;
  final String type;
  final String? nickname;

  const NotificationActorProfile({
    required this.id,
    required this.type,
    this.nickname,
  });

  factory NotificationActorProfile.fromJson(Map<String, dynamic> json) {
    return NotificationActorProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? '',
      nickname: json['nickname'] as String?,
    );
  }
}

class NotificationModel {
  final int id;
  final String notificationType;
  final String title;
  final String body;
  final bool isRead;
  final DateTime created;
  final Map<String, dynamic> metadata;
  final NotificationActorProfile? actorProfile;
  final String? objectType;
  final int? objectId;
  final String? targetUrl;

  const NotificationModel({
    required this.id,
    required this.notificationType,
    required this.title,
    required this.body,
    required this.isRead,
    required this.created,
    this.metadata = const {},
    this.actorProfile,
    this.objectType,
    this.objectId,
    this.targetUrl,
  });

  NotificationType get type {
    switch (notificationType) {
      case 'chat_message_received':
        return NotificationType.chatMessageReceived;
      case 'payment_request_created':
        return NotificationType.paymentRequestCreated;
      case 'payment_request_approved':
        return NotificationType.paymentRequestApproved;
      case 'payment_request_rejected':
        return NotificationType.paymentRequestRejected;
      case 'order_item_approved':
        return NotificationType.orderItemApproved;
      case 'order_item_rejected':
        return NotificationType.orderItemRejected;
      case 'auction_won':
        return NotificationType.auctionWon;
      case 'auction_outbid':
        return NotificationType.auctionOutbid;
      case 'complaint_created':
        return NotificationType.complaintCreated;
      case 'complaint_status_updated':
        return NotificationType.complaintStatusUpdated;
      case 'cashback_earned':
        return NotificationType.cashbackEarned;
      case 'badge_awarded':
        return NotificationType.badgeAwarded;
      case 'package_expiring_soon':
        return NotificationType.packageExpiringSoon;
      case 'manual_manager_notification':
        return NotificationType.manualManagerNotification;
      case 'auction_bid_placed':
        return NotificationType.auctionBidPlaced;
      case 'order_item_pending_seller':
        return NotificationType.orderItemPendingSeller;
      case 'order_item_auto_cancelled':
        return NotificationType.orderItemAutoCancelled;
      case 'agent_request_approved':
        return NotificationType.agentRequestApproved;
      case 'agent_request_rejected':
        return NotificationType.agentRequestRejected;
      case 'auction_ended':
        return NotificationType.auctionEnded;
      case 'deposit_proof_submitted':
        return NotificationType.depositProofSubmitted;
      case 'deposit_proof_approved':
        return NotificationType.depositProofApproved;
      case 'deposit_proof_rejected':
        return NotificationType.depositProofRejected;
      case 'auction_win_cancelled':
        return NotificationType.auctionWinCancelled;
      case 'auction_awarded_second_bidder':
        return NotificationType.auctionAwardedSecondBidder;
      case 'auction_reopened':
        return NotificationType.auctionReopened;
      case 'deposit_forfeited':
        return NotificationType.depositForfeited;
      case 'entry_deposit_submitted':
        return NotificationType.entryDepositSubmitted;
      case 'entry_deposit_approved':
        return NotificationType.entryDepositApproved;
      case 'entry_deposit_rejected':
        return NotificationType.entryDepositRejected;
      case 'seller_package_request_approved':
        return NotificationType.sellerPackageRequestApproved;
      case 'seller_package_request_rejected':
        return NotificationType.sellerPackageRequestRejected;
      case 'subscription_request_approved':
        return NotificationType.subscriptionRequestApproved;
      case 'subscription_request_rejected':
        return NotificationType.subscriptionRequestRejected;
      case 'clock_payment_request_approved':
        return NotificationType.clockPaymentRequestApproved;
      case 'clock_payment_request_rejected':
        return NotificationType.clockPaymentRequestRejected;
      case 'account_approved':
        return NotificationType.accountApproved;
      case 'account_suspended':
        return NotificationType.accountSuspended;
      case 'account_restored':
        return NotificationType.accountRestored;
      case 'balance_adjusted':
        return NotificationType.balanceAdjusted;
      case 'loft_addition_requested':
        return NotificationType.loftAdditionRequested;
      case 'loft_addition_approved':
        return NotificationType.loftAdditionApproved;
      case 'loft_addition_rejected':
        return NotificationType.loftAdditionRejected;
      default:
        return NotificationType.unknown;
    }
  }

  String get timeAgo {
    final now = DateTime.now().toUtc();
    var secs = now.difference(created.toUtc()).inSeconds;
    if (secs < 0) secs = 0;
    if (secs < 60) return localizedText(ar: 'الآن', en: 'now');
    if (secs < 3600) {
      final m = secs ~/ 60;
      return m == 1 ? localizedText(ar: 'منذ دقيقة', en: '1 minute ago') : 'منذ $m دقيقة';
    }
    if (secs < 86400) {
      final h = secs ~/ 3600;
      return h == 1 ? localizedText(ar: 'منذ ساعة', en: 'An hour ago') : 'منذ $h ساعة';
    }
    final d = secs ~/ 86400;
    return d == 1 ? localizedText(ar: 'منذ يوم', en: '1 day ago') : 'منذ $d يوم';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final readAt = json['read_at'];
    final createdRaw = json['created'] as String?;
    final actorJson = json['actor_profile'] as Map<String, dynamic>?;
    return NotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      notificationType: json['notification_type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: (json['body'] as String?)?.isNotEmpty == true
          ? json['body'] as String
          : '',
      isRead: json['is_read'] as bool? ?? (readAt != null),
      created: createdRaw != null
          ? DateTime.tryParse(createdRaw) ?? DateTime.now()
          : DateTime.now(),
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      actorProfile: actorJson != null
          ? NotificationActorProfile.fromJson(actorJson)
          : null,
      objectType: json['object_type'] as String?,
      objectId: (json['object_id'] as num?)?.toInt(),
      targetUrl: json['target_url'] as String?,
    );
  }

  NotificationModel markRead() => NotificationModel(
        id: id,
        notificationType: notificationType,
        title: title,
        body: body,
        isRead: true,
        created: created,
        metadata: metadata,
        actorProfile: actorProfile,
        objectType: objectType,
        objectId: objectId,
        targetUrl: targetUrl,
      );
}
