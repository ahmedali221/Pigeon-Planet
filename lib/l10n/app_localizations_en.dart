// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PP';

  @override
  String get login => 'Login';

  @override
  String get register => 'Create Account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get country => 'Country';

  @override
  String get city => 'City';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get home => 'Home';

  @override
  String get auctions => 'Auctions';

  @override
  String get market => 'Market';

  @override
  String get profile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get digitalId => 'Digital ID';

  @override
  String get ringNumber => 'Ring Number';

  @override
  String get breed => 'Breed';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get unknownGender => 'Unspecified';

  @override
  String get hatchDate => 'Hatch Date';

  @override
  String get raceResults => 'Race Results';

  @override
  String get addPhotos => 'Add Photos';

  @override
  String get recordVideo => 'Record Video';

  @override
  String get preview => 'Preview';

  @override
  String get publish => 'Publish';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get buyNow => 'Buy Now';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get verifyOtp => 'Verify Code';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get next => 'Next';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get search => 'Search';

  @override
  String get categories => 'Categories';

  @override
  String get products => 'Products';

  @override
  String get activeAuctions => 'Active Auctions';

  @override
  String get sellerDashboard => 'Seller Dashboard';

  @override
  String get buyerMode => 'Buyer';

  @override
  String get sellerMode => 'Service Provider';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get retry => 'Retry';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get back => 'Back';

  @override
  String get confirm => 'Confirm';

  @override
  String get send => 'Send';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get all => 'All';

  @override
  String get total => 'Total';

  @override
  String get viewDetails => 'View Details';

  @override
  String get change => 'Change';

  @override
  String get description => 'Description';

  @override
  String get notes => 'Notes';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get share => 'Share';

  @override
  String get follow => 'Follow';

  @override
  String get followed => 'Following';

  @override
  String get unfollow => 'Unfollow';

  @override
  String unfollowConfirmTitle(String name) {
    return 'Unfollow $name?';
  }

  @override
  String get unfollowConfirmBody =>
      'You won\'t be able to message this seller after unfollowing, and their auctions will no longer show in your following list.';

  @override
  String get newAuction => 'New Auction';

  @override
  String get myAuctions => 'My Auctions';

  @override
  String get endingSoon => 'Ending Soon';

  @override
  String get searchAuctionHint => 'Search for an auction...';

  @override
  String get noAuctions => 'No auctions found';

  @override
  String get auctionCreatedSuccess => 'Auction created successfully';

  @override
  String get addBirdLabel => 'Add Bird';

  @override
  String get noBirdsAdded => 'No birds added yet';

  @override
  String get addBirdBtn => '+ Add Bird';

  @override
  String birdNumber(Object number) {
    return 'Bird #$number';
  }

  @override
  String get pairedBird => 'Paired Bird';

  @override
  String get addPairedBird => '+ Add Paired Bird';

  @override
  String get startingPriceField => 'Starting Price *';

  @override
  String get startTimeField => 'Start Time *';

  @override
  String get endTimeField => 'End Time *';

  @override
  String get chooseCoverImage => 'Choose a cover image for the auction';

  @override
  String get cancelAuctionTitle => 'Cancel Auction';

  @override
  String get cancelAuctionConfirm =>
      'Are you sure you want to cancel this auction? This action cannot be undone.';

  @override
  String get auctionCancelledSuccess => 'Auction cancelled';

  @override
  String get auctionUpdatedSuccess => 'Auction updated successfully';

  @override
  String get editAuction => 'Edit Auction';

  @override
  String get reactivateAuction => 'Reactivate Auction';

  @override
  String get reactivateAuctionHint =>
      'Set a new future start and end time to relist this auction.';

  @override
  String get auctionReactivatedSuccess => 'Auction reactivated successfully';

  @override
  String get auctionDescriptionLabel => 'Auction Description';

  @override
  String get startingPriceLabel => 'Starting Price';

  @override
  String get currentPrice => 'Current Price';

  @override
  String get silentAuctionBadge => 'Silent Auction';

  @override
  String get silentPriceHiddenLabel => 'Price Hidden';

  @override
  String get yourOfferLabel => 'Your Offer';

  @override
  String get silentBidsHiddenMessage =>
      'Bids are secret in this silent auction — the winner will be announced when the auction ends.';

  @override
  String get silentEqualBidRule =>
      'Equal offers are accepted, but an earlier equal offer wins. Enter your true maximum offer.';

  @override
  String get silentNoOfferYetMessage =>
      'You haven\'t placed an offer on this item yet.';

  @override
  String get silentAuctionToggleLabel => 'Silent Auction';

  @override
  String get silentAuctionToggleDesc =>
      'Bidders can\'t see the current price or others\' offers — the winner is only announced when the auction ends.';

  @override
  String get silentReservePriceField => 'Secret Reserve Price (optional)';

  @override
  String get silentReservePriceTooLowError =>
      'Reserve price must be greater than or equal to the starting price';

  @override
  String get raffleToggleLabel => 'Post-Auction Raffle';

  @override
  String get raffleBadge => 'Raffle';

  @override
  String get raffleToggleDesc =>
      'A random draw among everyone who bid on this auction — the prize is granted the instant the auction ends.';

  @override
  String get rafflePrizeTypeLabel => 'Prize Type';

  @override
  String get rafflePrizeDiscountNextAuction =>
      '10% off purchases offered by the app only';

  @override
  String get rafflePrizeDiscountGiftNote =>
      'A gift from the app to your followers 🎀';

  @override
  String get rafflePrizeCashbackLastWin =>
      '10% cashback from your last won auction';

  @override
  String get rafflePrizeTypeRequiredError =>
      'Please select a prize type since the raffle is enabled';

  @override
  String get freeAuctionCreditOptionLabel => 'Free Auction';

  @override
  String get freeAuctionCreditOptionDesc =>
      'Lucky Wheel prize — no package deducted';

  @override
  String get prizeUsageFreeAuction =>
      'You can create one auction for free, with no package deducted.';

  @override
  String get useMyDiscountLabel => 'Use a discount from my offers';

  @override
  String get noDiscountOptionLabel => 'No discount';

  @override
  String get discountGrantsPersonalHint =>
      'These are your own personal rewards (from the Lucky Wheel, raffles, or prizes) — not a discount set by the seller for this item. Usable only on: Electronic Clock orders, or Packages & Subscriptions. Not usable on market, auctions, or any other purchase. Each reward can only be used once.';

  @override
  String discountOfferValueOff(String value) {
    return '$value off';
  }

  @override
  String get raffleWonTitle => '🎉 You won the raffle!';

  @override
  String get raffleResultTitle => 'Raffle Result';

  @override
  String get raffleWinnerLabel => 'Winner';

  @override
  String get raffleYouWon => 'You won this raffle 🎉';

  @override
  String get raffleBetterLuck =>
      'You entered the random draw — better luck next time!';

  @override
  String get discountNonStackableNote =>
      'Cannot be combined with other discounts — one discount per purchase, used on its own on app products.';

  @override
  String get details => 'Details';

  @override
  String get auctionDetails => 'Auction Details';

  @override
  String get sendPaymentRequestBtn => 'Send Payment Request';

  @override
  String get sendPaymentRequestTitle => 'Send Payment Request';

  @override
  String amountLabel(String amount) {
    return 'Amount: $amount EGP';
  }

  @override
  String get bidSuccessful => 'Bid placed successfully';

  @override
  String get bidNowBtn => 'Bid Now';

  @override
  String get placeBidTitle => 'Place a Bid';

  @override
  String get bidCount => 'Bid Count';

  @override
  String get limitedOffer => 'Limited Offer';

  @override
  String get limitedOfferRareOpportunity => 'Limited Offer - Rare Opportunity';

  @override
  String get ownTodaysChampionWinTomorrow =>
      'Own today\'s champion - achieve tomorrow\'s victories';

  @override
  String get tapToWatchVideo => 'Tap to watch video';

  @override
  String get officialAnnouncement => 'Official Announcement';

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get chatDisabled => 'Chat is currently disabled';

  @override
  String get breeder => 'Breeder';

  @override
  String get interestedInquiries => 'Interested Inquiries';

  @override
  String get beFirstToInquire => 'Be the first to inquire!';

  @override
  String get specialPrice => 'Special Price';

  @override
  String get freeDelivery => 'Free delivery to all governorates 🚚';

  @override
  String get cashOnDelivery => 'Cash on delivery available 💳';

  @override
  String get buyerReviews => 'Buyer Reviews';

  @override
  String get sponsored => 'Sponsored';

  @override
  String get presentedBy => 'Presented by';

  @override
  String get mySponsors => 'My Sponsors';

  @override
  String get mySponsorsLoadError => 'Failed to load sponsors';

  @override
  String get noSponsorsYet => 'No sponsors available for you yet';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get deleteBirdTitle => 'Delete Bird';

  @override
  String get deleteBirdConfirm =>
      'Are you sure you want to delete this bird? This cannot be undone.';

  @override
  String get birdDeletedSuccess => 'Bird deleted successfully';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get noteForSellerLabel => 'Note for seller (optional)';

  @override
  String get pleaseEnterAuctionTitle => 'Please enter the auction title';

  @override
  String get pleaseSelectStartTime => 'Please select the start time';

  @override
  String get startTimeMustBeFuture => 'Start time must be in the future';

  @override
  String get pleaseSelectEndTime => 'Please select the end time';

  @override
  String get endTimeAfterStartTime => 'End time must be after start time';

  @override
  String get pleaseEnterValidMinBid => 'Please enter a valid minimum bid';

  @override
  String get pleaseAddAtLeastOneBird => 'Please add at least one bird';

  @override
  String get pleaseSelectAtLeastOnePaymentMethod =>
      'Please select at least one payment method';

  @override
  String get disableChat => 'Disable Chat';

  @override
  String get enableChat => 'Enable Chat';

  @override
  String get auctionChatTooltip => 'Auction Chat';

  @override
  String get sellerBlockedSuccess => 'Seller blocked';

  @override
  String get sellerUnblockedSuccess => 'Seller unblocked';

  @override
  String get mustFollowFirst =>
      'You must follow the seller first to contact them';

  @override
  String get notifyWhenAvailable => 'Notify me when available';

  @override
  String get expectedPrice => 'Expected Price';

  @override
  String get myConversations => 'My Conversations';

  @override
  String get switchProfile => 'Switch Profile';

  @override
  String get myPackage => 'My Package';

  @override
  String get myBadges => 'My Badges';

  @override
  String get customerOrders => 'Customer Orders';

  @override
  String get paymentRequests => 'Payment Requests';

  @override
  String get shoppingCart => 'Shopping Cart';

  @override
  String get myOrders => 'My Orders';

  @override
  String get language => 'Language';

  @override
  String get myPrizes => 'My Prizes';

  @override
  String get challenges => 'Challenges';

  @override
  String get accountVerification => 'Account Verification';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get ownershipRecord => 'Ownership Record';

  @override
  String get ownershipRecordDesc => 'Protected and tamper-proof system';

  @override
  String get rewardsProgram => 'Rewards Program';

  @override
  String get inviteFriendsEarn => 'Invite friends and earn';

  @override
  String get inviteCode => 'Invite Code';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get notifyMe => 'Notify Me';

  @override
  String get pointsRedemptionComingSoon =>
      'Coming soon — redemption feature is under development';

  @override
  String get browseMarket => 'Browse Market';

  @override
  String get searchActiveAuctionsHint =>
      'Search by ring, breed, or description...';

  @override
  String get cartTitle => 'Shopping Cart';

  @override
  String get clearCartBtn => 'Clear';

  @override
  String get productCount => 'Product Count';

  @override
  String get customerPhone => 'Customer Phone';

  @override
  String get checkoutError => 'An error occurred while processing your order';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get noOrdersCurrently => 'No orders currently';

  @override
  String get sendingPaymentRequest => 'Sending payment request...';

  @override
  String get activityLogTitle => 'Activity Log';

  @override
  String get noActivityYet => 'No activity yet';

  @override
  String get profileDeletedSuccess => 'Profile deleted';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get conversationsTitle => 'Conversations';

  @override
  String get messageInputHint => 'Type your message...';

  @override
  String get notificationUpdateError => 'Could not update notification status';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get marketSearchHint => 'Search for category or product...';

  @override
  String get productSearchHint => 'Search products...';

  @override
  String get badgesTitle => 'Badges';

  @override
  String get myAwards => 'My Awards';

  @override
  String get luckyWheelTitle => 'Lucky Wheel';

  @override
  String get availablePrizes => 'Available Prizes';

  @override
  String get myPerks => 'My Perks';

  @override
  String get noPerksAvailable => 'No perks available right now';

  @override
  String get spinWheelForPerks => 'Spin the lucky wheel to get perks';

  @override
  String get auctionIdHint => 'Enter Auction ID';

  @override
  String get messageIdHint => 'Enter Message ID';

  @override
  String get auctionIdLabel => 'Auction ID';

  @override
  String get messageIdLabel => 'Message ID';

  @override
  String activatePerks(String name) {
    return 'Activate $name';
  }

  @override
  String get pinMessage => 'Pin Message';

  @override
  String get pinMessageDesc =>
      'Enter the message ID you want to pin for one minute';

  @override
  String get pin => 'Pin';

  @override
  String get viewMyPerks => 'View and use my perks';

  @override
  String get paymentRequestSentSuccess => 'Payment request sent successfully';

  @override
  String get noPaymentRequests => 'No payment requests yet';

  @override
  String get operationSuccessful => 'Operation completed successfully';

  @override
  String get saveNote => 'Save Note';

  @override
  String get imageUploadError => 'Image upload failed, please try again';

  @override
  String get paymentProofSentSuccess => 'Payment proof sent successfully';

  @override
  String get paymentProcessStepsTitle => 'What happens next';

  @override
  String get paymentProcessStep1 =>
      'The seller reviews the payment proof you sent';

  @override
  String get paymentProcessStep2 =>
      'You\'ll be notified as soon as it\'s approved or rejected';

  @override
  String get paymentProcessStep3 =>
      'Once approved, contact the seller in chat to arrange collection or shipping';

  @override
  String get paymentSupportTitle => 'Need help completing the payment?';

  @override
  String get paymentSupportDescription =>
      'If proof review is delayed or you have trouble completing the deal, contact support and the payment request number will be included automatically.';

  @override
  String get contactSupportAboutPayment => 'Contact support about this request';

  @override
  String paymentSupportPrefill(int requestId) {
    return 'I need help with payment request #$requestId.';
  }

  @override
  String get approvePaymentBtn => 'Approve Payment';

  @override
  String get orderAndProofSentSuccess =>
      'Payment proof submitted • Awaiting seller approval';

  @override
  String get addImageBtn => 'Add Image';

  @override
  String get sendProofBtn => 'Send Proof';

  @override
  String get rejectionNoteLabel => 'Rejection note (optional)';

  @override
  String get rejectionNoteHint => 'Reason for rejection if any...';

  @override
  String get noteForBuyerLabel => 'Your note to the seller';

  @override
  String get noteForBuyerHint => 'Add any comment or clarification...';

  @override
  String get complaintValidation =>
      'Please enter the complaint title and description';

  @override
  String get complaintSubmittedSuccess => 'Complaint submitted successfully';

  @override
  String get afterSaleComplaint => 'After Sale';

  @override
  String get rejectedPaymentComplaint => 'Rejected Payment';

  @override
  String get otherComplaint => 'Other';

  @override
  String get complaintCancelledSuccess => 'Complaint cancelled';

  @override
  String get cancelComplaintTitle => 'Cancel Complaint';

  @override
  String get cancelComplaintConfirm => 'Do you want to cancel this complaint?';

  @override
  String get complaintTitleLabel => 'Complaint Title';

  @override
  String get complaintTypeLabel => 'Complaint Type';

  @override
  String get complaintDescLabel => 'Problem Description';

  @override
  String get complaintDescHint => 'Describe what happened clearly...';

  @override
  String get enterRingNumber => 'Enter ring number';

  @override
  String get reviewSuccess => 'Reviewed successfully';

  @override
  String get pedigreeRingLabel => 'Bird Ring Number';

  @override
  String get pedigreeRingHint => 'e.g. EG-2024-12345';

  @override
  String get pedigreeDescHint =>
      'Additional description from the pedigree certificate';

  @override
  String get pdfFile => 'PDF File';

  @override
  String get ratingSubmittedSuccess => 'Submitted successfully';

  @override
  String get rateDealTitle => 'Rate the deal';

  @override
  String get dealCompletedRateHint =>
      'The deal is complete ✅ Share your experience';

  @override
  String get ratingLabel => 'Rating';

  @override
  String get commentLabel => 'Comment';

  @override
  String get submitRatingBtn => 'Submit Rating';

  @override
  String get submitCommentBtn => 'Submit Comment';

  @override
  String get addCommentHint => 'Add a comment (optional)';

  @override
  String get writeYourComment => 'Write your comment here...';

  @override
  String get rateProductTitle => 'Rate the product';

  @override
  String get rateSellerTitle => 'Rate the seller';

  @override
  String get rateBuyerTitle => 'Rate the buyer';

  @override
  String get commentOnProductTitle => 'Comment on the product';

  @override
  String get commentOnSellerTitle => 'Comment on the seller';

  @override
  String get commentOnBuyerTitle => 'Comment on the buyer';

  @override
  String get rateBuyerDealHint =>
      'The deal is complete ✅ This rating is for the buyer, not your product';

  @override
  String get rateSellerDealHint =>
      'The deal is complete ✅ This rating is for the seller';

  @override
  String ratedBuyerName(String name) {
    return 'Buyer: $name';
  }

  @override
  String ratedSellerName(String name) {
    return 'Seller: $name';
  }

  @override
  String get buyerPastRatings => 'This buyer\'s ratings';

  @override
  String get sellerPastRatings => 'This seller\'s ratings';

  @override
  String get myProductsRatingsTitle => 'Ratings on my products';

  @override
  String get myRatingsTitle => 'My ratings';

  @override
  String get receivedRatingTitle => 'Received rating';

  @override
  String ratingOnProduct(String title) {
    return 'On: $title';
  }

  @override
  String get invalidQrCode =>
      'Invalid QR code — does not belong to a bird in PP';

  @override
  String get pigeonFormValidation =>
      'Please enter the ring number, breed, and achievements';

  @override
  String get birdDataUpdated => 'Bird data updated successfully';

  @override
  String get capturePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get uploadPedigreeDocument => 'Upload Pedigree Certificate';

  @override
  String get pedigreeScanAi => 'AI Pedigree Scan';

  @override
  String get uploadingLabel => 'Uploading...';

  @override
  String requiredField(Object label) {
    return '$label *';
  }

  @override
  String get noPhotos => 'No photos';

  @override
  String get printFeatureComingSoon => 'Print feature coming soon';

  @override
  String get printBtn => 'Print';

  @override
  String get shareFeatureComingSoon => 'Share feature coming soon';

  @override
  String get birdDescBriefHint => 'Write a brief bird description';

  @override
  String get birdPublishedInMarket => 'Bird published to the market';

  @override
  String get birdListedInMarket => 'Bird is listed in the market';

  @override
  String get publishPigeon => 'Publish Pigeon';

  @override
  String get publishLinkComingSoon => 'Publish link coming in next step';

  @override
  String get viewPedigreeCertificate => 'View Pedigree Certificate';

  @override
  String get processingLabel => 'Processing...';

  @override
  String get reprocessBtn => 'Reprocess';

  @override
  String get otpNewCodeSent => 'New code sent';

  @override
  String get automatic => 'Automatic';

  @override
  String get useBtn => 'Use';

  @override
  String get later => 'Later';

  @override
  String get auctionTitleLabel => 'Auction Title';

  @override
  String get auctionTitleRequired => 'Title is required';

  @override
  String get auctionTitleHint => 'Enter auction title';

  @override
  String get auctionDescHint => 'Enter auction description';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsHint => 'e.g. pigeon, racing, rare';

  @override
  String get auctionEditNote =>
      'Title, description, tags, and start/end time can be edited. Prices and birds cannot be changed after the auction is created.';

  @override
  String get auctionEditTeamOnlyNote =>
      'You can only edit or delete this auction before it starts. Once it starts, changes can only be made by our support team.';

  @override
  String get auctionLockedAfterStartNote =>
      'This auction has started — editing and deleting are only available through our support team.';

  @override
  String get sellerChangesLockedTitle => 'Contact support to make changes';

  @override
  String get marketBirdLockedAfterListingNote =>
      'This bird is listed in the marketplace — deleting is only available through our support team. You can still edit it and send the changes for admin review.';

  @override
  String get deleteAuctionTitle => 'Delete Auction';

  @override
  String get deleteAuctionConfirm =>
      'Are you sure you want to delete this auction? This action cannot be undone.';

  @override
  String get auctionDeletedSuccess => 'Auction deleted';

  @override
  String get myAuctionBirds => 'My Auction Birds';

  @override
  String get editBirdLabel => 'Edit Bird';

  @override
  String get noAuctionBirdsYet => 'You haven\'t added any auction birds yet';

  @override
  String get birdUpdatedSuccess => 'Bird updated';

  @override
  String get birdLockedAfterAuctionStartNote =>
      'This bird is listed in an auction that has already started — editing and deleting are only available through our support team.';

  @override
  String get myBids => 'My Bids';

  @override
  String get noBidsYet => 'No bids yet';

  @override
  String get winningBid => 'Winning Bid';

  @override
  String bidderChampionName(Object arg0) {
    return 'Champion $arg0';
  }

  @override
  String get bidders => 'Bidders';

  @override
  String get unknown => 'Unknown';

  @override
  String get myCurrentBidLabel => 'Your Current Bid';

  @override
  String get myPreviousBidsLabel => 'Your Previous Bids';

  @override
  String get highestBid => 'Highest Bid';

  @override
  String get now => 'Just now';

  @override
  String get youLabel => 'You';

  @override
  String minutesAgo(int minutes) {
    return '$minutes minutes ago';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours hours ago';
  }

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get managePedigreeCertificate => 'Manage Pedigree Certificate';

  @override
  String get verifiedPedigree => 'Verified Pedigree';

  @override
  String get healthGuarantee => 'Health Guarantee';

  @override
  String get racesAndResults => 'Races & Results';

  @override
  String get races => 'Races';

  @override
  String get searchResults => 'Search Results';

  @override
  String get racesSearchHint => 'Search races...';

  @override
  String get noRacesYet => 'No races yet';

  @override
  String get noResults => 'No results';

  @override
  String get noMatchingResults => 'No matching results';

  @override
  String get season => 'Season';

  @override
  String get station => 'Station';

  @override
  String get applyFilter => 'Apply Filter';

  @override
  String get clear => 'Clear';

  @override
  String get raceSearchHint => 'Ring number or racer name...';

  @override
  String get raceSearchDesc => 'Search by pigeon ring number or racer name';

  @override
  String get bird => 'Bird';

  @override
  String get racer => 'Racer';

  @override
  String ringLabel(String ring) {
    return 'Ring: $ring';
  }

  @override
  String get loadMore => 'Load More';

  @override
  String get clubRaces => 'Club Races';

  @override
  String get olrRaces => 'O.L.R Races';

  @override
  String get rankLabel => 'Rank';

  @override
  String get clubNameLabel => 'Club Name';

  @override
  String get competitorNameLabel => 'Competitor Name';

  @override
  String get birdRingLabel => 'Bird Ring';

  @override
  String get pointNameLabel => 'Point Name';

  @override
  String get hobbyistNameLabel => 'Hobbyist Name';

  @override
  String get filterSearchPrompt =>
      'Select filters and press Search to view results';

  @override
  String get requiredFieldsError =>
      'Please fill in the required fields: Country, Club, and Season';

  @override
  String get clearData => 'Clear Data';

  @override
  String get chooseSeason => 'Choose Season';

  @override
  String get speedUnit => 'm/min';

  @override
  String get distanceKmUnit => 'km';

  @override
  String get racePointsLabel => 'Points';

  @override
  String get totalBirdsLabel => 'Total Birds';

  @override
  String get resultLine1Label => 'Result 1';

  @override
  String get resultLine2Label => 'Result 2';

  @override
  String get baskLabel => 'Bask';

  @override
  String get seasonLabel => 'Season';

  @override
  String get arrivalDateTimeLabel => 'Arrival Date & Time';

  @override
  String get timeDifferenceLabel => 'Time Diff';

  @override
  String get olrStationNameLabel => 'Station Name';

  @override
  String get olrSeasonLabel => 'Season';

  @override
  String get returningBirdsCountLabel => 'Returning Birds';

  @override
  String get participatingBirdsCountLabel => 'Participating Birds';

  @override
  String get uploadSizeHint => 'PNG, JPG up to 10MB';

  @override
  String get serviceProviderSubtitle => 'For companies and suppliers';

  @override
  String get mustAgreeToTerms => 'You must agree to the terms and conditions';

  @override
  String get registerSuccess => 'Account created successfully';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter username (no spaces)';

  @override
  String get usernameHelper =>
      '3-150 characters. Letters, numbers, and . @ + - _ only';

  @override
  String get passwordHint => 'At least 8 characters, letters and numbers';

  @override
  String get passwordHelper =>
      '• At least 8 characters\n• Not numbers only\n• Can\'t match your username';

  @override
  String get confirmPasswordHint => 'Re-enter your password to confirm';

  @override
  String get confirmPasswordHelper => 'Must match the password above';

  @override
  String get personalAccount => 'Personal Account';

  @override
  String get personalAccountSub => 'For breeders and buyers';

  @override
  String get personalAccountLoftManagerNote =>
      '(Loft Manager program requires a subscription)';

  @override
  String get phoneHint => 'e.g. +201xxxxxxxxx or +966xxxxxxxxx';

  @override
  String get phoneHelper => 'Include country code (+), no leading zero';

  @override
  String get signupPhoneHint => 'e.g. 5xxxxxxxx (no leading zero)';

  @override
  String get signupPhoneHelper => 'Tap the flag to pick the country code';

  @override
  String get phoneCountryMismatchError =>
      'Phone country code must match the selected country';

  @override
  String get age => 'Age';

  @override
  String get location => 'Location';

  @override
  String get flyingSpeed => 'Speed';

  @override
  String get kmPerHour => 'km/h';

  @override
  String get stamina => 'Stamina';

  @override
  String get achievements => 'Achievements';

  @override
  String get staminaExcellent => 'Excellent';

  @override
  String get staminaVeryGood => 'Very Good';

  @override
  String get staminaGood => 'Good';

  @override
  String get genderYoung => 'Young';

  @override
  String get genderUnspecified => 'Unspecified';

  @override
  String get auctionEnded => 'Ended';

  @override
  String priceEgpFormat(String amount) {
    return 'EGP $amount';
  }

  @override
  String get unspecified => 'Unspecified';

  @override
  String get lessThanAYear => 'Less than a year';

  @override
  String get notAvailable => 'Not available';

  @override
  String get noDescription => 'No description.';

  @override
  String get pigeonDetails => 'Pigeon Details';

  @override
  String savingsAmount(String amount) {
    return 'Save $amount EGP';
  }

  @override
  String switchedToLoft(String name) {
    return 'Switched to $name';
  }

  @override
  String discountPercent(Object percent) {
    return 'Discount $percent%';
  }

  @override
  String liveViewersCount(Object count) {
    return '$count people watching now';
  }

  @override
  String todayRequestsCount(Object count) {
    return '$count requests today';
  }

  @override
  String get thisBirdIsYours => 'This bird is yours';

  @override
  String get thisProductIsYours => 'This product is yours';

  @override
  String get sellerHasNoPaymentMethod =>
      'The seller hasn\'t set up a payment method yet';

  @override
  String get buyNowLimitedOffer => '🛒 Buy Now - Limited Time Offer!';

  @override
  String get dnaRegistered => 'DNA Registered';

  @override
  String get birdPhoto => 'Bird Photo';

  @override
  String get birdWing => 'Wing';

  @override
  String get birdEye => 'Eye';

  @override
  String get ringNumberThumbnail => 'Ring No.';

  @override
  String photoNumber(int number) {
    return 'Photo $number';
  }

  @override
  String get birdVideo => 'Bird Video';

  @override
  String get zeroViews => '0 Views';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String viewAllReviews(int count) {
    return 'View all reviews ($count)';
  }

  @override
  String get emptyCartTitle => 'Your cart is empty';

  @override
  String get emptyCartSubtitle =>
      'Browse the market and add products to your cart';

  @override
  String get completeOrder => 'Complete Order';

  @override
  String get paymentProofSheetTitle => 'Payment Proof';

  @override
  String get paymentProofSheetSubtitle =>
      'Please attach your payment proof before completing the order';

  @override
  String get attachProofBtn => 'Attach Payment Proof';

  @override
  String get changeProofBtn => 'Change File';

  @override
  String get proofRequired => 'Payment proof is required to proceed';

  @override
  String get proofAttached => 'Payment proof attached';

  @override
  String get confirmAndCheckout => 'Confirm & Complete Order';

  @override
  String get placeOrderBtn => 'Place Order';

  @override
  String get submitProofBtn => 'Submit Payment Proof';

  @override
  String get proofSubmittedForSeller => 'Payment proof submitted';

  @override
  String get uploadProofPerSellerHint =>
      'Upload payment proof separately for each seller below';

  @override
  String get birdsInThisAuction => 'Birds in this auction';

  @override
  String daysRemaining(int count) {
    return '$count days remaining';
  }

  @override
  String hoursRemaining(int count) {
    return '$count hours remaining';
  }

  @override
  String minutesRemaining(int count) {
    return '$count minutes remaining';
  }

  @override
  String auctionStartsInDays(int count) {
    return 'Starts in $count days';
  }

  @override
  String auctionStartsInHours(int count) {
    return 'Starts in $count hours';
  }

  @override
  String auctionStartsInMinutes(int count) {
    return 'Starts in $count minutes';
  }

  @override
  String get auctionStartsInMoments => 'Starting any moment';

  @override
  String get statusActive => 'Active';

  @override
  String get statusEnded => 'Ended';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusSold => 'Sold';

  @override
  String get statusUnsold => 'Unsold';

  @override
  String get statusReservedItem => 'Reserved';

  @override
  String get statusAwaitingDeposit => 'Awaiting deposit';

  @override
  String get finishedAuctions => 'Finished Auctions';

  @override
  String winnerLabel(Object arg0) {
    return 'Winner: $arg0';
  }

  @override
  String get noWinner => 'No winner';

  @override
  String get finalPriceLabel => 'Final price';

  @override
  String get priceInYourCurrency => 'Approx. price in your currency';

  @override
  String get auctionItemsAndWinners => 'Auction items & winners';

  @override
  String endedOnDate(Object arg0) {
    return 'Ended on $arg0';
  }

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusClosed => 'Closed';

  @override
  String get auctionTypeSingle => 'Single Bird';

  @override
  String get auctionTypeMulti => 'Multi-Bird';

  @override
  String get auctionTypePair => 'Pair (Male + Female)';

  @override
  String get auctionTypeBreeding => 'Breeding Pair';

  @override
  String get auctionTypeRacing => 'Racing Group';

  @override
  String minBidLabel(String amount) {
    return 'Minimum: $amount';
  }

  @override
  String birdCount(int count) {
    return '$count birds';
  }

  @override
  String bidCountLabel(int count) {
    return '$count bids';
  }

  @override
  String get byProceedingYouAgree => 'By proceeding, you agree to ';

  @override
  String get andConnector => ' and ';

  @override
  String auctionBidAmountEgp(String amount) {
    return '$amount EGP';
  }

  @override
  String get viewAllReviewsText => 'View all reviews';

  @override
  String get blockSeller => 'Block seller';

  @override
  String get unblockSeller => 'Unblock';

  @override
  String get followingNow => 'Following now';

  @override
  String get contactSeller => 'Contact seller';

  @override
  String get followSellerToContact => 'Follow this seller to contact them';

  @override
  String get aboutBreeder => 'About the breeder';

  @override
  String get noAdditionalInfo => 'No additional information';

  @override
  String get breederAuctions => 'Breeder auctions';

  @override
  String get reviews => 'Reviews';

  @override
  String get averageRating => 'Average rating';

  @override
  String get activeAuction => 'Active auction';

  @override
  String get outOfFive => 'out of 5';

  @override
  String get whatDoYouWantToAdd => 'What do you want to add?';

  @override
  String get addAuctionBirds => 'Add birds to auction';

  @override
  String get startAuctionForBirds => 'Start an auction for your racing pigeons';

  @override
  String get addFixedPriceBirds => 'Add fixed-price birds';

  @override
  String get directSaleFixedPrice => 'Direct sale with a preset price';

  @override
  String get addProducts => 'Add products';

  @override
  String get productsSubtitle => 'Medicine, supplements, supplies and more';

  @override
  String get manageSubscriptions => 'Manage my subscriptions';

  @override
  String get subscribeToCreateAuctions =>
      'Subscribe to a package to create auctions';

  @override
  String get dataLoadError => 'Failed to load data';

  @override
  String get discoverAuctionsAndBreeders =>
      'Discover the latest auctions and breeders';

  @override
  String get bestSeller => 'Best seller';

  @override
  String get browseProducts => 'Browse products';

  @override
  String get free => 'Free';

  @override
  String get homeDelivery => 'Home delivery';

  @override
  String get availableProduct => 'Available product';

  @override
  String get allProductsHighQuality => 'All products are high quality';

  @override
  String get certifiedOriginalProducts =>
      'Certified original products for your pigeons\' health';

  @override
  String get activeOffers => 'Active offers';

  @override
  String get suggestedForYou => 'Suggested for you';

  @override
  String get more => 'More';

  @override
  String get followedAlt => 'Followed';

  @override
  String get noProducts => 'No products';

  @override
  String productsCount(int count) {
    return '$count products';
  }

  @override
  String get newest => 'Newest';

  @override
  String get priceLowToHigh => 'Price: low to high';

  @override
  String get priceHighToLow => 'Price: high to low';

  @override
  String get sort => 'Sort';

  @override
  String reviewsCount(int count) {
    return '($count reviews)';
  }

  @override
  String get benefits => 'Benefits';

  @override
  String get myInsights => 'My Insights';

  @override
  String get insightsLoadError => 'Failed to load insights';

  @override
  String get closedAuctions => 'Closed auctions';

  @override
  String get totalOffersReceived => 'Total offers received';

  @override
  String get uniqueBidders => 'Unique bidders';

  @override
  String get completedSales => 'Completed sales';

  @override
  String get pendingPaymentRequests => 'Pending payment requests';

  @override
  String get listedProducts => 'Listed products';

  @override
  String get pendingOrders => 'Pending orders';

  @override
  String get lowStock => 'Low stock';

  @override
  String get engagement => 'Engagement';

  @override
  String get totalFollowers => 'Total followers';

  @override
  String get newFollowers7Days => 'New followers (7 days)';

  @override
  String get activeConversations => 'Active conversations';

  @override
  String get unreadMessages => 'Unread messages';

  @override
  String get profileViews7Days => 'Profile views (7 days)';

  @override
  String get auctionViews7Days => 'Auction views (7 days)';

  @override
  String get marketViews7Days => 'Market views (7 days)';

  @override
  String get trust => 'Trust';

  @override
  String get ratingsCount => 'Ratings count';

  @override
  String get newReviews7Days => 'New reviews (7 days)';

  @override
  String get badges => 'Badges';

  @override
  String get package => 'Package';

  @override
  String get currentPackage => 'Current package';

  @override
  String get packageNumber => 'Package number';

  @override
  String get subscriptionStatus => 'Subscription status';

  @override
  String get inactive => 'Inactive';

  @override
  String get remainingAuctionQuota => 'Remaining auction quota';

  @override
  String get remainingMarketQuota => 'Remaining market quota';

  @override
  String get remainingPackagePoints => 'Remaining package points';

  @override
  String get promotedAuctions => 'Promoted auctions';

  @override
  String get promotedProducts => 'Promoted products';

  @override
  String get packageExpiryDate => 'Package expiry date';

  @override
  String get activeOnly => 'Active only';

  @override
  String get previous => 'Previous';

  @override
  String get badgesLoadError => 'Failed to load badges';

  @override
  String get noBadgesYet => 'No badges yet';

  @override
  String get completeDealsForBadges =>
      'Complete deals and interact with the platform to earn badges';

  @override
  String get expired => 'Expired';

  @override
  String get enterValidPrice => 'Please enter a valid price';

  @override
  String get viewPackages => 'View Packages';

  @override
  String get createNewAuction => 'Create New Auction';

  @override
  String get auctionData => 'Auction Data';

  @override
  String get auctionTitleFieldLabel => 'Auction Title *';

  @override
  String get auctionTitleExample => 'Example: premium racing pigeon';

  @override
  String get auctionDescBriefHint => 'Write a brief auction description';

  @override
  String get auctionImage => 'Auction Image';

  @override
  String get auctionTypeField => 'Auction Type';

  @override
  String get chooseStartDateTime => 'Choose start date and time';

  @override
  String get chooseEndDateTime => 'Choose end date and time';

  @override
  String get minBidField => 'Minimum Bid';

  @override
  String get tagsFieldLabel => 'Tags';

  @override
  String get auctionSettings => 'Auction Settings';

  @override
  String get additionalFeaturesTitle => 'Additional Features';

  @override
  String get auctionModeNormalTitle => 'Regular Auction';

  @override
  String get auctionModeNormalDesc =>
      'Open bidding, full payment within 48 hours after winning.';

  @override
  String get auctionModeConditionalTitle => 'Conditional Auction';

  @override
  String get auctionModeConditionalDesc =>
      'When bidding, you can choose between a normal bid (full payment within 48 hours upon winning) or a conditional bid with a deposit (deposit paid within 60 minutes to reserve the bird, then the rest within the following period).';

  @override
  String get auctionModeSilentTitle => 'Silent Auction';

  @override
  String get auctionModeSilentDesc =>
      'Bidders can\'t see the current price or other offers — only the winner is announced when the auction ends.';

  @override
  String get auctionModeRequiredError => 'Please select an auction type';

  @override
  String get autoExtend => 'Auto Extend';

  @override
  String get autoExtendDesc =>
      'Automatically extend when bids arrive near the end';

  @override
  String get autoExtendOnHint =>
      'If a bid is placed in the last 10 minutes, the auction is extended by 5 minutes each time';

  @override
  String get autoExtendOffHint => 'Auction extension is disabled';

  @override
  String get extensionDuration => 'Extension Duration';

  @override
  String get depositRequired => 'Deposit Required';

  @override
  String get depositRequiredDesc => 'Require a deposit to confirm bids';

  @override
  String get paymentDeadlineDays => 'Payment Deadline Days';

  @override
  String birdsCount(Object arg0) {
    return 'Birds: $arg0';
  }

  @override
  String get createAuction => 'Create Auction';

  @override
  String get nextArrow => 'Next →';

  @override
  String get settings => 'Settings';

  @override
  String get birds => 'Birds';

  @override
  String get chick => 'Chick';

  @override
  String amountDisplay(Object arg0) {
    return 'Amount: $arg0 EGP';
  }

  @override
  String get viewPaymentDetails => 'View Payment Details';

  @override
  String minBidDisplay(Object arg0) {
    return 'Minimum bid: $arg0';
  }

  @override
  String myBidDisplay(Object arg0) {
    return 'Your current bid: $arg0';
  }

  @override
  String get yourAuctionCannotBid => 'You cannot bid on your own auction';

  @override
  String get auctionNotStartedYet => 'Auction has not started yet';

  @override
  String wonAuction(Object arg0) {
    return 'You won auction #$arg0';
  }

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String minBidValidation(Object arg0) {
    return 'Bid must be at least $arg0';
  }

  @override
  String get minimumLabel => 'Minimum';

  @override
  String get orderConfirmationTitle => 'Order Confirmation';

  @override
  String get orderSentSuccess => 'Order sent successfully';

  @override
  String get awaitingSellerApproval => 'Awaiting seller approval';

  @override
  String orderNumber(Object arg0) {
    return 'Order #$arg0';
  }

  @override
  String get statusLabel => 'Status';

  @override
  String get backToHome => 'Back to Home';

  @override
  String quantityLabel(Object arg0) {
    return 'Quantity: $arg0';
  }

  @override
  String get orderDetails => 'Order Details';

  @override
  String sellerName(Object arg0) {
    return 'Seller: $arg0';
  }

  @override
  String cashbackEarned(Object arg0) {
    return 'Cashback earned: $arg0';
  }

  @override
  String cashbackRedeemed(Object arg0) {
    return 'Cashback redeemed: $arg0';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusApproved => 'Approved';

  @override
  String get orderItemRejected => 'Rejected by seller';

  @override
  String get paymentUnderReview => 'Payment under review';

  @override
  String get statusPartialRejected => 'Partially rejected';

  @override
  String orderSummary(Object arg0, Object arg1) {
    return '$arg0 items - $arg1';
  }

  @override
  String orderItemSummary(Object arg0, Object arg1) {
    return '$arg0 × $arg1';
  }

  @override
  String orderTotalSar(Object arg0) {
    return 'Total: $arg0 SAR';
  }

  @override
  String get pointsLoyaltyLoadError =>
      'Could not load loyalty data from the server';

  @override
  String get pointsSystemTitle => 'PP Coins System';

  @override
  String get pointsSystemSubtitle =>
      'Earn points and redeem them for exclusive rewards';

  @override
  String get currentBalance => 'Current balance';

  @override
  String pointsAmount(Object count) {
    return '$count points';
  }

  @override
  String get pointsTabLabel => '🪙  Points';

  @override
  String get rewardsTabLabel => '🎁  Rewards';

  @override
  String get totalPoints => 'Total points';

  @override
  String get loyaltyPoints => 'Loyalty points';

  @override
  String get packagePoints => 'Package points';

  @override
  String get pointsLog => 'Points log';

  @override
  String get noPointTransactions => 'No point transactions yet';

  @override
  String get viewAllTransactions => 'View all transactions';

  @override
  String get howEarnPoints => 'How do you earn points?';

  @override
  String get pointsValue => 'Points value';

  @override
  String get pointsExpiryNote =>
      'Points are valid for one year from the earning date. They are added automatically after each completed action.';

  @override
  String get earnCompleteSalePurchase => 'Complete a sale or purchase';

  @override
  String get earnCompleteSalePurchaseSub => 'For each completed deal';

  @override
  String get earnPayOnTime => 'Pay on time';

  @override
  String get earnPayOnTimeSub => 'Within the payment deadline';

  @override
  String get earnFiveStarRating => '5-star rating';

  @override
  String get earnFiveStarRatingSub => 'From the buyer or seller';

  @override
  String get earnInviteFriend => 'Invite a friend';

  @override
  String get earnInviteFriendSub =>
      'When they register and complete their first deal';

  @override
  String get earnAddDigitalId => 'Add a bird digital ID';

  @override
  String get earnAddDigitalIdSub => 'First time for each bird';

  @override
  String get earnShareAuction => 'Share an auction';

  @override
  String get earnShareAuctionSub => 'Via WhatsApp or Twitter';

  @override
  String get earnDailyLogin => 'Daily login';

  @override
  String get earnDailyLoginSub => 'Once per day';

  @override
  String get pointsForCustomer => 'Customer Points';

  @override
  String get pointsForSeller => 'Seller Points';

  @override
  String get earnCompletePurchase => 'Complete a Purchase';

  @override
  String get earnCompletePurchaseSub => 'For each completed purchase';

  @override
  String get earnCompleteSale => 'Complete a Sale';

  @override
  String get earnCompleteSaleSub => 'For each completed sale';

  @override
  String get pointsValueDiscountPublish5 => '5 SAR discount on publishing fees';

  @override
  String get pointsValueDiscountDeal10 => '10 SAR discount on any deal';

  @override
  String get pointsValueFreeWeek => 'Free subscription for one week';

  @override
  String get pointsValueAdUpgrade2 => 'Free ad upgrade × 2';

  @override
  String get pointsValueTrustedSellerBadge =>
      '\"Trusted Seller\" badge for one month';

  @override
  String get pointsValueFreeMonth => 'Free subscription for a full month';

  @override
  String get pointsValueHomepageFeaturedAd => 'Featured ad on the home page';

  @override
  String get pointsValueVipThreeMonths => 'VIP membership for 3 months';

  @override
  String get myBadgesSection => 'My badges';

  @override
  String get noEarnedBadges => 'No earned badges yet';

  @override
  String get availableBadges => 'Available badges';

  @override
  String get howGetReward => 'How do you get a reward?';

  @override
  String get membershipLevels => 'Membership levels';

  @override
  String get rewardAuctionFeeDiscount => 'Auction fee discount';

  @override
  String get rewardAuctionFeeDiscountSub =>
      '10% discount on publishing any auction';

  @override
  String get rewardDiscountsCategory => 'Discounts';

  @override
  String get rewardFreeWeeklySubscription => 'Free weekly subscription';

  @override
  String get rewardFreeWeeklySubscriptionSub =>
      'Basic seller package subscription for 7 days';

  @override
  String get rewardSubscriptionsCategory => 'Subscriptions';

  @override
  String get rewardAdUpgrade => 'Ad upgrade';

  @override
  String get rewardAdUpgradeSub =>
      'Your ad appears at the top of search results for 3 days';

  @override
  String get rewardPromotionCategory => 'Promotion';

  @override
  String get rewardTrustedSellerBadge => 'Trusted seller badge';

  @override
  String get rewardTrustedSellerBadgeSub =>
      'A blue badge appears beside your name for one month';

  @override
  String get rewardFeaturesCategory => 'Features';

  @override
  String get rewardFreeMonthlySubscription => 'Free monthly subscription';

  @override
  String get rewardFreeMonthlySubscriptionSub =>
      'Professional seller package subscription for one month';

  @override
  String get rewardFeaturedHomepageAd => 'Featured ad - home page';

  @override
  String get rewardFeaturedHomepageAdSub =>
      'Your auction appears in the home page banner for one day';

  @override
  String get rewardVipMembership => 'VIP membership';

  @override
  String get rewardVipMembershipSub =>
      'All benefits + priority support + permanent 15% discount';

  @override
  String get redeem => 'Redeem';

  @override
  String get howRedeemEarnPoints =>
      'Earn points by completing deals and daily activities';

  @override
  String get howRedeemChooseReward =>
      'Choose the reward you want from the catalog below';

  @override
  String get howRedeemTapRedeem =>
      'Tap \"Redeem\" and points will be deducted and the reward activated immediately';

  @override
  String get howRedeemRewardAppears =>
      'The reward appears automatically in your account within minutes';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierBronzeRange => '0-499 points';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierSilverRange => '500-1,999 points';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierGoldRange => '2,000-4,999 points';

  @override
  String get tierVipRange => '5,000+ points';

  @override
  String get redeemableOffersSection => 'Points Prizes';

  @override
  String get pointsPrizeSectionEmpty =>
      'No prizes currently redeemable with points.';

  @override
  String pointsPrizeConfirmMessage(Object cost) {
    return 'This will deduct $cost points from your balance to get this prize.';
  }

  @override
  String get pointsPrizeSuccessTitle => 'Prize redeemed!';

  @override
  String pointsPrizeNewBalance(Object balance) {
    return 'New balance: $balance points';
  }

  @override
  String pointsPrizeRemainingLeft(Object count) {
    return '$count left';
  }

  @override
  String get pointsPrizeUsageBadge =>
      'A new badge will be added to your profile right after redeeming.';

  @override
  String get pointsPrizeUsageDiscount =>
      'You\'ll get a discount voucher ready to use on app purchases only.';

  @override
  String get pointsPrizeUsageFreeScan =>
      'You\'ll get a free pedigree scan credit — your next OCR scan won\'t use up your package quota.';

  @override
  String get pointsPrizeUsageFreeUpload =>
      'You\'ll get a free manual bird-add credit — your next manual add won\'t use up your package quota.';

  @override
  String redeemDiscountVoucherCta(Object cost) {
    return 'Redeem $cost points for this discount';
  }

  @override
  String redeemCashbackVoucherCta(Object cost) {
    return 'Redeem $cost points for this cashback';
  }

  @override
  String confirmRedeemOfferMessage(Object cost) {
    return '$cost points will be deducted from your balance to activate this voucher.';
  }

  @override
  String redeemOfferSuccess(Object cost) {
    return '$cost points redeemed successfully';
  }

  @override
  String get redeemPackageWithPointsBannerTitle =>
      'Redeem a free package with points';

  @override
  String get redeemPackageWithPointsBannerSubtitle =>
      'Use your points instead of manual payment';

  @override
  String get membershipLevelSectionTitle => 'Your membership level';

  @override
  String membershipLevelOrdersToNext(Object count, Object label) {
    return '$count more completed orders to reach $label';
  }

  @override
  String get membershipLevelMaxReached => 'You\'ve reached the highest level';

  @override
  String membershipDiscountPerk(Object percent) {
    return '$percent% discount on completed orders';
  }

  @override
  String membershipCashbackPerk(Object percent) {
    return '$percent% cashback on completed orders';
  }

  @override
  String get levelBasic => 'Basic';

  @override
  String get levelVerified => 'Verified';

  @override
  String get levelReliable => 'Reliable';

  @override
  String get levelGolden => 'Golden';

  @override
  String get levelElite => 'Elite';

  @override
  String get levelLegendary => 'Legendary';

  @override
  String get manualPaymentWithProofOption => 'Manual payment with proof';

  @override
  String get paidWithPointsLabel => 'Paid with points';

  @override
  String get orderItemBreakdownTitle => 'Price breakdown';

  @override
  String get grossTotalLabel => 'Original price';

  @override
  String get discountAppliedLabel => 'Discount applied';

  @override
  String get convertCashbackToPoints => 'Convert cashback to PP points';

  @override
  String get cashbackConversionRate => 'Each 1 cashback = 20 PP points';

  @override
  String cashbackConversionSuccess(Object count) {
    return 'Done! You earned $count PP points';
  }

  @override
  String get tryAgainError => 'An error occurred, please try again';

  @override
  String get cashbackBalanceLabel => 'Cashback balance:';

  @override
  String get cashbackAmountHint => 'Enter amount (cashback)';

  @override
  String get convertNow => 'Convert now';

  @override
  String get pointsTransactionFallback => 'Points transaction';

  @override
  String balanceAfterTransaction(Object balance) {
    return 'Balance after transaction: $balance';
  }

  @override
  String get revoked => 'Revoked';

  @override
  String thresholdLabel(Object value) {
    return 'Threshold: $value';
  }

  @override
  String get earnedBadge => 'Earned ✓';

  @override
  String get available => 'Available';

  @override
  String get welcomeBackGeneric => 'Welcome back! 👋';

  @override
  String welcomeWithName(String name) {
    return 'Hello $name 👋';
  }

  @override
  String get homeTickerWelcomeToApp => 'Welcome to PP App';

  @override
  String get homeTickerCustomerMarket =>
      'Discover live auctions, trusted breeders, and champion birds';

  @override
  String get homeTickerSellerTools =>
      'Manage your birds, auctions, listings, and seller tools';

  @override
  String get homeTickerTrustedCommunity =>
      'A trusted community for pigeon lovers';

  @override
  String get noPackage => 'No package';

  @override
  String get viewAll => 'View All';

  @override
  String get activitySummary => 'Activity Summary';

  @override
  String get viewAllStats => 'View All Stats';

  @override
  String get myListedBirds => 'My Listed Birds';

  @override
  String get noAuctionsAddedYet => 'No auctions added yet';

  @override
  String get noBirdsAddedYet => 'No birds added yet';

  @override
  String endsInDays(int count) {
    return 'Ends in $count day(s)';
  }

  @override
  String endsInHours(int count) {
    return 'Ends in $count hour(s)';
  }

  @override
  String endsInMinutes(int count) {
    return 'Ends in $count minute(s)';
  }

  @override
  String get fixedPriceBirds => 'Fixed-Price Birds';

  @override
  String get kmUnit => 'km';

  @override
  String get platformFeatures => 'Platform Features';

  @override
  String get auctionSystem => 'Auction System';

  @override
  String get auctionSystemSub => 'Live and advanced bidding';

  @override
  String get ownershipRecordProtected => 'Protected & tamper-proof';

  @override
  String get marketSubtitle => 'Feed, medicine, supplies';

  @override
  String get pointsAndLoyalty => 'Points & Loyalty';

  @override
  String get pointsAndLoyaltySub => 'Earn with every transaction';

  @override
  String get referralCodeHint => 'Code: PIGEON123';

  @override
  String get copied => 'Copied';

  @override
  String get copy => 'Copy';

  @override
  String get sellerRole => 'Seller';

  @override
  String get buyerRole => 'Buyer';

  @override
  String get breedersYouMayKnow => 'Breeders You May Know';

  @override
  String get auctionCountUnit => 'auction';

  @override
  String get upcomingAuctions => 'Upcoming Auctions';

  @override
  String get auctionsComingSoonBanner => 'Auctions coming soon – stay ready!';

  @override
  String get countdownSecond => 'sec';

  @override
  String get countdownMinute => 'min';

  @override
  String get countdownHour => 'hr';

  @override
  String get countdownDay => 'day';

  @override
  String get providerFeatures => 'Provider Features';

  @override
  String get sellerActivationRequired =>
      'Note: Seller account activation is required before full publishing.';

  @override
  String get digitalIdVideoRequired =>
      'Note: Digital ID and video are mandatory before publishing any auction';

  @override
  String get addAuctionWithDigitalId => 'Add Auction with Digital ID';

  @override
  String get addAuctionWithDigitalIdSub =>
      'Link the bird to a verified digital ID';

  @override
  String get viewDigitalId => 'View Digital ID';

  @override
  String get viewDigitalIdSub => 'QR Code + Ring Number';

  @override
  String get mandatoryVideo => 'Mandatory Video';

  @override
  String get mandatoryVideoSub => '4 required stages';

  @override
  String get importantNotifications => 'Important Notifications';

  @override
  String newCountBadge(int count) {
    return '$count new';
  }

  @override
  String get noRecentNotifications => 'No recent notifications';

  @override
  String get newBadge => 'New';

  @override
  String get myBirds => 'My Birds';

  @override
  String get addProductToStore => 'Add Product to Store';

  @override
  String get followers => 'Followers';

  @override
  String get manageFollowers => 'Manage followers';

  @override
  String get noFollowersYet => 'No followers yet';

  @override
  String get removeFollower => 'Remove follower';

  @override
  String removeFollowerConfirm(String username) {
    return 'Remove $username from your room\'s followers?';
  }

  @override
  String get remove => 'Remove';

  @override
  String get bidsLabel => 'Bids';

  @override
  String get myToolsAndFeatures => 'My Tools & Features';

  @override
  String get toolsPageSubtitle =>
      'Notifications · publishing requirements · advanced tools';

  @override
  String get sellerProviderTools => 'Provider Tools';

  @override
  String get multiRoomManagement => 'Multi-Room Management';

  @override
  String get newBadgeLabel => 'NEW';

  @override
  String get multiRoomDesc => 'Create and manage multiple auction rooms';

  @override
  String get threePackages => '3 packages';

  @override
  String get fullCustomization => 'Full customization';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get viewOwnershipRecord => 'View Ownership Record';

  @override
  String get ownershipRecordFull => 'Full record of all transfers';

  @override
  String get ownershipTransfer => 'Ownership Transfer';

  @override
  String get ownershipTransferStages =>
      '3 stages: payment ← delivery ← confirmation';

  @override
  String get recordProtectionLabel => 'Record protection:';

  @override
  String get tamperProof => 'Tamper-proof';

  @override
  String get visibleToSellerBuyerOnly => 'Visible only to seller and buyer';

  @override
  String get autoDeleteAfter7Days => 'Auto-deleted after 7 days';

  @override
  String get manualDeleteAfterMonth => 'Manual delete after 1 month (seller)';

  @override
  String get perInviteLabel => 'per invite';

  @override
  String get earningsLabel => 'Earnings';

  @override
  String get invitesLabel => 'Invites';

  @override
  String get scanBirdCardTooltip => 'Scan bird card';

  @override
  String get serviceProvider => 'Service Provider';

  @override
  String get statsPageTitle => 'Statistics';

  @override
  String get fullPerformanceDashboard => 'Full Performance Dashboard';

  @override
  String get loftSubscribersLabel => 'Subscribers';

  @override
  String get loftTotalBirdsLabel => 'Total birds';

  @override
  String get miniKpiAuctions => 'auctions';

  @override
  String get miniKpiSales => 'sales';

  @override
  String get miniKpiOrders => 'orders';

  @override
  String get miniKpiListings => 'listings';

  @override
  String get todayStats => 'Today\'s Stats';

  @override
  String get activeAuctionsLabel => 'Active Auctions';

  @override
  String get trendFromYesterday => '+2 from yesterday';

  @override
  String get totalSalesLabel => 'Total Sales';

  @override
  String get auctionPlusStore => 'Auction + Store';

  @override
  String get needsReview => 'Needs review';

  @override
  String get activeListingsLabel => 'Active Listings';

  @override
  String get totalPublished => 'Total published';

  @override
  String get balanceAndPoints => 'Balance & Points';

  @override
  String get currentBalanceLabel => 'Current Balance';

  @override
  String get loyaltyPointsLabel => 'Loyalty Points';

  @override
  String get weeklyPerformance => 'Weekly Performance';

  @override
  String get last7DaysSales => 'Sales over the last 7 days';

  @override
  String get accountHealth => 'Account Health';

  @override
  String get accountActivation => 'Account Activation';

  @override
  String get basicPublishingRequirement => 'Required before publishing';

  @override
  String get digitalIdSubtitle => 'QR Code + Ring Number';

  @override
  String get mandatoryVideoLabel => 'Mandatory Video';

  @override
  String get fourStagesRequired => '4 required stages';

  @override
  String get addAuctionLabel => 'Add Auction';

  @override
  String get firstAuctionOnPlatform => 'Your first auction on the platform';

  @override
  String get recentActivities => 'Recent Activities';

  @override
  String get controlCenter => 'Control Center';

  @override
  String get toolsPageTagline =>
      'Your notifications • features • tools in one place';

  @override
  String get featuresChip => 'Features';

  @override
  String get toolsChip => 'Tools';

  @override
  String get myProducts => 'My Products';

  @override
  String get manageProductsInStore =>
      'Add and manage your products in the store';

  @override
  String myAuctionsWithCount(int count) {
    return 'My Auctions ($count)';
  }

  @override
  String activeTabWithCount(int count) {
    return 'Active ($count)';
  }

  @override
  String endedTabWithCount(int count) {
    return 'Ended ($count)';
  }

  @override
  String get noEndedAuctions => 'No ended auctions';

  @override
  String get noActiveAuctions => 'No active auctions';

  @override
  String get endedAuctionsWillAppearHere => 'Ended auctions will appear here';

  @override
  String get createFirstAuction =>
      'Create your first auction to showcase your birds';

  @override
  String timeLabelDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String timeLabelHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String timeLabelMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get auctionTypeDefault => 'Auction';

  @override
  String get availableForAuction => 'Available for auction';

  @override
  String get inAuction => 'In auction';

  @override
  String get noBirdsYet => 'No birds yet';

  @override
  String get addBirdsToAuctionsAndMarket =>
      'Add your birds to showcase them in auctions and the market';

  @override
  String get noBirdsWithFilter => 'No birds match this filter';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get availableBadge => 'Available';

  @override
  String get daySun => 'Sun';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String bidsCountLabel(int count) {
    return '$count bid(s)';
  }

  @override
  String get usedPackageLabel => 'Package used';

  @override
  String get addNewBirdTitle => 'Add New Bird';

  @override
  String get addNewBirdSubtitle =>
      'Create a new bird profile and add it to the auction';

  @override
  String get chooseFromMyBirds => 'Selection of my birds';

  @override
  String get chooseFromMyBirdsSub =>
      'Choose an existing bird not listed in an auction or market';

  @override
  String get selectBirdTitle => 'Select a Bird';

  @override
  String get myBirdsAvailableForAuction =>
      'My birds available to add to the auction';

  @override
  String get noBirdsAvailable => 'No birds available';

  @override
  String get allBirdsListed =>
      'All your birds are already listed in auctions or the market';

  @override
  String get noActivePackageWarning =>
      'No active package — creation will be rejected';

  @override
  String get subscribeBtn => 'Subscribe';

  @override
  String packagePointsInfo(int remaining, int cost) {
    return '$remaining points remaining · Auction cost: $cost points';
  }

  @override
  String get endingSoonFilter => 'Ending soon 🕐';

  @override
  String get myAuctionsFilter => 'My auctions ✈️';

  @override
  String activeAuctionsCount(int count) {
    return '$count active auction(s)';
  }

  @override
  String get loadingMore => 'Loading more...';

  @override
  String auctionCountBadge(int count) {
    return '$count auction(s)';
  }

  @override
  String allAuctionsLoaded(int count) {
    return 'All auctions loaded ($count)';
  }

  @override
  String get myBidsTooltip => 'My bids';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get pointsHistoryTitle => 'Points History';

  @override
  String get pointsLoadError =>
      'Failed to load history. Check your connection and try again.';

  @override
  String pointsPaginationLabel(int from, int to, int count) {
    return '$from–$to of $count';
  }

  @override
  String pointsBalanceAfter(int balance) {
    return 'Balance: $balance';
  }

  @override
  String get noPointsTransactions => 'No points transactions yet';

  @override
  String get cashbackHistoryTitle => 'Cashback History';

  @override
  String get cashbackBalanceTitle => 'Cashback Balance';

  @override
  String get egpCurrency => 'EGP';

  @override
  String get discount => 'Discount';

  @override
  String get cashback => 'Cashback';

  @override
  String get sellerLabel => 'Seller';

  @override
  String get noCashbackTransactionsYet => 'No transactions yet';

  @override
  String get cashbackTransactionsWillAppear =>
      'Cashback transactions will appear here after purchases are completed';

  @override
  String get followersAuctions => 'Followed Auctions';

  @override
  String get whoIFollow => 'Who I Follow';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get noFollowedAuctionsYet => 'No auctions yet';

  @override
  String get followSellersToSeeAuctions =>
      'Follow sellers to see their auctions here first';

  @override
  String get discoverSellers => 'Discover Sellers';

  @override
  String compactHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String compactMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get packageFollowing => 'Package following';

  @override
  String get discovery => 'Discovery';

  @override
  String get editBird => 'Edit Bird';

  @override
  String get pigeonBasicData => 'Basic bird data';

  @override
  String get ringNumberRequired => 'Ring number *';

  @override
  String get breedRequired => 'Breed *';

  @override
  String get breedHint => 'Example: racing pigeon';

  @override
  String get genderRequired => 'Gender *';

  @override
  String get optionalData => 'Optional data';

  @override
  String get chooseHatchDate => 'Choose hatch date';

  @override
  String get achievementsRequired => 'Achievements *';

  @override
  String get achievementsHint =>
      'Write the bird\'s most important achievements';

  @override
  String get staminaRequired => 'Stamina ability *';

  @override
  String get saleData => 'Sale data';

  @override
  String get displayName => 'Display name';

  @override
  String get displayNameHint => 'Name shown to buyers';

  @override
  String get priceEgpRequired => 'Price (EGP) *';

  @override
  String get priceHint => 'Example: 1500';

  @override
  String get flyingSpeedKmh => 'Flying speed (km/h)';

  @override
  String get flyingSpeedHint => 'Example: 75.5';

  @override
  String get birdStatus => 'Bird status';

  @override
  String get pedigreeData => 'Pedigree data';

  @override
  String get fatherRingOptional => 'Father number (optional)';

  @override
  String get motherRingOptional => 'Mother number (optional)';

  @override
  String get birdIdHint => 'Bird ID';

  @override
  String get saving => 'Saving...';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get nextAddPhotos => 'Next - Add Photos';

  @override
  String get listInMarket => 'List in market';

  @override
  String get listInMarketDesc => 'The bird will appear to buyers in the market';

  @override
  String get auction => 'This auction accepts only one bird';

  @override
  String get adfMnIla => 'Add 2 to 10 birds — each bird is bid independently';

  @override
  String get pairType =>
      'Add one bird, then choose a pair from the bird card (male + female)';

  @override
  String get pairType2 =>
      'Breeding Auction — One bird with a pair (male + female) from the bird card';

  @override
  String get racingType => 'Add at least two birds to the racing group';

  @override
  String get packageLabel => 'Bouquet';

  @override
  String get pointsLabel => 'points';

  @override
  String get singleType => 'individual';

  @override
  String get multipleType => 'Multiple';

  @override
  String get pairType3 => 'husband';

  @override
  String get breedingType => 'reproduction';

  @override
  String get racingType2 => 'race';

  @override
  String get add => 'Add a new bird';

  @override
  String get auction2 => 'Create a new bird\'s data and add it to the auction';

  @override
  String get chooseBird =>
      'Choose an existing bird that is not listed at an auction or store';

  @override
  String get notSpecified => 'Not specified';

  @override
  String sna(Object years) {
    return '$years year';
  }

  @override
  String get aqlMnSna => 'Less than a year';

  @override
  String get notAvailable2 => 'Not available';

  @override
  String get no => 'There is no description.';

  @override
  String get no2 => 'Note to seller (optional)';

  @override
  String get no3 => 'This is your auction — you can\'t bid';

  @override
  String get auctionEnded2 => 'The auction has ended';

  @override
  String get auctionNotStarted => 'The auction has not started yet';

  @override
  String get sold => 'Sold';

  @override
  String get sold2 => 'Unsold';

  @override
  String get active => 'active';

  @override
  String get expired2 => 'finished';

  @override
  String get upcoming => 'coming';

  @override
  String get enterValidNumber2 => 'Enter a valid number';

  @override
  String minimumBid(Object value) {
    return 'Minimum $value';
  }

  @override
  String get minimumBid2 => 'minimum';

  @override
  String get currentPrice2 => 'Current price';

  @override
  String jM(Object value) {
    return '$value EGP';
  }

  @override
  String get minimumBid3 => 'minimum';

  @override
  String jM2(Object value) {
    return '$value EGP';
  }

  @override
  String get jM3 => 'J.M';

  @override
  String get all2 => 'everyone';

  @override
  String get ynthyQryba => 'Ends soon 🕐';

  @override
  String get auction3 => 'My auctions ✈️';

  @override
  String no4(Object _searchQuery) {
    return 'No results for \"$_searchQuery\"';
  }

  @override
  String get loading => 'Load more';

  @override
  String get loading2 => 'Loading...';

  @override
  String get myBids2 => 'My bids';

  @override
  String get refresh => 'to update';

  @override
  String sna2(Object years) {
    return '$years year';
  }

  @override
  String get buyer => 'Buyer';

  @override
  String get user => 'user';

  @override
  String shhr(int floor) {
    return '$floor month';
  }

  @override
  String ywm(int inDays) {
    return '$inDays day';
  }

  @override
  String saaa(int inHours) {
    return '$inHours Hour';
  }

  @override
  String get now2 => 'now';

  @override
  String get loading3 => 'Failed to load messages';

  @override
  String get errorOccurred2 => 'An error occurred';

  @override
  String get now3 => 'now';

  @override
  String mnthD(int inMinutes) {
    return 'Since $inMinutes d';
  }

  @override
  String mnthS(int inHours) {
    return 'Since $inHours Q';
  }

  @override
  String mnthAyam(int inDays) {
    return '$inDays days ago';
  }

  @override
  String get paymentRejectionDispute => 'Objection to refusal of payment';

  @override
  String get postSaleComplaint => 'After-sales complaint';

  @override
  String get submitComplaint => 'File a complaint';

  @override
  String get submit => 'Sending...';

  @override
  String get submitComplaintAction => 'Submit a complaint';

  @override
  String shkwa(Object id) {
    return 'Complaint #$id';
  }

  @override
  String get complaintNumber => 'Complaint number';

  @override
  String get paymentRequest => 'Payment request';

  @override
  String get type => 'Type';

  @override
  String get creationDate => 'Creation date';

  @override
  String get resolutionDate => 'Solution date';

  @override
  String get cancel2 => 'Cancellation date';

  @override
  String get no5 => 'There is no description';

  @override
  String get complaints => 'Complaints';

  @override
  String get following => 'Who do I follow?';

  @override
  String almrbwnAlmtabawn(int length) {
    return 'Followed breeders ($length)';
  }

  @override
  String albaqatAlmtabaa(int length) {
    return 'Follow-up packages ($length)';
  }

  @override
  String get peopleMayKnow => 'Breeders you may know';

  @override
  String get refresh2 => 'to update';

  @override
  String get room => 'room';

  @override
  String get listed => 'Shown';

  @override
  String get search2 => 'Search by room or country name';

  @override
  String get auction4 => 'Auction';

  @override
  String get item => 'component';

  @override
  String get rating => 'evaluation';

  @override
  String get no6 => 'There are no rooms currently available';

  @override
  String get no7 => 'No matching results found';

  @override
  String get search3 => 'Try searching by another name or a different country';

  @override
  String get refresh3 => 'Swipe down to refresh and try again';

  @override
  String get room2 => 'room';

  @override
  String mrbyMhtrfMn(String country) {
    return 'Professional breeder from $country';
  }

  @override
  String get hmamZajl => 'Carrier pigeon';

  @override
  String get mrbyMhtrf => 'Professional breeder';

  @override
  String get auction5 => 'Auctions';

  @override
  String get pairType4 => 'Breeding pair auction';

  @override
  String get auction6 => 'Belgian homing auction';

  @override
  String get sarMbdyyJM => 'Starting price: EGP 5,000';

  @override
  String get sarMbdyyJM2 => 'Starting price: EGP 12,000';

  @override
  String get klAlanwaa => 'All types';

  @override
  String get thanya => 'second';

  @override
  String get dqyqa => 'minute';

  @override
  String get saaa2 => 'hour';

  @override
  String get ywm2 => 'day';

  @override
  String get alryysya => 'Home';

  @override
  String get auction7 => 'Auctions';

  @override
  String get almtjr => 'Store';

  @override
  String get rooms => 'Rooms';

  @override
  String get sellersNavLabel => 'Sellers';

  @override
  String get alntayj => 'Results';

  @override
  String get alsaaa => 'Timer';

  @override
  String get brnamjAlwft => 'Electronic Clock';

  @override
  String get brnamjAlloft => 'LOFT M';

  @override
  String get active2 => 'Active auctions';

  @override
  String get tnthyQryba => 'Expires soon';

  @override
  String alawsma(int length) {
    return 'Decorations ($length)';
  }

  @override
  String get mlgha => 'Canceled';

  @override
  String get sjlAjlaAlhz => 'Lucky Wheel history';

  @override
  String get tmAlfwz => 'Won done';

  @override
  String get lmTfz => 'You didn\'t win';

  @override
  String get loading4 => 'An error occurred in loading the wheel';

  @override
  String get auction8 =>
      'You get a free spin after your auction ends with a paid sale';

  @override
  String get auction9 =>
      'You got a free spin after participating in the auction';

  @override
  String get thanyna => '🎉 Congratulations!';

  @override
  String get jrbHzkMraAkhra => '🎲 Try your luck again!';

  @override
  String get betterLuckNextTime => '🍀 Better luck next time';

  @override
  String get rayaAstlmJayztk => 'amazing! Receive your award';

  @override
  String get upcoming2 => 'Well, next time';

  @override
  String get spinAgain => '🎰 Spin Again!';

  @override
  String spinAttemptsRemaining(int count) {
    return '$count attempts remaining';
  }

  @override
  String get prizeUsagePpCoins =>
      'PP Coins added to your balance — use them for discounts, rewards, and more.';

  @override
  String get prizeUsageDiscountOffer =>
      'A discount voucher has been added to your account. Apply it on app purchases only.';

  @override
  String get prizeUsageBadge =>
      'A new badge has been added to your profile. It will be visible to everyone on the platform.';

  @override
  String get prizeUsageFreePedigreeUpload =>
      'You\'ve earned a free pedigree upload — your next manually-added bird won\'t use your pedigree package quota.';

  @override
  String get prizeUsageFreePedigreeScan =>
      'You\'ve earned a free pedigree scan — your next AI-scanned pedigree won\'t use your pedigree package quota.';

  @override
  String get spinNowLabel => 'Spin Now';

  @override
  String get spinningLabel => 'Spinning...';

  @override
  String get noAttemptsLabel => 'No attempts available';

  @override
  String get noPrizesLabel => 'No prizes configured';

  @override
  String get availableAttemptsTitle => 'Available Attempts';

  @override
  String get canSpinNowHint => 'You can spin the wheel now.';

  @override
  String get earnAttemptsHint =>
      'Earn attempts from eligible auction activity.';

  @override
  String get noPrizesConfiguredHint => 'Wheel prizes are not configured yet.';

  @override
  String wheelSpinsAvailableCount(int count) {
    return '🎰 You have $count spins available!';
  }

  @override
  String get noPrizesWheelEmpty => 'No prizes';

  @override
  String get addPrizesToShowWheel =>
      'Add active Lucky Wheel prizes to show wheel items.';

  @override
  String get noPrizesYet => 'No wheel prizes yet';

  @override
  String get prizesListEmptyRefresh =>
      'The prize list is currently empty. Refresh the page to try again.';

  @override
  String get loading5 => 'Notifications failed to load';

  @override
  String tlbDfa(Object id) {
    return 'Payment request #$id';
  }

  @override
  String get rqmAltlb => 'order number';

  @override
  String get type2 => 'Type';

  @override
  String get almntj => 'Product';

  @override
  String get alfya => 'Category';

  @override
  String get buyer2 => 'Buyer name';

  @override
  String get auction10 => 'Auction lot number';

  @override
  String get item2 => 'Order item number';

  @override
  String get creationDate2 => 'Creation date';

  @override
  String get tarykhAlqbwl => 'Acceptance date';

  @override
  String get tarykhAlrfd => 'Date of rejection';

  @override
  String get no8 => 'Buyer Note';

  @override
  String get no9 => 'Seller Note';

  @override
  String get fthAlswra => 'Open the image';

  @override
  String get irfaqIthbatAldfa => 'Attach proof of payment';

  @override
  String get resubmitPaymentTitle => 'Resubmit Payment Request';

  @override
  String get resubmitPaymentSubtitle => 'Payment proof is required to resubmit';

  @override
  String get proofRequiredHint => 'Payment proof is required';

  @override
  String get resubmit => 'Resubmit';

  @override
  String shhadaNsb(Object id) {
    return 'Certificate of lineage #$id';
  }

  @override
  String get tmtAlmrajaa => 'Reviewed';

  @override
  String get save2 => 'The reviewed data has been saved successfully.';

  @override
  String get tmtAlmaalja => 'Processed';

  @override
  String get tmAstkhrajAlbyanatRajahaAdnah =>
      'Data were extracted. Check it out below.';

  @override
  String get fshlAltarfAltlqayy => 'Automatic recognition failed';

  @override
  String get lmYtmAltarfTlqayyaYmknk =>
      'It is not recognized automatically, you can review manually.';

  @override
  String get mrfwa => 'Up';

  @override
  String get jaryMaaljaAlmlf => 'The file is being processed.';

  @override
  String get save3 => 'Saving...';

  @override
  String get save4 => 'Save the review';

  @override
  String get shhadatAlnsb => 'Lineage certificates';

  @override
  String get rfaShhada => 'Upload a certificate';

  @override
  String get jaryAlrfa => 'Uploading...';

  @override
  String get tmtAlmrajaa2 => 'Reviewed';

  @override
  String get tmtAlmaalja2 => 'Processed';

  @override
  String get fshlMrajaaYdwya => 'OCR failed — manual review';

  @override
  String get mrfwa2 => 'Up';

  @override
  String get mshRmz => 'Scan the QR code';

  @override
  String get no10 => 'Flash';

  @override
  String get loading6 => 'Loading bird data...';

  @override
  String get wjhAlkamyraNhwRmzAla =>
      'Point the camera at the QR code on the bird\'s tag';

  @override
  String get delete2 => 'An error occurred while deleting';

  @override
  String get alhala => 'the condition';

  @override
  String get mwthq => 'Notarized ✓';

  @override
  String get loading7 => 'Unable to download lineage documents';

  @override
  String get jarAlmaalja => 'Processing';

  @override
  String get tmtAlmaalja3 => 'Processed';

  @override
  String get mraja => 'References';

  @override
  String get fshl => 'to fail';

  @override
  String wthyqa(Object id) {
    return 'Document #$id';
  }

  @override
  String get swrAlhmama => 'Pigeon photos';

  @override
  String get next2 => 'Next — live video recording';

  @override
  String get akhtyary => 'optional';

  @override
  String get mrajaaAlbyanat => 'Data review';

  @override
  String get almrajaaAlnhayya => 'Final review';

  @override
  String get albyanatAlasasya => 'Basic data';

  @override
  String get thkr => 'Male 🔵';

  @override
  String get antha => 'Female 🔴';

  @override
  String alswr(int length) {
    return 'Pictures ($length)';
  }

  @override
  String get fydywZajl => 'A live video';

  @override
  String get tmTsjylFydywZajlBnjah =>
      'Zajel video has been recorded successfully ✓';

  @override
  String get lmYtmTsjylAlfydywBad => 'The video has not been recorded yet';

  @override
  String racingType3(int length) {
    return 'Race results ($length)';
  }

  @override
  String get inshaAlhwyaAlrqmya => 'Create a digital identity';

  @override
  String get mktml => 'complete';

  @override
  String get naqs => 'minus';

  @override
  String get btaqaAltayr => 'Bird card';

  @override
  String get sraaAltyran => 'Airspeed';

  @override
  String get alqdraAlaAlthml => 'Endurance';

  @override
  String get almrby => 'Breeder';

  @override
  String get no11 => 'The whole body';

  @override
  String get no12 =>
      'Point the camera to capture the entire pigeon from the side';

  @override
  String get aljnahYmynYsar => 'Wing (right/left)';

  @override
  String get afrdAljnahWqrbhMnAlkamyra =>
      'Spread the wing and bring it close to the camera';

  @override
  String get alaynMakrw => 'eye (macro)';

  @override
  String get no13 => 'Bring the camera closer to the eye to capture details';

  @override
  String get takdMnWdwhArqamAldbla =>
      'Make sure the dial numbers are clear in the box at the bottom of the screen';

  @override
  String get rqmAldbla => 'Ring number';

  @override
  String get mtlwbIthnAlkamyra => 'Camera permission is required';

  @override
  String get no14 => 'No camera available';

  @override
  String get tathrTshghylAlkamyra => 'The camera could not be turned on';

  @override
  String get fshlDmjAlfydyw => 'Video merging failed';

  @override
  String get fshlDmjAlfydyw2 => 'Video merging failed';

  @override
  String get thabtSybdaAltsjylTlqayya =>
      'Fixed ✓ — Recording will start automatically';

  @override
  String get thbtAlkamyraLbdAltsjyl =>
      'Stabilize the camera to start recording';

  @override
  String get add2 => 'Add a new room';

  @override
  String get errorOccurred3 => 'An error occurred, try again';

  @override
  String get mthalHmamAlzajlAlthhby => 'Example: golden carrier pigeon';

  @override
  String get rooms2 => 'Enter the room name';

  @override
  String get no15 => 'The name is too short';

  @override
  String get no16 => 'Display name';

  @override
  String get asmkFyAlmnsa => 'Your name on the platform';

  @override
  String get no17 => 'Name required';

  @override
  String get akhtrDwltk => 'Choose your country';

  @override
  String get alamla => 'Currency';

  @override
  String get akhtrAlamla => 'Select currency';

  @override
  String get mntqaAlkhtr => 'Danger zone';

  @override
  String get msr => 'Egypt';

  @override
  String get alsawdya => 'Saudi Arabia';

  @override
  String get alimarat => 'The UAE';

  @override
  String get alkwyt => 'Kuwait';

  @override
  String get qtr => 'Qatar';

  @override
  String get albhryn => 'Bahrain';

  @override
  String get aman => 'Oman';

  @override
  String get alardn => 'Jordan';

  @override
  String get alaraq => 'Iraq';

  @override
  String get lbnan => 'Lebanon';

  @override
  String get swrya => 'Syria';

  @override
  String get flstyn => 'Palestine';

  @override
  String get alymn => 'Yemen';

  @override
  String get almghrb => 'Morocco';

  @override
  String get twns => 'Tunisia';

  @override
  String get aljzayr => 'Algeria';

  @override
  String get lybya => 'Libya';

  @override
  String get alswdan => 'Sudan';

  @override
  String get trkya => 'Türkiye';

  @override
  String get errorOccurred4 => 'An error occurred, try again';

  @override
  String get edit2 => 'Room modification';

  @override
  String get rooms3 => 'Room name';

  @override
  String get mthalHmamAlzajlAlthhby2 => 'Example: golden carrier pigeon';

  @override
  String get rooms4 => 'Enter the room name';

  @override
  String get no18 => 'The name is too short';

  @override
  String get aldwla => 'State';

  @override
  String get loading8 => 'An error occurred loading the profile';

  @override
  String get buyer3 => 'Buyer';

  @override
  String get baya => 'Seller';

  @override
  String get ghyrMfal => 'Inactive';

  @override
  String get mfal => 'Activated';

  @override
  String get salh => 'righteous';

  @override
  String get ghyrSalh => 'Invalid';

  @override
  String get rsydAlkashbak => 'Cashback balance';

  @override
  String get alamla2 => 'Currency';

  @override
  String get no19 => 'Joining date';

  @override
  String get altlbatAlmktmla => 'Completed orders';

  @override
  String get aldawatAlnajha => 'Successful invitations';

  @override
  String get khsmAlmstwa => 'Level discount';

  @override
  String get kashBakAlmstwa => 'Cashback level';

  @override
  String get alarwdWaltkhfydat => 'Offers and discounts';

  @override
  String get arwdkAlkhasa => 'Your special offers';

  @override
  String get arwdAltkhfyd => 'Discount offers';

  @override
  String get arwdAlkashBak => 'Cashback offers';

  @override
  String get tkhfyd => 'discount';

  @override
  String get kashBak => 'Cashback';

  @override
  String get racingType4 => 'Race details';

  @override
  String get loading9 => 'An error occurred loading the race';

  @override
  String get no20 => 'Launch time';

  @override
  String get addAltywr => 'Number of birds';

  @override
  String get addAlmtsabqyn => 'Number of contestants';

  @override
  String get almsafaAlmkhtta => 'Planned distance';

  @override
  String get halaAltqs => 'weather';

  @override
  String get no21 => 'comments';

  @override
  String get errorOccurred5 => 'An error occurred';

  @override
  String get search4 => 'Search by pigeon ring number or racer name';

  @override
  String get errorOccurred6 => 'An error occurred';

  @override
  String get no22 => 'No matching results found';

  @override
  String get altalyqat => 'Comments';

  @override
  String get brnamjAlihala => 'Referral program';

  @override
  String get loading10 => 'Failed to load code';

  @override
  String get adkhlAlkwdHna => 'Enter the code here...';

  @override
  String get alfya2 => 'Category';

  @override
  String get asmAlmntj => 'Product name';

  @override
  String get mthalAlfHmamBrymks => 'Example: premix pigeon feed';

  @override
  String get no23 => 'The name must be at least 3 characters long';

  @override
  String get sfAlmntjBshklWadh => 'Describe the product clearly...';

  @override
  String get alwsfMtlwb => 'Description required';

  @override
  String get alsarJM => 'Price (EGP)';

  @override
  String get sarGhyrSalh => 'Invalid price';

  @override
  String get kmyaGhyrSalha => 'Invalid quantity';

  @override
  String get alhala2 => 'the condition';

  @override
  String get alswrHta => 'Photos (up to 5)';

  @override
  String get packageLabel2 => 'Package used';

  @override
  String get add3 => 'Add product';

  @override
  String get save5 => 'Save modifications';

  @override
  String get edit3 => 'Modify the product';

  @override
  String get add4 => 'Add a new product';

  @override
  String get iksswarat => 'Accessories';

  @override
  String get no24 => 'Feed and grains';

  @override
  String get no25 => 'Nutritional supplements';

  @override
  String get mtah => 'Available';

  @override
  String get mbaa => 'Sold out';

  @override
  String get active3 => 'Inactive';

  @override
  String get errorOccurred7 => 'An error occurred';

  @override
  String get all3 => 'All';

  @override
  String get iksswarat2 => 'Accessories';

  @override
  String get no26 => 'Supplements';

  @override
  String get no27 => 'Feed';

  @override
  String get lmTdfAyMntjatBad => 'You haven\'t added any products yet';

  @override
  String get no28 => 'There are no products in this category';

  @override
  String get loading11 => 'An error occurred loading products';

  @override
  String jM4(double price) {
    return '$price EGP';
  }

  @override
  String qtaa(int count) {
    return '$count Piece';
  }

  @override
  String get alakthrShabya => 'Most popular';

  @override
  String get shhr2 => 'month';

  @override
  String get shhran => 'Two months';

  @override
  String ashhr(int days) {
    return '$days months';
  }

  @override
  String ywm3(Object days) {
    return '$days day';
  }

  @override
  String nqtaIjmalya(Object points) {
    return '$points Total point';
  }

  @override
  String auction11(Object auctionCost) {
    return 'Create an auction: $auctionCost Points per auction';
  }

  @override
  String nshrMntjNqtaLklMntj(Object productCost) {
    return 'Post a product: $productCost Point for each product';
  }

  @override
  String salhaLmda(Object value) {
    return 'Valid for $value';
  }

  @override
  String get no29 =>
      'The subscription request has been submitted successfully. The package will be activated by the admin soon';

  @override
  String get errorOccurred8 => 'An unexpected error occurred';

  @override
  String get bantzarTfaylAlmshrf => 'Waiting for admin activation';

  @override
  String get tmIrfaqIthbatAldfa => 'Proof of payment is attached';

  @override
  String get lmYrfqIthbatAldfa => 'No proof of payment is included';

  @override
  String get ynayr => 'January';

  @override
  String get ywnyw => 'June';

  @override
  String get mayw => 'May';

  @override
  String get fbrayr => 'February';

  @override
  String get mars => 'March';

  @override
  String get abryl => 'April';

  @override
  String get dysmbr => 'December';

  @override
  String get ywlyw => 'July';

  @override
  String get aghsts => 'August';

  @override
  String get sbtmbr => 'September';

  @override
  String get aktwbr => 'October';

  @override
  String get nwfmbr => 'November';

  @override
  String auction12(Object auctionCost) {
    return 'Auction: $auctionCost point';
  }

  @override
  String mntjNqta(Object productCost) {
    return 'Product: $productCost point';
  }

  @override
  String get akhtrMlf => 'Choose file (JPG/PNG/PDF)';

  @override
  String get jM5 => 'J.M';

  @override
  String get packageLabel3 => 'Choose this package';

  @override
  String get subscribe => 'Subscribe now';

  @override
  String get racingChampion => 'racing, champion, ...';

  @override
  String get writeComment => 'Write a comment';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get replyAction => 'Reply';

  @override
  String get originalCommentDeleted => 'Original comment deleted';

  @override
  String get notesTitle => 'Notes';

  @override
  String get paymentProofTitle => 'Payment Proof';

  @override
  String get sellerActionTitle => 'Seller Action';

  @override
  String paymentRequestNum(Object id) {
    return 'Payment request #$id';
  }

  @override
  String get auctionPaymentRejectedNotice =>
      'The payment request was rejected by the seller. You cannot resubmit a payment request for this auction item.';

  @override
  String get selectBirdSubtitle => 'My birds available to add to the auction';

  @override
  String get reservePriceField => 'Reserve Price';

  @override
  String get pickSourceTitle => 'Choose upload method';

  @override
  String get browseFiles => 'Browse Files';

  @override
  String get selectFromGallery => 'Select from Gallery';

  @override
  String get takePhoto => 'Take a Photo';

  @override
  String get ongoingAuctions => 'Ongoing Auctions';

  @override
  String get noAuctionsInCategory => 'No auctions in this category right now';

  @override
  String get layoutHorizontal => 'Horizontal';

  @override
  String get layoutGrid => 'Grid';

  @override
  String get cannotBidSellerBlocked =>
      'You cannot bid while this seller is blocked';

  @override
  String wonAuctionBird(String birdName) {
    return 'Won auction for $birdName';
  }

  @override
  String get discussion => 'Discussion';

  @override
  String get deleteCommentTitle => 'Delete Comment';

  @override
  String get deleteCommentConfirm =>
      'Are you sure you want to delete this comment? This cannot be undone.';

  @override
  String get auctionClosedLabel => 'Auction closed';

  @override
  String get ownerPill => 'Owner';

  @override
  String get auctionClosedComments =>
      'This auction is closed. Comments are no longer accepted.';

  @override
  String get noAuctionItemComments => 'No auction item available for comments.';

  @override
  String get blocked => 'Blocked';

  @override
  String get messageSeller => 'Message';

  @override
  String get followFirst => 'Follow first';

  @override
  String get auctionEventsLabel => 'Events';

  @override
  String get badgeDetailTitle => 'Badge Details';

  @override
  String get badgeAwardedOn => 'Awarded on';

  @override
  String get howToEarnThisBadge => 'How to earn this badge';

  @override
  String badgeRequiredCount(int count) {
    return 'Required: $count times';
  }

  @override
  String get badgeCriteriaOnce => 'Complete it just once';

  @override
  String get badgeNotYetEarned => 'Not yet earned';

  @override
  String get badgeExpireson => 'Expires on';

  @override
  String get openFullPage => 'Open Full Page';

  @override
  String get rewardsProgress => 'Your Rewards Progress';

  @override
  String pointsLeft(int n) {
    return '$n points left';
  }

  @override
  String get readyToRedeem => 'Ready to Redeem ✓';

  @override
  String get viewAllBadges => 'View All Badges';

  @override
  String get badgePurchasable => 'Purchasable';

  @override
  String buyBadgeFor(int cost) {
    return 'Buy for $cost points';
  }

  @override
  String get badgePurchasedSuccess => 'Badge purchased successfully!';

  @override
  String get badgePurchaseFailed => 'Purchase failed';

  @override
  String get confirmPurchaseTitle => 'Confirm Purchase';

  @override
  String pointsWillBeDeducted(int cost) {
    return '$cost points will be deducted from your balance';
  }

  @override
  String get badgeRequestSubmitted => 'Purchase request submitted for review';

  @override
  String get badgeRequestSubmitFailed => 'Failed to submit purchase request';

  @override
  String get badgeRequestPending => 'Pending review';

  @override
  String get badgeRequestPendingInfo =>
      'Your request is under admin review. You\'ll be notified once a decision is made.';

  @override
  String get badgeRequestRejectedBanner =>
      'Your previous request was rejected and your points were refunded';

  @override
  String badgeRequestRejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get badgeRequestNoteLabel => 'Note';

  @override
  String get badgeRequestNoteHint => 'Add an optional note for this request';

  @override
  String get submitRequestBtn => 'Submit Request';

  @override
  String get howYouEarnedThisBadge => 'How you earned this badge';

  @override
  String get badgeRevokedOn => 'Revoked on';

  @override
  String get pendingBadgeRequestsSection => 'Pending review';

  @override
  String get rejectedBadgeRequestsSection => 'Rejected requests';

  @override
  String get myEarnedBadgesSection => 'Earned badges';

  @override
  String get badgeRequestedOn => 'Requested on';

  @override
  String get badgeRequestRejected => 'Rejected';

  @override
  String get badgeRequestNoReasonGiven => 'No reason was given by the admin.';

  @override
  String get criteriaActivityType => 'Activity type';

  @override
  String get birdColour => 'Bird colour';

  @override
  String get birdColourHint => 'e.g. white, grey...';

  @override
  String get birdPriceField => 'Price (EGP)';

  @override
  String get irpaSupport => 'IRPA Help Request';

  @override
  String get irpaSupportHint =>
      'The IRPA team is ready to help with auctions, timing, and memberships.';

  @override
  String get callAction => 'Call';

  @override
  String get whatsappAction => 'WhatsApp';

  @override
  String get contactViaWhatsapp => 'Contact via WhatsApp';

  @override
  String get sendToTeam => 'Send to Team';

  @override
  String get writeYourQuestion => 'Write your question or problem...';

  @override
  String get messageSentSuccess => 'Your message was sent successfully';

  @override
  String get noSupportContact => 'No contact available at the moment';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortDefault => 'Default';

  @override
  String get sortMostRecent => 'Most Recent';

  @override
  String get sortMostBidders => 'Most Bidders';

  @override
  String get buyPointsCardTitle => 'Buy Points';

  @override
  String get buyPointsCardSubtitle =>
      'Buy extra points with cash via payment proof';

  @override
  String get permissionRequiredTitle => 'Permission Required';

  @override
  String get openSettingsBtn => 'Open Settings';

  @override
  String get galleryPermissionRationale =>
      'The app needs access to your photos to choose an image from the gallery.';

  @override
  String get cameraPermissionRationale =>
      'The app needs camera access to take a photo.';

  @override
  String get microphonePermissionRationale =>
      'The app needs microphone access to record video.';

  @override
  String get welcome => 'Welcome';

  @override
  String get appTagline => 'Pigeon racing auction platform';

  @override
  String get chooseAccountType => 'Choose your account type to get started';

  @override
  String get orText => 'or';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get trustedPlatform => 'A trusted, certified platform';

  @override
  String get termsNotice =>
      'By continuing, you agree to the Terms & Conditions and Privacy Policy';

  @override
  String get termsLink => 'Terms & Conditions';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createNewAccount => 'Create New Account';

  @override
  String get cityHint => 'Choose your country first';

  @override
  String get cityHintActive => 'Enter your city/governorate';

  @override
  String get agreeToTerms => 'I agree to the Terms & Conditions and ';

  @override
  String get idPhoto => 'ID or Personal Card Photo';

  @override
  String get uploadIdHint => 'Tap to upload your ID photo';

  @override
  String get companyName => 'Company / Store Name';

  @override
  String get companyNameHint => 'Enter your business name';

  @override
  String get businessType => 'Business Type';

  @override
  String get businessTypeHint => 'e.g. pigeon supplies, medicine, feed';

  @override
  String get commercialReg => 'Commercial Registration Number (optional)';

  @override
  String get commercialRegHint => 'Commercial registration number';

  @override
  String get taxCardPhoto => 'Tax Card or Commercial Registration Photo';

  @override
  String get uploadDocHint => 'Tap to upload the image';

  @override
  String get invalidCredentials => 'Invalid email or password';

  @override
  String get loginSuccess => 'Logged in successfully';

  @override
  String get demoAccountsLabel => 'Demo Accounts';

  @override
  String get fieldRequiredError => 'This field is required';

  @override
  String get invalidEmailError => 'Invalid email address';

  @override
  String get passwordTooShortError => 'Password must be at least 8 characters';

  @override
  String get passwordAllNumericError => 'Password cannot be numbers only';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match';

  @override
  String get passwordSameAsUsernameError =>
      'Password cannot be the same as or contain your username';

  @override
  String get invalidPhoneError => 'Invalid phone number';

  @override
  String get usernameTooShortError => 'Username must be at least 3 characters';

  @override
  String get usernameTooLongError => 'Username cannot exceed 150 characters';

  @override
  String get usernameInvalidCharsError =>
      'Only letters, numbers, and . @ + - _ are allowed';

  @override
  String get usernameNoSpacesError =>
      'Spaces are not allowed in the username. Letters, numbers, and . @ + - _ are allowed';

  @override
  String get paymentMethodBankTransfer => 'Bank Transfer';

  @override
  String get paymentMethodInstapay => 'InstaPay';

  @override
  String get paymentMethodCashWallet => 'E-Wallet';

  @override
  String get failurePolicyReopen => 'Reopen the auction for 6 hours';

  @override
  String get failurePolicySecondBidder => 'Award to the previous bidder';

  @override
  String get countryHint => 'Choose your country';

  @override
  String get currency => 'Currency';

  @override
  String get currencyHint => 'Choose your currency';

  @override
  String get pedigreeEnterRingNumberError => 'Enter the ring number';

  @override
  String get pedigreeAddPhotoError => 'Please add a photo of the bird';

  @override
  String get pedigreeSoldFieldsRequiredError =>
      'When status is \"Sold\", you must enter the sale price, buyer name and buyer phone';

  @override
  String get pedigreeOlrPointNameRequiredError =>
      'When status is \"Active OLR\" or \"Lost OLR\", you must enter the point name';

  @override
  String get pedigreeParentBirthdayInvalidError =>
      'The birth date must be after the selected parent\'s birth date';

  @override
  String get pedigreeAncestorBirthdayInvalidError =>
      'The birth date must be after every ancestor recorded in the pedigree tree';

  @override
  String get pedigreeDescendantBirthdayInvalidError =>
      'The birth date can\'t be changed to a date after an already-recorded child\'s birth date';

  @override
  String get pedigreeOwnerNameRequiredError => 'Enter the owner name';

  @override
  String get pedigreeGenderRequiredError => 'Please select the bird\'s gender';

  @override
  String get pedigreeGenderLabel => 'Gender *';

  @override
  String get pedigreeSiblingsButton => 'Siblings';

  @override
  String get pedigreeOffspringButton => 'Offspring';

  @override
  String get pedigreePhotoUploadFailedError =>
      'Failed to upload the photo, please try again';

  @override
  String get pedigreeSaveFailedError => 'Failed to save';

  @override
  String get pedigreeEditBirdTitle => 'Edit Bird';

  @override
  String get pedigreeAddBirdTitle => 'Add Bird';

  @override
  String get pedigreeBirdPhotoLabel => 'Bird photo';

  @override
  String get pedigreeNameLabel => 'Name';

  @override
  String get pedigreeNameHint => 'Bird name';

  @override
  String get pedigreeRingNumberLabel => 'Ring number *';

  @override
  String get pedigreeRingColourLabel => 'Ring colour';

  @override
  String get pedigreeStatusLabel => 'Status';

  @override
  String get pedigreeSalePriceLabel => 'Sale price';

  @override
  String get pedigreeApproximatePriceLabel => 'Approximate price';

  @override
  String get pedigreeBuyerNameLabel => 'Buyer name';

  @override
  String get pedigreeBuyerPhoneLabel => 'Buyer phone';

  @override
  String get pedigreeBuyerPhoneHint => 'Buyer\'s phone number';

  @override
  String get pedigreePointNameLabel => 'Point name';

  @override
  String get pedigreeOwnerLabel => 'Owner';

  @override
  String get pedigreeOwnerHint => 'Owner name';

  @override
  String get pedigreeBirthdayLabel => 'Birth date';

  @override
  String get pedigreeRecordDateLabel => 'Flying record date';

  @override
  String get pedigreeColourLabel => 'Colour';

  @override
  String get pedigreeFatherLabel => 'Father';

  @override
  String get pedigreeMotherLabel => 'Mother';

  @override
  String get pedigreeParentInheritHint =>
      'Choosing a father or mother from your birds automatically inherits its pedigree tree.';

  @override
  String get pedigreeAddNewBirdOption => 'Add a new bird';

  @override
  String get pedigreeQuickAddFatherTitle => 'Add New Father';

  @override
  String get pedigreeQuickAddMotherTitle => 'Add New Mother';

  @override
  String get pedigreeSaveChangesButton => 'Save changes';

  @override
  String get pedigreeSaveBirdButton => 'Save bird';

  @override
  String get pedigreeChooseDateHint => 'Choose date';

  @override
  String get pedigreeDeleteBirdTitle => 'Delete Bird';

  @override
  String get pedigreeDeleteBirdConfirm =>
      'Are you sure you want to delete this bird?';

  @override
  String get pedigreeDeleteNodeTitle => 'Delete Bird & Ancestors';

  @override
  String get pedigreeDeleteNodeConfirm =>
      'This will delete this bird along with its father, mother, and every ancestor above it in this tree. This cannot be undone.';

  @override
  String get pedigreeViewTreeButton => 'Pedigree tree';

  @override
  String get pedigreeMedicationsTitle => 'Medications';

  @override
  String get pedigreeAddButton => 'Add';

  @override
  String get pedigreeNoMedicationsMessage => 'No medications recorded yet';

  @override
  String get pedigreeDeleteMedicationTitle => 'Delete record';

  @override
  String get pedigreeDeleteMedicationConfirm =>
      'Are you sure you want to delete this treatment record?';

  @override
  String get pedigreeAddMedicationTitle => 'Add medication';

  @override
  String get pedigreeEditMedicationTitle => 'Edit medication';

  @override
  String get pedigreeTreatmentDateLabel => 'Treatment date';

  @override
  String get pedigreeTreatmentTypeLabel => 'Treatment type';

  @override
  String get pedigreeTreatmentTypeHint => 'e.g. Antibiotic';

  @override
  String get pedigreeDosageLabel => 'Dosage';

  @override
  String get pedigreeDosageHint => 'e.g. 5ml twice daily';

  @override
  String get pedigreeMedicationNotesLabel => 'Notes (optional)';

  @override
  String pedigreeMedicationSummary(String date, String dosage) {
    return 'Date: $date   •   Dosage: $dosage';
  }

  @override
  String get pedigreeCertRingNumberRequiredError =>
      'Enter the bird\'s ring number';

  @override
  String get pedigreeCertGenericError => 'An error occurred, please try again';

  @override
  String get pedigreeCertAddTitle => 'Add Pedigree Certificate';

  @override
  String get pedigreeCertInfoBanner =>
      'Enter the bird\'s pedigree details to add them to its record';

  @override
  String get pedigreeCertDataSectionTitle => 'Pedigree Details';

  @override
  String get pedigreeCertRingNumberLabel => 'Bird ring number *';

  @override
  String get pedigreeCertRingNumberHint => 'Enter the band number';

  @override
  String get pedigreeCertDescriptionLabel => 'Pedigree description';

  @override
  String get pedigreeCertDescriptionHint =>
      'Enter a pedigree description (optional)';

  @override
  String get pedigreeCertSavingLabel => 'Saving...';

  @override
  String get pedigreeCertSaveButton => 'Save pedigree certificate';

  @override
  String get almalwmatAlasasya => 'Basic information';

  @override
  String get mthalSbyd => 'Example: Speed';

  @override
  String get mtlwb => 'required';

  @override
  String get mthal => 'Example: EG-2024-123456';

  @override
  String get mtlwb2 => 'required';

  @override
  String get mthalAbyd => 'Example: white';

  @override
  String get mtlwb3 => 'required';

  @override
  String get mthalHwmr => 'Example: Homer';

  @override
  String get mtlwb4 => 'required';

  @override
  String get mwasfatIdafyaAnAltayr =>
      'Additional specifications about the bird...';

  @override
  String get racingType5 => 'Race data';

  @override
  String get altsnyfAkhtyary => 'Classification (optional)';

  @override
  String get previous2 => 'Record of previous races (optional)';

  @override
  String swrAltayrMtlwbSwrAla(Object _minImages) {
    return 'Photos of the bird (first one required, up to 3 more optional)';
  }

  @override
  String get lmYtmMnhIthnAlwswl =>
      'Permission to access the images has not been granted';

  @override
  String get fydywAlzajlMtlwb => 'Al-Zajel video (optional)';

  @override
  String get iaadaTswyrAlfydyw => 'Reshoot the video';

  @override
  String get tswyrFydywAlzajl => 'Filming a video of Al-Zajel';

  @override
  String get yrjaIdkhalAlwsf => 'Please enter a description';

  @override
  String get no30 => 'Please upload the cover image';

  @override
  String get no31 => 'Please select start and end times';

  @override
  String get no32 => 'The end time must be later than the start time';

  @override
  String get minimumBid4 => 'Please enter the minimum increase';

  @override
  String get add5 => 'At least two birds must be added';

  @override
  String multipleType2(Object _maxBirds) {
    return 'The maximum number of birds in a multi-auction is $_maxBirds';
  }

  @override
  String get no33 =>
      'The same ring number cannot be added more than once in the same auction';

  @override
  String get yrjaIdkhalAsaarShyhaLjmya =>
      'Please enter correct prices for all birds';

  @override
  String get almhlaYjbAnTkwnByn =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn =>
      'Please choose the term to pay the deposit';

  @override
  String get yrjaThdydAlijraAndAdm =>
      'Please specify the procedure when the deposit is not paid';

  @override
  String get add6 => 'Please add at least one payment method';

  @override
  String fshlRfaSwrTayr(Object name) {
    return 'Failed to upload bird photos \"$name\", please try again.';
  }

  @override
  String get multipleType3 => 'Multiple auction';

  @override
  String get auction13 => 'Auction information';

  @override
  String get no34 => 'Cover photo';

  @override
  String get no35 => 'Cover photo';

  @override
  String get altwqyt => 'Timing';

  @override
  String get wqtAlbd => 'Start time';

  @override
  String get akhtrWqtAlbd => 'Choose a start time';

  @override
  String get no36 => 'End time';

  @override
  String get no37 => 'Choose an end time';

  @override
  String get iadadatAlmzayda => 'Bidding settings';

  @override
  String get minimumBid5 => 'Minimum increase';

  @override
  String get yrjaIdkhalQymaShyha => 'Please enter a valid value';

  @override
  String get alwswmAkhtyary => 'Tags (optional)';

  @override
  String get mthalNadrMmyz => 'Example: rare, special';

  @override
  String tayr(Object value) {
    return 'Bird $value';
  }

  @override
  String get no38 => 'Starting price';

  @override
  String get altmdydAltlqayy => 'Automatic extension';

  @override
  String get no39 =>
      'Automatically extend the auction when there is a bid near the end';

  @override
  String get mdaAltmdydBaldqayq => 'Extension duration (minutes)';

  @override
  String get almhlaYjbAnTkwnByn2 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get shrwtAldfa => 'Payment terms';

  @override
  String get auction14 => 'Conditional auction';

  @override
  String get auction15 => 'Activate special payment terms for the auction';

  @override
  String get ok =>
      'The customer must pay this deposit and obtain your approval before he can bid on this…';

  @override
  String get yrjaIdkhalAlwsf2 => 'Please enter a description';

  @override
  String get no40 => 'Please upload the cover image';

  @override
  String get no41 => 'The end time must be later than the start time';

  @override
  String get minimumBid6 => 'Please enter the minimum increase';

  @override
  String get no42 => 'Please enter the starting price for the pair';

  @override
  String get almhlaYjbAnTkwnByn3 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn2 =>
      'Please choose the term to pay the deposit';

  @override
  String get yrjaThdydAlijraAndAdm2 =>
      'Please specify the procedure when the deposit is not paid';

  @override
  String get add8 => 'Please add at least one payment method';

  @override
  String get add10 => 'Please add the first bird';

  @override
  String get add11 => 'Please add a second bird';

  @override
  String get no43 =>
      'The same bird (same ring number) cannot be selected twice';

  @override
  String get fshlRfaSwrAltayrAlawl =>
      'Failed to upload photos of the first bird, please try again';

  @override
  String get fshlRfaSwrAltayrAlthany =>
      'Failed to upload photos of the second bird, please try again';

  @override
  String get altayrAlawl => 'The first bird';

  @override
  String get altayrAlthany => 'The second bird';

  @override
  String get auction17 => 'Auction information';

  @override
  String get no44 => 'Cover photo';

  @override
  String get no45 => 'Cover photo';

  @override
  String get altwqyt2 => 'Timing';

  @override
  String get wqtAlbd2 => 'Start time';

  @override
  String get akhtrWqtAlbd2 => 'Choose a start time';

  @override
  String get no46 => 'End time';

  @override
  String get no47 => 'Choose an end time';

  @override
  String get iadadatAlmzayda2 => 'Bidding settings';

  @override
  String get minimumBid7 => 'Minimum increase';

  @override
  String get yrjaIdkhalQymaShyha2 => 'Please enter a valid value';

  @override
  String get alwswmAkhtyary2 => 'Tags (optional)';

  @override
  String get mthalNadrMmyz2 => 'Example: rare, special';

  @override
  String get no48 => 'The starting price of the pair';

  @override
  String get altmdydAltlqayy2 => 'Automatic extension';

  @override
  String get no49 =>
      'Automatically extend the auction when there is a bid near the end';

  @override
  String get mdaAltmdydBaldqayq2 => 'Extension duration (minutes)';

  @override
  String get almhlaYjbAnTkwnByn4 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get shrwtAldfa2 => 'Payment terms';

  @override
  String get auction18 => 'Conditional auction';

  @override
  String get auction19 => 'Activate special payment terms for the auction';

  @override
  String get ok2 =>
      'The customer must pay this deposit and obtain your approval before he can bid on this…';

  @override
  String get pairType5 => 'Pair auction';

  @override
  String get altayrAlawl2 => 'The first bird';

  @override
  String get altayrAlthany2 => 'The second bird';

  @override
  String get alasaar => 'Prices';

  @override
  String get yrjaIdkhalAlwsf3 => 'Please enter a description';

  @override
  String get no50 => 'Please upload the cover image';

  @override
  String get no51 => 'Please select start and end times';

  @override
  String get no52 => 'The end time must be later than the start time';

  @override
  String get minimumBid8 => 'Please enter the minimum increase';

  @override
  String get add12 =>
      'A minimum of two birds must be added to the race auction';

  @override
  String get no53 =>
      'The same ring number cannot be added more than once in the same auction';

  @override
  String get yrjaIdkhalAsaarShyhaLjmya2 =>
      'Please enter correct prices for all birds';

  @override
  String get almhlaYjbAnTkwnByn5 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn3 =>
      'Please choose the term to pay the deposit';

  @override
  String get yrjaThdydAlijraAndAdm3 =>
      'Please specify the procedure when the deposit is not paid';

  @override
  String get add13 => 'Please add at least one payment method';

  @override
  String fshlRfaSwrTayr2(Object name) {
    return 'Failed to upload bird photos \"$name\", please try again.';
  }

  @override
  String get racingType6 => 'One Loft Race Auction';

  @override
  String get racingType7 => 'Racing birds';

  @override
  String get auction21 => 'Auction information';

  @override
  String get no54 => 'Cover photo';

  @override
  String get no55 => 'Cover photo';

  @override
  String get altwqyt3 => 'Timing';

  @override
  String get wqtAlbd3 => 'Start time';

  @override
  String get akhtrWqtAlbd3 => 'Choose a start time';

  @override
  String get no56 => 'End time';

  @override
  String get no57 => 'Choose an end time';

  @override
  String get iadadatAlmzayda3 => 'Bidding settings';

  @override
  String get minimumBid9 => 'Minimum increase';

  @override
  String get yrjaIdkhalQymaShyha3 => 'Please enter a valid value';

  @override
  String get alwswmAkhtyary3 => 'Tags (optional)';

  @override
  String get racingType8 => 'Example: race, championship';

  @override
  String tayr2(Object value) {
    return 'Bird $value';
  }

  @override
  String get no58 => 'Starting price';

  @override
  String get altmdydAltlqayy3 => 'Automatic extension';

  @override
  String get no59 =>
      'Automatically extend the auction when there is a bid near the end';

  @override
  String get mdaAltmdydBaldqayq3 => 'Extension duration (minutes)';

  @override
  String get almhlaYjbAnTkwnByn6 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get shrwtAldfa3 => 'Payment terms';

  @override
  String get auction22 => 'Conditional auction';

  @override
  String get auction23 => 'Activate special payment terms for the auction';

  @override
  String get ok3 =>
      'The customer must pay this deposit and obtain your approval before he can bid on this…';

  @override
  String get singleType2 => 'Individual auction';

  @override
  String get altayr => 'The bird';

  @override
  String get altayr2 => 'The bird';

  @override
  String get no60 => 'Starting price';

  @override
  String get no61 => 'Starting price *';

  @override
  String get yrjaIdkhalQymaShyha4 => 'Please enter a valid value';

  @override
  String get altwqyt4 => 'Timing';

  @override
  String get wqtAlbdaya => 'Start time';

  @override
  String get akhtrWqtAlbdaya => 'Choose a start time';

  @override
  String get wqtAlnhaya => 'End time';

  @override
  String get akhtrWqtAlnhaya => 'Choose an end time';

  @override
  String get iadadatAlmzayda4 => 'Bidding settings';

  @override
  String get yrjaIdkhalQymaShyha5 => 'Please enter a valid value';

  @override
  String get alwswmAkhtyary4 => 'Tags (optional)';

  @override
  String get mthalNadrSrya => 'Example: rare, fast';

  @override
  String get altmdydAltlqayy4 => 'Automatic extension';

  @override
  String get auction25 =>
      'Extending the auction when there is a last-minute bid';

  @override
  String get mdaAltmdydBaldqayq4 => 'Extension duration in minutes';

  @override
  String get almhlaYjbAnTkwnByn7 =>
      'The time limit should be between 3 and 5 minutes';

  @override
  String get auction26 => 'Auction terms';

  @override
  String get auction27 => 'Auction subject to deposit';

  @override
  String get no62 =>
      'The winner pays a deposit within 60 minutes and then pays the rest within the chosen period';

  @override
  String get ok4 =>
      'The customer must pay this deposit and obtain your approval before he can bid on this…';

  @override
  String get now4 => 'You won the auction — pay your deposit now';

  @override
  String get altyrMhjwzLkAkmlAlsdad =>
      'The bird is reserved for you — complete payment';

  @override
  String get auction29 => 'You won the auction — complete your purchase';

  @override
  String auction30(int length) {
    return 'The auction will be ended immediately and all birds ($length) will be awarded to the highest bidder…';
  }

  @override
  String get auction31 =>
      'The auction will be ended immediately and awarded to the highest bidder. If there are no bids, the bid will be considered...';

  @override
  String no63(Object percent, Object days) {
    return 'If you win: pay your $percent% deposit within 60 minutes, then the balance within $days day(s)';
  }

  @override
  String get no64 =>
      'If you win: pay the deposit within 60 minutes, then the balance within the period set by the seller';

  @override
  String get mzaydaAadya => 'Regular bidding';

  @override
  String get no65 => 'Full payment within 48 hours upon winning';

  @override
  String get mzaydaMshrwtaBarbwn => 'Bidding conditional upon deposit';

  @override
  String get no66 =>
      '1 hour upon winning) or conditional bidding with a deposit (payment of deposit within 60 minutes';

  @override
  String get no67 =>
      'To reserve the bird, then the rest during the following period).';

  @override
  String get singleType3 => 'Individual auction';

  @override
  String get tayrWahdAlsarYbdaMn =>
      'One bird — price starts at your bid and goes up by bids';

  @override
  String get multipleType4 => 'Multiple auction';

  @override
  String get multipleType5 =>
      'Multiple birds in one auction — each bird has an independent price and bids';

  @override
  String get pairType6 => 'Pair auction';

  @override
  String get tayranBsarWahdMshtrkThkran =>
      'Two birds for one shared price — two males, two females or a mix';

  @override
  String get racingType9 => 'One Loft Race Auction';

  @override
  String get view =>
      'Multiple racing birds — Independent bidding for each bird, displaying results and rankings from previous races';

  @override
  String get auction32 => 'Auction result';

  @override
  String get active4 => 'This win is no longer active';

  @override
  String get anthtMhlaSdadAlmblghAlmtbqy =>
      'The deadline for paying the remaining amount has expired and the entire deposit has been deducted in favor of the seller.';

  @override
  String get cancel3 =>
      'The win has been canceled or the auction has been awarded to another bidder. See notices for more details.';

  @override
  String get alarbwnQydAlmrajaa => 'The deposit is under review';

  @override
  String get tmRfdIthbatAlarbwn => 'Proof of the deposit was rejected';

  @override
  String submit2(Object rejectionReason) {
    return 'Reason: $rejectionReason You can resubmit before the timeout expires.';
  }

  @override
  String get submit3 =>
      'You can resubmit a valid proof before the time limit expires.';

  @override
  String get altyrMhjwzBasmk => 'The bird is reserved in your name 🎉';

  @override
  String get tmQbwlAlarbwnWqflAltyr =>
      'The deposit was accepted and the bird was locked away from any other bidder. Complete the payment of the remaining amount before the end...';

  @override
  String get view2 => 'View payment request details';

  @override
  String get sdadAlmblghAlmtbqy => 'Pay the remaining amount';

  @override
  String get tmItmamAlshra => 'Purchase completed 🎉';

  @override
  String get tmAatmadAldfaWnqlMlkya =>
      'Payment has been approved and ownership of the bird has been transferred to you. Congrats!';

  @override
  String get view3 => 'View payment request details';

  @override
  String get submit4 => 'Pay the full amount and send proof';

  @override
  String get notAvailable3 => 'Status not available';

  @override
  String get no68 =>
      'The status of this item cannot be viewed currently. Try updating.';

  @override
  String get mzaydtkAlfayza => 'Your winning bid:';

  @override
  String get auction33 =>
      'The payment term and deposit percentage are fixed—set by the seller when creating the auction.';

  @override
  String get nsbaAlarbwnTatmdAlaAlmda =>
      'The deposit percentage depends on the period you choose - the periods are determined by the seller in advance.';

  @override
  String get no69 => 'Click to choose an image or proof file';

  @override
  String get mzaydtkAlfayza2 => 'Your winning bid';

  @override
  String get almblghAlmtbqy => 'The remaining amount';

  @override
  String get almblghAlmtlwb => 'Amount required:';

  @override
  String get no70 => 'Note (optional)';

  @override
  String get auction34 => 'My winning auctions';

  @override
  String get auction35 => 'My winning auctions';

  @override
  String get bantzarAlarbwnDqyqa => 'Waiting for the deposit - 60 minutes';

  @override
  String get mhjwzBantzarSdadAlmtbqy => 'Reserved — pending payment of balance';

  @override
  String get mktmlTmNqlAlmlkya => 'Completed — Ownership has been transferred';

  @override
  String get bantzarMrajaaAldfa => 'Waiting for payment review';

  @override
  String get bantzarAldfaAlkaml => 'Awaiting full payment';

  @override
  String get shrwtAlbaya => 'Seller\'s terms';

  @override
  String get edit4 => 'Modify the condition';

  @override
  String get add15 => 'Add a new condition';

  @override
  String get alanwan => 'the address';

  @override
  String get mtlwb5 => 'required';

  @override
  String get mthalSyasaAlirjaa => 'Example: return policy';

  @override
  String get mtlwb6 => 'required';

  @override
  String get aktbTfasylAlshrtHna => 'Enter the condition details here...';

  @override
  String get add16 => 'Add condition';

  @override
  String get rqmAlaybanAwAlhsab => 'IBAN or account number';

  @override
  String get instaBay => 'InstaPay';

  @override
  String get save6 => 'Cash wallet';

  @override
  String get save7 => 'Wallet number';

  @override
  String get mwadSdadAlwdyaa => 'Deposit payment deadline';

  @override
  String get no71 => 'Choose a due date';

  @override
  String get mdaSdadAlarbwn => 'Duration of payment of the deposit';

  @override
  String get no72 => 'If the winner does not pay the deposit within 60 minutes';

  @override
  String get auction36 => 'Reopen the auction for a short period (6 hours)';

  @override
  String get previous3 =>
      'Awarding the bird to the previous bidder (at the same price)';

  @override
  String get fwdafwn => 'Vodafone';

  @override
  String get no73 => 'communication';

  @override
  String get awrnj => 'Orange';

  @override
  String get sbbAlrfdAkhtyary2 => 'Reason for rejection (optional)';

  @override
  String get bantzarMrajatk => 'Waiting for your review';

  @override
  String get matmdAltyrMhjwzLlfayz =>
      'Certified — The bird is reserved for the winner';

  @override
  String get mrfwd2 => 'unacceptable';

  @override
  String km2(Object value, Object distanceKm) {
    return '$value · $distanceKm km';
  }

  @override
  String get racingType10 => 'Race/station name';

  @override
  String get mtlwb7 => 'required';

  @override
  String get racingType11 => 'Race history';

  @override
  String get almsafaKmAkhtyary => 'Distance (km) - optional';

  @override
  String get altrtybAlmrkz => 'Ranking/position';

  @override
  String get enterValidNumber3 => 'Enter an integer greater than zero';

  @override
  String get tlbTwkyl => 'Request for power of attorney';

  @override
  String get shrwtAltwkyl => 'Power of attorney terms and conditions';

  @override
  String get btqdymHthaAltlbAqrBan =>
      'By submitting this application, I declare that all data and documents provided are correct';

  @override
  String get cancel4 =>
      'and complete, I understand that any misleading information may result in the order being rejected or cancelled';

  @override
  String get no74 =>
      'Power of attorney later. I agree to abide by the PP platform policies and regulations';

  @override
  String get no75 =>
      'agents, and I bear full responsibility for the activities that take place';

  @override
  String get basmyFyAlmhafzaAlmkhssa =>
      'In my name in the designated governorate.';

  @override
  String get akhtyarMlf => 'Choose a file';

  @override
  String get alswraAlshkhsya => 'Personal photo';

  @override
  String get asmAlwkyl => 'Agent name';

  @override
  String get rqmWatsab => 'WhatsApp number';

  @override
  String get asmAlnadyAltabaLh => 'The name of the club he belongs to';

  @override
  String get mthalJmayaAlabtalAlmhtrfynBasywt =>
      'Example: Professional Champions Association in Assiut';

  @override
  String get nbthaTaryfya => 'Introduction';

  @override
  String get aktbNbthaMkhtsraAnKhbrtk =>
      'Write a brief summary of your experience and the reason for submitting this application...';

  @override
  String get aljnsyaAldwla => 'Nationality/Country';

  @override
  String get almhafza => 'Governorate';

  @override
  String get no76 => 'There are no governorates available';

  @override
  String get akhtrAlmhafza => 'Select the governorate';

  @override
  String get yrjaAkhtyarAlmhafza => 'Please select a governorate';

  @override
  String get hsabBnky => 'Bank account';

  @override
  String get nfthAlmkhzwn => 'Out of stock';

  @override
  String get now6 => 'Order now';

  @override
  String get nfthAlmkhzwn2 => 'Out of stock';

  @override
  String get errorOccurred9 => 'An error occurred during the request';

  @override
  String get qtaa2 => '/ piece';

  @override
  String get no77 => 'Note (optional)';

  @override
  String get no78 => 'Note to management (optional)';

  @override
  String get alsaaat => 'Watches';

  @override
  String get no79 => 'Agents';

  @override
  String get klAlmarkat => 'All brands';

  @override
  String get alsaaatAlilktrwnya => 'Electronic watches';

  @override
  String get search5 => 'I\'m looking for a watch...';

  @override
  String view4(int shown, int total) {
    return 'Showing $shown of $total clocks';
  }

  @override
  String get no80 => 'There are no hours available at this time';

  @override
  String get no81 => 'There are no matching watches';

  @override
  String get klAldwl => 'All countries';

  @override
  String view5(int shown, int total) {
    return 'Showing $shown of $total rooms';
  }

  @override
  String get pointsLabel2 => 'Earn points';

  @override
  String get pointsLabel3 => 'Exchange points';

  @override
  String get no82 => 'Expiry';

  @override
  String get tsjylHsab => 'Register an account';

  @override
  String get auction37 => 'Complete an auction';

  @override
  String get mkafaaQymaAltlb => 'Order value bonus';

  @override
  String get mkafaaItmamAltlb => 'Reward for completing the order';

  @override
  String get auction38 => 'Post an auction';

  @override
  String get rating2 => 'Rating received';

  @override
  String get qbwlIhala => 'Accept a referral';

  @override
  String get awlMzaydaMktmla => 'First completed bid';

  @override
  String get fayzBalmwsm => 'Season winner';

  @override
  String get thwylKashbak => 'Cashback transfer';

  @override
  String get shraShara => 'Buy a badge';

  @override
  String get edit5 => 'Administrative modification';

  @override
  String get notSpecified2 => 'Unspecified source';

  @override
  String get nqta => 'a point';

  @override
  String get mkafaaTrhybyaBadTsjylAlhsab =>
      'Welcome bonus after account registration.';

  @override
  String get pointsLabel4 => 'Points you won from the Lucky Wheel.';

  @override
  String get auction39 =>
      'A reward associated with the completion of an auction.';

  @override
  String get mkafaaMhswbaBnaAlaQyma =>
      'Bonus calculated based on the order value.';

  @override
  String get mkafaaIdafyaBsbbItmamAltlb =>
      'Additional bonus due to order completion.';

  @override
  String get pointsLabel5 => 'Points added due to posting an auction.';

  @override
  String get pointsLabel6 =>
      'Points due to a rating associated with your account.';

  @override
  String get mkafaaBsbbQbwlIhalaAw =>
      'Bonus due to accepting a referral or invitation.';

  @override
  String get mkafaaAwlMzaydaMktmla => 'Bonus for first completed bid.';

  @override
  String get mkafaaMrtbtaBntyjaAwFwz =>
      'A bonus tied to a result or win in a season.';

  @override
  String get pointsLabel7 => 'Convert cashback balance into points.';

  @override
  String get pointsLabel8 => 'Deduct points for purchasing a badge.';

  @override
  String get edit6 => 'Modification made by management.';

  @override
  String get save8 => 'This movement is recorded in the points wallet.';

  @override
  String add17(Object points, Object value) {
    return '$points point added to your balance. Reason: $value. After this procedure...';
  }

  @override
  String tmKhsmNqtaMnRsydk(Object points, Object value) {
    return '$points point has been deducted from your balance. Reason: $value. After this process, I…';
  }

  @override
  String tghyrRsydkBqymaNqtaAlsbb(Object points, Object value) {
    return 'Your balance changed by $points points. Reason: $value. The balance after the operation...';
  }

  @override
  String get pointsLabel9 => 'Point movement details';

  @override
  String get mathaYanyHtha => 'What does this mean?';

  @override
  String get tfasylAlamlya => 'Process details';

  @override
  String get alsbb => 'the reason';

  @override
  String get nwaAlhrka => 'Movement type';

  @override
  String get pointsLabel10 => 'Number of points';

  @override
  String get alrsydBadAlamlya => 'Balance after the transaction';

  @override
  String get almsdr => 'Source';

  @override
  String get shrhAlmsdr => 'Explain the source';

  @override
  String get kwdAlmsdr => 'Source code';

  @override
  String get rqmAlmsdr => 'Source number';

  @override
  String get rqmAlamlya => 'Transaction number';

  @override
  String get rqmAlmlf => 'File number';

  @override
  String get altarykhWalwqt => 'Date and time';

  @override
  String view6(Object shown, int length) {
    return 'View $shown from $length auction';
  }

  @override
  String get no83 => 'There are no matching auctions';

  @override
  String view7(int length) {
    return 'View all auctions ($length)';
  }

  @override
  String get no84 => 'Search by name or origin...';

  @override
  String view8(Object shown, int length) {
    return 'View $shown from $length auction';
  }

  @override
  String get no85 => 'There are no matching auctions';

  @override
  String get klAldwl2 => 'All countries';

  @override
  String get no86 => 'Search by name or country...';

  @override
  String view9(Object shown, int length) {
    return 'View $shown from $length breeder';
  }

  @override
  String get no87 => 'There are no matching breeders';

  @override
  String get search6 => 'Search by title, description, or episode number...';

  @override
  String view10(Object shown, int length) {
    return 'View $shown from $length Upcoming auction';
  }

  @override
  String get no88 => 'There are no matching upcoming auctions';

  @override
  String view11(int length) {
    return 'View all auctions ($length)';
  }

  @override
  String get search7 => 'Search auctions...';

  @override
  String get no89 => 'There are no matching auctions';

  @override
  String get search8 => 'Search your products...';

  @override
  String get no90 => 'There are no products yet';

  @override
  String get no91 => 'There are no matching products';

  @override
  String get search9 => 'Search by bird name or bird number...';

  @override
  String view12(int shown, int total) {
    return 'Showing $shown of $total birds';
  }

  @override
  String get no92 => 'There are no birds in the store';

  @override
  String get no93 => 'There are no matching birds';

  @override
  String view13(int length) {
    return 'Show all birds ($length)';
  }

  @override
  String get qymaAlfwzAlkamla => 'Full win value';

  @override
  String alarbwnAlmdfwaYwm(Object depositTierDays) {
    return 'The deposit paid ($depositTierDays days)';
  }

  @override
  String get alarbwnAlmdfwa2 => 'Paid deposit';

  @override
  String get tarykhDfaAlarbwn => 'Date of payment of the deposit';

  @override
  String get almtbqyHthaAltlb => 'Remaining (this order)';

  @override
  String get alajyal => 'Generations';

  @override
  String get no94 => 'Ancestors';

  @override
  String get altayr3 => 'The bird';

  @override
  String get tathrtAlqraa => 'Unable to read';

  @override
  String get save9 => 'The tree could not be saved';

  @override
  String get edit7 => 'Editing the lineage tree';

  @override
  String get add18 => 'Adding a family tree';

  @override
  String get altayrAlaslyRqmAldblaMtlwb =>
      'Original bird — drum number required';

  @override
  String get save10 => 'Save the tree';

  @override
  String get altayrFqt => 'Only the bird';

  @override
  String hta(Object value) {
    return 'Until $value';
  }

  @override
  String shhadaNsb2(Object exportKey) {
    return 'Certificate of lineage $exportKey';
  }

  @override
  String get fshlTsdyrAlswra => 'Image export failed';

  @override
  String get fshlTsdyrMlf => 'Failed to export PDF file';

  @override
  String get pedigreeImageSaved => 'Image saved to your gallery';

  @override
  String get pedigreeImageSaveFailed =>
      'Couldn\'t save the image to your gallery — check photo access permission';

  @override
  String get pedigreePdfSaved => 'PDF saved to the location you chose';

  @override
  String get pedigreeExportImageTitle => 'Export pedigree image';

  @override
  String get pedigreeExportPdfTitle => 'Export pedigree PDF';

  @override
  String get pedigreeExportFileNameLabel => 'File name';

  @override
  String get pedigreeExportFileNameRequiredError => 'Enter a file name';

  @override
  String get pedigreeExportShareHint =>
      'After saving the name, choose Save to Files, Instagram, Facebook, WhatsApp, or another compatible app.';

  @override
  String get pedigreeChooseTemplateTitle => 'Choose a certificate template';

  @override
  String get pedigreeChooseTemplateHint =>
      'Tap the eye icon to preview the certificate, then tap \"Tap to select\" to choose the template';

  @override
  String get pedigreeTemplatesMaxGenerationsNotice =>
      'All templates can hold up to 7 generations';

  @override
  String get pedigreeTemplateDetailed => 'Detailed';

  @override
  String get pedigreeTemplateDetailedDescription =>
      'Photo, full owner contact details, and a colorable generation grid';

  @override
  String get pedigreeTemplateClassicFrame => 'Classic Frame';

  @override
  String get pedigreeTemplateClassicFrameDescription =>
      'Gold frame with shadowed boxes linked by family lines';

  @override
  String get pedigreeTemplateModernBadge => 'Modern Badge';

  @override
  String get pedigreeTemplateModernBadgeDescription =>
      'Rounded badge card with a circular photo and loft logo';

  @override
  String get pedigreeTemplateMaroonLedger => 'Maroon Ledger';

  @override
  String get pedigreeTemplateMaroonLedgerDescription =>
      'Maroon-bordered ledger with Cock/Hen labels';

  @override
  String get pedigreeTemplateOriginLedger => 'Origin Ledger';

  @override
  String get pedigreeTemplateOriginLedgerDescription =>
      'Minimal ledger with a loft origin subtitle';

  @override
  String get akhtrMrbaaWahdaAlaAlaql =>
      'Choose at least one box and mark its position';

  @override
  String get yjbThdydAhdAlmrbaatBaatbarh =>
      'One of the squares must be marked as the bird itself';

  @override
  String get no95 =>
      'The same position cannot be selected for more than one square';

  @override
  String get adkhlRqmAlhlqaLklMrba =>
      'Enter the episode number for each box checked';

  @override
  String get mrajaaAlshjraAlkamla => 'Review the full tree';

  @override
  String get almwdaFyAlshjra => 'Position in the tree';

  @override
  String get rqmAlhlqa => 'Episode number *';

  @override
  String get no96 => 'Name (optional)';

  @override
  String get lmYtmRfaShhadaNsb =>
      'A pedigree certificate has not yet been uploaded for this bird';

  @override
  String get no97 => 'There are no pedigree certificates for this bird yet';

  @override
  String get auction40 => 'Auction details';

  @override
  String get view14 =>
      'Open the details of any auction and press the \"View Certificate of Pedigree\" button';

  @override
  String get mnBtaqaAltayr => 'From the bird card';

  @override
  String get afthBtaqaAltayrWadghtAla =>
      'Open the bird\'s card and press the \"Certificate of Pedigree\" button';

  @override
  String get altywrAlmwthqa => 'Documented birds';

  @override
  String get shhadatAlnsbAlmwthqaTzhrBshara =>
      'Authenticated parentage certificates appear with a green badge on the bird’s tag';

  @override
  String get save11 => 'Unable to save modifications';

  @override
  String get mthal2 => 'Example: EG 3603-2022';

  @override
  String get asmAltayrAkhtyary => 'Bird name (optional)';

  @override
  String get asmAlmalkAkhtyary => 'Owner\'s name (optional)';

  @override
  String get no98 => 'Breed type (optional)';

  @override
  String get racingType12 => 'Race results';

  @override
  String get mthal3 => 'Example: 30th 200km 1602p';

  @override
  String get akhtrMnTywrk => 'Choose from your birds';

  @override
  String get no99 => 'Search by episode number or name';

  @override
  String get no100 => 'Union';

  @override
  String get alsna => 'Sunnah';

  @override
  String get alrqm => 'Number';

  @override
  String get search10 => 'Search for the country';

  @override
  String get submit5 =>
      'A request to purchase points has been sent, awaiting management review';

  @override
  String get adkhlMdyntk => 'Enter your city';

  @override
  String get alrqmAlqwmy => 'National number';

  @override
  String get adkhlAlrqmAlqwmy => 'Enter the national number';

  @override
  String get alanwan2 => 'the address';

  @override
  String get adkhlAnwank => 'Enter your address';

  @override
  String get tnzylKswra => 'Download as image';

  @override
  String get exportAsPdf => 'Download as PDF';

  @override
  String get chooseExportFormat => 'Choose download format';

  @override
  String get saveSuccess => 'Saved successfully';

  @override
  String get saveFailed => 'Couldn\'t save';

  @override
  String get saveCancelled => 'Save cancelled';

  @override
  String get selectResults => 'Select';

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String downloadSelectedCount(int count) {
    return 'Download selected ($count)';
  }

  @override
  String get selectAllResults => 'Select all';

  @override
  String get nqlAlmlkya => 'Transfer of ownership';

  @override
  String get nqlAlmlkya2 => 'Transfer of ownership';

  @override
  String get search11 => 'Search by seller name or phone number';

  @override
  String get no101 => 'Add a note for transfer...';

  @override
  String tfasylAlnql(Object id) {
    return 'Transportation details #$id';
  }

  @override
  String get malkAsly => 'Original owner';

  @override
  String get rqmAlnql => 'Transport number';

  @override
  String get nwaAlnql => 'Transport type';

  @override
  String get rqmAlasl => 'Origin number';

  @override
  String get auction41 => 'Bird number (auction)';

  @override
  String get hatfAlmrsl => 'Sender\'s phone';

  @override
  String get hatfAlmstlm => 'Recipient\'s phone';

  @override
  String get tarykhAlnql => 'Transfer date';

  @override
  String sjlMlkya(Object assetTitle) {
    return 'Ownership record: $assetTitle';
  }

  @override
  String get sjlNqlAlmlkya => 'Ownership transfer record';

  @override
  String get malkAsly2 => 'Original owner';

  @override
  String egpigeonsPigeons(Object buyerRole) {
    return '$buyerRole 1 — EG Pigeons';
  }

  @override
  String gulfWings(Object buyerRole) {
    return '$buyerRole 2 — Gulf Wings';
  }

  @override
  String dohaPigeons(Object buyerRole) {
    return '$buyerRole 5 — Doha Pigeons';
  }

  @override
  String egpigeonsPigeons2(Object sellerRole) {
    return '$sellerRole 1 — EG Pigeons';
  }

  @override
  String gulfWings2(Object sellerRole) {
    return '$sellerRole 2 — Gulf Wings';
  }

  @override
  String dohaPigeons2(Object sellerRole) {
    return '$sellerRole 5 — Doha Pigeons';
  }

  @override
  String get exampleMailCom => 'example@mail.com';

  @override
  String depositReviewSummary(Object winner, Object days, Object amount) {
    return 'Winner: $winner • Duration: $days days • Deposit: $amount';
  }

  @override
  String get agentConsentText =>
      'By submitting this request, I confirm that all provided information and documents are accurate and complete. I understand that misleading information may result in rejection or later revocation of the agency. I agree to follow PP\'s agent policies and rules and accept full responsibility for activity performed in my name in the assigned governorate.';

  @override
  String get conditionalAuctionExplanation =>
      'No payment is required while bidding. In a conditional auction, choose either a standard bid (full payment within 48 hours after winning) or a deposit-based conditional bid (pay the deposit within 60 minutes after winning to reserve the bird, then pay the balance within the period set by the seller).';

  @override
  String auctionNumberLabel(Object id) {
    return 'Auction #$id';
  }

  @override
  String depositProofPendingApproval(Object amount, Object days) {
    return 'Deposit payment proof submitted ($amount — payment within $days days). Awaiting seller approval.';
  }

  @override
  String get deadlineExpired => 'The deadline has expired';

  @override
  String durationDaysHours(int days, int hours) {
    return '$days days and $hours hours';
  }

  @override
  String distanceInKm(Object distance) {
    return '$distance km';
  }

  @override
  String get migratedText001 => 'You must shoot a video of the carrier';

  @override
  String get migratedText002 => 'Select the category';

  @override
  String get migratedText003 => 'Add previous race record';

  @override
  String get migratedText004 => 'Add photos';

  @override
  String get migratedText005 =>
      'Please activate permission from app settings to continue';

  @override
  String get migratedText006 => 'No birds have been added yet';

  @override
  String get migratedText007 => 'Add a bird';

  @override
  String get migratedText008 =>
      'Upon winning the regular auction, the winner must pay the full value of the bird within 48 hours.';

  @override
  String get migratedText010 => 'Add the first bird of the pair';

  @override
  String get migratedText011 => 'Add the first bird';

  @override
  String get migratedText012 => 'Add the second bird to the pair';

  @override
  String get migratedText013 => 'Add the second bird';

  @override
  String get migratedText014 => 'No racing birds have been added yet';

  @override
  String get migratedText015 =>
      'The racing auction requires a minimum of two birds';

  @override
  String get migratedText016 => 'Add a racing bird';

  @override
  String get migratedText017 =>
      'There is no official racing record for this bird';

  @override
  String get migratedText018 => 'Please add the bird first';

  @override
  String get migratedText019 => 'Please enter a valid starting price';

  @override
  String get migratedText020 => 'Please specify a start and end time';

  @override
  String get migratedText021 => 'The start time must be in the future';

  @override
  String get auctionStartHourInPastError =>
      'The auction can\'t start in the current hour or earlier — please pick a time at least an hour from now';

  @override
  String get migratedText022 =>
      'The end time must be later than the start time';

  @override
  String get migratedText023 => 'Failed to upload images, please try again';

  @override
  String get migratedText024 =>
      'The auction has ended and the results have been awarded';

  @override
  String get migratedText025 => 'End the auction now';

  @override
  String get migratedText026 =>
      'The auction will be ended immediately and awarded to the highest bidder. If there are no bids the bird will be considered unsold. Are you sure?';

  @override
  String get migratedText027 => 'End the auction';

  @override
  String get migratedText028 => 'Choose the bid type';

  @override
  String get migratedText029 => 'Racing record as stated by seller';

  @override
  String get migratedText030 => 'Choose the auction type';

  @override
  String get migratedText031 => 'Select the type of auction you want to create';

  @override
  String get migratedText032 =>
      'Proof of deposit has been sent — awaiting seller review';

  @override
  String get migratedText033 =>
      'The deposit was accepted and the bird was locked away from any other bidder. Complete the payment of the remaining amount before the end of the period.';

  @override
  String get migratedText034 => 'The remaining amount is to pay the deposit';

  @override
  String get migratedText035 =>
      'Failure to pay the deposit within the deadline will result in cancellation of the win and ban from bidding';

  @override
  String get migratedText036 => 'Remaining amount to complete payment';

  @override
  String get migratedText037 =>
      '1. Duration of payment of the remaining amount';

  @override
  String get migratedText038 => '2. Pay via one of the payment methods';

  @override
  String get migratedText039 => '3. Upload proof of payment';

  @override
  String get migratedText040 => 'Send proof of deposit';

  @override
  String get migratedText041 => 'The account number has been copied';

  @override
  String get migratedText042 => 'Available payment methods';

  @override
  String get migratedText043 => 'Remaining payment:';

  @override
  String get migratedText044 =>
      'Failure to pay the remaining amount within the period = loss of the entire deposit (100%) in favor of the seller.';

  @override
  String get migratedText045 => 'Instant Auction — Full payment required';

  @override
  String get migratedText046 => 'Submit proof of payment';

  @override
  String get migratedText050 => 'The proof image could not be displayed';

  @override
  String get migratedText052 => 'Haven\'t won any auctions yet';

  @override
  String get migratedText053 => 'There are no conditions yet';

  @override
  String get migratedText054 =>
      'Add your terms as a seller and they will appear on all of your auctions';

  @override
  String get migratedText055 => 'Add a condition';

  @override
  String get migratedText056 => 'Choose a cover photo';

  @override
  String get migratedText057 =>
      'Choose only one term — the deposit percentage is fixed for each term, and the buyer cannot change it.';

  @override
  String get migratedText058 => 'Auction created successfully!';

  @override
  String get migratedText059 =>
      'Your auction will be visible to buyers once it\'s been reviewed';

  @override
  String get migratedText060 => 'Go to the main page';

  @override
  String get migratedText061 => 'PIGEON PLANET';

  @override
  String get migratedText062 => 'He refused to prove the deposit';

  @override
  String get migratedText063 => 'The deposit (conditional auction deposit)';

  @override
  String get migratedText064 => 'Accepting and reserving birds';

  @override
  String get migratedText067 => 'Please select a race date';

  @override
  String get migratedText068 => 'Previous racing record';

  @override
  String get migratedText069 => 'You must follow the seller first';

  @override
  String get migratedText070 => 'Follow this seller to be able to contact him';

  @override
  String get migratedText071 => 'Return';

  @override
  String get migratedText072 => 'Start the conversation by sending a message';

  @override
  String get migratedText073 => 'There are no talks yet';

  @override
  String get migratedText074 => 'Connect with sellers from their profile page';

  @override
  String get migratedText075 => 'No complaints yet';

  @override
  String get migratedText076 => 'Management note';

  @override
  String get migratedText077 =>
      'Your request has been sent successfully, it will be reviewed soon';

  @override
  String get migratedText078 =>
      'Please read the following terms and requirements carefully before submitting your power of attorney request';

  @override
  String get migratedText079 => 'I agree to the terms and complete the order';

  @override
  String get migratedText080 =>
      'No terms have been set yet. You can go ahead and submit the application.';

  @override
  String get migratedText081 => 'Acknowledgment of consent';

  @override
  String get migratedText082 => 'File upload failed, try again';

  @override
  String get migratedText083 => 'Please upload a personal photo first';

  @override
  String get migratedText084 => 'Please upload your ID document first';

  @override
  String get migratedText085 => 'Select country';

  @override
  String get migratedText086 => 'Uploaded successfully';

  @override
  String get migratedText087 => 'Click to choose an image';

  @override
  String get migratedText088 => 'Identity document/document';

  @override
  String get migratedText089 =>
      'Click to upload a photo of your ID or document';

  @override
  String get migratedText090 =>
      'Payment proof has been sent, will be reviewed soon';

  @override
  String get migratedText091 => 'Back';

  @override
  String get migratedText092 => 'Click to play the video';

  @override
  String get migratedText093 =>
      'Send the amount and attach a photo of the payment receipt';

  @override
  String get migratedText094 =>
      'There are no payment methods available for this hour currently, contact the administration';

  @override
  String get migratedText095 => 'Choose the payment method';

  @override
  String get migratedText096 => 'Uploaded';

  @override
  String get migratedText097 => 'Click to add a photo of your receipt';

  @override
  String get migratedText098 => 'Camera or photo gallery';

  @override
  String get migratedText099 => 'Please choose a payment method first';

  @override
  String get migratedText100 => 'Please upload a photo of your receipt first';

  @override
  String get migratedText101 => 'The data has been copied';

  @override
  String get migratedText102 => 'Apply to become an agent';

  @override
  String get migratedText103 => 'Available only';

  @override
  String get migratedText104 => 'Electronic clock';

  @override
  String get migratedText105 => 'There are no agents available';

  @override
  String get migratedText106 => 'do';

  @override
  String get migratedText107 => 'Don\'t follow anyone yet';

  @override
  String get migratedText108 =>
      'Find and follow breeders to see their auctions and products first';

  @override
  String get migratedText109 => 'There are no suggestions currently';

  @override
  String get migratedText110 => 'Follow sellers to get similar suggestions';

  @override
  String get migratedText111 => 'Discover active and featured accounts';

  @override
  String get migratedText112 => 'Unable to load rooms';

  @override
  String get migratedText113 => 'Check the connection and try again';

  @override
  String get migratedText114 => 'Room control';

  @override
  String get migratedText115 => 'Show all statistics';

  @override
  String get migratedText116 => 'No rolls yet';

  @override
  String get migratedText117 =>
      'Your Lucky Wheel spin results will appear here';

  @override
  String get migratedText118 => 'Loading...';

  @override
  String get migratedText119 => 'Read all';

  @override
  String get migratedText120 => 'Details of the deposit';

  @override
  String get migratedText121 => 'Adjusting proportions';

  @override
  String get migratedText122 => 'No pedigree found';

  @override
  String get migratedText123 => 'View the complete pedigree';

  @override
  String get migratedText124 => 'All cases';

  @override
  String get migratedText125 => 'All colors';

  @override
  String get migratedText126 => 'There are no pedigree certificates';

  @override
  String get migratedText127 => 'Extracted data (OCR)';

  @override
  String get migratedText128 =>
      'No squares have been detected in the image yet';

  @override
  String get migratedText129 => 'Manual review';

  @override
  String get migratedText130 => 'Enter the original bird\'s ring number';

  @override
  String get migratedText131 => 'Optional — Click to add';

  @override
  String get migratedText132 => 'the previous';

  @override
  String get migratedText133 => 'Number of generations required to be exported';

  @override
  String get migratedText134 => 'Save as image';

  @override
  String get migratedText135 => 'Save as PDF file';

  @override
  String get migratedText136 => 'Modify the tree';

  @override
  String get migratedText137 => 'Pigeon lineage certificate';

  @override
  String get migratedText138 => 'A photo of the bird is not available';

  @override
  String get migratedText139 => 'Data of the owner of the lineage certificate';

  @override
  String get migratedText140 => 'No data available';

  @override
  String get migratedText141 => 'LOFT-Manager • PP';

  @override
  String get migratedText142 =>
      'For each square, determine its place in the family tree (bird, father, mother...) and correct the ring number if necessary. Only one square must be the \"same bird\".';

  @override
  String get migratedText143 => 'Save the complete tree';

  @override
  String get migratedText144 => 'This box could not be read';

  @override
  String get migratedText145 => 'Ignore this box';

  @override
  String get migratedText146 => 'Show lineage';

  @override
  String get migratedText147 => 'Discover documented birds';

  @override
  String get migratedText148 =>
      'You can view the pedigree certificate for any bird through its details page';

  @override
  String get migratedText149 => 'How to reach';

  @override
  String get migratedText150 => 'Add predecessor';

  @override
  String get migratedText151 => 'Modify data';

  @override
  String get migratedText152 => 'Enter the ring number before saving';

  @override
  String get migratedText153 => 'Modify lineage card data';

  @override
  String get migratedText154 => 'Add a race result';

  @override
  String get migratedText155 => 'Add a photo of the bird';

  @override
  String get migratedText156 => 'There are no birds';

  @override
  String get migratedText157 =>
      'Add your birds and their pedigrees to display here';

  @override
  String get migratedText158 =>
      'The app needs camera access permission to scan the code';

  @override
  String get migratedText159 => 'PP';

  @override
  String get migratedText160 => 'Scan to check';

  @override
  String get migratedText161 => 'Verified digital identity — Planet Pigeons';

  @override
  String get migratedText162 => 'Back to my birds';

  @override
  String get migratedText163 => 'Lineage documents';

  @override
  String get migratedText164 => 'There are no pedigree documents for this bird';

  @override
  String get migratedText165 => 'the pictures';

  @override
  String get migratedText166 => 'EG-2024-001';

  @override
  String get migratedText167 =>
      'You must add at least 4 photos (maximum 8 photos) from different angles: side, front, from above, ring';

  @override
  String get migratedText168 => 'Minimum completed';

  @override
  String get migratedText169 => 'Digital verification code';

  @override
  String get migratedText170 => 'Click the Register button to start';

  @override
  String get migratedText171 => 'Merging videos...';

  @override
  String get migratedText172 => 'This may take a few seconds';

  @override
  String get migratedText173 => 'Skip the video and continue';

  @override
  String get migratedText174 => 'Filming was successful!';

  @override
  String get migratedText175 => 'The video is merged and watermark added';

  @override
  String get migratedText176 => 'Show preview';

  @override
  String get migratedText177 => 'Buy points';

  @override
  String get migratedText178 => 'Choose a points package to purchase with cash';

  @override
  String get migratedText179 =>
      'There are no points packages currently available';

  @override
  String get migratedText180 => 'A request to buy points is pending';

  @override
  String get migratedText181 => 'buy it now';

  @override
  String get migratedText182 =>
      'You can attach a photo or file of proof of payment for your admin to review';

  @override
  String get migratedText183 =>
      'The room has been created successfully, you can switch to it now';

  @override
  String get migratedText184 => 'Edit phone number';

  @override
  String get migratedText185 => 'Delete profile';

  @override
  String get migratedText186 =>
      'Are you sure you want to delete this profile? This action cannot be undone.';

  @override
  String get migratedText187 => 'Profile has been updated';

  @override
  String get migratedText188 => 'Profile picture has been updated';

  @override
  String get migratedText189 => 'Phone number has been updated';

  @override
  String get migratedText190 => 'Save changes';

  @override
  String get migratedText191 => 'This account will be permanently disabled';

  @override
  String get migratedText192 => 'The room has been successfully updated';

  @override
  String get migratedText193 => 'Edit the image';

  @override
  String get migratedText194 => 'current';

  @override
  String get migratedText195 => 'Delete room';

  @override
  String get migratedText196 => 'There are no offers available now';

  @override
  String get migratedText197 =>
      'Follow us to get the latest offers and discounts';

  @override
  String get migratedText198 => 'The image has been saved successfully';

  @override
  String get migratedText199 => 'The image could not be saved';

  @override
  String get migratedText200 => 'There are no results for this race yet';

  @override
  String get migratedText201 => 'Contestant/Episode';

  @override
  String get migratedText202 => 'Speed/distance';

  @override
  String get migratedText203 => 'There are no ratings or comments yet';

  @override
  String get migratedText204 => 'Add your rating';

  @override
  String get migratedText205 => 'Add your comment';

  @override
  String get migratedText206 => 'Referral code successfully used! 🎉';

  @override
  String get migratedText207 => 'Your referral code';

  @override
  String get migratedText208 =>
      'Share this code with your friends and earn rewards when they register';

  @override
  String get migratedText209 => 'Share link copied';

  @override
  String get migratedText210 => 'Copy the share link';

  @override
  String get migratedText211 => 'The code has been copied';

  @override
  String get migratedText212 => 'Use a referral code';

  @override
  String get migratedText213 => 'Enter the refer a friend code to get a reward';

  @override
  String get migratedText214 => 'Use the code';

  @override
  String get migratedText215 => 'Add a product';

  @override
  String get migratedText216 => 'Click + to add your first product';

  @override
  String get migratedText217 => 'Uploading pictures...';

  @override
  String get migratedText218 =>
      'The product will be shown to buyers in the store';

  @override
  String get migratedText219 => 'No active package—deployment will be rejected';

  @override
  String get migratedText220 => 'Delete the product';

  @override
  String get migratedText221 => 'Offered';

  @override
  String get migratedText222 => 'Choose your package';

  @override
  String get migratedText223 => 'Sign up to be able to create auctions';

  @override
  String get migratedText224 => 'There are no packages currently available';

  @override
  String get migratedText225 => 'Available packages';

  @override
  String get migratedText226 => 'Pending subscription request';

  @override
  String get migratedText227 => 'Remaining points';

  @override
  String get migratedText228 =>
      'Your points are running out, renew your subscription soon';

  @override
  String get migratedText229 => 'Ownership has been transferred successfully';

  @override
  String get migratedText230 => 'The bird to be transported';

  @override
  String get migratedText231 => 'bird';

  @override
  String get migratedText232 => 'Recipient';

  @override
  String get migratedText233 => 'Confirmation of ownership transfer';

  @override
  String get migratedText234 => 'There is no ownership transfer record yet';

  @override
  String get migratedText235 =>
      'Failed to upload the pigeon video. Check your internet connection and try again';

  @override
  String fileSizeKilobytes(Object name, Object size) {
    return '$name ($size KB)';
  }

  @override
  String get sellerLoftNameLabel => 'Loft name';

  @override
  String get sellerLoftNameHint => 'Enter your loft name';

  @override
  String get sellerLoftNameHelper =>
      'The name shown to buyers for your loft or store';

  @override
  String get sellerLoftNameRequiredError => 'Loft name is required';

  @override
  String loftNameEditDaysRemaining(int count) {
    return 'You can still change your loft name — $count days left';
  }

  @override
  String get loftNameEditLastDay => 'Last day to change your loft name';

  @override
  String get loftNameEditLocked =>
      'The 60-day window to change your loft name has ended. Contact support if you need it changed.';

  @override
  String get loftDrawerAllPigeons => 'My Pigeons';

  @override
  String get loftDrawerStock => 'Stock';

  @override
  String get loftDrawerFlying => 'Flying';

  @override
  String get loftDrawerStatusSection => 'Bird Status';

  @override
  String get loftDrawerDead => 'Dead';

  @override
  String get loftDrawerLost => 'Lost';

  @override
  String get loftDrawerSold => 'Sold';

  @override
  String get loftDrawerLostOlr => 'Lost OLR';

  @override
  String get loftDrawerActiveRace => 'Active OLR';

  @override
  String get loftDrawerMedicationLog => 'My Pigeons\' Medication Log';

  @override
  String get loftDrawerProfile => 'Profile';

  @override
  String get loftDrawerPackages => 'Package Plan';

  @override
  String get pedigreePackagesTitle => 'Pedigree Packages';

  @override
  String get pedigreePackagesSubtitle => 'Subscribe to add pedigree birds';

  @override
  String get pedigreePackagesEmptyCatalog =>
      'No pedigree packages available yet';

  @override
  String pedigreePackagesQuotaFeature(Object limit) {
    return 'Up to $limit birds';
  }

  @override
  String get pedigreePackagesRemainingBirdsLabel => 'Remaining birds';

  @override
  String get pedigreePackagesLowQuotaWarning =>
      'Your bird quota is running low — renew soon';

  @override
  String get pedigreePackagesExhaustedWarning =>
      'Your bird quota is exhausted. Renew your package to add more birds.';

  @override
  String get pedigreePackagesNoActiveMessage =>
      'No active pedigree package. Subscribe below to start adding birds.';

  @override
  String get pedigreePackagesRenewCta => 'Renew';

  @override
  String get close => 'Close';

  @override
  String get addBirdToMyLoft => 'Add bird to my loft';

  @override
  String get loftRequestPendingLabel => 'Request pending';

  @override
  String get loftRequestSentSuccessMessage =>
      'Request sent — waiting for the owner\'s approval';

  @override
  String get loftAdditionRequestsTitle => 'Loft Addition Requests';

  @override
  String get loftAdditionRequestsIncomingTab => 'Incoming';

  @override
  String get loftAdditionRequestsSentTab => 'Sent';

  @override
  String loftAdditionRequestFrom(Object name) {
    return 'Request from $name';
  }

  @override
  String loftAdditionRequestOwner(Object name) {
    return 'Owner: $name';
  }

  @override
  String get approve => 'Approve';

  @override
  String get rejectLoftAdditionRequestTitle => 'Reject Addition Request';

  @override
  String get rejectionReasonOptional => 'Rejection reason (optional)';

  @override
  String get noIncomingLoftRequests =>
      'No incoming requests to add birds to your loft';

  @override
  String get noSentLoftRequests =>
      'You haven\'t sent any loft addition requests';

  @override
  String get scanBirdQrDrawerTile => 'Scan Bird QR';

  @override
  String get auctionUrgencyFiveMin =>
      'Final 5 minutes! Every bid earns gold points and an \"Ignites the Ending\" badge';

  @override
  String get auctionUrgencyTenMin =>
      'Final 10 minutes! You can challenge a rival now';

  @override
  String get challengeBidderButton => 'Challenge';

  @override
  String get challengeBidderTitle => 'Challenge a Bidder';

  @override
  String get challengeBidderPrompt => 'Pick a bidder to challenge on this bird';

  @override
  String get challengeBidderSent => 'Challenge sent!';

  @override
  String get challengeBidderNoRivals => 'No other bidders on this item yet';

  @override
  String get challengeReceivedBanner =>
      'Another bidder challenged you! Place a stronger bid before time runs out.';

  @override
  String get pickRivalButton => 'Pick a Rival';

  @override
  String get pickRivalTitle => 'Pick a Rival';

  @override
  String get pickRivalPrompt =>
      'Pick a bidder to be your rival — you\'ll be alerted when they bid again, and earn a bonus if you beat them';

  @override
  String get pickRivalSent => 'Rival picked!';

  @override
  String get pickRivalNoRivals => 'No other bidders on this item yet';

  @override
  String get pickRivalChooseTab => 'Choose a Rival';

  @override
  String get pickRivalMyPickTab => 'My Current Rival';

  @override
  String pickRivalCurrentLabel(Object name) {
    return 'Your current rival: $name';
  }

  @override
  String get pickRivalNonePickedYet =>
      'You haven\'t picked a rival on this item yet';

  @override
  String get pickRivalChangeHint =>
      'Open the \"Choose a Rival\" tab to change your pick';

  @override
  String get roomPrivacyTitle => 'Auction Privacy';

  @override
  String get roomPrivacyToggleLabel => 'My room followers only';

  @override
  String get roomPrivacyToggleSubtitle =>
      'When enabled, only customers who follow you can see this auction. Leave off for a public auction visible to everyone.';

  @override
  String get auctionTargetLabel => 'Admin Target';

  @override
  String get auctionTargetReachedLabel => 'Target reached!';

  @override
  String get auctionTargetPrizeTypeBadge => 'Special Badge';

  @override
  String get auctionTargetPrizeTypeDiscount => 'Discount Coupon';

  @override
  String get auctionTargetPrizeTypeAmount => 'Cash Prize';

  @override
  String auctionTargetPrizeInfo(Object prizeType) {
    return 'Prize: $prizeType';
  }

  @override
  String get ignitesTheEndingBadgeLabel => 'Ignites the Ending';

  @override
  String goldenPointsEarnedToast(Object points) {
    return 'You earned $points gold points and an \"Ignites the Ending\" badge!';
  }

  @override
  String get advertiseDrawerTitle => 'Advertising';

  @override
  String get advertiseHeroEyebrow => 'Pigeon Planet · Ads';

  @override
  String get advertiseHeroTitleLine1 => 'Advertise with us on';

  @override
  String get advertiseHeroSubtitle =>
      'Put your brand in front of an audience that genuinely cares about racing pigeons, races, products and services.';

  @override
  String get advertiseStatUsers => '50K+';

  @override
  String get advertiseStatUsersLabel => 'Users';

  @override
  String get advertiseStatPlacements => '4';

  @override
  String get advertiseStatPlacementsLabel => 'Ad placements';

  @override
  String get advertiseStatEngagement => '98%';

  @override
  String get advertiseStatEngagementLabel => 'Engagement';

  @override
  String get advertiseStatSupport => '24/7';

  @override
  String get advertiseStatSupportLabel => 'Support';

  @override
  String get advertiseIntro =>
      'On Pigeon Planet, you don\'t reach a random crowd. Your brand appears inside a specialized community focused on racing pigeons, races, auctions, and related products.';

  @override
  String get advertiseWhyEyebrow => 'The opportunity';

  @override
  String get advertiseWhyTitle => 'Why advertise with us?';

  @override
  String get advertiseWhySubtitle =>
      'Because reaching the right audience matters more than just reaching a bigger one.';

  @override
  String get advertiseWhyCard1Title => 'A specialized audience';

  @override
  String get advertiseWhyCard1Desc =>
      'Reach people with a genuine interest in racing pigeons, races and products.';

  @override
  String get advertiseWhyCard2Title => 'Visibility in the right places';

  @override
  String get advertiseWhyCard2Desc =>
      'Place your brand inside the pages Pigeon Planet\'s audience uses constantly.';

  @override
  String get advertiseWhyCard3Title => 'A stronger presence for your brand';

  @override
  String get advertiseWhyCard3Desc =>
      'Keep your products and services present for your audience at the right place and time.';

  @override
  String get advertiseWhyCard4Title => 'A dedicated team';

  @override
  String get advertiseWhyCard4Desc =>
      'We\'ll help you choose the best way to showcase your brand effectively.';

  @override
  String get advertisePlacementsEyebrow => 'Ad placements';

  @override
  String get advertisePlacementsTitle => 'Where will your ad appear?';

  @override
  String get advertisePlacementsSubtitle =>
      'Four ad placements designed to give your brand clear visibility across the Pigeon Planet experience.';

  @override
  String get advertisePlacementBannerLabel => 'Banner strip';

  @override
  String get advertisePlacementBannerSub =>
      'Continuous visibility across app pages';

  @override
  String get advertisePlacementBannerDesc =>
      'Keep your ad message present as users browse the Pigeon Planet experience.';

  @override
  String get advertisePlacementAuctionsLabel =>
      'Ad inside the auctions section';

  @override
  String get advertisePlacementAuctionsSub =>
      'Be present where the competition begins';

  @override
  String get advertisePlacementAuctionsDesc =>
      'Place your brand inside the auctions section to reach an audience highly engaged with racing pigeons.';

  @override
  String get advertisePlacementStoreLabel => 'Ad inside the products section';

  @override
  String get advertisePlacementStoreSub =>
      'Put your products in front of people looking for them';

  @override
  String get advertisePlacementStoreDesc =>
      'An ideal space for stores and companies to showcase products to a racing-pigeon audience.';

  @override
  String get advertisePlacementHomeLabel => 'Visual ad on the home page';

  @override
  String get advertisePlacementHomeSub =>
      'Your brand front and center for everyone';

  @override
  String get advertisePlacementHomeDesc =>
      'A prominent visual space that gives your brand clear presence from the moment users open the app.';

  @override
  String get advertiseBrandEyebrow => 'Your message';

  @override
  String get advertiseBrandTitle => 'Make your brand seen the way it deserves';

  @override
  String get advertiseBrandSubtitle =>
      'Whether you\'re a store, a company, a farm, a loft, a service provider or a specialized brand — our advertising team will help you find the best fit.';

  @override
  String get advertiseBrandCard1Title => 'Image';

  @override
  String get advertiseBrandCard1Desc =>
      'Showcase your brand with a strong, eye-catching image.';

  @override
  String get advertiseBrandCard2Title => 'Message';

  @override
  String get advertiseBrandCard2Desc =>
      'Deliver your offer straight to your audience.';

  @override
  String get advertiseBrandCard3Title => 'Full presence';

  @override
  String get advertiseBrandCard3Desc => 'Bring image and message together.';

  @override
  String get advertiseAudienceEyebrow => 'The audience';

  @override
  String get advertiseAudienceTitle =>
      'Your ad in front of an audience that knows what it wants';

  @override
  String get advertiseAudienceHighlight =>
      'Don\'t go looking for your audience... it\'s already here.';

  @override
  String get advertiseAudienceDesc =>
      'Pigeon Planet brings together a specialized racing-pigeon community — races, supplies and all — in one place.';

  @override
  String get advertiseAudienceCat1 => '🏆 Racing pigeon supplies';

  @override
  String get advertiseAudienceCat2 => '🏁 Pigeon races';

  @override
  String get advertiseAudienceCat3 => '🏪 Stores';

  @override
  String get advertiseAudienceCat4 => '🧬 Farms and lofts';

  @override
  String get advertiseAudienceCat5 => '💊 Products and supplements';

  @override
  String get advertiseAudienceCat6 => '📦 Shipping and services';

  @override
  String get advertiseAudienceCat7 => '🏢 Companies and brands';

  @override
  String get advertiseAudienceCat8 => '👤 Specialized services';

  @override
  String get advertiseEmotionalTitleLine1 =>
      'Every appearance is a new opportunity';

  @override
  String get advertiseEmotionalTitleAccent => 'for your brand';

  @override
  String get advertiseEmotionalDesc1 =>
      'When your ad reaches people genuinely interested in what you offer, every appearance becomes more valuable.';

  @override
  String get advertiseEmotionalDesc2 =>
      'Make Pigeon Planet part of your brand\'s growth strategy.';

  @override
  String get advertiseCtaTitle => 'Ready to give your brand more presence?';

  @override
  String get advertiseCtaDesc =>
      'Talk to the Pigeon Planet advertising team and discover the best way to showcase your brand to a specialized, engaged audience.';

  @override
  String get advertiseCtaButton => 'Chat with the advertising team';

  @override
  String get advertiseCtaDisclaimer =>
      'Communication happens inside the app only · no WhatsApp or external links';

  @override
  String get advertiseChatTeamName => 'Advertising team';

  @override
  String get advertiseChatOnline => 'Online now';

  @override
  String get advertiseChatPrompt => 'Choose your topic';

  @override
  String get advertiseChatOpt1 => 'I want to advertise for the first time';

  @override
  String get advertiseChatOpt2 => 'I want to know the prices';

  @override
  String get advertiseChatOpt3 => 'I want to renew a previous ad';

  @override
  String get advertiseChatOpt4 => 'I want a custom ad package';

  @override
  String get advertiseChatOpt5 => 'I already have a design ready';

  @override
  String get advertiseChatOpt6 => 'I need help with the design';

  @override
  String get advertiseChatPlaceholder => 'Or write your message here...';

  @override
  String get advertiseChatSend => 'Send';

  @override
  String get advertiseChatSentTitle => 'Sent!';

  @override
  String get advertiseChatSentSubtitle =>
      'The advertising team will get back to you shortly';

  @override
  String get advertiseChatInquiryTitle => 'Advertising inquiry';

  @override
  String get advertiseMockupPromoBanner =>
      '🏆 Special discount on pigeon racing supplies — order now';

  @override
  String get advertiseMockupAdLabel => 'Ad';

  @override
  String get advertiseMockupYourAdHere => 'Your ad here';

  @override
  String get advertiseMockupActiveAuctions => '🏆 Active Auctions';

  @override
  String get advertiseMockupSupplementTitle => 'Professional bird supplements';

  @override
  String get advertiseMockupSupplementSub => 'Best products for your races';

  @override
  String get advertiseMockupProducts => '🛒 Products';

  @override
  String get advertiseMockupMedicineTitle => 'Correct loft medicine';

  @override
  String get advertiseMockupMedicineSub => 'Now available in the app';

  @override
  String get advertiseMockupStationTitle => 'Professional bird station';

  @override
  String get advertiseMockupStationSub =>
      'Everything you need for your races in one place';

  @override
  String get advertiseMockupPrice1 => '2,500 EGP';

  @override
  String get advertiseMockupPrice2 => '4,800 EGP';

  @override
  String get packageScopeTitle => 'Package scope';

  @override
  String get sellerAccountScopeLabel => 'Seller account';

  @override
  String get sellerAccountScopeDesc => 'Auctions, products, and the store';

  @override
  String get loftManagerScopeDesc => 'Loft management';

  @override
  String get scopeIncludedBadge => 'Included';

  @override
  String get scopeSeparatePackageBadge => 'Separate package';

  @override
  String get packagesIndependenceNote =>
      'Each package (Points, Pedigree, Loft Manager) is independent of the others';

  @override
  String get loftManagerSeparatePackageNote =>
      'The Loft Manager package is separate from the seller package';

  @override
  String get drawerHotlineLabel => 'Hotline';

  @override
  String get drawerFollowUsTitle => 'Follow us';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get instagramLabel => 'Instagram';

  @override
  String get chooseExportScope => 'Choose export scope';

  @override
  String get exportScopeTopTen => 'Top 10 only';

  @override
  String get exportScopeCurrentTable => 'Current table';

  @override
  String get marketCategorySupplies => 'Pigeon supplies';

  @override
  String get marketCategoryAccessories => 'Accessories';

  @override
  String get marketCategorySupplements => 'Nutritional supplements';

  @override
  String get marketCategoryFeeds => 'Feed and grains';

  @override
  String get marketCategoryBirdsForSale => 'Pigeons for sale';

  @override
  String get sellerCategoryBirds => 'Birds';

  @override
  String get sellerCategorySupplies => 'Supplies';

  @override
  String get sellerStatusSold => 'Sold';

  @override
  String get pigeonPlanetStoreLabel => 'Pigeon Planet Store';

  @override
  String get paymentMethodsForBuyersLabel => 'Payment methods for buyers';

  @override
  String packageRemainingPointsInfo(int remaining, int cost) {
    return '$remaining point remaining · Product cost: $cost point';
  }

  @override
  String showingProductsCount(int shown, int total) {
    return 'Showing $shown of $total products';
  }

  @override
  String showAllProductsCount(int count) {
    return 'Show all products ($count)';
  }

  @override
  String deleteProductConfirm(String title) {
    return 'Do you want to delete \"$title\"?';
  }

  @override
  String get otherRoomsTab => 'Other rooms';

  @override
  String get activeProductsStatLabel => 'Active Products';

  @override
  String get activeBirdsStatLabel => 'Active Birds';

  @override
  String get activeBirdsBreakdownTitle => 'Active Birds Breakdown';

  @override
  String get totalBirdsStatLabel => 'Total Birds';

  @override
  String get marketBirdsStatLabel => 'Market Birds';

  @override
  String get auctionBirdsStatLabel => 'Auction Birds';

  @override
  String get myAgencyStatusEntryButton => 'My agency request status';

  @override
  String get myAgencyStatusTitle => 'Agency request status';

  @override
  String get agentRequestStatusPending => 'Pending review';

  @override
  String get agentRequestStatusApproved =>
      'Approved — you\'re an official agent';

  @override
  String get agentRequestStatusRejected => 'Rejected';

  @override
  String get agentRequestStatusRevoked => 'Agency ended';

  @override
  String get agentRequestAdminNoteLabel => 'Admin note';

  @override
  String get withdrawAgentRequestButton => 'Withdraw request';

  @override
  String get endAgencyButton => 'End agency';

  @override
  String get withdrawAgentRequestConfirm => 'Withdraw your agent request?';

  @override
  String get endAgencyConfirm =>
      'Are you sure you want to end this agency? You can apply again later.';

  @override
  String get agentRequestRevokedSuccess => 'Request ended successfully';

  @override
  String get noAgentRequestsYet =>
      'You haven\'t applied to become an agent yet';

  @override
  String get alreadyAgentTitle => 'You\'re already an agent';

  @override
  String alreadyAgentMessage(String governorate) {
    return 'Your agency request for $governorate was approved. You can\'t submit another agency request.';
  }

  @override
  String get agentRequestAlreadySentTitle => 'Request already sent';

  @override
  String agentRequestAlreadySentMessage(String governorate) {
    return 'Your agency request for $governorate is under review. You\'ll be notified once it\'s answered.';
  }

  @override
  String get myClockOrdersEntryButton => 'My Clock Orders';

  @override
  String get noClockOrdersYet => 'No clock orders yet';

  @override
  String get clockOrderStatusAwaitingPayment => 'Awaiting payment';

  @override
  String get clockPaymentStatusApproved => 'Approved';

  @override
  String get clockPaymentStatusRejected => 'Rejected';

  @override
  String get clockPaymentStatusPending => 'Under review';

  @override
  String get clockOrderPaymentRequestLabel => 'Payment request';

  @override
  String get deleteCommentConfirmTitle => 'Delete comment';

  @override
  String get deleteCommentConfirmBody =>
      'Delete this comment? This can\'t be undone.';

  @override
  String get clockOrderCompletePaymentButton => 'Complete payment';

  @override
  String get clockOrderResubmitPaymentButton => 'Resubmit payment proof';

  @override
  String get sendForReview => 'Send for review';

  @override
  String get birdEditRequiresApprovalNote =>
      'This bird is listed in the market. Your changes will be sent to the admin for review, and buyers keep seeing the current details until they are approved.';

  @override
  String get birdEditRequestSent =>
      'Changes sent for review. We\'ll notify you once the admin approves.';

  @override
  String get birdEditRequestPendingNote =>
      'Your changes to this bird are under admin review. The current details stay live until approved.';

  @override
  String get birdEditRequestRejectedNote =>
      'The admin rejected your last edit request for this bird.';

  @override
  String birdEditRequestRejectedWithReason(String reason) {
    return 'The admin rejected your last edit request for this bird.\nReason: $reason';
  }

  @override
  String get birdEditRequestCancel => 'Cancel request';

  @override
  String get auctionTermsTitle => 'Auction terms';

  @override
  String get auctionTermsHint => 'Write the auction terms you want...';

  @override
  String get editBirdPhotos => 'Edit photos';

  @override
  String get birdPhotosDone => 'Done';

  @override
  String get birdDeleteLockedNote =>
      'This bird can\'t be deleted because it is listed in the market, sold, or has a purchase request. Please contact support.';

  @override
  String priceWithCurrency(String currency) {
    return 'Price ($currency)';
  }

  @override
  String get noEarnRulesYet =>
      'No ways to earn points are available right now.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'The account deletion request page will open. You will need your phone number and password to confirm. Your account and personal data are permanently deleted within 30 days.';

  @override
  String get deleteAccountContinue => 'Continue';

  @override
  String get browseAsGuest => 'Browse as guest';

  @override
  String get guestRestrictedTitle => 'Create an account to continue';

  @override
  String get guestRestrictedBody =>
      'You are browsing as a guest. To do this (bid, buy, chat or list birds) you need to create an account or log in.';

  @override
  String get guestSignUpOrLogin => 'Log in / Create account';

  @override
  String get guestNotNow => 'Not now';

  @override
  String get guestName => 'Guest';

  @override
  String get forgotPasswordSheetTitle => 'Forgot your password?';

  @override
  String get forgotPasswordSheetBody =>
      'Contact our team on WhatsApp to recover your password. They will help you step by step.';

  @override
  String get forgotPasswordWhatsappButton => 'Contact us on WhatsApp';

  @override
  String get forgotPasswordWhatsappMessage =>
      'Hello, I forgot my Pigeon Planet account password and need help recovering it.';

  @override
  String get forgotPasswordContactUnavailable =>
      'Support number is unavailable right now. Please try again later.';

  @override
  String get paymentMethodPaypal => 'PayPal';

  @override
  String get paymentMethodWesternUnion => 'Western Union';

  @override
  String get paymentMethodUsdt => 'USDT (Crypto)';

  @override
  String get paymentMethodAccountDetails =>
      'Account details (email, number or address)';

  @override
  String get searchAllBreeders => 'Search all breeders';

  @override
  String get pointsEarnedOnCompletionNote =>
      'Points are earned when an auction is completed or a product is purchased, and they stay recorded in your points balance.';

  @override
  String get noSellerPackageGateTitle =>
      'You\'re not subscribed to a seller package';

  @override
  String get noSellerPackageGateMessage =>
      'Subscribe to a seller package first so you can add an auction or a product, then come back and continue.';

  @override
  String get buyerRedeemPackageTitle => 'Redeem points for a seller package';

  @override
  String get buyerRedeemPackageMessage =>
      'Seller packages are activated on your seller account, and each account has its own points. To redeem points for a package, switch to your seller account, then open the points screen and choose \"Redeem points for a package\".';

  @override
  String get autoExtendOnMultiHint =>
      'If a bid is placed in the last 10 minutes, the auction is extended by 5 minutes each time. A multi-bird auction has one timer, so the extension applies to every bird in it.';

  @override
  String get unpaidWinTitle => 'The winner did not pay — choose what to do';

  @override
  String get unpaidWinMessage =>
      'The payment deadline passed and the buyer\'s win was cancelled. Decide what to do with this bird.';

  @override
  String get unpaidWinSecondBidder => 'Offer to the next bidder';

  @override
  String get unpaidWinSecondBidderHint =>
      'Awards it to the highest remaining bid at that price, with a new payment deadline.';

  @override
  String get unpaidWinRelist => 'Relist';

  @override
  String get unpaidWinRelistHint =>
      'The bird is available again; you will go to create a new auction for it.';

  @override
  String get unpaidWinArchive => 'Archive';

  @override
  String get unpaidWinArchiveHint =>
      'Close the matter and hide the auction from listings once all its items are finished.';

  @override
  String get unpaidWinDone => 'Your decision was saved';
}
