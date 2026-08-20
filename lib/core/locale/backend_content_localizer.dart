import 'locale_service.dart';

/// Localizes fixed, backend-owned content by its stable machine code.
///
/// Loyalty and Lucky Wheel records predate bilingual database columns, so
/// their human-readable values can be Arabic-only. The API still exposes
/// stable codes (badge_type, criteria_type, source_type and prize_type),
/// which are the reliable localization keys used here. Explicit `*_ar` and
/// `*_en` values are preferred when the backend starts returning them.
class BackendContentLocalizer {
  BackendContentLocalizer._();

  static bool get _isArabic => LocaleService.isArabic;

  static final RegExp _arabicText = RegExp(r'[\u0600-\u06ff]');

  static String? explicitValue(Map<String, dynamic> json, String field) {
    final language = _isArabic ? 'ar' : 'en';
    return valueForLanguage(json, field, language);
  }

  static String? valueForLanguage(
    Map<String, dynamic> json,
    String field,
    String language,
  ) {
    final direct = _nonEmpty(json['${field}_$language']);
    if (direct != null) return direct;

    final translations = json['translations'];
    if (translations is Map) {
      final languageValues = translations[language];
      if (languageValues is Map) {
        final translated = _nonEmpty(languageValues[field]);
        if (translated != null) return translated;
      }
    }

    final metadata = json['metadata'];
    if (metadata is Map) {
      final translated = _nonEmpty(metadata['${field}_$language']);
      if (translated != null) return translated;
    }
    return null;
  }

