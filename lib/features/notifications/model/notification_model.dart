enum NotificationType {
  chatMessageReceived,
  paymentRequestCreated,
  paymentRequestSubmitted,
  paymentRequestApproved,
  paymentRequestRejected,
  paymentAwaitingHandoff,
  dealCompletedRatingAvailable,
  ratingReceived,
  orderItemApproved,
  orderItemRejected,
  auctionWon,
  auctionOutbid,
  auctionBidderChallenge,
  complaintCreated,
  complaintStatusUpdated,
  cashbackEarned,
  badgeAwarded,
  badgePurchaseRequestSubmitted,
  badgePurchaseRequestRejected,
  pointPurchaseRequestSubmitted,
  pointPurchaseRequestApproved,
  pointPurchaseRequestRejected,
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
  accountPendingApproval,
  sellerPackageRequestSubmitted,
  sellerPackageRequestApproved,
  sellerPackageRequestRejected,
  subscriptionRequestSubmitted,
  subscriptionRequestApproved,
  subscriptionRequestRejected,
  subscriptionExpiringSoon,
  clockPaymentRequestApproved,
  clockPaymentRequestRejected,
  accountApproved,
  accountSuspended,
  accountRestored,
  balanceAdjusted,
  loftAdditionRequested,
  loftAdditionApproved,
  loftAdditionRejected,
  supportMessageReceived,
  auctionRaffleWon,
  auctionRaffleDrawn,
  auctionRaffleLost,
  auctionRivalBid,
  auctionSilentBidUpdate,
  auctionSilentLost,
  auctionSilentReserveNotMet,
  auctionSilentReserveNotMetSeller,
  welcomePrizeGranted,
  pedigreeBirdAddedByManager,
  pedigreeBirdUpdatedByManager,
  pedigreeBirdDeletedByManager,
  pedigreeTemplateAccessGranted,
  pedigreeTemplateAccessRevoked,
  subscriptionTemplatesUpdated,
  sellerFollowed,
  adRequestCreated,
  adRequestStatusUpdated,
  adRequestMessageReceived,
  birdEditRequestApproved,
  birdEditRequestRejected,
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
      case 'payment_request_submitted':
        return NotificationType.paymentRequestSubmitted;
      case 'payment_request_approved':
        return NotificationType.paymentRequestApproved;
      case 'payment_request_rejected':
        return NotificationType.paymentRequestRejected;
      case 'payment_awaiting_handoff':
        return NotificationType.paymentAwaitingHandoff;
      case 'deal_completed_rating_available':
        return NotificationType.dealCompletedRatingAvailable;
      case 'rating_received':
        return NotificationType.ratingReceived;
      case 'order_item_approved':
        return NotificationType.orderItemApproved;
      case 'order_item_rejected':
        return NotificationType.orderItemRejected;
      case 'auction_won':
        return NotificationType.auctionWon;
      case 'auction_outbid':
        return NotificationType.auctionOutbid;
      case 'auction_bidder_challenge':
        return NotificationType.auctionBidderChallenge;
      case 'complaint_created':
        return NotificationType.complaintCreated;
      case 'complaint_status_updated':
        return NotificationType.complaintStatusUpdated;
      case 'ad_request_created':
        return NotificationType.adRequestCreated;
      case 'ad_request_status_updated':
        return NotificationType.adRequestStatusUpdated;
      case 'ad_request_message_received':
        return NotificationType.adRequestMessageReceived;
      case 'cashback_earned':
        return NotificationType.cashbackEarned;
      case 'badge_awarded':
        return NotificationType.badgeAwarded;
      case 'badge_purchase_request_submitted':
        return NotificationType.badgePurchaseRequestSubmitted;
      case 'badge_purchase_request_rejected':
        return NotificationType.badgePurchaseRequestRejected;
      case 'point_purchase_request_submitted':
        return NotificationType.pointPurchaseRequestSubmitted;
      case 'point_purchase_request_approved':
        return NotificationType.pointPurchaseRequestApproved;
      case 'point_purchase_request_rejected':
        return NotificationType.pointPurchaseRequestRejected;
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
      case 'account_pending_approval':
        return NotificationType.accountPendingApproval;
      case 'seller_package_request_submitted':
        return NotificationType.sellerPackageRequestSubmitted;
      case 'seller_package_request_approved':
        return NotificationType.sellerPackageRequestApproved;
      case 'seller_package_request_rejected':
        return NotificationType.sellerPackageRequestRejected;
      case 'subscription_request_submitted':
        return NotificationType.subscriptionRequestSubmitted;
      case 'subscription_request_approved':
        return NotificationType.subscriptionRequestApproved;
      case 'subscription_request_rejected':
        return NotificationType.subscriptionRequestRejected;
      case 'subscription_expiring_soon':
        return NotificationType.subscriptionExpiringSoon;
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
      case 'support_message_received':
        return NotificationType.supportMessageReceived;
      case 'auction_raffle_won':
        return NotificationType.auctionRaffleWon;
      case 'auction_raffle_drawn':
        return NotificationType.auctionRaffleDrawn;
      case 'auction_raffle_lost':
        return NotificationType.auctionRaffleLost;
      case 'auction_rival_bid':
        return NotificationType.auctionRivalBid;
      case 'auction_silent_bid_update':
        return NotificationType.auctionSilentBidUpdate;
      case 'auction_silent_lost':
        return NotificationType.auctionSilentLost;
      case 'auction_silent_reserve_not_met':
        return NotificationType.auctionSilentReserveNotMet;
      case 'auction_silent_reserve_not_met_seller':
        return NotificationType.auctionSilentReserveNotMetSeller;
      case 'welcome_prize_granted':
        return NotificationType.welcomePrizeGranted;
      case 'pedigree_bird_added_by_manager':
        return NotificationType.pedigreeBirdAddedByManager;
      case 'pedigree_bird_updated_by_manager':
        return NotificationType.pedigreeBirdUpdatedByManager;
      case 'pedigree_bird_deleted_by_manager':
        return NotificationType.pedigreeBirdDeletedByManager;
      case 'pedigree_template_access_granted':
        return NotificationType.pedigreeTemplateAccessGranted;
      case 'pedigree_template_access_revoked':
        return NotificationType.pedigreeTemplateAccessRevoked;
      case 'subscription_templates_updated':
        return NotificationType.subscriptionTemplatesUpdated;
      case 'seller_followed':
        return NotificationType.sellerFollowed;
      case 'bird_edit_request_approved':
        return NotificationType.birdEditRequestApproved;
      case 'bird_edit_request_rejected':
        return NotificationType.birdEditRequestRejected;
      default:
        return NotificationType.unknown;
    }
  }

  /// Seconds since [created], clamped to zero. The view layer turns this
  /// into localized copy via [AppLocalizations] (see
  /// notifications_page.dart's `_timeAgo`) instead of this model hardcoding
  /// its own "X ago" strings — that bypassed AppLocalizations entirely, so
  /// it never updated when the app language was switched.
  int get secondsAgo {
    final now = DateTime.now().toUtc();
    final secs = now.difference(created.toUtc()).inSeconds;
    return secs < 0 ? 0 : secs;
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
