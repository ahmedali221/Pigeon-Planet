class ApiConstants {
  ApiConstants._();

  //   static const String baseUrl = 'http://10.0.2.2:8000/api'; // TEMP: local demo
  // static const String baseUrl = 'http://192.168.1.36:8000/api';   // real device (same Wi-Fi)
  // static const String baseUrl = 'http://127.0.0.1:8000/api'; // TEMP: Playwright QA run, revert before done
  // static const String baseUrl = 'https://ppw-api.vercel.app/api';
  // static const String baseUrl = 'http://72.61.110.101:8010/api';
  static const String baseUrl = 'https://api.pigeon-planet.com/api';
  //   static const String baseUrl = 'http://34.68.71.154/api';

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/auth/login/';
  static const String guestLogin = '/auth/guest/';
  static const String registerCustomer = '/auth/register/customer/';
  static const String registerSeller = '/auth/register/seller/';
  static const String tokenRefresh = '/auth/token/refresh/';
  static const String switchProfile = '/auth/switch-profile/';
  static const String changePhone = '/auth/change-phone/';

  // ── User profiles ─────────────────────────────────────────────────────────
  static const String mySellers = '/users/mobile/sellers/';
  static String sellerDetail(int id) => '/users/mobile/sellers/$id/';
  static String sellerAvatar(int id) => '/users/mobile/sellers/$id/avatar/';
  static const String myCustomers = '/users/mobile/customers/';
  static String customerDetail(int id) => '/users/mobile/customers/$id/';
  static String customerAvatar(int id) => '/users/mobile/customers/$id/avatar/';

  // ── Insights ──────────────────────────────────────────────────────────────
  static const String insightsSellerHome = '/insights/seller/home/';
  static const String insightsLoftOverview = '/insights/loft/overview/';

  // ── Loyalty ───────────────────────────────────────────────────────────────
  static const String loyaltyPoints = '/loyalty/points/';
  static const String loyaltyPointsTransactions =
      '/loyalty/points/transactions/';
  static const String loyaltyBadges = '/loyalty/badges/';
  static const String loyaltyMyBadges = '/loyalty/badges/my/';
  static const String loyaltyBadgeRequests = '/loyalty/badge-requests/';
  static const String loyaltyPointsEarnRules = '/loyalty/points-earn-rules/';
  static const String pointsPrizesRedeemable = '/loyalty/points-prizes/';
  static String pointsPrizeRedeem(int id) =>
      '/loyalty/points-prizes/$id/redeem/';

  // ── Notifications ─────────────────────────────────────────────────────────
  static const String notifications = '/notifications/';
  static const String notificationsUnreadCount = '/notifications/unread-count/';
  static const String notificationsMarkAllRead =
      '/notifications/mark-all-read/';
  static String notificationMarkRead(int id) => '/notifications/$id/mark-read/';

  // Served off the host root by a separate Daphne/Channels process, not
  // nested under `/api/` — derived from [baseUrl] so scheme/host/port stay
  // in sync with wherever the REST API points.
  static String get notificationsWebSocketUrl {
    final uri = Uri.parse(baseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return '$wsScheme://${uri.authority}/ws/notifications/';
  }

  // Same separate Daphne/Channels process as [notificationsWebSocketUrl],
  // but scoped per auction item — every viewer of one item's page joins the
  // same group, unlike the per-profile notifications/chat sockets.
  static String auctionItemWebSocketUrl(int itemId) {
    final uri = Uri.parse(baseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return '$wsScheme://${uri.authority}/ws/auctions/items/$itemId/';
  }

  // Announcements
  static const String announcements = '/announcements/';
  static const String announcementsTicker = '/announcements/ticker/';
  static const String announcementsPopups = '/announcements/popups/';

  // Sponsors
  static const String sponsors = '/sponsors/';
  static const String mySponsors = '/sponsors/mine/';
  static String showSponsor(int id) => '/sponsors/mine/$id/show/';
  static String hideSponsor(int id) => '/sponsors/mine/$id/hide/';

  // ── Assets ────────────────────────────────────────────────────────────────
  static const String birds = '/assets/birds/';
  static String birdDetail(int id) => '/assets/birds/$id/';
  static String birdEditRequest(int id) => '/assets/birds/$id/edit-request/';
  static String publicBird(String publicId) =>
      '/assets/birds/public/$publicId/';
  static const String supplies = '/assets/supplies/';
  static const String accessories = '/assets/accessories/';
  static const String feeds = '/assets/feeds/';
  static const String supplements = '/assets/supplements/';

  // ── Auctions ──────────────────────────────────────────────────────────────
  static const String auctions = '/auctions/';
  static const String auctionsActive = '/auctions/active/';
  static const String auctionsUpcoming = '/auctions/upcoming/';
  static const String auctionsEndingSoon = '/auctions/ending_soon/';
  static const String auctionsMyAuctions = '/auctions/my_auctions/';
  static const String auctionsFreeCredit = '/auctions/free-credit/';
  static String auctionDetail(int id) => '/auctions/$id/';
  static String auctionCancel(int id) => '/auctions/$id/cancel/';
  static String auctionClose(int id) => '/auctions/$id/close/';
  static String auctionReactivate(int id) => '/auctions/$id/reactivate/';
  // Items are fetched via query param — no nested /<id>/items/ endpoint exists
  static const String auctionItems = '/auctions/items/';
  static String auctionItemDetail(int id) => '/auctions/items/$id/';
  static String auctionItemUnpaidResolution(int id) =>
      '/auctions/items/$id/unpaid-resolution/';
  static String placeBid(int itemId) => '/auctions/items/$itemId/place_bid/';
  static const String bids = '/auctions/bids/';
  static const String myBids = '/auctions/bids/my_bids/';
  static const String myAuctionWins = '/auctions/items/my_wins/';
  static const String depositProofs = '/auctions/deposit-proofs/';
  static const String myDepositProofs = '/auctions/deposit-proofs/my_proofs/';
  static String approveDepositProof(int id) =>
      '/auctions/deposit-proofs/$id/approve/';
  static String rejectDepositProof(int id) =>
      '/auctions/deposit-proofs/$id/reject/';
  static const String auctionEvents = '/auctions/events/';
  static const String auctionBirds = '/auctions/birds/';
  static String auctionBirdDetail(int id) => '/auctions/birds/$id/';
  static const String auctionTerms = '/auctions/terms/';
  static String auctionTermDetail(int id) => '/auctions/terms/$id/';
  static const String auctionItemComments = '/auctions/comments/';
  static String auctionItemCommentDetail(int id) => '/auctions/comments/$id/';

  // ── Packages ──────────────────────────────────────────────────────────────
  static const String packages = '/packages/';
  static const String mySellerPackages = '/packages/my-packages/';
  static String cancelSellerPackage(int id) =>
      '/packages/my-packages/$id/cancel/';

  // ── Auction Boosts ────────────────────────────────────────────────────────
  static const String auctionBoostPlans = '/auction-boosts/plans/';
  static const String myAuctionBoostPurchases = '/auction-boosts/my-purchases/';

  // ── Promotions ────────────────────────────────────────────────────────────
  static const String currentDiscountOffers =
      '/promotions/discount-offers/current/';
  static const String currentCashbackOffers =
      '/promotions/cashback-offers/current/';
  static const String cashbackBalance = '/promotions/cashback/balance/';
  static const String cashbackTransactions = '/promotions/cashback/my/';
  static const String myPromotionGrants = '/promotions/my-grants/';

  // ── Races ─────────────────────────────────────────────────────────────────
  static const String races = '/races/';
  static String raceDetail(int id) => '/races/$id/';
  static String raceResults(int raceId) => '/races/$raceId/results/';
  static const String raceResultsGlobal = '/race-results/';
  static const String raceFilterOptions = '/races/filter-options/';

  // ── Ratings & Comments ────────────────────────────────────────────────────
  static const String assetRatings = '/asset-ratings/';
  static const String sellerRatings = '/seller-ratings/';
  static const String customerRatings = '/customer-ratings/';
  static const String assetComments = '/asset-comments/';
  static String assetCommentDetail(int id) => '/asset-comments/$id/';
  static const String sellerComments = '/seller-comments/';
  static String sellerCommentDetail(int id) => '/seller-comments/$id/';
  static const String customerComments = '/customer-comments/';

  // ── Orders ────────────────────────────────────────────────────────────────
  static const String orders = '/orders/';
  static String orderDetail(int id) => '/orders/$id/';
  static const String orderItems = '/orders/items/';
  static String approveOrderItem(int itemId) =>
      '/orders/items/$itemId/approve/';
  static String rejectOrderItem(int itemId) => '/orders/items/$itemId/reject/';

  // ── Cart & Checkout ───────────────────────────────────────────────────────
  static const String cart = '/orders/cart/';
  static const String cartItems = '/orders/cart/items/';
  static String cartItemDetail(int id) => '/orders/cart/items/$id/';
  static const String cartClear = '/orders/cart/clear/';
  static const String checkout = '/orders/checkout/';

  // ── Payments ──────────────────────────────────────────────────────────────
  static const String paymentRequests = '/payments/requests/';
  static const String auctionPaymentRequest =
      '/payments/requests/auction-item/';
  static const String marketPaymentRequest = '/payments/requests/order-item/';
  static String paymentRequestDetail(int id) => '/payments/requests/$id/';
  static String approvePaymentRequest(int id) =>
      '/payments/requests/$id/approve/';
  static String rejectPaymentRequest(int id) =>
      '/payments/requests/$id/reject/';
  static String confirmPaymentRequestReceipt(int id) =>
      '/payments/requests/$id/confirm-receipt/';

  // ── Ownership Transfers ───────────────────────────────────────────────────
  static const String transfers = '/transfers/';
  static String transferDetail(int id) => '/transfers/$id/';

  // ── Loft Addition Requests (QR scan → request → owner approves) ─────────
  static const String loftAdditionRequests = '/transfers/loft-requests/';
  static const String loftAdditionRequestCreate =
      '/transfers/loft-requests/create/';
  static String loftAdditionRequestDetail(int id) =>
      '/transfers/loft-requests/$id/';
  static String approveLoftAdditionRequest(int id) =>
      '/transfers/loft-requests/$id/approve/';
  static String rejectLoftAdditionRequest(int id) =>
      '/transfers/loft-requests/$id/reject/';

  // ── Complaints ────────────────────────────────────────────────────────────
  static const String complaints = '/complaints/';
  static const String myComplaints = '/complaints/my/';
  static String complaintDetail(int id) => '/complaints/$id/';
  static String cancelComplaint(int id) => '/complaints/$id/cancel/';
  static String reopenComplaint(int id) => '/complaints/$id/reopen/';

  // ── Advertising ───────────────────────────────────────────────────────────
  static const String adRequests = '/advertising/';
  static String adRequestDetail(int id) => '/advertising/$id/';
  static String adRequestMessages(int id) => '/advertising/$id/messages/';

  // ── Support ───────────────────────────────────────────────────────────────
  static const String supportContact = '/support/contact/';
  static const String supportMessages = '/support/messages/';

  // ── Lucky Wheel ───────────────────────────────────────────────────────────
  static const String luckyWheelCurrent = '/lucky-wheel/current/';
  static const String luckyWheelSpin = '/lucky-wheel/spin/';
  static const String luckyWheelMySpins = '/lucky-wheel/spins/my/';

  // ── Loyalty (extended) ────────────────────────────────────────────────────
  static const String loyaltyBuyWithCashback =
      '/loyalty/points/buy-with-cashback/';

  // ── Point Purchases (buy points with cash) ───────────────────────────────
  static const String pointPackages = '/loyalty/point-packages/';
  static const String pointPurchasePaymentMethods =
      '/loyalty/point-purchase-payment-methods/';
  static const String pointPurchaseRequests =
      '/loyalty/point-purchase-requests/';

  // ── Referrals ─────────────────────────────────────────────────────────────
  static const String referralCodes = '/referrals/codes/';
  static const String referralRedeem = '/referrals/redeem/';
  static const String referralCampaign = '/referrals/campaign/';
  static String referralCodeLookup(String code) => '/referrals/codes/$code/';

  // ── Chat ──────────────────────────────────────────────────────────────────
  static const String chatConversations = '/chat/conversations/';
  static String chatMessages(int conversationId) =>
      '/chat/conversations/$conversationId/messages/';
  static String chatMarkRead(int conversationId) =>
      '/chat/conversations/$conversationId/mark-read/';

  // ── Feed ──────────────────────────────────────────────────────────────────
  static const String feedAuctions = '/feed/auctions/';
  static const String feedMarket = '/feed/market/';
  static const String feedSellersList = '/feed/sellers/';
  static const String peopleYouMayKnow = '/feed/people-you-may-know/';
  static String followSeller(int sellerId) => '/feed/sellers/$sellerId/follow/';
  static String unfollowSeller(int sellerId) =>
      '/feed/sellers/$sellerId/unfollow/';
  static const String following = '/feed/sellers/following/';
  static String followSellerPackage(int packageId) =>
      '/feed/seller-packages/$packageId/follow/';
  static String unfollowSellerPackage(int packageId) =>
      '/feed/seller-packages/$packageId/unfollow/';
  static const String followingPackages = '/feed/seller-packages/following/';
  static const String blocks = '/feed/blocks/customer-seller/';
  // Unblock uses the opposite profile's id, not the block record id
  static String unblock(int profileId) =>
      '/feed/blocks/customer-seller/$profileId/';
  static String sellerFollowers(int sellerId) =>
      '/feed/sellers/$sellerId/followers/';
  static String removeSellerFollower(int sellerId, int followerId) =>
      '/feed/sellers/$sellerId/followers/$followerId/';

  // ── Pedigrees ─────────────────────────────────────────────────────────────
  static const String pedigreeDocuments = '/pedigrees/documents/';
  static const String pedigreeDocumentAiScanAccess =
      '/pedigrees/documents/ai-scan-access/';
  static String pedigreeDocumentDetail(int id) => '/pedigrees/documents/$id/';
  static String pedigreeDocumentReview(int id) =>
      '/pedigrees/documents/$id/review/';
  // Private profile-owned pedigree bird graph (independent from assets.Bird).
  static const String pedigreeBirds = '/pedigrees/birds/';
  static const String pedigreeBirdCounts = '/pedigrees/birds/counts/';
  static const String pedigreeBirdUploadAccess =
      '/pedigrees/birds/upload-access/';
  static String pedigreeBirdDetail(int id) => '/pedigrees/birds/$id/';
  // Saved certificate card colors/shapes for one bird (GET/PUT).
  static String pedigreeBirdReportStyle(int id) =>
      '/pedigrees/birds/$id/report-style/';
  // Whole-page certificate background image of one bird (GET/PUT/DELETE).
  static String pedigreeBirdReportBackground(int id) =>
      '/pedigrees/birds/$id/report-background/';
  // One bird's own card colors (GET/PUT), and many birds' at once (?ids=).
  static String pedigreeBirdCardStyle(int id) =>
      '/pedigrees/birds/$id/card-style/';
  static const String pedigreeBirdCardStyles = '/pedigrees/birds/card-styles/';
  // Treatment/medication history for the owner's loft.
  static const String pedigreeMedications = '/pedigrees/medications/';
  static String pedigreeMedicationDetail(int id) =>
      '/pedigrees/medications/$id/';
  // External FastReport certificate provider (proxied by PPW).
  static const String pedigreeTemplates = '/pedigrees/templates/';
  static const String pedigreeTemplatePreview = '/pedigrees/templates/preview/';
  static String pedigreeTemplateStyleParameters(int shape) =>
      '/pedigrees/templates/$shape/style-parameters/';
  static const String pedigreeGenerate = '/pedigrees/generate/';
  static const String pedigreeGeneratedCertificates = '/pedigrees/generated/';
  // Free re-render of a bird's already-generated certificate — no quota
  // charge, unlike pedigreeGenerate.
  static String pedigreeBirdCertificate(int birdId) =>
      '/pedigrees/birds/$birdId/certificate/';

  // ── Subscriptions (build-your-own pedigree subscription) ─────────────────
  static const String subscriptionDurationPlans =
      '/subscriptions/duration-plans/';
  static const String subscriptionPedigreeTiers =
      '/subscriptions/pedigree-tiers/';
  static const String subscriptionAddOns = '/subscriptions/add-ons/';
  static const String subscriptionQuote = '/subscriptions/quote/';
  static const String mySubscriptions = '/subscriptions/my-subscriptions/';
  static String cancelMySubscription(int id) =>
      '/subscriptions/my-subscriptions/$id/cancel/';
  static const String subscriptionOtherProfileStatus =
      '/subscriptions/my-subscriptions/other-profile-status/';
  static const String subscriptionBackups = '/subscriptions/backups/';
  static const String subscriptionExportExcel = '/subscriptions/export/excel/';
  static const String subscriptionAddOnRequests =
      '/subscriptions/my-subscription/addon-requests/';

  // ── Electronic Clocks ─────────────────────────────────────────────────────
  static const String clocks = '/clocks/';
  static const String clockAgents = '/clocks/agents/';
  static String clockDetail(int id) => '/clocks/$id/';
  static const String clockOrders = '/clocks/orders/';
  static String clockOrderDetail(int id) => '/clocks/orders/$id/';
  static String clockOrderPay(int id) => '/clocks/orders/$id/pay/';
  static String clockOrderCancel(int id) => '/clocks/orders/$id/cancel/';
  static const String agentConditions = '/clocks/agent-conditions/';
  static const String availableGovernorates = '/clocks/available-governorates/';
  static const String agentRequests = '/clocks/agent-requests/';
  static String agentRequestApprove(int id) =>
      '/clocks/agent-requests/$id/approve/';
  static String agentRequestReject(int id) =>
      '/clocks/agent-requests/$id/reject/';
  static String agentRequestRevoke(int id) =>
      '/clocks/agent-requests/$id/revoke/';

  static const String favorites = '/favorites/';
  static String favoriteDetail(int id) => '/favorites/$id/';
  static String auctionChallengeBidder(int itemId) =>
      '/auctions/items/$itemId/challenge_bidder/';
  static String auctionPickRival(int itemId) =>
      '/auctions/items/$itemId/pick_rival/';

  // ── Dead / unimplemented backend endpoints (DO NOT USE in new code) ───────
  // `/core/activity/` does not exist in the current backend — feature is a stub
  static const String coreActivity = '/core/activity/';
}