  static String badgeName({
    required String badgeType,
    required String backendValue,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        _humanizeBadgeType(badgeType),
        'شارة',
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _badgeEnglishNames[badgeType],
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      _humanizeBadgeType(badgeType),
      'Badge',
    ]);
  }

  static String badgeDescription({
    required String badgeType,
    required String backendValue,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        'أكمل متطلبات الشارة للحصول عليها.',
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _badgeEnglishDescriptions[badgeType],
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      'Complete this badge’s requirements to earn it.',
    ]);
  }

  static String criteriaType(String code, {String backendValue = ''}) {
    final values = _isArabic ? _criteriaArabic : _criteriaEnglish;
    return _firstNonEmpty([
      values[code],
      _isUsableForCurrentLanguage(backendValue) ? backendValue : null,
      _humanize(code),
    ]);
  }

  static String transactionType(String code, {String backendValue = ''}) {
    final values = _isArabic ? _transactionTypeArabic : _transactionTypeEnglish;
    return _firstNonEmpty([
      values[code],
      _isUsableForCurrentLanguage(backendValue) ? backendValue : null,
      _humanize(code),
    ]);
  }

  static String sourceType(String code, {String backendValue = ''}) {
    final values = _isArabic ? _sourceArabic : _sourceEnglish;
    return _firstNonEmpty([
      values[code],
      _isUsableForCurrentLanguage(backendValue) ? backendValue : null,
      _humanize(code),
    ]);
  }

  static String transactionReason({
    required String backendValue,
    required String sourceType,
    required String transactionType,
    Map<String, dynamic> metadata = const {},
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        _transactionReasonArabic[sourceType],
        transactionType == 'spend' ? 'خصم نقاط' : 'مكافأة نقاط',
      ]);
    }

    final rewardCode = metadata['reward_code']?.toString() ?? '';
    if (_badgeEnglishNames.containsKey(rewardCode)) {
      return 'Reward for earning the ${badgeName(badgeType: rewardCode, backendValue: '')} badge';
    }

    return _firstNonEmpty([
      explicitEnglish,
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      _transactionReasonEnglish[sourceType],
      transactionType == 'spend' ? 'Points spent' : 'Points reward',
    ]);
  }

  static String requestStatus(String code, {String backendValue = ''}) {
    final values = _isArabic ? _statusArabic : _statusEnglish;
    return _firstNonEmpty([
      values[code],
      _isUsableForCurrentLanguage(backendValue) ? backendValue : null,
      _humanize(code),
    ]);
  }

  static String pointPackageName({
    required int points,
    required String backendValue,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        _pointPackageArabic[points],
        'باقة $points نقطة',
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _pointPackageEnglish[points],
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      '$points PP Coins package',
    ]);
  }

  static String promotionOfferTitle({
    required String backendValue,
    required bool isCashback,
    required String valueType,
    required String value,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        isCashback ? 'عرض كاش باك' : 'عرض خصم',
      ]);
    }
    final formattedValue = valueType == 'percentage'
        ? '${_trimDecimal(value)}%'
        : _trimDecimal(value);
    return _firstNonEmpty([
      explicitEnglish,
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      '$formattedValue ${isCashback ? 'cashback' : 'discount'}',
    ]);
  }

  static String promotionOfferDescription({
    required String backendValue,
    required bool isCashback,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        isCashback
            ? 'استبدل نقاطك بهذا العرض واحصل على كاش باك.'
            : 'استبدل نقاطك بهذا العرض واحصل على خصم.',
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      isCashback
          ? 'Redeem your points for this cashback offer.'
          : 'Redeem your points for this discount offer.',
    ]);
  }

  static String promotionGrantTitle({
    required String backendValue,
    required bool isCashback,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        isCashback ? 'عرض كاش باك' : 'عرض خصم',
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      isCashback ? 'Cashback offer' : 'Discount offer',
    ]);
  }

  static String cashbackTransactionType(String code) {
    final values = _isArabic
        ? const {
            'earned': 'مكتسب',
            'redeemed': 'مستخدم',
            'refunded': 'مسترجع',
            'admin_adjustment': 'تعديل إداري',
            'points_purchase': 'شراء نقاط',
          }
        : const {
            'earned': 'Earned',
            'redeemed': 'Redeemed',
            'refunded': 'Refunded',
            'admin_adjustment': 'Administrative adjustment',
            'points_purchase': 'Points purchase',
          };
    return values[code] ?? _humanize(code);
  }

  static String cashbackTransactionDescription(
    String backendValue, {
    required String transactionType,
  }) {
    if (!_isArabic) {
      return _firstNonEmpty([
        _arabicText.hasMatch(backendValue) ? null : backendValue,
        cashbackTransactionType(transactionType),
      ]);
    }
    const known = {
      'Cashback redeemed for order item approval.':
          'تم استخدام الكاش باك عند اعتماد عنصر الطلب.',
      'Cashback earned for completed order item.':
          'تم اكتساب الكاش باك عند إتمام عنصر الطلب.',
      'Cashback redemption refunded for order item.':
          'تم استرداد الكاش باك المستخدم لعنصر الطلب.',
      'Cashback converted into PP Coins.': 'تم تحويل الكاش باك إلى عملات PP.',
    };
    return _firstNonEmpty([
      known[backendValue.trim()],
      _arabicText.hasMatch(backendValue) ? backendValue : null,
      cashbackTransactionType(transactionType),
    ]);
  }

  static String wheelPrizeLabel({
    required String prizeType,
    required String backendValue,
    int? pointsAmount,
    String? badgeType,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        _wheelLabel(
          prizeType,
          pointsAmount: pointsAmount,
          badgeType: badgeType,
          arabic: true,
        ),
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _wheelLabel(
        prizeType,
        pointsAmount: pointsAmount,
        badgeType: badgeType,
        arabic: false,
      ),
      _arabicText.hasMatch(backendValue) ? null : backendValue,
      'Prize',
    ]);
  }

  static String wheelPrizeDescription({
    required String prizeType,
    required String backendValue,
    int? pointsAmount,
    String? badgeType,
    String? explicitArabic,
    String? explicitEnglish,
  }) {
    if (_isArabic) {
      return _firstNonEmpty([
        explicitArabic,
        backendValue,
        _wheelDescription(
          prizeType,
          pointsAmount: pointsAmount,
          badgeType: badgeType,
          arabic: true,
        ),
      ]);
    }
    return _firstNonEmpty([
      explicitEnglish,
      _wheelDescription(
        prizeType,
        pointsAmount: pointsAmount,
        badgeType: badgeType,
        arabic: false,
      ),
      _arabicText.hasMatch(backendValue) ? null : backendValue,
    ]);
  }

  static String _wheelLabel(
    String prizeType, {
    required bool arabic,
    int? pointsAmount,
    String? badgeType,
  }) {
    return switch (prizeType) {
      'pp_coins' =>
        pointsAmount == null
            ? (arabic ? 'عملات PP' : 'PP Coins')
            : (arabic ? '$pointsAmount عملة PP' : '$pointsAmount PP Coins'),
      'discount_offer' => arabic ? 'عرض خصم' : 'Discount offer',
      'cashback_offer' => arabic ? 'عرض كاش باك' : 'Cashback offer',
      'badge' => badgeName(badgeType: badgeType ?? '', backendValue: ''),
      'free_pedigree_upload' => arabic ? 'رفع نسب مجاني' : 'Free pedigree upload',
      'free_pedigree_scan' => arabic ? 'مسح نسب مجاني' : 'Free pedigree scan',
      'no_prize' =>
        arabic ? 'حظاً أوفر في المرة القادمة' : 'Better luck next time',
      'lucky_next' => arabic ? 'حاول مرة أخرى' : 'Try again',
      _ => arabic ? 'جائزة' : 'Prize',
    };
  }

  static String _wheelDescription(
    String prizeType, {
    required bool arabic,
    int? pointsAmount,
    String? badgeType,
  }) {
    return switch (prizeType) {
      'pp_coins' =>
        pointsAmount == null
            ? (arabic ? 'اربح عملات PP.' : 'Win PP Coins.')
            : (arabic
                  ? 'اربح $pointsAmount عملة PP!'
                  : 'Win $pointsAmount PP Coins!'),
      'discount_offer' =>
        arabic
            ? 'اربح عرض خصم يمكنك استخدامه في المنصة.'
            : 'Win a discount offer to use on the platform.',
      'cashback_offer' =>
        arabic
            ? 'اربح عرض كاش باك يضاف إلى حسابك.'
            : 'Win a cashback offer for your account.',
      'badge' =>
        arabic
            ? 'اربح شارة جديدة تظهر في ملفك الشخصي.'
            : 'Win the ${badgeName(badgeType: badgeType ?? '', backendValue: '')} badge for your profile.',
      'free_pedigree_upload' =>
        arabic
            ? 'اربح رفع نسب مجاني بدون خصم من رصيد باقتك.'
            : 'Win a free pedigree upload without using your package quota.',
      'free_pedigree_scan' =>
        arabic
            ? 'اربح مسح نسب مجاني بدون خصم من رصيد باقتك.'
            : 'Win a free pedigree scan without using your package quota.',
      'no_prize' =>
        arabic
            ? 'لا توجد جائزة هذه المرة. حاول مرة أخرى!'
            : 'No prize this time. Try again!',
      'lucky_next' =>
        arabic ? 'لديك فرصة أخرى للمحاولة.' : 'You have another chance to try.',
      _ => '',
    };
  }

  static bool _isUsableForCurrentLanguage(String value) {
    if (value.trim().isEmpty) return false;
    return _isArabic || !_arabicText.hasMatch(value);
  }

  static String? _nonEmpty(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static String _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      final text = value?.trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  static String _humanizeBadgeType(String code) {
    var value = code;
    if (value.startsWith('SELLER_')) value = value.substring(7);
    if (value.startsWith('CUSTOMER_')) value = value.substring(9);
    return _humanize(value);
  }

  static String _humanize(String code) {
    if (code.trim().isEmpty) return '';
    return code
        .toLowerCase()
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  static String _trimDecimal(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return value;
    return parsed == parsed.roundToDouble()
        ? parsed.toInt().toString()
        : parsed.toString();
  }

  static const Map<String, String> _badgeEnglishNames = {
    'FIRST_ORDER': 'First Order',
    'POINTS_STARTER': 'Points Starter',
    'SELLER_STARTER': 'Seller Starter',
    'WELCOME_BUYER': 'Welcome Buyer',
    'WELCOME_SELLER': 'Welcome Seller',
    'FIRST_BIDDER': 'First Bidder',
    'LAST_MINUTE_FIGHTER': 'Last Minute Fighter',
    'AUCTION_PURCHASE_CONFIRMED': 'Auction Purchase Confirmed',
    'MARKET_PURCHASE_CONFIRMED': 'Market Purchase Confirmed',
    'REVIEWER_BUYER': 'Reviewer Buyer',
    'LOYAL_FOLLOWER': 'Loyal Follower',
    'FIRST_AUCTION_PUBLISHED': 'First Auction Published',
    'FIRST_MARKET_ITEM_LISTED': 'First Market Item Listed',
    'FIRST_AUCTION_SALE_CONFIRMED': 'First Auction Sale Confirmed',
    'FIRST_MARKET_SALE_CONFIRMED': 'First Market Sale Confirmed',
    'TRUSTED_BUYER': 'Trusted Buyer',
    'TRUSTED_SELLER': 'Trusted Seller',
    'GOLDEN_WINGS': 'Golden Wings',
    'VIP_BUYER': 'VIP Buyer',
    'PREMIUM_SELLER': 'Premium Seller',
    'SELLER_CERTIFIED': 'Certified',
    'SELLER_PROFESSIONAL_PRESENTATION': 'Professional Presentation',
    'SELLER_ACTIVE': 'Active',
    'SELLER_FAST': 'Fast',
    'SELLER_ACCURATE_DESCRIPTION': 'Accurate Description',
    'SELLER_SMOOTH': 'Smooth',
    'SELLER_OUTSTANDING': 'Outstanding',
    'SELLER_CONTINUOUS': 'Continuous',
    'SELLER_SMART_PRICING': 'Smart Pricing',
    'SELLER_HIGH_RATING': 'High Rating',
    'SELLER_PROFESSIONAL': 'Professional',
    'SELLER_ELITE': 'Elite',
    'SELLER_TRUSTED': 'Trusted',
    'SELLER_COMMITTED': 'Committed',
    'SELLER_INTERNATIONAL': 'International',
    'SELLER_VIDEO_DOCUMENTED': 'Video Documented',
    'SELLER_DISPUTE_FREE': 'Dispute-Free',
    'SELLER_HIGH_VALUE': 'High Value',
    'CUSTOMER_ACTIVE': 'Active',
    'CUSTOMER_FAST': 'Fast',
    'CUSTOMER_SMART': 'Smart',
    'CUSTOMER_DECISIVE': 'Decisive',
    'CUSTOMER_DECISION_MAKER': 'Decision-Maker',
    'CUSTOMER_WISE_CHOICE': 'Wise Choice',
    'CUSTOMER_WINNER': 'Winner',
    'CUSTOMER_COMMITTED': 'Committed',
    'CUSTOMER_STRONG_COMEBACK': 'Strong Comeback',
    'CUSTOMER_GOLD_RATING': 'Gold Rating',
    'CUSTOMER_UNCONTESTED': 'Uncontested',
    'CUSTOMER_PROFESSIONAL_OBSERVER': 'Professional Observer',
    'CUSTOMER_DISTINGUISHED': 'Distinguished',
    'CUSTOMER_ADVANCED': 'Advanced',
    'CUSTOMER_ELITE': 'Elite',
    'CUSTOMER_PERFECT_TIMING': 'Perfect Timing',
    'CUSTOMER_SUCCESSFUL_SHOT': 'Successful Shot',
    'CUSTOMER_BOLD': 'Bold',
  };

  static const Map<String, String> _badgeEnglishDescriptions = {
    'FIRST_ORDER': 'Awarded for completing your first order.',
    'POINTS_STARTER':
        'Awarded when you first participate in the points program.',
    'SELLER_STARTER': 'Awarded to sellers at the beginning of their activity.',
    'WELCOME_BUYER': 'A welcome reward for every new customer.',
    'WELCOME_SELLER': 'A welcome reward for every new seller.',
    'FIRST_BIDDER': 'Awarded after your first accepted bid.',
    'LAST_MINUTE_FIGHTER':
        'A temporary badge for an accepted bid in an auction’s final five minutes.',
    'AUCTION_PURCHASE_CONFIRMED':
        'Awarded when a seller approves your auction payment request.',
    'MARKET_PURCHASE_CONFIRMED':
        'Awarded when a seller approves your market payment request.',
    'REVIEWER_BUYER': 'Awarded after your first valid rating.',
    'LOYAL_FOLLOWER': 'Awarded after you follow your first seller.',
    'FIRST_AUCTION_PUBLISHED': 'Awarded after publishing your first auction.',
    'FIRST_MARKET_ITEM_LISTED':
        'Awarded after creating your first market listing.',
    'FIRST_AUCTION_SALE_CONFIRMED':
        'Awarded after approving your first auction payment request.',
    'FIRST_MARKET_SALE_CONFIRMED':
        'Awarded after approving your first market payment request.',
    'TRUSTED_BUYER': 'Awarded to customers with ten confirmed purchases.',
    'TRUSTED_SELLER': 'Awarded to sellers with ten confirmed sales.',
    'GOLDEN_WINGS':
        'A premium badge available for purchase by any active profile.',
    'VIP_BUYER': 'An exclusive badge available for purchase by customers.',
    'PREMIUM_SELLER': 'An exclusive badge available for purchase by sellers.',
    'SELLER_CERTIFIED':
        'Identity verification and farm proof submitted and approved.',
    'SELLER_PROFESSIONAL_PRESENTATION':
        '10 listing videos filmed using the smart-frame technique.',
    'SELLER_ACTIVE': '5 successful auctions completed within 30 days.',
    'SELLER_FAST': 'Delivery completed within 48 hours for 3 purchases.',
    'SELLER_ACCURATE_DESCRIPTION':
        'A 4.8+ average rating for listing description accuracy.',
    'SELLER_SMOOTH': 'No disputes across 20 transactions.',
    'SELLER_OUTSTANDING': 'Winner of a seasonal award.',
    'SELLER_CONTINUOUS': '6 consecutive months of activity.',
    'SELLER_SMART_PRICING': 'An 80% auction sell-through rate.',
    'SELLER_HIGH_RATING': 'A 4.9+ average rating across 50+ reviews.',
    'SELLER_PROFESSIONAL': '3 years of documented experience.',
    'SELLER_ELITE': '100,000+ in total sales.',
    'SELLER_TRUSTED': 'No cancellations initiated by the seller.',
    'SELLER_COMMITTED': 'Consistent commitment to delivery deadlines.',
    'SELLER_INTERNATIONAL': 'International delivery to 5+ countries.',
    'SELLER_VIDEO_DOCUMENTED': 'All listed birds include the required video.',
    'SELLER_DISPUTE_FREE': '6 months without a complaint.',
    'SELLER_HIGH_VALUE': 'An average sale price of 5,000+.',
    'CUSTOMER_ACTIVE': '10 auction participations per month.',
    'CUSTOMER_FAST': 'Payment made within one hour of winning.',
    'CUSTOMER_SMART': 'A 30% bid win rate.',
    'CUSTOMER_DECISIVE': 'Won 5 auctions in their final moments.',
    'CUSTOMER_DECISION_MAKER': 'Won auctions with a record purchase number.',
    'CUSTOMER_WISE_CHOICE': '90% of purchases proved profitable.',
    'CUSTOMER_WINNER': 'Won 20 auctions.',
    'CUSTOMER_COMMITTED': 'No payment defaults.',
    'CUSTOMER_STRONG_COMEBACK': 'Won after 3 repeated losses.',
    'CUSTOMER_GOLD_RATING': 'A 4.9+ average rating from sellers.',
    'CUSTOMER_UNCONTESTED': '6 months without a complaint.',
    'CUSTOMER_PROFESSIONAL_OBSERVER': 'Following 50+ auctions each month.',
    'CUSTOMER_DISTINGUISHED': 'Purchased 10 rare birds.',
    'CUSTOMER_ADVANCED': '50,000+ in total purchases.',
    'CUSTOMER_ELITE': '100,000+ in total purchases.',
    'CUSTOMER_PERFECT_TIMING': 'Won an auction in its final 5 minutes.',
    'CUSTOMER_SUCCESSFUL_SHOT': 'Purchased a championship-winning bird.',
    'CUSTOMER_BOLD': 'Bid on 20 birds without winning.',
  };

  static const Map<String, String> _criteriaEnglish = {
    'total_completed_orders': 'Completed orders',
    'total_points_earned': 'Total points earned',
    'manual': 'Achievement requirements',
    'customer_profile_created': 'Create a customer profile',
    'seller_profile_created': 'Create a seller profile',
    'bid_placed': 'Place a bid',
    'auction_payment_request_approved': 'Auction payment approved',
    'market_payment_request_approved': 'Market payment approved',
    'rating_created': 'Submit a rating',
    'seller_followed': 'Follow a seller',
    'auction_published': 'Publish an auction',
    'market_item_listed': 'List a market item',
    'approved_payment_request_count': 'Confirmed purchases',
    'purchasable': 'Purchasable with points',
  };

  static const Map<String, String> _criteriaArabic = {
    'total_completed_orders': 'عدد الطلبات المكتملة',
    'total_points_earned': 'إجمالي النقاط المكتسبة',
    'manual': 'متطلبات الإنجاز',
    'customer_profile_created': 'إنشاء حساب مشتري',
    'seller_profile_created': 'إنشاء حساب بائع',
    'bid_placed': 'تقديم مزايدة',
    'auction_payment_request_approved': 'تأكيد دفع مزاد',
    'market_payment_request_approved': 'تأكيد دفع في السوق',
    'rating_created': 'تقديم تقييم',
    'seller_followed': 'متابعة بائع',
    'auction_published': 'نشر مزاد',
    'market_item_listed': 'إدراج منتج في السوق',
    'approved_payment_request_count': 'عدد عمليات الشراء المؤكدة',
    'purchasable': 'قابل للشراء بالنقاط',
  };

  static const Map<String, String> _transactionTypeEnglish = {
    'earn': 'Points earned',
    'spend': 'Points spent',
    'expire': 'Points expired',
  };

  static const Map<String, String> _transactionTypeArabic = {
    'earn': 'ربح نقاط',
    'spend': 'صرف نقاط',
    'expire': 'انتهاء صلاحية النقاط',
  };

  static const Map<String, String> _sourceEnglish = {
    'onboarding': 'Account registration',
    'lucky_wheel': 'Lucky Wheel',
    'auction_completed': 'Auction completed',
    'order_completed_amount': 'Order value reward',
    'order_completed_bonus': 'Order completion bonus',
    'auction_posted': 'Auction published',
    'rating_received': 'Rating received',
    'referral_accepted': 'Referral accepted',
    'first_bid_completed': 'First completed bid',
    'season_winner': 'Season winner',
    'cashback_points_purchase': 'Cashback conversion',
    'badge_purchased': 'Badge purchase',
    'badge_purchase_requested': 'Badge purchase request',
    'badge_purchase_refunded': 'Badge purchase refund',
    'promotion_redeemed': 'Promotion redeemed',
    'package_purchase_requested': 'Package purchase request',
    'package_purchase_refunded': 'Package purchase refund',
    'point_purchase_approved': 'Points purchased',
    'manager_adjustment': 'Administrative adjustment',
  };

  static const Map<String, String> _sourceArabic = {
    'onboarding': 'تسجيل حساب',
    'lucky_wheel': 'عجلة الحظ',
    'auction_completed': 'إتمام مزاد',
    'order_completed_amount': 'مكافأة قيمة الطلب',
    'order_completed_bonus': 'مكافأة إتمام الطلب',
    'auction_posted': 'نشر مزاد',
    'rating_received': 'تقييم مستلم',
    'referral_accepted': 'قبول إحالة',
    'first_bid_completed': 'أول مزايدة مكتملة',
    'season_winner': 'فائز بالموسم',
    'cashback_points_purchase': 'شراء نقاط بالكاش باك',
    'badge_purchased': 'شراء شارة بالنقاط',
    'badge_purchase_requested': 'طلب شراء شارة',
    'badge_purchase_refunded': 'استرداد نقاط شراء شارة',
    'promotion_redeemed': 'استبدال نقاط بعرض ترويجي',
    'package_purchase_requested': 'طلب باقة بالنقاط',
    'package_purchase_refunded': 'استرداد نقاط طلب باقة',
    'point_purchase_approved': 'شراء نقاط',
    'manager_adjustment': 'تعديل إداري',
  };

  static const Map<String, String> _transactionReasonEnglish = {
    'onboarding': 'Welcome reward',
    'lucky_wheel': 'Lucky Wheel prize',
    'auction_completed': 'Auction completion reward',
    'order_completed_amount': 'Order value reward',
    'order_completed_bonus': 'Order completion bonus',
    'auction_posted': 'Reward for publishing an auction',
    'rating_received': 'Reward for receiving a rating',
    'referral_accepted': 'Referral reward',
    'first_bid_completed': 'First successful auction purchase reward',
    'season_winner': 'Season winner reward',
    'cashback_points_purchase': 'PP Coins purchased with cashback',
    'badge_purchased': 'Badge purchased with points',
    'badge_purchase_requested': 'Badge purchase request',
    'badge_purchase_refunded': 'Refund for a rejected badge request',
    'promotion_redeemed': 'Points redeemed for a promotion',
    'package_purchase_requested': 'Package purchase request',
    'package_purchase_refunded': 'Refund for a cancelled package request',
    'point_purchase_approved': 'PP Coins purchase approved',
    'manager_adjustment': 'Administrative points adjustment',
  };

  static const Map<String, String> _transactionReasonArabic = {
    'onboarding': 'مكافأة ترحيبية',
    'lucky_wheel': 'جائزة عجلة الحظ',
    'auction_completed': 'مكافأة إتمام المزاد',
    'order_completed_amount': 'مكافأة قيمة الطلب',
    'order_completed_bonus': 'مكافأة إتمام الطلب',
    'auction_posted': 'مكافأة نشر مزاد',
    'rating_received': 'مكافأة تقييم مستلم',
    'referral_accepted': 'مكافأة إحالة',
    'first_bid_completed': 'مكافأة أول شراء ناجح عبر المزايدة',
    'season_winner': 'مكافأة الفوز بالموسم',
    'cashback_points_purchase': 'شراء عملات PP بالكاش باك',
    'badge_purchased': 'شراء شارة بالنقاط',
    'badge_purchase_requested': 'طلب شراء شارة',
    'badge_purchase_refunded': 'استرداد طلب شراء شارة',
    'promotion_redeemed': 'استبدال النقاط بعرض ترويجي',
    'package_purchase_requested': 'طلب شراء باقة',
    'package_purchase_refunded': 'استرداد طلب باقة ملغي',
    'point_purchase_approved': 'شراء عملات PP',
    'manager_adjustment': 'تعديل إداري للنقاط',
  };

  static const Map<String, String> _statusEnglish = {
    'pending': 'Pending review',
    'approved': 'Approved',
    'rejected': 'Rejected',
    'awarded': 'Awarded',
    'no_prize': 'No prize',
    'failed': 'Failed',
  };

  static const Map<String, String> _statusArabic = {
    'pending': 'قيد المراجعة',
    'approved': 'مقبول',
    'rejected': 'مرفوض',
    'awarded': 'تم الفوز',
    'no_prize': 'بدون جائزة',
    'failed': 'فشل',
  };

  static const Map<int, String> _pointPackageEnglish = {
    100: 'Starter package',
    550: 'Popular package',
    1200: 'Value package',
    2600: 'Best value',
    7000: 'Mega package',
  };

  static const Map<int, String> _pointPackageArabic = {
    100: 'باقة البداية',
    550: 'الباقة الشائعة',
    1200: 'باقة القيمة',
    2600: 'أفضل قيمة',
    7000: 'الباقة الضخمة',
  };
}
