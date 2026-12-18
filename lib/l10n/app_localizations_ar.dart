// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'PP';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get country => 'الدولة';

  @override
  String get city => 'المدينة';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get home => 'الرئيسية';

  @override
  String get auctions => 'المزادات';

  @override
  String get market => 'المتجر';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get digitalId => 'الهوية الرقمية';

  @override
  String get ringNumber => 'رقم الدبلة';

  @override
  String get breed => 'السلالة';

  @override
  String get gender => 'الجنس';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get unknownGender => 'غير محدد';

  @override
  String get hatchDate => 'تاريخ الفقس';

  @override
  String get raceResults => 'نتائج السباقات';

  @override
  String get addPhotos => 'إضافة الصور';

  @override
  String get recordVideo => 'تسجيل الفيديو';

  @override
  String get preview => 'المعاينة';

  @override
  String get publish => 'نشر';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get buyNow => 'اشتري الآن';

  @override
  String get price => 'السعر';

  @override
  String get quantity => 'الكمية';

  @override
  String get verifyOtp => 'التحقق من الرمز';

  @override
  String get resendCode => 'إعادة الإرسال';

  @override
  String get next => 'التالي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get search => 'بحث';

  @override
  String get categories => 'الفئات';

  @override
  String get products => 'المنتجات';

  @override
  String get activeAuctions => 'المزادات النشطة';

  @override
  String get sellerDashboard => 'لوحة البائع';

  @override
  String get buyerMode => 'مشترٍ';

  @override
  String get sellerMode => 'مقدم خدمة';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get back => 'تراجع';

  @override
  String get confirm => 'تأكيد';

  @override
  String get send => 'إرسال';

  @override
  String get accept => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get all => 'الكل';

  @override
  String get total => 'الإجمالي';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get change => 'تغيير';

  @override
  String get description => 'الوصف';

  @override
  String get notes => 'ملاحظات';

  @override
  String get errorOccurred => 'حدث خطأ';

  @override
  String get share => 'مشاركة';

  @override
  String get follow => 'متابعة';

  @override
  String get followed => 'متابع';

  @override
  String get unfollow => 'إلغاء المتابعة';

  @override
  String unfollowConfirmTitle(String name) {
    return 'إلغاء متابعة $name؟';
  }

  @override
  String get unfollowConfirmBody =>
      'لن تتمكن من إرسال رسائل لهذا البائع بعد إلغاء المتابعة، ولن تظهر مزاداته في قائمة متابعاتك.';

  @override
  String get newAuction => 'مزاد جديد';

  @override
  String get myAuctions => 'مزاداتي';

  @override
  String get endingSoon => 'ينتهي قريباً';

  @override
  String get searchAuctionHint => 'ابحث عن مزاد...';

  @override
  String get noAuctions => 'لا توجد مزادات';

  @override
  String get auctionCreatedSuccess => 'تم إنشاء المزاد بنجاح';

  @override
  String get addBirdLabel => 'إضافة طائر';

  @override
  String get noBirdsAdded => 'لم تتم إضافة طيور بعد';

  @override
  String get addBirdBtn => '+ إضافة طائر';

  @override
  String birdNumber(Object number) {
    return 'طير #$number';
  }

  @override
  String get pairedBird => 'الطائر المزاوج';

  @override
  String get addPairedBird => '+ أضف طائراً مزاوجاً';

  @override
  String get startingPriceField => 'سعر البدء *';

  @override
  String get startTimeField => 'وقت البدء *';

  @override
  String get endTimeField => 'وقت الانتهاء *';

  @override
  String get chooseCoverImage => 'اختر صورة غلاف للمزاد';

  @override
  String get cancelAuctionTitle => 'إلغاء المزاد';

  @override
  String get cancelAuctionConfirm =>
      'هل أنت متأكد من إلغاء هذا المزاد؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get auctionCancelledSuccess => 'تم إلغاء المزاد';

  @override
  String get auctionUpdatedSuccess => 'تم تحديث المزاد بنجاح';

  @override
  String get editAuction => 'تعديل المزاد';

  @override
  String get reactivateAuction => 'إعادة تفعيل المزاد';

  @override
  String get reactivateAuctionHint =>
      'حدد وقت بدء ونهاية جديدين في المستقبل لإعادة نشر هذا المزاد.';

  @override
  String get auctionReactivatedSuccess => 'تم إعادة تفعيل المزاد بنجاح';

  @override
  String get auctionDescriptionLabel => 'وصف المزاد';

  @override
  String get startingPriceLabel => 'سعر البداية';

  @override
  String get currentPrice => 'السعر الحالي';

  @override
  String get silentAuctionBadge => 'مزاد صامت';

  @override
  String get silentPriceHiddenLabel => 'السعر مخفي';

  @override
  String get yourOfferLabel => 'عرضك';

  @override
  String get silentBidsHiddenMessage =>
      'العروض سرية في هذا المزاد الصامت — سيتم إعلان الفائز عند انتهاء المزاد.';

  @override
  String get silentEqualBidRule =>
      'تُقبل العروض المتساوية، لكن يفوز العرض المتساوي الأسبق. أدخل أعلى عرض حقيقي لديك.';

  @override
  String get silentNoOfferYetMessage => 'لم تقدم عرضاً بعد على هذا العنصر.';

  @override
  String get silentAuctionToggleLabel => 'مزاد صامت';

  @override
  String get silentAuctionToggleDesc =>
      'لا يرى المزايدون السعر الحالي أو عروض الآخرين — يُعلن الفائز فقط عند انتهاء المزاد.';

  @override
  String get silentReservePriceField => 'السعر الاحتياطي السري (اختياري)';

  @override
  String get silentReservePriceTooLowError =>
      'يجب أن يكون السعر الاحتياطي أكبر من أو يساوي سعر البداية';

  @override
  String get raffleToggleLabel => 'السحب الإلكتروني بعد المزاد';

  @override
  String get raffleBadge => 'سحب إلكتروني';

  @override
  String get raffleToggleDesc =>
      'سحب عشوائي بين كل من زايد على المزاد — تُمنح الجائزة فور انتهاء المزاد.';

  @override
  String get rafflePrizeTypeLabel => 'نوع الجائزة';

  @override
  String get rafflePrizeDiscountNextAuction =>
      'خصم 10% على مشتريات يقدمها التطبيق فقط';

  @override
  String get rafflePrizeDiscountGiftNote => 'وهذه هدية من التطبيق لمتابعينك 🎀';

  @override
  String get rafflePrizeCashbackLastWin => 'استرجاع 10% من آخر مزاد فاز به';

  @override
  String get rafflePrizeTypeRequiredError =>
      'الرجاء اختيار نوع الجائزة عند تفعيل السحب الإلكتروني';

  @override
  String get freeAuctionCreditOptionLabel => 'مزاد مجاني';

  @override
  String get freeAuctionCreditOptionDesc =>
      'جائزة من عجلة الحظ — بدون خصم من أي باقة';

  @override
  String get prizeUsageFreeAuction =>
      'يمكنك إنشاء مزاد واحد مجانًا بدون خصم من باقتك.';

  @override
  String get useMyDiscountLabel => 'استخدام خصم من عروضي';

  @override
  String get noDiscountOptionLabel => 'بدون خصم';

  @override
  String get discountGrantsPersonalHint =>
      'هذه مكافآت شخصية خاصة بحسابك (من عجلة الحظ أو السحوبات أو الجوائز)، وليست خصمًا حدده البائع لهذا العنصر. تُستخدم فقط على: الساعة الإلكترونية - الباقات والاشتراكات. لا يمكن استخدامها في السوق أو المزادات أو أي عملية شراء أخرى. كل مكافأة تُستخدم لمرة واحدة فقط.';

  @override
  String discountOfferValueOff(String value) {
    return 'خصم $value';
  }

  @override
  String get raffleWonTitle => '🎉 فزت بالسحب الإلكتروني!';

  @override
  String get raffleResultTitle => 'نتيجة السحب الإلكتروني';

  @override
  String get raffleWinnerLabel => 'الفائز';

  @override
  String get raffleYouWon => 'أنت الفائز بهذا السحب 🎉';

  @override
  String get raffleBetterLuck =>
      'لقد دخلت السحب العشوائي — حظ أوفر في المرة القادمة!';

  @override
  String get discountNonStackableNote =>
      'غير قابل للتجميع مع خصومات أخرى — خصم واحد فقط لكل عملية شراء، ويُستخدم كل خصم بشكل مستقل على منتجات التطبيق.';

  @override
  String get details => 'التفاصيل';

  @override
  String get auctionDetails => 'تفاصيل المزاد';

  @override
  String get sendPaymentRequestBtn => 'إرسال طلب دفع';

  @override
  String get sendPaymentRequestTitle => 'إرسال طلب دفع';

  @override
  String amountLabel(String amount) {
    return 'المبلغ: $amount ج.م';
  }

  @override
  String get bidSuccessful => 'تمت المزايدة بنجاح';

  @override
  String get bidNowBtn => 'زايد الآن';

  @override
  String get placeBidTitle => 'تقديم مزايدة';

  @override
  String get bidCount => 'عدد المزايدات';

  @override
  String get limitedOffer => 'عرض محدود';

  @override
  String get limitedOfferRareOpportunity => 'عرض محدود - فرصة نادرة';

  @override
  String get ownTodaysChampionWinTomorrow =>
      'اقتني بطل اليوم - حقق انتصارات الغد';

  @override
  String get tapToWatchVideo => 'اضغط لعرض الفيديو';

  @override
  String get officialAnnouncement => 'إعلان رسمي';

  @override
  String get noCommentsYet => 'لا توجد تعليقات بعد';

  @override
  String get chatDisabled => 'الشات غير مفعل حالياً';

  @override
  String get breeder => 'المربي';

  @override
  String get interestedInquiries => 'استفسارات المهتمين';

  @override
  String get beFirstToInquire => 'كن أول من يستفسر!';

  @override
  String get specialPrice => 'السعر الخاص';

  @override
  String get freeDelivery => 'توصيل مجاني لجميع المحافظات 🚚';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام متاح 💳';

  @override
  String get buyerReviews => 'تجارب المشترين';

  @override
  String get sponsored => 'برعاية';

  @override
  String get presentedBy => 'مقدم من';

  @override
  String get mySponsors => 'رعاتي';

  @override
  String get mySponsorsLoadError => 'تعذر تحميل الرعاة';

  @override
  String get noSponsorsYet => 'لا يوجد رعاة متاحون لك حاليًا';

  @override
  String get show => 'إظهار';

  @override
  String get hide => 'إخفاء';

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get deselectAll => 'إلغاء تحديد الكل';

  @override
  String get deleteBirdTitle => 'حذف الطائر';

  @override
  String get deleteBirdConfirm =>
      'هل أنت متأكد من حذف هذا الطائر؟ لا يمكن التراجع.';

  @override
  String get birdDeletedSuccess => 'تم حذف الطائر بنجاح';

  @override
  String get addedToCart => 'تمت الإضافة إلى السلة';

  @override
  String get noteForSellerLabel => 'ملاحظة للبائع (اختياري)';

  @override
  String get pleaseEnterAuctionTitle => 'يرجى إدخال عنوان المزاد';

  @override
  String get pleaseSelectStartTime => 'يرجى تحديد وقت البدء';

  @override
  String get startTimeMustBeFuture => 'وقت البدء يجب أن يكون في المستقبل';

  @override
  String get pleaseSelectEndTime => 'يرجى تحديد وقت الانتهاء';

  @override
  String get endTimeAfterStartTime => 'وقت الانتهاء يجب أن يكون بعد وقت البدء';

  @override
  String get pleaseEnterValidMinBid => 'يرجى إدخال حد أدنى صحيح للمزايدة';

  @override
  String get pleaseAddAtLeastOneBird => 'يرجى إضافة طائر واحد على الأقل';

  @override
  String get pleaseSelectAtLeastOnePaymentMethod =>
      'يرجى اختيار طريقة دفع واحدة على الأقل';

  @override
  String get disableChat => 'تعطيل الشات';

  @override
  String get enableChat => 'تفعيل الشات';

  @override
  String get auctionChatTooltip => 'شات المزاد';

  @override
  String get sellerBlockedSuccess => 'تم حظر هذا البائع';

  @override
  String get sellerUnblockedSuccess => 'تم إلغاء الحظر';

  @override
  String get mustFollowFirst => 'يجب متابعة البائع أولاً للتواصل معه';

  @override
  String get notifyWhenAvailable => 'أخبرني عند النزول';

  @override
  String get expectedPrice => 'السعر المتوقع';

  @override
  String get myConversations => 'محادثاتي';

  @override
  String get switchProfile => 'تبديل الملف الشخصي';

  @override
  String get myPackage => 'باقتي';

  @override
  String get myBadges => 'أوسمتي';

  @override
  String get customerOrders => 'طلبات العملاء';

  @override
  String get paymentRequests => 'طلبات الدفع';

  @override
  String get shoppingCart => 'سلة الشراء';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get language => 'اللغة';

  @override
  String get myPrizes => 'جوائزي';

  @override
  String get challenges => 'التحديات';

  @override
  String get accountVerification => 'توثيق الحساب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get ownershipRecord => 'سجل الملكية';

  @override
  String get ownershipRecordDesc => 'نظام محمي وغير قابل للتلاعب';

  @override
  String get rewardsProgram => 'برنامج المكافآت';

  @override
  String get inviteFriendsEarn => 'ادعُ أصدقاءك واكسب';

  @override
  String get inviteCode => 'كود الدعوة';

  @override
  String get whatsapp => 'واتساب';

  @override
  String get notifyMe => 'أخبرني';

  @override
  String get pointsRedemptionComingSoon =>
      'قريباً — ميزة الاستبدال قيد التطوير';

  @override
  String get browseMarket => 'تصفّح السوق';

  @override
  String get searchActiveAuctionsHint => 'ابحث بالحلقة أو السلالة أو الوصف...';

  @override
  String get cartTitle => 'عربة التسوق';

  @override
  String get clearCartBtn => 'إفراغ';

  @override
  String get productCount => 'عدد المنتجات';

  @override
  String get customerPhone => 'رقم هاتف العميل';

  @override
  String get checkoutError => 'حدث خطأ أثناء إتمام الطلب';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get noOrdersCurrently => 'لا توجد طلبات حالياً';

  @override
  String get sendingPaymentRequest => 'جاري إرسال طلب الدفع…';

  @override
  String get activityLogTitle => 'سجل النشاط';

  @override
  String get noActivityYet => 'لا يوجد نشاط حتى الآن';

  @override
  String get profileDeletedSuccess => 'تم حذف الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get conversationsTitle => 'المحادثات';

  @override
  String get messageInputHint => 'اكتب رسالتك...';

  @override
  String get notificationUpdateError => 'تعذر تحديث حالة الإشعار';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get marketSearchHint => 'ابحث عن فئة أو منتج...';

  @override
  String get productSearchHint => 'ابحث في المنتجات...';

  @override
  String get badgesTitle => 'الأوسمة';

  @override
  String get myAwards => 'جوائزي';

  @override
  String get luckyWheelTitle => 'عجلة الحظ';

  @override
  String get availablePrizes => 'الجوائز المتاحة';

  @override
  String get myPerks => 'امتيازاتي';

  @override
  String get noPerksAvailable => 'لا امتيازات متاحة حالياً';

  @override
  String get spinWheelForPerks => 'أدر عجلة الحظ للحصول على امتيازات';

  @override
  String get auctionIdHint => 'أدخل ID المزاد';

  @override
  String get messageIdHint => 'أدخل ID الرسالة';

  @override
  String get auctionIdLabel => 'رقم المزاد';

  @override
  String get messageIdLabel => 'رقم الرسالة';

  @override
  String activatePerks(String name) {
    return 'تفعيل $name';
  }

  @override
  String get pinMessage => 'تثبيت رسالة';

  @override
  String get pinMessageDesc => 'أدخل رقم الرسالة التي تريد تثبيتها لمدة دقيقة';

  @override
  String get pin => 'تثبيت';

  @override
  String get viewMyPerks => 'عرض امتيازاتي واستخدامها';

  @override
  String get paymentRequestSentSuccess => 'تم إرسال طلب الدفع بنجاح';

  @override
  String get noPaymentRequests => 'لا توجد طلبات دفع حتى الآن';

  @override
  String get operationSuccessful => 'تمت العملية بنجاح';

  @override
  String get saveNote => 'حفظ الملاحظة';

  @override
  String get imageUploadError => 'فشل رفع الصورة، حاول مجدداً';

  @override
  String get paymentProofSentSuccess => 'تم إرسال إثبات الدفع بنجاح';

  @override
  String get paymentProcessStepsTitle => 'الخطوات التالية';

  @override
  String get paymentProcessStep1 => 'يراجع البائع إثبات الدفع الذي أرسلته';

  @override
  String get paymentProcessStep2 => 'ستصلك رسالة فور الموافقة أو الرفض';

  @override
  String get paymentProcessStep3 =>
      'بعد الموافقة، تواصل مع البائع عبر الدردشة لتنسيق الاستلام أو الشحن';

  @override
  String get paymentSupportTitle => 'هل تحتاج مساعدة في إكمال الدفع؟';

  @override
  String get paymentSupportDescription =>
      'إذا تأخرت مراجعة الإثبات أو واجهتك مشكلة في إكمال الصفقة، تواصل مع فريق الدعم وسيتم إرسال رقم طلب الدفع تلقائياً.';

  @override
  String get contactSupportAboutPayment => 'تواصل مع الدعم بخصوص الطلب';

  @override
  String paymentSupportPrefill(int requestId) {
    return 'أحتاج مساعدة بخصوص طلب الدفع رقم #$requestId.';
  }

  @override
  String get approvePaymentBtn => 'قبول الدفع';

  @override
  String get orderAndProofSentSuccess =>
      'تم إرسال إثبات الدفع • بانتظار موافقة البائع';

  @override
  String get addImageBtn => 'إضافة صورة';

  @override
  String get sendProofBtn => 'إرسال الإثبات';

  @override
  String get rejectionNoteLabel => 'ملاحظة الرفض (اختياري)';

  @override
  String get rejectionNoteHint => 'سبب الرفض إن وجد…';

  @override
  String get noteForBuyerLabel => 'ملاحظتك للبائع';

  @override
  String get noteForBuyerHint => 'أضف أي تعليق أو توضيح…';

  @override
  String get complaintValidation => 'أدخل عنوان الشكوى ووصفها';

  @override
  String get complaintSubmittedSuccess => 'تم تقديم الشكوى بنجاح';

  @override
  String get afterSaleComplaint => 'ما بعد البيع';

  @override
  String get rejectedPaymentComplaint => 'دفع مرفوض';

  @override
  String get otherComplaint => 'أخرى';

  @override
  String get complaintCancelledSuccess => 'تم إلغاء الشكوى';

  @override
  String get cancelComplaintTitle => 'إلغاء الشكوى';

  @override
  String get cancelComplaintConfirm => 'هل تريد إلغاء هذه الشكوى؟';

  @override
  String get complaintTitleLabel => 'عنوان الشكوى';

  @override
  String get complaintTypeLabel => 'نوع الشكوى';

  @override
  String get complaintDescLabel => 'وصف المشكلة';

  @override
  String get complaintDescHint => 'اشرح ما حدث بوضوح...';

  @override
  String get enterRingNumber => 'أدخل رقم الدبلة';

  @override
  String get reviewSuccess => 'تمت المراجعة بنجاح';

  @override
  String get pedigreeRingLabel => 'رقم حلقة الطائر';

  @override
  String get pedigreeRingHint => 'مثال: EG-2024-12345';

  @override
  String get pedigreeDescHint => 'وصف إضافي من شهادة النسب';

  @override
  String get pdfFile => 'ملف PDF';

  @override
  String get ratingSubmittedSuccess => 'تم الإرسال بنجاح';

  @override
  String get rateDealTitle => 'قيّم الصفقة';

  @override
  String get dealCompletedRateHint => 'الصفقة اكتملت ✅ شاركنا رأيك في تجربتك';

  @override
  String get ratingLabel => 'تقييم';

  @override
  String get commentLabel => 'تعليق';

  @override
  String get submitRatingBtn => 'إرسال التقييم';

  @override
  String get submitCommentBtn => 'إرسال التعليق';

  @override
  String get addCommentHint => 'أضف تعليقاً (اختياري)';

  @override
  String get writeYourComment => 'اكتب تعليقك هنا...';

  @override
  String get rateProductTitle => 'قيّم المنتج';

  @override
  String get rateSellerTitle => 'قيّم البائع';

  @override
  String get rateBuyerTitle => 'قيّم المشتري';

  @override
  String get commentOnProductTitle => 'أضف تعليقاً على المنتج';

  @override
  String get commentOnSellerTitle => 'أضف تعليقاً على البائع';

  @override
  String get commentOnBuyerTitle => 'أضف تعليقاً على المشتري';

  @override
  String get rateBuyerDealHint =>
      'الصفقة اكتملت ✅ هذا التقييم للمشتري نفسه وليس لمنتجك';

  @override
  String get rateSellerDealHint => 'الصفقة اكتملت ✅ هذا التقييم للبائع نفسه';

  @override
  String ratedBuyerName(String name) {
    return 'المشتري: $name';
  }

  @override
  String ratedSellerName(String name) {
    return 'البائع: $name';
  }

  @override
  String get buyerPastRatings => 'تقييمات هذا المشتري';

  @override
  String get sellerPastRatings => 'تقييمات هذا البائع';

  @override
  String get myProductsRatingsTitle => 'تقييمات منتجاتي';

  @override
  String get myRatingsTitle => 'تقييماتي';

  @override
  String get receivedRatingTitle => 'التقييم المستلم';

  @override
  String ratingOnProduct(String title) {
    return 'على: $title';
  }

  @override
  String get invalidQrCode => 'رمز QR غير صالح — لا ينتمي لطائر في PP';

  @override
  String get pigeonFormValidation =>
      'يرجى إدخال رقم الدبلة والسلالة والإنجازات';

  @override
  String get birdDataUpdated => 'تم تعديل بيانات الطائر بنجاح';

  @override
  String get capturePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get uploadPedigreeDocument => 'رفع شهادة نسب';

  @override
  String get pedigreeScanAi => 'مسح النسب الذكي';

  @override
  String get uploadingLabel => 'جارٍ الرفع...';

  @override
  String requiredField(Object label) {
    return 'إلزامي';
  }

  @override
  String get noPhotos => 'لا توجد صور';

  @override
  String get printFeatureComingSoon => 'سيتم إضافة الطباعة قريباً';

  @override
  String get printBtn => 'طباعة';

  @override
  String get shareFeatureComingSoon => 'سيتم إضافة المشاركة قريباً';

  @override
  String get birdDescBriefHint => 'اكتب وصفاً مختصراً للطير';

  @override
  String get birdPublishedInMarket => 'تم نشر الطير في السوق بنجاح';

  @override
  String get birdListedInMarket => 'الطير منشور في السوق';

  @override
  String get publishPigeon => 'نشر الحمامة';

  @override
  String get publishLinkComingSoon => 'سيتم ربط النشر في الخطوة القادمة';

  @override
  String get viewPedigreeCertificate => 'عرض شهادة النسب';

  @override
  String get processingLabel => 'تسجيل...';

  @override
  String get reprocessBtn => 'إعادة المعالجة';

  @override
  String get otpNewCodeSent => 'تم إرسال رمز جديد';

  @override
  String get automatic => 'تلقائي';

  @override
  String get useBtn => 'استخدام';

  @override
  String get later => 'لاحقاً';

  @override
  String get auctionTitleLabel => 'عنوان المزاد';

  @override
  String get auctionTitleRequired => 'العنوان مطلوب';

  @override
  String get auctionTitleHint => 'أدخل عنوان المزاد';

  @override
  String get auctionDescHint => 'أدخل وصف المزاد';

  @override
  String get tagsLabel => 'الوسوم (Tags)';

  @override
  String get tagsHint => 'مثال: حمام, سباق, نادر';

  @override
  String get auctionEditNote =>
      'يمكن تعديل العنوان والوصف والوسوم ووقتي البدء والنهاية، ولا يمكن تعديل الأسعار أو الطيور بعد إنشاء المزاد.';

  @override
  String get auctionEditTeamOnlyNote =>
      'يمكنك تعديل هذا المزاد أو حذفه فقط قبل بدء موعده. بعد بدء المزاد، أي تعديل يتم من خلال فريق الدعم فقط.';

  @override
  String get auctionLockedAfterStartNote =>
      'هذا المزاد بدأ بالفعل — التعديل والحذف متاحان فقط من خلال فريق الدعم.';

  @override
  String get sellerChangesLockedTitle => 'تواصل مع الدعم لإجراء التعديلات';

  @override
  String get marketBirdLockedAfterListingNote =>
      'هذا الطائر معروض في السوق — الحذف متاح فقط من خلال فريق الدعم. يمكنك تعديل بياناته وإرسال التعديل للإدارة للمراجعة.';

  @override
  String get deleteAuctionTitle => 'حذف المزاد';

  @override
  String get deleteAuctionConfirm =>
      'هل أنت متأكد من حذف هذا المزاد؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get auctionDeletedSuccess => 'تم حذف المزاد';

  @override
  String get myAuctionBirds => 'طيور المزاد الخاصة بي';

  @override
  String get editBirdLabel => 'تعديل الطائر';

  @override
  String get noAuctionBirdsYet => 'لم تقم بإضافة أي طيور مزاد بعد';

  @override
  String get birdUpdatedSuccess => 'تم تحديث بيانات الطائر';

  @override
  String get birdLockedAfterAuctionStartNote =>
      'هذا الطائر مدرج في مزاد بدأ بالفعل — التعديل والحذف متاحان فقط من خلال فريق الدعم.';

  @override
  String get myBids => 'مزايداتي';

  @override
  String get noBidsYet => 'لا توجد مزايدات بعد';

  @override
  String get winningBid => 'مزايدة فائزة';

  @override
  String bidderChampionName(Object arg0) {
    return 'البطل $arg0';
  }

  @override
  String get bidders => 'المزايدون';

  @override
  String get unknown => 'مجهول';

  @override
  String get myCurrentBidLabel => 'مزايدتك الحالية';

  @override
  String get myPreviousBidsLabel => 'مزايداتك السابقة';

  @override
  String get highestBid => 'أعلى مزايدة';

  @override
  String get now => 'الآن';

  @override
  String get youLabel => 'أنت';

  @override
  String minutesAgo(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String hoursAgo(int hours) {
    return 'منذ $hours ساعة';
  }

  @override
  String daysAgo(int days) {
    return 'منذ $days يوم';
  }

  @override
  String get managePedigreeCertificate => 'إدارة شهادة النسب';

  @override
  String get verifiedPedigree => 'نسب موثقة';

  @override
  String get healthGuarantee => 'ضمان صحي';

  @override
  String get racesAndResults => 'النتائج والسباقات';

  @override
  String get races => 'السباقات';

  @override
  String get searchResults => 'بحث النتائج';

  @override
  String get racesSearchHint => 'بحث في السباقات...';

  @override
  String get noRacesYet => 'لا توجد سباقات بعد';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noMatchingResults => 'لا توجد نتائج مطابقة';

  @override
  String get season => 'الموسم';

  @override
  String get station => 'المحطة';

  @override
  String get applyFilter => 'تطبيق الفلتر';

  @override
  String get clear => 'مسح';

  @override
  String get raceSearchHint => 'رقم الدبلة أو اسم المتسابق...';

  @override
  String get raceSearchDesc => 'ابحث برقم حلقة الحمام أو اسم المتسابق';

  @override
  String get bird => 'طائر';

  @override
  String get racer => 'متسابق';

  @override
  String ringLabel(String ring) {
    return 'حلقة: $ring';
  }

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get clubRaces => 'سباقات الأندية';

  @override
  String get olrRaces => 'سباقات O.L.R';

  @override
  String get rankLabel => 'المركز';

  @override
  String get clubNameLabel => 'اسم النادي';

  @override
  String get competitorNameLabel => 'اسم المتسابق';

  @override
  String get birdRingLabel => 'رقم الطير';

  @override
  String get pointNameLabel => 'اسم النقطة';

  @override
  String get hobbyistNameLabel => 'اسم الهاوي';

  @override
  String get filterSearchPrompt => 'اختر الفلاتر واضغط بحث لعرض النتائج';

  @override
  String get requiredFieldsError =>
      'يرجى ملء الحقول الإلزامية: الدولة والنادي والسيزون';

  @override
  String get clearData => 'مسح البيانات';

  @override
  String get chooseSeason => 'اختر السيزون';

  @override
  String get speedUnit => 'م/د';

  @override
  String get distanceKmUnit => 'كم';

  @override
  String get racePointsLabel => 'النقاط';

  @override
  String get totalBirdsLabel => 'إجمالي عدد الطيور';

  @override
  String get resultLine1Label => 'النتيجة 1';

  @override
  String get resultLine2Label => 'النتيجة 2';

  @override
  String get baskLabel => 'Bask';

  @override
  String get seasonLabel => 'السيزون';

  @override
  String get arrivalDateTimeLabel => 'تاريخ ووقت الوصول';

  @override
  String get timeDifferenceLabel => 'فرق التوقيت';

  @override
  String get olrStationNameLabel => 'اسم المحطة';

  @override
  String get olrSeasonLabel => 'السيزون';

  @override
  String get returningBirdsCountLabel => 'عدد الطيور العائدة';

  @override
  String get participatingBirdsCountLabel => 'الطيور المشاركة';

  @override
  String get uploadSizeHint => 'PNG, JPG حتى 10MB';

  @override
  String get serviceProviderSubtitle => 'للشركات والموردين';

  @override
  String get mustAgreeToTerms => 'يجب الموافقة على الشروط والأحكام';

  @override
  String get registerSuccess => 'تم إنشاء الحساب بنجاح';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameHint => 'أدخل اسم المستخدم (بدون مسافات)';

  @override
  String get usernameHelper =>
      'من 3 إلى 150 حرفًا، ويُسمح فقط بالحروف والأرقام والرموز: . @ + - _';

  @override
  String get passwordHint => '8 أحرف على الأقل، أرقام وحروف';

  @override
  String get passwordHelper =>
      '• 8 أحرف على الأقل\n• ليست أرقامًا فقط\n• غير مطابقة لاسم المستخدم';

  @override
  String get confirmPasswordHint => 'أعد كتابة كلمة المرور للتأكيد';

  @override
  String get confirmPasswordHelper => 'يجب أن تتطابق مع كلمة المرور أعلاه';

  @override
  String get personalAccount => 'حساب شخصي';

  @override
  String get personalAccountSub => 'للمربين والمشترين';

  @override
  String get personalAccountLoftManagerNote =>
      '(برنامج Loft Manager يتطلب اشتراك)';

  @override
  String get phoneHint => 'مثال: +201xxxxxxxxx أو +966xxxxxxxxx';

  @override
  String get phoneHelper => 'يجب إدخال رمز الدولة (+) بدون صفر في البداية';

  @override
  String get signupPhoneHint => 'مثال: 5xxxxxxxx (بدون صفر في البداية)';

  @override
  String get signupPhoneHelper => 'اضغط على العلم لاختيار رمز الدولة';

  @override
  String get phoneCountryMismatchError =>
      'رمز الدولة في رقم الهاتف يجب أن يطابق الدولة المختارة';

  @override
  String get age => 'العمر';

  @override
  String get location => 'الموقع';

  @override
  String get flyingSpeed => 'السرعة';

  @override
  String get kmPerHour => 'كم/س';

  @override
  String get stamina => 'التحمل';

  @override
  String get achievements => 'الإنجازات';

  @override
  String get staminaExcellent => 'ممتاز';

  @override
  String get staminaVeryGood => 'جيد جداً';

  @override
  String get staminaGood => 'جيد';

  @override
  String get genderYoung => 'صغير';

  @override
  String get genderUnspecified => 'غير محدد';

  @override
  String get auctionEnded => 'انتهى';

  @override
  String priceEgpFormat(String amount) {
    return 'ج.م $amount';
  }

  @override
  String get unspecified => 'غير محدد';

  @override
  String get lessThanAYear => 'أقل من سنة';

  @override
  String get notAvailable => 'غير متاح';

  @override
  String get noDescription => 'لا يوجد وصف.';

  @override
  String get pigeonDetails => 'تفاصيل الحمام';

  @override
  String savingsAmount(String amount) {
    return 'توفير $amount ج.م';
  }

  @override
  String switchedToLoft(String name) {
    return 'تم التبديل إلى $name';
  }

  @override
  String discountPercent(Object percent) {
    return 'خصم $percent%';
  }

  @override
  String liveViewersCount(Object count) {
    return '$count شخص يشاهدون الآن';
  }

  @override
  String todayRequestsCount(Object count) {
    return '$count طلب اليوم';
  }

  @override
  String get thisBirdIsYours => 'هذا الطائر ملكك';

  @override
  String get thisProductIsYours => 'هذا المنتج ملكك';

  @override
  String get sellerHasNoPaymentMethod => 'لم يقم البائع بتحديد طريقة دفع بعد';

  @override
  String get buyNowLimitedOffer => '🛒 اشتري الآن - عرض لفترة محدودة!';

  @override
  String get dnaRegistered => 'DNA مسجل';

  @override
  String get birdPhoto => 'صورة الطير';

  @override
  String get birdWing => 'الجناح';

  @override
  String get birdEye => 'العين';

  @override
  String get ringNumberThumbnail => 'رقم الدبلة';

  @override
  String photoNumber(int number) {
    return 'صورة $number';
  }

  @override
  String get birdVideo => 'فيديو الطير';

  @override
  String get zeroViews => '0 مشاهدة';

  @override
  String get noReviewsYet => 'لا توجد تقييمات بعد';

  @override
  String viewAllReviews(int count) {
    return 'عرض جميع التقييمات ($count)';
  }

  @override
  String get emptyCartTitle => 'عربتك فارغة';

  @override
  String get emptyCartSubtitle => 'تصفّح السوق وأضف منتجات إلى عربتك';

  @override
  String get completeOrder => 'إتمام الطلب';

  @override
  String get paymentProofSheetTitle => 'إثبات الدفع';

  @override
  String get paymentProofSheetSubtitle =>
      'يرجى إرفاق صورة إثبات الدفع قبل إتمام الطلب';

  @override
  String get attachProofBtn => 'إرفاق إثبات الدفع';

  @override
  String get changeProofBtn => 'تغيير الملف';

  @override
  String get proofRequired => 'يجب إرفاق إثبات الدفع للمتابعة';

  @override
  String get proofAttached => 'تم إرفاق إثبات الدفع';

  @override
  String get confirmAndCheckout => 'تأكيد وإتمام الطلب';

  @override
  String get placeOrderBtn => 'إرسال الطلب';

  @override
  String get submitProofBtn => 'إرسال إثبات الدفع';

  @override
  String get proofSubmittedForSeller => 'تم إرسال إثبات الدفع';

  @override
  String get uploadProofPerSellerHint =>
      'ارفع إثبات الدفع لكل بائع على حدة بالأسفل';

  @override
  String get birdsInThisAuction => 'الطيور في هذا المزاد';

  @override
  String daysRemaining(int count) {
    return '$count يوم متبقي';
  }

  @override
  String hoursRemaining(int count) {
    return '$count ساعة متبقية';
  }

  @override
  String minutesRemaining(int count) {
    return '$count دقيقة متبقية';
  }

  @override
  String auctionStartsInDays(int count) {
    return 'يبدأ خلال $count يوم';
  }

  @override
  String auctionStartsInHours(int count) {
    return 'يبدأ خلال $count ساعة';
  }

  @override
  String auctionStartsInMinutes(int count) {
    return 'يبدأ خلال $count دقيقة';
  }

  @override
  String get auctionStartsInMoments => 'يبدأ خلال لحظات';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusEnded => 'منتهي';

  @override
  String get statusUpcoming => 'قادم';

  @override
  String get statusSold => 'مُباع';

  @override
  String get statusUnsold => 'غير مُباع';

  @override
  String get statusReservedItem => 'محجوز';

  @override
  String get statusAwaitingDeposit => 'بانتظار العربون';

  @override
  String get finishedAuctions => 'المزادات المنتهية';

  @override
  String winnerLabel(Object arg0) {
    return 'الفائز: $arg0';
  }

  @override
  String get noWinner => 'بدون فائز';

  @override
  String get finalPriceLabel => 'السعر النهائي';

  @override
  String get priceInYourCurrency => 'السعر التقريبي بعملتك';

  @override
  String get auctionItemsAndWinners => 'عناصر المزاد والفائزون';

  @override
  String endedOnDate(Object arg0) {
    return 'انتهى في $arg0';
  }

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusClosed => 'مغلق';

  @override
  String get auctionTypeSingle => 'طائر واحد';

  @override
  String get auctionTypeMulti => 'متعدد الطيور';

  @override
  String get auctionTypePair => 'زوج (ذكر وأنثى)';

  @override
  String get auctionTypeBreeding => 'زوج تربية';

  @override
  String get auctionTypeRacing => 'مجموعة سباق';

  @override
  String minBidLabel(String amount) {
    return 'حد أدنى: $amount';
  }

  @override
  String birdCount(int count) {
    return '$count طائر';
  }

  @override
  String bidCountLabel(int count) {
    return '$count مزايدة';
  }

  @override
  String get byProceedingYouAgree => 'بالمتابعة، أنت توافق على ';

  @override
  String get andConnector => ' و';

  @override
  String auctionBidAmountEgp(String amount) {
    return '$amount ج.م';
  }

  @override
  String get viewAllReviewsText => 'عرض جميع التقييمات';

  @override
  String get blockSeller => 'حظر البائع';

  @override
  String get unblockSeller => 'إلغاء الحظر';

  @override
  String get followingNow => 'تتابع الآن';

  @override
  String get contactSeller => 'تواصل مع البائع';

  @override
  String get followSellerToContact => 'تابع هذا البائع للتواصل معه';

  @override
  String get aboutBreeder => 'نبذة عن المربي';

  @override
  String get noAdditionalInfo => 'لا توجد معلومات إضافية';

  @override
  String get breederAuctions => 'مزادات المربي';

  @override
  String get reviews => 'التقييمات';

  @override
  String get averageRating => 'متوسط التقييم';

  @override
  String get activeAuction => 'مزاد نشط';

  @override
  String get outOfFive => 'من 5';

  @override
  String get whatDoYouWantToAdd => 'ماذا تريد أن تضيف؟';

  @override
  String get addAuctionBirds => 'إضافة طيور للمزاد';

  @override
  String get startAuctionForBirds => 'ابدأ مزاد على حمامك الزاجل';

  @override
  String get addFixedPriceBirds => 'إضافة طيور بسعر ثابت';

  @override
  String get directSaleFixedPrice => 'بيع مباشر بسعر محدد مسبقاً';

  @override
  String get addProducts => 'إضافة منتجات';

  @override
  String get productsSubtitle => 'أدوية، مكملات، مستلزمات وأكثر';

  @override
  String get manageSubscriptions => 'إدارة اشتراكاتي';

  @override
  String get subscribeToCreateAuctions =>
      'اشترك في باقة لتتمكن من إنشاء المزادات';

  @override
  String get dataLoadError => 'حدث خطأ في تحميل البيانات';

  @override
  String get discoverAuctionsAndBreeders => 'اكتشف أحدث المزادات والمربين';

  @override
  String get bestSeller => 'الأكثر مبيعاً';

  @override
  String get browseProducts => 'تصفح المنتجات';

  @override
  String get free => 'مجاني';

  @override
  String get homeDelivery => 'توصيل للمنزل';

  @override
  String get availableProduct => 'منتج متاح';

  @override
  String get allProductsHighQuality => 'جميع المنتجات عالية الجودة';

  @override
  String get certifiedOriginalProducts => 'منتجات أصلية معتمدة لصحة حمامك';

  @override
  String get activeOffers => 'عروض نشطة';

  @override
  String get suggestedForYou => 'مقترح لك';

  @override
  String get more => 'المزيد';

  @override
  String get followedAlt => 'متابَع';

  @override
  String get noProducts => 'لا توجد منتجات';

  @override
  String productsCount(int count) {
    return '$count منتج';
  }

  @override
  String get newest => 'الأحدث';

  @override
  String get priceLowToHigh => 'السعر: الأقل أولاً';

  @override
  String get priceHighToLow => 'السعر: الأعلى أولاً';

  @override
  String get sort => 'ترتيب';

  @override
  String reviewsCount(int count) {
    return '($count تقييم)';
  }

  @override
  String get benefits => 'الفوائد';

  @override
  String get myInsights => 'إحصائياتي';

  @override
  String get insightsLoadError => 'فشل تحميل الإحصائيات';

  @override
  String get closedAuctions => 'مزادات مغلقة';

  @override
  String get totalOffersReceived => 'إجمالي العروض المستلمة';

  @override
  String get uniqueBidders => 'مزايدون فريدون';

  @override
  String get completedSales => 'مبيعات مكتملة';

  @override
  String get pendingPaymentRequests => 'طلبات دفع معلقة';

  @override
  String get listedProducts => 'منتجات معروضة';

  @override
  String get pendingOrders => 'طلبات معلقة';

  @override
  String get lowStock => 'مخزون منخفض';

  @override
  String get engagement => 'التفاعل';

  @override
  String get totalFollowers => 'إجمالي المتابعين';

  @override
  String get newFollowers7Days => 'متابعون جدد (7 أيام)';

  @override
  String get activeConversations => 'محادثات نشطة';

  @override
  String get unreadMessages => 'رسائل غير مقروءة';

  @override
  String get profileViews7Days => 'مشاهدات الملف (7 أيام)';

  @override
  String get auctionViews7Days => 'مشاهدات المزادات (7 أيام)';

  @override
  String get marketViews7Days => 'مشاهدات المتجر (7 أيام)';

  @override
  String get trust => 'الموثوقية';

  @override
  String get ratingsCount => 'عدد التقييمات';

  @override
  String get newReviews7Days => 'مراجعات جديدة (7 أيام)';

  @override
  String get badges => 'الأوسمة';

  @override
  String get package => 'الباقة';

  @override
  String get currentPackage => 'الباقة الحالية';

  @override
  String get packageNumber => 'رقم الباقة';

  @override
  String get subscriptionStatus => 'حالة الاشتراك';

  @override
  String get inactive => 'غير نشط';

  @override
  String get remainingAuctionQuota => 'حصة المزادات المتبقية';

  @override
  String get remainingMarketQuota => 'حصة المتجر المتبقية';

  @override
  String get remainingPackagePoints => 'نقاط الباقة المتبقية';

  @override
  String get promotedAuctions => 'مزادات مروجة';

  @override
  String get promotedProducts => 'منتجات مروجة';

  @override
  String get packageExpiryDate => 'تاريخ انتهاء الباقة';

  @override
  String get activeOnly => 'النشطة فقط';

  @override
  String get previous => 'السابقة';

  @override
  String get badgesLoadError => 'حدث خطأ في تحميل الأوسمة';

  @override
  String get noBadgesYet => 'لا توجد أوسمة بعد';

  @override
  String get completeDealsForBadges =>
      'أكمل صفقاتك وتفاعل مع المنصة لتحصل على أوسمة';

  @override
  String get expired => 'منتهٍ';

  @override
  String get enterValidPrice => 'يرجى إدخال سعر صحيح';

  @override
  String get viewPackages => 'عرض الباقات';

  @override
  String get createNewAuction => 'إنشاء مزاد جديد';

  @override
  String get auctionData => 'بيانات المزاد';

  @override
  String get auctionTitleFieldLabel => 'عنوان المزاد *';

  @override
  String get auctionTitleExample => 'مثال: حمام زاجل مميز';

  @override
  String get auctionDescBriefHint => 'اكتب وصفاً مختصراً للمزاد';

  @override
  String get auctionImage => 'صورة المزاد';

  @override
  String get auctionTypeField => 'نوع المزاد';

  @override
  String get chooseStartDateTime => 'اختر تاريخ ووقت البدء';

  @override
  String get chooseEndDateTime => 'اختر تاريخ ووقت الانتهاء';

  @override
  String get minBidField => 'الحد الأدنى للمزايدة';

  @override
  String get tagsFieldLabel => 'الوسوم';

  @override
  String get auctionSettings => 'إعدادات المزاد';

  @override
  String get additionalFeaturesTitle => 'ميزات إضافية';

  @override
  String get auctionModeNormalTitle => 'مزاد عادي';

  @override
  String get auctionModeNormalDesc =>
      'مزايدة مفتوحة، وسداد القيمة كاملة خلال 48 ساعة بعد الفوز.';

  @override
  String get auctionModeConditionalTitle => 'مزاد مشروط';

  @override
  String get auctionModeConditionalDesc =>
      'عند المزايدة يمكنك الاختيار بين مزايدة عادية (سداد كامل خلال 48 ساعة عند الفوز) أو مزايدة مشروطة بعربون (سداد عربون خلال 60 دقيقة لحجز الطير، ثم الباقي خلال المدة الآتية).';

  @override
  String get auctionModeSilentTitle => 'مزاد صامت';

  @override
  String get auctionModeSilentDesc =>
      'لا يرى المزايدون السعر الحالي أو عروض الآخرين — يُعلن الفائز فقط عند انتهاء المزاد.';

  @override
  String get auctionModeRequiredError => 'يرجى اختيار نوع المزاد';

  @override
  String get autoExtend => 'تمديد تلقائي';

  @override
  String get autoExtendDesc =>
      'تمديد المزاد تلقائياً عند وجود مزايدات في آخر الدقائق';

  @override
  String get autoExtendOnHint =>
      'في حالة المزايدة آخر 10 دقائق يتم تمديد المزاد 5 دقائق في كل مرة';

  @override
  String get autoExtendOffHint => 'تمديد المزاد غير مفعل';

  @override
  String get extensionDuration => 'مدة التمديد';

  @override
  String get depositRequired => 'العربون مطلوب';

  @override
  String get depositRequiredDesc => 'يتطلب المزاد دفع عربون لتأكيد المزايدة';

  @override
  String get paymentDeadlineDays => 'مهلة الدفع بالأيام';

  @override
  String birdsCount(Object arg0) {
    return 'عدد الطيور: $arg0';
  }

  @override
  String get createAuction => 'إنشاء المزاد';

  @override
  String get nextArrow => 'التالي ←';

  @override
  String get settings => 'الإعدادات';

  @override
  String get birds => 'الطيور';

  @override
  String get chick => 'فرخ';

  @override
  String amountDisplay(Object arg0) {
    return 'المبلغ: $arg0 ج.م';
  }

  @override
  String get viewPaymentDetails => 'عرض تفاصيل الدفع';

  @override
  String minBidDisplay(Object arg0) {
    return 'الحد الأدنى: $arg0';
  }

  @override
  String myBidDisplay(Object arg0) {
    return 'عرضك الحالي: $arg0';
  }

  @override
  String get yourAuctionCannotBid => 'لا يمكنك المزايدة على مزادك';

  @override
  String get auctionNotStartedYet => 'المزاد لم يبدأ بعد';

  @override
  String wonAuction(Object arg0) {
    return 'فزت بالمزاد #$arg0';
  }

  @override
  String get enterValidNumber => 'أدخل رقماً صحيحاً';

  @override
  String minBidValidation(Object arg0) {
    return 'يجب ألا تقل المزايدة عن $arg0';
  }

  @override
  String get minimumLabel => 'الحد الأدنى';

  @override
  String get orderConfirmationTitle => 'تأكيد الطلب';

  @override
  String get orderSentSuccess => 'تم إرسال الطلب بنجاح';

  @override
  String get awaitingSellerApproval => 'بانتظار موافقة البائع';

  @override
  String orderNumber(Object arg0) {
    return 'طلب #$arg0';
  }

  @override
  String get statusLabel => 'الحالة';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String quantityLabel(Object arg0) {
    return 'الكمية: $arg0';
  }

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String sellerName(Object arg0) {
    return 'البائع: $arg0';
  }

  @override
  String cashbackEarned(Object arg0) {
    return 'كاش باك مكتسب: $arg0';
  }

  @override
  String cashbackRedeemed(Object arg0) {
    return 'كاش باك مستخدم: $arg0';
  }

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusProcessing => 'قيد المعالجة';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusApproved => 'موافق عليه';

  @override
  String get orderItemRejected => 'مرفوض من البائع';

  @override
  String get paymentUnderReview => 'الدفع قيد المراجعة';

  @override
  String get statusPartialRejected => 'مرفوض جزئياً';

  @override
  String orderSummary(Object arg0, Object arg1) {
    return '$arg0 منتجات - $arg1';
  }

  @override
  String orderItemSummary(Object arg0, Object arg1) {
    return '$arg0 × $arg1';
  }

  @override
  String orderTotalSar(Object arg0) {
    return 'الإجمالي: $arg0 ر.س';
  }

  @override
  String get pointsLoyaltyLoadError => 'تعذر تحميل بيانات الولاء من الخادم';

  @override
  String get pointsSystemTitle => 'نظام PP Coins';

  @override
  String get pointsSystemSubtitle => 'اكسب نقاطاً واستبدلها بجوائز حصرية';

  @override
  String get currentBalance => 'رصيدك الحالي';

  @override
  String pointsAmount(Object count) {
    return '$count نقطة';
  }

  @override
  String get pointsTabLabel => '🪙  النقاط';

  @override
  String get rewardsTabLabel => '🎁  الجوائز';

  @override
  String get totalPoints => 'إجمالي النقاط';

  @override
  String get loyaltyPoints => 'نقاط الولاء';

  @override
  String get packagePoints => 'نقاط الباقة';

  @override
  String get pointsLog => 'سجل النقاط';

  @override
  String get noPointTransactions => 'لا توجد معاملات نقاط بعد';

  @override
  String get viewAllTransactions => 'عرض كل المعاملات';

  @override
  String get howEarnPoints => 'كيف تكسب نقاطاً؟';

  @override
  String get pointsValue => 'قيمة النقاط';

  @override
  String get pointsExpiryNote =>
      'النقاط صالحة لمدة سنة من تاريخ الكسب. تُضاف تلقائياً بعد إتمام كل عملية.';

  @override
  String get earnCompleteSalePurchase => 'إتمام بيع أو شراء';

  @override
  String get earnCompleteSalePurchaseSub => 'لكل صفقة مكتملة';

  @override
  String get earnPayOnTime => 'سداد في الوقت المحدد';

  @override
  String get earnPayOnTimeSub => 'خلال مهلة الدفع';

  @override
  String get earnFiveStarRating => 'تقييم 5 نجوم';

  @override
  String get earnFiveStarRatingSub => 'من المشتري أو البائع';

  @override
  String get earnInviteFriend => 'دعوة صديق';

  @override
  String get earnInviteFriendSub => 'عند تسجيله وإتمام أول صفقة';

  @override
  String get earnAddDigitalId => 'إضافة هوية رقمية للطائر';

  @override
  String get earnAddDigitalIdSub => 'أول مرة لكل طائر';

  @override
  String get earnShareAuction => 'مشاركة مزاد';

  @override
  String get earnShareAuctionSub => 'عبر واتساب أو تويتر';

  @override
  String get earnDailyLogin => 'تسجيل الدخول اليومي';

  @override
  String get earnDailyLoginSub => 'مرة واحدة يومياً';

  @override
  String get pointsForCustomer => 'نقاط المشتري';

  @override
  String get pointsForSeller => 'نقاط البائع';

  @override
  String get earnCompletePurchase => 'إتمام عملية شراء';

  @override
  String get earnCompletePurchaseSub => 'لكل صفقة شراء مكتملة';

  @override
  String get earnCompleteSale => 'إتمام عملية بيع';

  @override
  String get earnCompleteSaleSub => 'لكل صفقة بيع مكتملة';

  @override
  String get pointsValueDiscountPublish5 => 'خصم 5 ريال على رسوم النشر';

  @override
  String get pointsValueDiscountDeal10 => 'خصم 10 ريال على أي صفقة';

  @override
  String get pointsValueFreeWeek => 'اشتراك مجاني لمدة أسبوع';

  @override
  String get pointsValueAdUpgrade2 => 'ترقية إعلان مجانية × 2';

  @override
  String get pointsValueTrustedSellerBadge => 'شارة \"بائع موثوق\" لمدة شهر';

  @override
  String get pointsValueFreeMonth => 'اشتراك مجاني لمدة شهر كامل';

  @override
  String get pointsValueHomepageFeaturedAd => 'إعلان مميز على الصفحة الرئيسية';

  @override
  String get pointsValueVipThreeMonths => 'عضوية VIP لمدة 3 أشهر';

  @override
  String get myBadgesSection => 'أوسمتي';

  @override
  String get noEarnedBadges => 'لا توجد شارات مكتسبة بعد';

  @override
  String get availableBadges => 'الأوسمة المتاحة';

  @override
  String get howGetReward => 'كيف تحصل على جائزة؟';

  @override
  String get membershipLevels => 'مستويات العضوية';

  @override
  String get rewardAuctionFeeDiscount => 'تخفيض على رسوم المزاد';

  @override
  String get rewardAuctionFeeDiscountSub => 'خصم 10% على رسوم نشر أي مزاد';

  @override
  String get rewardDiscountsCategory => 'خصومات';

  @override
  String get rewardFreeWeeklySubscription => 'اشتراك أسبوعي مجاني';

  @override
  String get rewardFreeWeeklySubscriptionSub =>
      'اشتراك في باقة البائع الأساسية لمدة 7 أيام';

  @override
  String get rewardSubscriptionsCategory => 'اشتراكات';

  @override
  String get rewardAdUpgrade => 'ترقية إعلان';

  @override
  String get rewardAdUpgradeSub =>
      'ظهور إعلانك في أعلى نتائج البحث لمدة 3 أيام';

  @override
  String get rewardPromotionCategory => 'ترويج';

  @override
  String get rewardTrustedSellerBadge => 'شارة البائع الموثوق';

  @override
  String get rewardTrustedSellerBadgeSub =>
      'شارة زرقاء تظهر بجانب اسمك لمدة شهر';

  @override
  String get rewardFeaturesCategory => 'مميزات';

  @override
  String get rewardFreeMonthlySubscription => 'اشتراك شهري مجاني';

  @override
  String get rewardFreeMonthlySubscriptionSub =>
      'اشتراك في باقة البائع الاحترافية لمدة شهر';

  @override
  String get rewardFeaturedHomepageAd => 'إعلان مميز - الصفحة الرئيسية';

  @override
  String get rewardFeaturedHomepageAdSub =>
      'ظهور مزادك في بانر الصفحة الرئيسية لمدة يوم';

  @override
  String get rewardVipMembership => 'عضوية VIP';

  @override
  String get rewardVipMembershipSub =>
      'جميع المزايا + دعم أولوية + خصم دائم 15%';

  @override
  String get redeem => 'استبدال';

  @override
  String get howRedeemEarnPoints =>
      'اكسب نقاطاً من خلال إتمام الصفقات والأنشطة اليومية';

  @override
  String get howRedeemChooseReward =>
      'اختر الجائزة التي تريدها من الكتالوج أدناه';

  @override
  String get howRedeemTapRedeem =>
      'اضغط \"استبدال\" وسيتم خصم النقاط وتفعيل الجائزة فوراً';

  @override
  String get howRedeemRewardAppears =>
      'تظهر الجائزة تلقائياً في حسابك خلال دقائق';

  @override
  String get tierBronze => 'برونزي';

  @override
  String get tierBronzeRange => '0 – 499 نقطة';

  @override
  String get tierSilver => 'فضي';

  @override
  String get tierSilverRange => '500 – 1,999 نقطة';

  @override
  String get tierGold => 'ذهبي';

  @override
  String get tierGoldRange => '2,000 – 4,999 نقطة';

  @override
  String get tierVipRange => '5,000+ نقطة';

  @override
  String get redeemableOffersSection => 'جوائز النقاط';

  @override
  String get pointsPrizeSectionEmpty =>
      'لا توجد جوائز متاحة للاستبدال بالنقاط حالياً';

  @override
  String pointsPrizeConfirmMessage(Object cost) {
    return 'سيتم خصم $cost نقطة من رصيدك للحصول على هذه الجائزة.';
  }

  @override
  String get pointsPrizeSuccessTitle => 'تم الحصول على الجائزة!';

  @override
  String pointsPrizeNewBalance(Object balance) {
    return 'الرصيد الجديد: $balance نقطة';
  }

  @override
  String pointsPrizeRemainingLeft(Object count) {
    return 'متبقٍ $count';
  }

  @override
  String get pointsPrizeUsageBadge =>
      'ستُضاف شارة جديدة إلى ملفك الشخصي فور الاستبدال.';

  @override
  String get pointsPrizeUsageDiscount =>
      'ستحصل على قسيمة خصم جاهزة للاستخدام في مشتريات التطبيق فقط.';

  @override
  String get pointsPrizeUsageFreeScan =>
      'ستحصل على رصيد مسح نسب مجاني — لن تُخصم عملية المسح القادمة من باقتك.';

  @override
  String get pointsPrizeUsageFreeUpload =>
      'ستحصل على رصيد إضافة طائر يدوي مجاني — لن تُخصم الإضافة القادمة من باقتك.';

  @override
  String redeemDiscountVoucherCta(Object cost) {
    return 'استبدل $cost نقطة بهذا الخصم';
  }

  @override
  String redeemCashbackVoucherCta(Object cost) {
    return 'استبدل $cost نقطة بهذا الكاش باك';
  }

  @override
  String confirmRedeemOfferMessage(Object cost) {
    return 'سيتم خصم $cost نقطة من رصيدك لتفعيل هذه القسيمة.';
  }

  @override
  String redeemOfferSuccess(Object cost) {
    return 'تم استبدال $cost نقطة بنجاح';
  }

  @override
  String get redeemPackageWithPointsBannerTitle => 'استبدل باقة مجانية بالنقاط';

  @override
  String get redeemPackageWithPointsBannerSubtitle =>
      'استخدم نقاطك بدلاً من الدفع اليدوي';

  @override
  String get membershipLevelSectionTitle => 'مستوى عضويتك';

  @override
  String membershipLevelOrdersToNext(Object count, Object label) {
    return '$count طلبات مكتملة إضافية للوصول إلى $label';
  }

  @override
  String get membershipLevelMaxReached => 'لقد وصلت إلى أعلى مستوى';

  @override
  String membershipDiscountPerk(Object percent) {
    return 'خصم $percent% على الطلبات المكتملة';
  }

  @override
  String membershipCashbackPerk(Object percent) {
    return 'كاش باك $percent% على الطلبات المكتملة';
  }

  @override
  String get levelBasic => 'أساسي';

  @override
  String get levelVerified => 'موثّق';

  @override
  String get levelReliable => 'موثوق';

  @override
  String get levelGolden => 'ذهبي';

  @override
  String get levelElite => 'النخبة';

  @override
  String get levelLegendary => 'أسطوري';

  @override
  String get manualPaymentWithProofOption => 'دفع يدوي بإثبات';

  @override
  String get paidWithPointsLabel => 'تم الدفع بالنقاط';

  @override
  String get orderItemBreakdownTitle => 'تفاصيل السعر';

  @override
  String get grossTotalLabel => 'السعر الأصلي';

  @override
  String get discountAppliedLabel => 'الخصم المطبق';

  @override
  String get convertCashbackToPoints => 'حوّل كاش باك إلى نقاط PP';

  @override
  String get cashbackConversionRate => 'كل 1 كاش باك = 20 نقطة PP';

  @override
  String cashbackConversionSuccess(Object count) {
    return 'تم! حصلت على $count نقطة PP';
  }

  @override
  String get tryAgainError => 'حدث خطأ، حاول مرة أخرى';

  @override
  String get cashbackBalanceLabel => 'رصيد الكاش باك:';

  @override
  String get cashbackAmountHint => 'أدخل المبلغ (كاش باك)';

  @override
  String get convertNow => 'تحويل الآن';

  @override
  String get pointsTransactionFallback => 'معاملة نقاط';

  @override
  String balanceAfterTransaction(Object balance) {
    return 'الرصيد بعد العملية: $balance';
  }

  @override
  String get revoked => 'مُلغى';

  @override
  String thresholdLabel(Object value) {
    return 'الحد: $value';
  }

  @override
  String get earnedBadge => 'مكتسبة ✓';

  @override
  String get available => 'متاحة';

  @override
  String get welcomeBackGeneric => 'مرحباً بعودتك! 👋';

  @override
  String welcomeWithName(String name) {
    return 'مرحباً $name 👋';
  }

  @override
  String get homeTickerWelcomeToApp => 'مرحباً بك في تطبيق PP';

  @override
  String get homeTickerCustomerMarket =>
      'اكتشف المزادات المباشرة والمربين الموثوقين وطيور الأبطال';

  @override
  String get homeTickerSellerTools =>
      'أدر طيورك ومزاداتك وإعلاناتك وأدوات البائع';

  @override
  String get homeTickerTrustedCommunity => 'مجتمع موثوق لمحبي الحمام';

  @override
  String get noPackage => 'بدون باقة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get activitySummary => 'ملخص نشاطك';

  @override
  String get viewAllStats => 'عرض كل الإحصائيات';

  @override
  String get myListedBirds => 'طيوري المعروضة';

  @override
  String get noAuctionsAddedYet => 'لا توجد مزادات مضافة بعد';

  @override
  String get noBirdsAddedYet => 'لا توجد طيور مضافة بعد';

  @override
  String endsInDays(int count) {
    return 'ينتهي خلال $count يوم';
  }

  @override
  String endsInHours(int count) {
    return 'ينتهي خلال $count ساعة';
  }

  @override
  String endsInMinutes(int count) {
    return 'ينتهي خلال $count دقيقة';
  }

  @override
  String get fixedPriceBirds => 'طيور بسعر ثابت';

  @override
  String get kmUnit => 'كم';

  @override
  String get platformFeatures => 'مميزات المنصة';

  @override
  String get auctionSystem => 'نظام المزايدات';

  @override
  String get auctionSystemSub => 'مزايدة حية ومتقدمة';

  @override
  String get ownershipRecordProtected => 'محمي وغير قابل للتلاعب';

  @override
  String get marketSubtitle => 'علف، أدوية، مستلزمات';

  @override
  String get pointsAndLoyalty => 'نقاط وولاء';

  @override
  String get pointsAndLoyaltySub => 'اكسب مع كل عملية';

  @override
  String get referralCodeHint => 'كود: PIGEON123';

  @override
  String get copied => 'تم النسخ';

  @override
  String get copy => 'نسخ';

  @override
  String get sellerRole => 'بائع';

  @override
  String get buyerRole => 'مشتري';

  @override
  String get breedersYouMayKnow => 'مربيون قد تعرفهم';

  @override
  String get auctionCountUnit => 'مزاد';

  @override
  String get upcomingAuctions => 'مزادات قادمة';

  @override
  String get auctionsComingSoonBanner =>
      'سوف تنزل المزادات قريباً - كن مستعداً!';

  @override
  String get countdownSecond => 'ثانية';

  @override
  String get countdownMinute => 'دقيقة';

  @override
  String get countdownHour => 'ساعة';

  @override
  String get countdownDay => 'يوم';

  @override
  String get providerFeatures => 'مميزات مقدمي الخدمة';

  @override
  String get sellerActivationRequired =>
      'تنبيه: تفعيل حساب البائع مطلوب قبل النشر الكامل.';

  @override
  String get digitalIdVideoRequired =>
      'ملاحظة: الهوية الرقمية والفيديو الإلزاميان قبل نشر أي مزاد';

  @override
  String get addAuctionWithDigitalId => 'إضافة مزاد بالهوية الرقمية';

  @override
  String get addAuctionWithDigitalIdSub => 'ربط الطائر بهوية رقمية موثقة';

  @override
  String get viewDigitalId => 'عرض الهوية الرقمية';

  @override
  String get viewDigitalIdSub => 'QR Code + رقم الدبلة';

  @override
  String get mandatoryVideo => 'الفيديو الإلزامي';

  @override
  String get mandatoryVideoSub => '4 مراحل مطلوبة';

  @override
  String get importantNotifications => 'إشعارات مهمة';

  @override
  String newCountBadge(int count) {
    return '$count جديدة';
  }

  @override
  String get noRecentNotifications => 'لا إشعارات حديثة';

  @override
  String get newBadge => 'جديد';

  @override
  String get myBirds => 'طيوري';

  @override
  String get addProductToStore => 'إضافة منتج للمتجر';

  @override
  String get followers => 'متابع';

  @override
  String get manageFollowers => 'إدارة المتابعين';

  @override
  String get noFollowersYet => 'لا يوجد متابعون بعد';

  @override
  String get removeFollower => 'إزالة متابع';

  @override
  String removeFollowerConfirm(String username) {
    return 'هل تريد إزالة $username من متابعي غرفتك؟';
  }

  @override
  String get remove => 'إزالة';

  @override
  String get bidsLabel => 'مزايدة';

  @override
  String get myToolsAndFeatures => 'أدواتي ومميزاتي';

  @override
  String get toolsPageSubtitle => 'إشعارات · متطلبات النشر · أدوات متقدمة';

  @override
  String get sellerProviderTools => 'أدوات مقدم الخدمة';

  @override
  String get multiRoomManagement => 'إدارة الغرف المتعددة';

  @override
  String get newBadgeLabel => 'NEW';

  @override
  String get multiRoomDesc => 'إنشاء وإدارة عدة غرف مزادات';

  @override
  String get threePackages => '3 باقات مختلفة';

  @override
  String get fullCustomization => 'تخصيص كامل';

  @override
  String get unlimited => 'غير محدود';

  @override
  String get viewOwnershipRecord => 'عرض سجل الملكية';

  @override
  String get ownershipRecordFull => 'سجل كامل لجميع عمليات النقل';

  @override
  String get ownershipTransfer => 'عملية نقل الملكية';

  @override
  String get ownershipTransferStages => '3 مراحل: سداد ← تسليم ← تأكيد';

  @override
  String get recordProtectionLabel => 'حماية السجل:';

  @override
  String get tamperProof => 'غير قابل للتلاعب';

  @override
  String get visibleToSellerBuyerOnly => 'يظهر فقط للبائع والمشتري';

  @override
  String get autoDeleteAfter7Days => 'حذف تلقائي بعد 7 أيام';

  @override
  String get manualDeleteAfterMonth => 'حذف يدوي بعد شهر (للبائع)';

  @override
  String get perInviteLabel => 'لكل دعوة';

  @override
  String get earningsLabel => 'أرباح';

  @override
  String get invitesLabel => 'دعوات';

  @override
  String get scanBirdCardTooltip => 'مسح بطاقة طائر';

  @override
  String get serviceProvider => 'مقدم الخدمة';

  @override
  String get statsPageTitle => 'الإحصائيات';

  @override
  String get fullPerformanceDashboard => 'لوحة الأداء الكاملة';

  @override
  String get loftSubscribersLabel => 'المشتركين';

  @override
  String get loftTotalBirdsLabel => 'عدد الطيور';

  @override
  String get miniKpiAuctions => 'مزادات';

  @override
  String get miniKpiSales => 'مبيعات';

  @override
  String get miniKpiOrders => 'طلبات';

  @override
  String get miniKpiListings => 'قوائم';

  @override
  String get todayStats => 'إحصائيات اليوم';

  @override
  String get activeAuctionsLabel => 'مزادات نشطة';

  @override
  String get trendFromYesterday => '+2 من الأمس';

  @override
  String get totalSalesLabel => 'إجمالي المبيعات';

  @override
  String get auctionPlusStore => 'المزاد + المتجر';

  @override
  String get needsReview => 'تحتاج مراجعة';

  @override
  String get activeListingsLabel => 'قوائم نشطة';

  @override
  String get totalPublished => 'إجمالي المنشورات';

  @override
  String get balanceAndPoints => 'الرصيد والنقاط';

  @override
  String get currentBalanceLabel => 'الرصيد الحالي';

  @override
  String get loyaltyPointsLabel => 'نقاط الولاء';

  @override
  String get weeklyPerformance => 'الأداء الأسبوعي';

  @override
  String get last7DaysSales => 'المبيعات خلال آخر 7 أيام';

  @override
  String get accountHealth => 'صحة الحساب';

  @override
  String get accountActivation => 'تفعيل الحساب';

  @override
  String get basicPublishingRequirement => 'شرط أساسي للنشر';

  @override
  String get digitalIdSubtitle => 'QR Code + رقم الدبلة';

  @override
  String get mandatoryVideoLabel => 'الفيديو الإلزامي';

  @override
  String get fourStagesRequired => '4 مراحل مطلوبة';

  @override
  String get addAuctionLabel => 'إضافة مزاد';

  @override
  String get firstAuctionOnPlatform => 'أول مزاد لك على المنصة';

  @override
  String get recentActivities => 'آخر النشاطات';

  @override
  String get controlCenter => 'مركز التحكم';

  @override
  String get toolsPageTagline => 'إشعاراتك • مميزاتك • أدواتك في مكان واحد';

  @override
  String get featuresChip => 'المميزات';

  @override
  String get toolsChip => 'الأدوات';

  @override
  String get myProducts => 'منتجاتي';

  @override
  String get manageProductsInStore => 'إضافة وإدارة منتجاتك في المتجر';

  @override
  String myAuctionsWithCount(int count) {
    return 'مزاداتي ($count)';
  }

  @override
  String activeTabWithCount(int count) {
    return 'نشطة ($count)';
  }

  @override
  String endedTabWithCount(int count) {
    return 'منتهية ($count)';
  }

  @override
  String get noEndedAuctions => 'لا توجد مزادات منتهية';

  @override
  String get noActiveAuctions => 'لا توجد مزادات نشطة';

  @override
  String get endedAuctionsWillAppearHere => 'ستظهر هنا المزادات بعد انتهائها';

  @override
  String get createFirstAuction => 'أنشئ مزادك الأول لعرض طيورك';

  @override
  String timeLabelDaysHours(int days, int hours) {
    return '$days يوم و$hours ساعة';
  }

  @override
  String timeLabelHoursMinutes(int hours, int minutes) {
    return '$hours ساعة و$minutes دقيقة';
  }

  @override
  String timeLabelMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get auctionTypeDefault => 'مزاد';

  @override
  String get availableForAuction => 'متاح للمزاد';

  @override
  String get inAuction => 'في مزاد';

  @override
  String get noBirdsYet => 'لا توجد طيور بعد';

  @override
  String get addBirdsToAuctionsAndMarket =>
      'أضف طيورك لعرضها في المزادات والسوق';

  @override
  String get noBirdsWithFilter => 'لا توجد طيور بهذا الفلتر';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get availableBadge => 'متاح';

  @override
  String get daySun => 'أحد';

  @override
  String get dayMon => 'اثن';

  @override
  String get dayTue => 'ثلا';

  @override
  String get dayWed => 'أرب';

  @override
  String get dayThu => 'خمي';

  @override
  String get dayFri => 'جمع';

  @override
  String get daySat => 'سبت';

  @override
  String bidsCountLabel(int count) {
    return '$count مزايدة';
  }

  @override
  String get usedPackageLabel => 'الباقة المستخدمة';

  @override
  String get addNewBirdTitle => 'إضافة طائر جديد';

  @override
  String get addNewBirdSubtitle => 'أنشئ بيانات طائر جديد وأضفه إلى المزاد';

  @override
  String get chooseFromMyBirds => 'اختيار من طيوري';

  @override
  String get chooseFromMyBirdsSub =>
      'اختر طائراً موجوداً لم يُدرج في مزاد أو متجر';

  @override
  String get selectBirdTitle => 'اختر طائراً';

  @override
  String get myBirdsAvailableForAuction => 'طيوري المتاحة للإضافة في المزاد';

  @override
  String get noBirdsAvailable => 'لا توجد طيور متاحة';

  @override
  String get allBirdsListed => 'جميع طيورك مدرجة في مزادات أو المتجر';

  @override
  String get noActivePackageWarning =>
      'لا توجد باقة نشطة — ستُرفض عملية الإنشاء';

  @override
  String get subscribeBtn => 'اشترك';

  @override
  String packagePointsInfo(int remaining, int cost) {
    return '$remaining نقطة متبقية · تكلفة المزاد: $cost نقطة';
  }

  @override
  String get endingSoonFilter => 'ينتهي قريباً 🕐';

  @override
  String get myAuctionsFilter => 'مزاداتي ✈️';

  @override
  String activeAuctionsCount(int count) {
    return '$count مزاد نشط';
  }

  @override
  String get loadingMore => 'جارٍ التحميل...';

  @override
  String auctionCountBadge(int count) {
    return '$count مزاد';
  }

  @override
  String allAuctionsLoaded(int count) {
    return 'تم عرض كل المزادات ($count)';
  }

  @override
  String get myBidsTooltip => 'مزايداتي';

  @override
  String get refreshTooltip => 'تحديث';

  @override
  String noResultsFor(String query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get pointsHistoryTitle => 'سجل النقاط';

  @override
  String get pointsLoadError =>
      'تعذر تحميل السجل. تحقق من اتصالك وحاول مجدداً.';

  @override
  String pointsPaginationLabel(int from, int to, int count) {
    return '$from–$to من $count';
  }

  @override
  String pointsBalanceAfter(int balance) {
    return 'الرصيد: $balance';
  }

  @override
  String get noPointsTransactions => 'لا توجد معاملات نقاط بعد';

  @override
  String get cashbackHistoryTitle => 'سجل الكاش باك';

  @override
  String get cashbackBalanceTitle => 'رصيد الكاش باك';

  @override
  String get egpCurrency => 'ج.م';

  @override
  String get discount => 'خصم';

  @override
  String get cashback => 'كاش باك';

  @override
  String get sellerLabel => 'البائع';

  @override
  String get noCashbackTransactionsYet => 'لا توجد معاملات حتى الآن';

  @override
  String get cashbackTransactionsWillAppear =>
      'ستظهر هنا معاملات الكاش باك عند إتمام عمليات الشراء';

  @override
  String get followersAuctions => 'مزادات المتابعين';

  @override
  String get whoIFollow => 'من أتابعهم';

  @override
  String get suggestions => 'اقتراحات';

  @override
  String get noFollowedAuctionsYet => 'لا توجد مزادات بعد';

  @override
  String get followSellersToSeeAuctions =>
      'تابع بائعين لترى مزاداتهم هنا أولاً';

  @override
  String get discoverSellers => 'اكتشف بائعين';

  @override
  String compactHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String compactMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get packageFollowing => 'باقة متابعة';

  @override
  String get discovery => 'اكتشاف';

  @override
  String get editBird => 'تعديل الطائر';

  @override
  String get pigeonBasicData => 'بيانات الطائر الأساسية';

  @override
  String get ringNumberRequired => 'رقم الدبلة *';

  @override
  String get breedRequired => 'السلالة *';

  @override
  String get breedHint => 'مثال: حمام زاجل';

  @override
  String get genderRequired => 'الجنس *';

  @override
  String get optionalData => 'بيانات اختيارية';

  @override
  String get chooseHatchDate => 'اختر تاريخ الفقس';

  @override
  String get achievementsRequired => 'الإنجازات *';

  @override
  String get achievementsHint => 'اكتب أهم إنجازات الطائر';

  @override
  String get staminaRequired => 'قدرة التحمل *';

  @override
  String get saleData => 'بيانات البيع';

  @override
  String get displayName => 'اسم العرض';

  @override
  String get displayNameHint => 'الاسم الظاهر للمشترين';

  @override
  String get priceEgpRequired => 'السعر (ج.م) *';

  @override
  String get priceHint => 'مثال: 1500';

  @override
  String get flyingSpeedKmh => 'سرعة الطيران (كم/س)';

  @override
  String get flyingSpeedHint => 'مثال: 75.5';

  @override
  String get birdStatus => 'حالة الطائر';

  @override
  String get pedigreeData => 'بيانات النسب';

  @override
  String get fatherRingOptional => 'رقم الأب (اختياري)';

  @override
  String get motherRingOptional => 'رقم الأم (اختياري)';

  @override
  String get birdIdHint => 'معرّف الطائر';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get nextAddPhotos => 'التالي - إضافة الصور';

  @override
  String get listInMarket => 'عرض في المتجر';

  @override
  String get listInMarketDesc => 'سيظهر الطائر للمشترين في المتجر';

  @override
  String get auction => 'هذا المزاد يقبل طائراً واحداً فقط';

  @override
  String get adfMnIla =>
      'أضف من ٢ إلى ١٠ طيور — كل طائر يُزايد عليه بشكل مستقل';

  @override
  String get pairType =>
      'أضف طائراً واحداً ثم اختر زوجه من بطاقة الطائر (ذكر + أنثى)';

  @override
  String get pairType2 =>
      'مزاد تناسل — طائر واحد مع زوجه (ذكر + أنثى) من بطاقة الطائر';

  @override
  String get racingType => 'أضف طائرين على الأقل لمجموعة السباق';

  @override
  String get packageLabel => 'باقة';

  @override
  String get pointsLabel => 'نقاط';

  @override
  String get singleType => 'فردي';

  @override
  String get multipleType => 'متعدد';

  @override
  String get pairType3 => 'زوج';

  @override
  String get breedingType => 'تناسل';

  @override
  String get racingType2 => 'سباق';

  @override
  String get add => 'إضافة طائر جديد';

  @override
  String get auction2 => 'أنشئ بيانات طائر جديد وأضفه إلى المزاد';

  @override
  String get chooseBird => 'اختر طائراً موجوداً لم يُدرج في مزاد أو متجر';

  @override
  String get notSpecified => 'غير محدد';

  @override
  String sna(Object years) {
    return '$years سنة';
  }

  @override
  String get aqlMnSna => 'أقل من سنة';

  @override
  String get notAvailable2 => 'غير متاح';

  @override
  String get no => 'لا يوجد وصف.';

  @override
  String get no2 => 'ملاحظة للبائع (اختياري)';

  @override
  String get no3 => 'هذا مزادك — لا يمكنك المزايدة';

  @override
  String get auctionEnded2 => 'انتهى المزاد';

  @override
  String get auctionNotStarted => 'المزاد لم يبدأ بعد';

  @override
  String get sold => 'مُباع';

  @override
  String get sold2 => 'غير مُباع';

  @override
  String get active => 'نشط';

  @override
  String get expired2 => 'منتهي';

  @override
  String get upcoming => 'قادم';

  @override
  String get enterValidNumber2 => 'أدخل رقمًا صحيحًا';

  @override
  String minimumBid(Object value) {
    return 'الحد الأدنى $value';
  }

  @override
  String get minimumBid2 => 'الحد الأدنى';

  @override
  String get currentPrice2 => 'السعر الحالي';

  @override
  String jM(Object value) {
    return '$value ج.م';
  }

  @override
  String get minimumBid3 => 'الحد الأدنى';

  @override
  String jM2(Object value) {
    return '$value ج.م';
  }

  @override
  String get jM3 => 'ج.م';

  @override
  String get all2 => 'الكل';

  @override
  String get ynthyQryba => 'ينتهي قريباً 🕐';

  @override
  String get auction3 => 'مزاداتي ✈️';

  @override
  String no4(Object _searchQuery) {
    return 'لا توجد نتائج لـ \"$_searchQuery\"';
  }

  @override
  String get loading => 'تحميل المزيد';

  @override
  String get loading2 => 'جارٍ التحميل...';

  @override
  String get myBids2 => 'مزايداتي';

  @override
  String get refresh => 'تحديث';

  @override
  String sna2(Object years) {
    return '$years سنة';
  }

  @override
  String get buyer => 'مشتري';

  @override
  String get user => 'مستخدم';

  @override
  String shhr(int floor) {
    return '$floor شهر';
  }

  @override
  String ywm(int inDays) {
    return '$inDays يوم';
  }

  @override
  String saaa(int inHours) {
    return '$inHours ساعة';
  }

  @override
  String get now2 => 'الآن';

  @override
  String get loading3 => 'فشل تحميل الرسائل';

  @override
  String get errorOccurred2 => 'حدث خطأ';

  @override
  String get now3 => 'الآن';

  @override
  String mnthD(int inMinutes) {
    return 'منذ $inMinutes د';
  }

  @override
  String mnthS(int inHours) {
    return 'منذ $inHours س';
  }

  @override
  String mnthAyam(int inDays) {
    return 'منذ $inDays أيام';
  }

  @override
  String get paymentRejectionDispute => 'اعتراض على رفض الدفع';

  @override
  String get postSaleComplaint => 'شكوى ما بعد البيع';

  @override
  String get submitComplaint => 'تقديم شكوى';

  @override
  String get submit => 'جاري الإرسال...';

  @override
  String get submitComplaintAction => 'تقديم الشكوى';

  @override
  String shkwa(Object id) {
    return 'شكوى #$id';
  }

  @override
  String get complaintNumber => 'رقم الشكوى';

  @override
  String get paymentRequest => 'طلب الدفع';

  @override
  String get type => 'النوع';

  @override
  String get creationDate => 'تاريخ الإنشاء';

  @override
  String get resolutionDate => 'تاريخ الحل';

  @override
  String get cancel2 => 'تاريخ الإلغاء';

  @override
  String get no5 => 'لا يوجد وصف';

  @override
  String get complaints => 'الشكاوى';

  @override
  String get following => 'من أتابع';

  @override
  String almrbwnAlmtabawn(int length) {
    return 'المربّون المتابَعون ($length)';
  }

  @override
  String albaqatAlmtabaa(int length) {
    return 'الباقات المتابَعة ($length)';
  }

  @override
  String get peopleMayKnow => 'مربيون قد تعرفهم';

  @override
  String get refresh2 => 'تحديث';

  @override
  String get room => 'غرفة';

  @override
  String get listed => 'معروضة';

  @override
  String get search2 => 'ابحث باسم الغرفة أو الدولة';

  @override
  String get auction4 => 'مزاد';

  @override
  String get item => 'عنصر';

  @override
  String get rating => 'تقييم';

  @override
  String get no6 => 'لا توجد غرف حالياً';

  @override
  String get no7 => 'لا توجد نتائج مطابقة';

  @override
  String get search3 => 'جرّب البحث باسم آخر أو دولة مختلفة';

  @override
  String get refresh3 => 'اسحب للأسفل للتحديث والمحاولة مجدداً';

  @override
  String get room2 => 'غرفة';

  @override
  String mrbyMhtrfMn(String country) {
    return 'مربي محترف من $country';
  }

  @override
  String get hmamZajl => 'حمام زاجل';

  @override
  String get mrbyMhtrf => 'مربي محترف';

  @override
  String get auction5 => 'مزادات';

  @override
  String get pairType4 => 'مزاد زوج تربية';

  @override
  String get auction6 => 'مزاد زاجل بلجيكي';

  @override
  String get sarMbdyyJM => 'سعر مبدئي: ج.م 5,000';

  @override
  String get sarMbdyyJM2 => 'سعر مبدئي: ج.م 12,000';

  @override
  String get klAlanwaa => 'كل الأنواع';

  @override
  String get thanya => 'ثانية';

  @override
  String get dqyqa => 'دقيقة';

  @override
  String get saaa2 => 'ساعة';

  @override
  String get ywm2 => 'يوم';

  @override
  String get alryysya => 'الرئيسية';

  @override
  String get auction7 => 'المزادات';

  @override
  String get almtjr => 'المتجر';

  @override
  String get rooms => 'الغرف';

  @override
  String get sellersNavLabel => 'البائعين';

  @override
  String get alntayj => 'النتائج';

  @override
  String get alsaaa => 'الساعة';

  @override
  String get brnamjAlwft => 'الساعة الإلكترونية';

  @override
  String get brnamjAlloft => 'LOFT M';

  @override
  String get active2 => 'مزادات نشطة';

  @override
  String get tnthyQryba => 'تنتهي قريباً';

  @override
  String alawsma(int length) {
    return 'الأوسمة ($length)';
  }

  @override
  String get mlgha => 'مُلغى';

  @override
  String get sjlAjlaAlhz => 'سجل عجلة الحظ';

  @override
  String get tmAlfwz => 'تم الفوز';

  @override
  String get lmTfz => 'لم تفز';

  @override
  String get loading4 => 'حدث خطأ في تحميل العجلة';

  @override
  String get auction8 =>
      'حصلت على دورة مجانية بعد انتهاء مزادك بعملية بيع مدفوعة';

  @override
  String get auction9 => 'حصلت على دورة مجانية بعد مشاركتك في المزاد';

  @override
  String get thanyna => '🎉 تهانينا!';

  @override
  String get jrbHzkMraAkhra => '🎲 جرّب حظك مرة أخرى!';

  @override
  String get betterLuckNextTime => '🍀 حظ أوفر المرة القادمة';

  @override
  String get rayaAstlmJayztk => 'رائع! استلم جائزتك';

  @override
  String get upcoming2 => 'حسناً، في المرة القادمة';

  @override
  String get spinAgain => '🎰 أدر مرة أخرى!';

  @override
  String spinAttemptsRemaining(int count) {
    return 'لديك $count محاولة متبقية';
  }

  @override
  String get prizeUsagePpCoins =>
      'تمت إضافة عملات PP إلى رصيدك — استخدمها للحصول على خصومات ومكافآت والمزيد.';

  @override
  String get prizeUsageDiscountOffer =>
      'تمت إضافة قسيمة خصم إلى حسابك. استخدمها في مشتريات التطبيق فقط.';

  @override
  String get prizeUsageBadge =>
      'تمت إضافة شارة جديدة إلى ملفك الشخصي. ستظهر لجميع المستخدمين على المنصة.';

  @override
  String get prizeUsageFreePedigreeUpload =>
      'لقد فزت برفع نسب مجاني — الطائر القادم الذي تضيفه يدويًا لن يستهلك رصيد باقة النسب.';

  @override
  String get prizeUsageFreePedigreeScan =>
      'لقد فزت بمسح نسب مجاني — عملية المسح الضوئي القادمة لن تستهلك رصيد باقة النسب.';

  @override
  String get spinNowLabel => 'أدر الآن';

  @override
  String get spinningLabel => 'جاري الدوران...';

  @override
  String get noAttemptsLabel => 'لا توجد محاولات متاحة';

  @override
  String get noPrizesLabel => 'لا توجد جوائز مُعدّة';

  @override
  String get availableAttemptsTitle => 'المحاولات المتاحة';

  @override
  String get canSpinNowHint => 'يمكنك الآن تدوير عجلة الحظ.';

  @override
  String get earnAttemptsHint => 'احصل على محاولات من خلال نشاطك في المزادات.';

  @override
  String get noPrizesConfiguredHint => 'لم يتم تعيين جوائز لعجلة الحظ بعد.';

  @override
  String wheelSpinsAvailableCount(int count) {
    return '🎰 لديك $count دورة متاحة!';
  }

  @override
  String get noPrizesWheelEmpty => 'لا توجد جوائز';

  @override
  String get addPrizesToShowWheel =>
      'أضف جوائز عجلة الحظ النشطة لعرض عناصر العجلة.';

  @override
  String get noPrizesYet => 'لا توجد جوائز بعد';

  @override
  String get prizesListEmptyRefresh =>
      'قائمة الجوائز فارغة حالياً. حدّث الصفحة للمحاولة مجدداً.';

  @override
  String get loading5 => 'فشل تحميل الإشعارات';

  @override
  String tlbDfa(Object id) {
    return 'طلب دفع #$id';
  }

  @override
  String get rqmAltlb => 'رقم الطلب';

  @override
  String get type2 => 'النوع';

  @override
  String get almntj => 'المنتج';

  @override
  String get alfya => 'الفئة';

  @override
  String get buyer2 => 'اسم المشتري';

  @override
  String get auction10 => 'رقم قطعة المزاد';

  @override
  String get item2 => 'رقم عنصر الطلب';

  @override
  String get creationDate2 => 'تاريخ الإنشاء';

  @override
  String get tarykhAlqbwl => 'تاريخ القبول';

  @override
  String get tarykhAlrfd => 'تاريخ الرفض';

  @override
  String get no8 => 'ملاحظة المشتري';

  @override
  String get no9 => 'ملاحظة البائع';

  @override
  String get fthAlswra => 'فتح الصورة';

  @override
  String get irfaqIthbatAldfa => 'إرفاق إثبات الدفع';

  @override
  String get resubmitPaymentTitle => 'إعادة إرسال طلب الدفع';

  @override
  String get resubmitPaymentSubtitle => 'يجب إرفاق إثبات الدفع لإعادة الإرسال';

  @override
  String get proofRequiredHint => 'إرفاق إثبات الدفع مطلوب';

  @override
  String get resubmit => 'إعادة الإرسال';

  @override
  String shhadaNsb(Object id) {
    return 'شهادة نسب #$id';
  }

  @override
  String get tmtAlmrajaa => 'تمت المراجعة';

  @override
  String get save2 => 'تم حفظ البيانات المُراجَعة بنجاح.';

  @override
  String get tmtAlmaalja => 'تمت المعالجة';

  @override
  String get tmAstkhrajAlbyanatRajahaAdnah =>
      'تم استخراج البيانات. راجعها أدناه.';

  @override
  String get fshlAltarfAltlqayy => 'فشل التعرف التلقائي';

  @override
  String get lmYtmAltarfTlqayyaYmknk =>
      'لم يتم التعرف تلقائياً، يمكنك المراجعة اليدوية.';

  @override
  String get mrfwa => 'مرفوع';

  @override
  String get jaryMaaljaAlmlf => 'جاري معالجة الملف.';

  @override
  String get save3 => 'جاري الحفظ...';

  @override
  String get save4 => 'حفظ المراجعة';

  @override
  String get shhadatAlnsb => 'شهادات النسب';

  @override
  String get rfaShhada => 'رفع شهادة';

  @override
  String get jaryAlrfa => 'جاري الرفع...';

  @override
  String get tmtAlmrajaa2 => 'تمت المراجعة';

  @override
  String get tmtAlmaalja2 => 'تمت المعالجة';

  @override
  String get fshlMrajaaYdwya => 'OCR فشل — مراجعة يدوية';

  @override
  String get mrfwa2 => 'مرفوع';

  @override
  String get mshRmz => 'مسح رمز QR';

  @override
  String get no10 => 'الفلاش';

  @override
  String get loading6 => 'جارٍ تحميل بيانات الطائر...';

  @override
  String get wjhAlkamyraNhwRmzAla =>
      'وجّه الكاميرا نحو رمز QR على بطاقة الطائر';

  @override
  String get delete2 => 'حدث خطأ أثناء الحذف';

  @override
  String get alhala => 'الحالة';

  @override
  String get mwthq => 'موثّق ✓';

  @override
  String get loading7 => 'تعذّر تحميل وثائق النسب';

  @override
  String get jarAlmaalja => 'جارٍ المعالجة';

  @override
  String get tmtAlmaalja3 => 'تمت المعالجة';

  @override
  String get mraja => 'مراجع';

  @override
  String get fshl => 'فشل';

  @override
  String wthyqa(Object id) {
    return 'وثيقة #$id';
  }

  @override
  String get swrAlhmama => 'صور الحمامة';

  @override
  String get next2 => 'التالي — تسجيل فيديو زاجل';

  @override
  String get akhtyary => 'اختياري';

  @override
  String get mrajaaAlbyanat => 'مراجعة البيانات';

  @override
  String get almrajaaAlnhayya => 'المراجعة النهائية';

  @override
  String get albyanatAlasasya => 'البيانات الأساسية';

  @override
  String get thkr => 'ذكر 🔵';

  @override
  String get antha => 'أنثى 🔴';

  @override
  String alswr(int length) {
    return 'الصور ($length)';
  }

  @override
  String get fydywZajl => 'فيديو زاجل';

  @override
  String get tmTsjylFydywZajlBnjah => 'تم تسجيل فيديو زاجل بنجاح ✓';

  @override
  String get lmYtmTsjylAlfydywBad => 'لم يتم تسجيل الفيديو بعد';

  @override
  String racingType3(int length) {
    return 'نتائج السباقات ($length)';
  }

  @override
  String get inshaAlhwyaAlrqmya => 'إنشاء الهوية الرقمية';

  @override
  String get mktml => 'مكتمل';

  @override
  String get naqs => 'ناقص';

  @override
  String get btaqaAltayr => 'بطاقة الطائر';

  @override
  String get sraaAltyran => 'سرعة الطيران';

  @override
  String get alqdraAlaAlthml => 'القدرة على التحمل';

  @override
  String get almrby => 'المربّي';

  @override
  String get no11 => 'الجسم كاملاً';

  @override
  String get no12 => 'وجّه الكاميرا لالتقاط الحمامة بالكامل من الجانب';

  @override
  String get aljnahYmynYsar => 'الجناح (يمين / يسار)';

  @override
  String get afrdAljnahWqrbhMnAlkamyra => 'افرد الجناح وقربه من الكاميرا';

  @override
  String get alaynMakrw => 'العين (ماكرو)';

  @override
  String get no13 => 'قرّب الكاميرا من العين لالتقاط التفاصيل';

  @override
  String get takdMnWdwhArqamAldbla =>
      'تأكد من وضوح أرقام الدبلة في المربع أسفل الشاشة';

  @override
  String get rqmAldbla => 'رقم الدبلة';

  @override
  String get mtlwbIthnAlkamyra => 'مطلوب إذن الكاميرا';

  @override
  String get no14 => 'لا توجد كاميرا متاحة';

  @override
  String get tathrTshghylAlkamyra => 'تعذّر تشغيل الكاميرا';

  @override
  String get fshlDmjAlfydyw => 'فشل دمج الفيديو';

  @override
  String get fshlDmjAlfydyw2 => 'فشل دمج الفيديو';

  @override
  String get thabtSybdaAltsjylTlqayya => 'ثابت ✓ — سيبدأ التسجيل تلقائياً';

  @override
  String get thbtAlkamyraLbdAltsjyl => 'ثبّت الكاميرا لبدء التسجيل';

  @override
  String get add2 => 'إضافة غرفة جديدة';

  @override
  String get errorOccurred3 => 'حدث خطأ، حاول مجدداً';

  @override
  String get mthalHmamAlzajlAlthhby => 'مثال: حمام الزاجل الذهبي';

  @override
  String get rooms2 => 'أدخل اسم الغرفة';

  @override
  String get no15 => 'الاسم قصير جداً';

  @override
  String get no16 => 'الاسم المعروض';

  @override
  String get asmkFyAlmnsa => 'اسمك في المنصة';

  @override
  String get no17 => 'الاسم مطلوب';

  @override
  String get akhtrDwltk => 'اختر دولتك';

  @override
  String get alamla => 'العملة';

  @override
  String get akhtrAlamla => 'اختر العملة';

  @override
  String get mntqaAlkhtr => 'منطقة الخطر';

  @override
  String get msr => 'مصر';

  @override
  String get alsawdya => 'السعودية';

  @override
  String get alimarat => 'الإمارات';

  @override
  String get alkwyt => 'الكويت';

  @override
  String get qtr => 'قطر';

  @override
  String get albhryn => 'البحرين';

  @override
  String get aman => 'عُمان';

  @override
  String get alardn => 'الأردن';

  @override
  String get alaraq => 'العراق';

  @override
  String get lbnan => 'لبنان';

  @override
  String get swrya => 'سوريا';

  @override
  String get flstyn => 'فلسطين';

  @override
  String get alymn => 'اليمن';

  @override
  String get almghrb => 'المغرب';

  @override
  String get twns => 'تونس';

  @override
  String get aljzayr => 'الجزائر';

  @override
  String get lybya => 'ليبيا';

  @override
  String get alswdan => 'السودان';

  @override
  String get trkya => 'تركيا';

  @override
  String get errorOccurred4 => 'حدث خطأ، حاول مجدداً';

  @override
  String get edit2 => 'تعديل الغرفة';

  @override
  String get rooms3 => 'اسم الغرفة';

  @override
  String get mthalHmamAlzajlAlthhby2 => 'مثال: حمام الزاجل الذهبي';

  @override
  String get rooms4 => 'أدخل اسم الغرفة';

  @override
  String get no18 => 'الاسم قصير جداً';

  @override
  String get aldwla => 'الدولة';

  @override
  String get loading8 => 'حدث خطأ في تحميل الملف الشخصي';

  @override
  String get buyer3 => 'مشتري';

  @override
  String get baya => 'بائع';

  @override
  String get ghyrMfal => 'غير مفعّل';

  @override
  String get mfal => 'مفعّل';

  @override
  String get salh => 'صالح';

  @override
  String get ghyrSalh => 'غير صالح';

  @override
  String get rsydAlkashbak => 'رصيد الكاشباك';

  @override
  String get alamla2 => 'العملة';

  @override
  String get no19 => 'تاريخ الانضمام';

  @override
  String get altlbatAlmktmla => 'الطلبات المكتملة';

  @override
  String get aldawatAlnajha => 'الدعوات الناجحة';

  @override
  String get khsmAlmstwa => 'خصم المستوى';

  @override
  String get kashBakAlmstwa => 'كاش باك المستوى';

  @override
  String get alarwdWaltkhfydat => 'العروض والتخفيضات';

  @override
  String get arwdkAlkhasa => 'عروضك الخاصة';

  @override
  String get arwdAltkhfyd => 'عروض التخفيض';

  @override
  String get arwdAlkashBak => 'عروض الكاش باك';

  @override
  String get tkhfyd => 'تخفيض';

  @override
  String get kashBak => 'كاش باك';

  @override
  String get racingType4 => 'تفاصيل السباق';

  @override
  String get loading9 => 'حدث خطأ في تحميل السباق';

  @override
  String get no20 => 'وقت الإطلاق';

  @override
  String get addAltywr => 'عدد الطيور';

  @override
  String get addAlmtsabqyn => 'عدد المتسابقين';

  @override
  String get almsafaAlmkhtta => 'المسافة المخططة';

  @override
  String get halaAltqs => 'حالة الطقس';

  @override
  String get no21 => 'ملاحظات';

  @override
  String get errorOccurred5 => 'حدث خطأ';

  @override
  String get search4 => 'ابحث برقم حلقة الحمام أو اسم المتسابق';

  @override
  String get errorOccurred6 => 'حدث خطأ';

  @override
  String get no22 => 'لا توجد نتائج مطابقة';

  @override
  String get altalyqat => 'التعليقات';

  @override
  String get brnamjAlihala => 'برنامج الإحالة';

  @override
  String get loading10 => 'فشل في تحميل الكود';

  @override
  String get adkhlAlkwdHna => 'أدخل الكود هنا...';

  @override
  String get alfya2 => 'الفئة';

  @override
  String get asmAlmntj => 'اسم المنتج';

  @override
  String get mthalAlfHmamBrymks => 'مثال: علف حمام بريمكس';

  @override
  String get no23 => 'الاسم يجب أن يكون 3 أحرف على الأقل';

  @override
  String get sfAlmntjBshklWadh => 'صف المنتج بشكل واضح...';

  @override
  String get alwsfMtlwb => 'الوصف مطلوب';

  @override
  String get alsarJM => 'السعر (ج.م)';

  @override
  String get sarGhyrSalh => 'سعر غير صالح';

  @override
  String get kmyaGhyrSalha => 'كمية غير صالحة';

  @override
  String get alhala2 => 'الحالة';

  @override
  String get alswrHta => 'الصور (حتى 5)';

  @override
  String get packageLabel2 => 'الباقة المستخدمة';

  @override
  String get add3 => 'إضافة المنتج';

  @override
  String get save5 => 'حفظ التعديلات';

  @override
  String get edit3 => 'تعديل المنتج';

  @override
  String get add4 => 'إضافة منتج جديد';

  @override
  String get iksswarat => 'إكسسوارات';

  @override
  String get no24 => 'أعلاف والحبوب';

  @override
  String get no25 => 'مكملات غذائية';

  @override
  String get mtah => 'متاح';

  @override
  String get mbaa => 'مباع';

  @override
  String get active3 => 'غير نشط';

  @override
  String get errorOccurred7 => 'حدث خطأ';

  @override
  String get all3 => 'الكل';

  @override
  String get iksswarat2 => 'إكسسوارات';

  @override
  String get no26 => 'مكملات';

  @override
  String get no27 => 'أعلاف';

  @override
  String get lmTdfAyMntjatBad => 'لم تضف أي منتجات بعد';

  @override
  String get no28 => 'لا توجد منتجات في هذه الفئة';

  @override
  String get loading11 => 'حدث خطأ في تحميل المنتجات';

  @override
  String jM4(double price) {
    return '$price ج.م';
  }

  @override
  String qtaa(int count) {
    return '$count قطعة';
  }

  @override
  String get alakthrShabya => 'الأكثر شعبية';

  @override
  String get shhr2 => 'شهر';

  @override
  String get shhran => 'شهران';

  @override
  String ashhr(int days) {
    return '$days أشهر';
  }

  @override
  String ywm3(Object days) {
    return '$days يوم';
  }

  @override
  String nqtaIjmalya(Object points) {
    return '$points نقطة إجمالية';
  }

  @override
  String auction11(Object auctionCost) {
    return 'إنشاء مزاد: $auctionCost نقطة لكل مزاد';
  }

  @override
  String nshrMntjNqtaLklMntj(Object productCost) {
    return 'نشر منتج: $productCost نقطة لكل منتج';
  }

  @override
  String salhaLmda(Object value) {
    return 'صالحة لمدة $value';
  }

  @override
  String get no29 =>
      'تم تقديم طلب الاشتراك بنجاح سيتم تفعيل الباقة من قِبَل المشرف قريباً';

  @override
  String get errorOccurred8 => 'حدث خطأ غير متوقع';

  @override
  String get bantzarTfaylAlmshrf => 'بانتظار تفعيل المشرف';

  @override
  String get tmIrfaqIthbatAldfa => 'تم إرفاق إثبات الدفع';

  @override
  String get lmYrfqIthbatAldfa => 'لم يُرفق إثبات الدفع';

  @override
  String get ynayr => 'يناير';

  @override
  String get ywnyw => 'يونيو';

  @override
  String get mayw => 'مايو';

  @override
  String get fbrayr => 'فبراير';

  @override
  String get mars => 'مارس';

  @override
  String get abryl => 'أبريل';

  @override
  String get dysmbr => 'ديسمبر';

  @override
  String get ywlyw => 'يوليو';

  @override
  String get aghsts => 'أغسطس';

  @override
  String get sbtmbr => 'سبتمبر';

  @override
  String get aktwbr => 'أكتوبر';

  @override
  String get nwfmbr => 'نوفمبر';

  @override
  String auction12(Object auctionCost) {
    return 'مزاد: $auctionCost نقطة';
  }

  @override
  String mntjNqta(Object productCost) {
    return 'منتج: $productCost نقطة';
  }

  @override
  String get akhtrMlf => 'اختر ملف (JPG / PNG / PDF)';

  @override
  String get jM5 => 'ج.م';

  @override
  String get packageLabel3 => 'اختر هذه الباقة';

  @override
  String get subscribe => 'اشترك الآن';

  @override
  String get racingChampion => 'racing, champion, ...';

  @override
  String get writeComment => 'اكتب تعليقاً';

  @override
  String replyingTo(String name) {
    return 'الرد على $name';
  }

  @override
  String get cancelReply => 'إلغاء الرد';

  @override
  String get replyAction => 'رد';

  @override
  String get originalCommentDeleted => 'تم حذف التعليق الأصلي';

  @override
  String get notesTitle => 'الملاحظات';

  @override
  String get paymentProofTitle => 'إثبات الدفع';

  @override
  String get sellerActionTitle => 'إجراء البائع';

  @override
  String paymentRequestNum(Object id) {
    return 'طلب دفع #$id';
  }

  @override
  String get auctionPaymentRejectedNotice =>
      'تم رفض طلب الدفع من قِبَل البائع. لا يمكن إعادة تقديم طلب دفع لهذا المزاد.';

  @override
  String get selectBirdSubtitle => 'طيوري المتاحة للإضافة في المزاد';

  @override
  String get reservePriceField => 'السعر الاحتياطي';

  @override
  String get pickSourceTitle => 'اختر طريقة الرفع';

  @override
  String get browseFiles => 'استعراض الملفات';

  @override
  String get selectFromGallery => 'الاختيار من المعرض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get ongoingAuctions => 'مزادات جارية';

  @override
  String get noAuctionsInCategory => 'لا توجد مزادات في هذه الفئة حالياً';

  @override
  String get layoutHorizontal => 'أفقي';

  @override
  String get layoutGrid => 'شبكة';

  @override
  String get cannotBidSellerBlocked =>
      'لا يمكنك المزايدة بينما هذا البائع محظور';

  @override
  String wonAuctionBird(String birdName) {
    return 'فاز في مزاد $birdName';
  }

  @override
  String get discussion => 'المناقشات';

  @override
  String get deleteCommentTitle => 'حذف التعليق';

  @override
  String get deleteCommentConfirm =>
      'هل أنت متأكد من حذف هذا التعليق؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get auctionClosedLabel => 'المزاد مغلق';

  @override
  String get ownerPill => 'المالك';

  @override
  String get auctionClosedComments =>
      'هذا المزاد مغلق. لم تعد التعليقات مقبولة.';

  @override
  String get noAuctionItemComments => 'لا يوجد طائر في المزاد للتعليق.';

  @override
  String get blocked => 'محظور';

  @override
  String get messageSeller => 'مراسلة';

  @override
  String get followFirst => 'تابع أولاً';

  @override
  String get auctionEventsLabel => 'الأحداث';

  @override
  String get badgeDetailTitle => 'تفاصيل الوسمة';

  @override
  String get badgeAwardedOn => 'تاريخ الحصول';

  @override
  String get howToEarnThisBadge => 'كيفية الحصول عليها';

  @override
  String badgeRequiredCount(int count) {
    return 'العدد المطلوب: $count مرة';
  }

  @override
  String get badgeCriteriaOnce => 'أكملها مرة واحدة فقط';

  @override
  String get badgeNotYetEarned => 'لم تُكتسب بعد';

  @override
  String get badgeExpireson => 'تنتهي في';

  @override
  String get openFullPage => 'فتح الصفحة الكاملة';

  @override
  String get rewardsProgress => 'تقدمك نحو المكافآت';

  @override
  String pointsLeft(int n) {
    return 'متبقي $n نقطة';
  }

  @override
  String get readyToRedeem => 'جاهز للاسترداد ✓';

  @override
  String get viewAllBadges => 'عرض جميع الأوسمة';

  @override
  String get badgePurchasable => 'قابل للشراء';

  @override
  String buyBadgeFor(int cost) {
    return 'شراء مقابل $cost نقطة';
  }

  @override
  String get badgePurchasedSuccess => 'تم شراء الشارة بنجاح!';

  @override
  String get badgePurchaseFailed => 'فشل في شراء الشارة';

  @override
  String get confirmPurchaseTitle => 'تأكيد الشراء';

  @override
  String pointsWillBeDeducted(int cost) {
    return 'سيتم خصم $cost نقطة من رصيدك';
  }

  @override
  String get badgeRequestSubmitted => 'تم إرسال طلب الشراء للمراجعة';

  @override
  String get badgeRequestSubmitFailed => 'فشل إرسال طلب الشراء';

  @override
  String get badgeRequestPending => 'قيد المراجعة';

  @override
  String get badgeRequestPendingInfo =>
      'طلبك قيد مراجعة الإدارة، وسيتم إعلامك فور اتخاذ القرار.';

  @override
  String get badgeRequestRejectedBanner =>
      'تم رفض طلبك السابق وتمت إعادة النقاط إلى رصيدك';

  @override
  String badgeRequestRejectedReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get badgeRequestNoteLabel => 'ملاحظة';

  @override
  String get badgeRequestNoteHint => 'أضف ملاحظة اختيارية لهذا الطلب';

  @override
  String get submitRequestBtn => 'إرسال الطلب';

  @override
  String get howYouEarnedThisBadge => 'كيف حصلت على هذه الوسمة';

  @override
  String get badgeRevokedOn => 'تاريخ الإلغاء';

  @override
  String get pendingBadgeRequestsSection => 'قيد المراجعة';

  @override
  String get rejectedBadgeRequestsSection => 'طلبات مرفوضة';

  @override
  String get myEarnedBadgesSection => 'الأوسمة المكتسبة';

  @override
  String get badgeRequestedOn => 'تاريخ الطلب';

  @override
  String get badgeRequestRejected => 'مرفوض';

  @override
  String get badgeRequestNoReasonGiven => 'لم تُذكر إدارة المنصة سبباً للرفض.';

  @override
  String get criteriaActivityType => 'نوع النشاط';

  @override
  String get birdColour => 'لون الحمامة';

  @override
  String get birdColourHint => 'مثال: أبيض، رمادي...';

  @override
  String get birdPriceField => 'السعر (ج.م)';

  @override
  String get irpaSupport => 'طلب مساعدة IRPA';

  @override
  String get irpaSupportHint =>
      'فريق IRPA جاهز لمساعدتك في المزادات، اللوقت، والعضويات.';

  @override
  String get callAction => 'اتصال';

  @override
  String get whatsappAction => 'واتساب';

  @override
  String get contactViaWhatsapp => 'تواصل عبر واتساب';

  @override
  String get sendToTeam => 'إرسال للفريق';

  @override
  String get writeYourQuestion => 'اكتب سؤالك أو مشكلتك...';

  @override
  String get messageSentSuccess => 'تم إرسال رسالتك بنجاح';

  @override
  String get noSupportContact => 'لا يوجد رقم تواصل متاح حالياً';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get sortDefault => 'الافتراضي';

  @override
  String get sortMostRecent => 'الأحدث';

  @override
  String get sortMostBidders => 'الأكثر مزايدين';

  @override
  String get buyPointsCardTitle => 'اشترِ نقاط';

  @override
  String get buyPointsCardSubtitle => 'اشترِ نقاطاً إضافية نقداً عبر إثبات دفع';

  @override
  String get permissionRequiredTitle => 'الإذن مطلوب';

  @override
  String get openSettingsBtn => 'فتح الإعدادات';

  @override
  String get galleryPermissionRationale =>
      'يحتاج التطبيق إذن الوصول إلى الصور لاختيار صورة من المعرض.';

  @override
  String get cameraPermissionRationale =>
      'يحتاج التطبيق إذن الوصول إلى الكاميرا لالتقاط صورة.';

  @override
  String get microphonePermissionRationale =>
      'يحتاج التطبيق إذن الوصول إلى الميكروفون لتسجيل الفيديو.';

  @override
  String get welcome => 'مرحباً بك';

  @override
  String get appTagline => 'منصة مزادات الحمام الزاجل';

  @override
  String get chooseAccountType => 'اختر نوع الحساب للبدء';

  @override
  String get orText => 'أو';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get trustedPlatform => 'منصة آمنة ومعتمدة';

  @override
  String get termsNotice =>
      'بالمتابعة، أنت توافق على الشروط والأحكام وسياسة الخصوصية';

  @override
  String get termsLink => 'الشروط والأحكام';

  @override
  String get privacyLink => 'سياسة الخصوصية';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get createNewAccount => 'إنشاء حساب جديد';

  @override
  String get cityHint => 'اختر الدولة أولاً';

  @override
  String get cityHintActive => 'أدخل المحافظة / المدينة';

  @override
  String get agreeToTerms => 'أوافق على الشروط والأحكام و';

  @override
  String get idPhoto => 'صورة الهوية أو البطاقة الشخصية';

  @override
  String get uploadIdHint => 'انقر لرفع صورة الهوية';

  @override
  String get companyName => 'اسم الشركة / المتجر';

  @override
  String get companyNameHint => 'أدخل اسم العمل التجاري';

  @override
  String get businessType => 'نوع النشاط التجاري';

  @override
  String get businessTypeHint => 'مثال: مستلزمات حمام، أدوية، أعلاف';

  @override
  String get commercialReg => 'رقم السجل التجاري (اختياري)';

  @override
  String get commercialRegHint => 'رقم السجل التجاري';

  @override
  String get taxCardPhoto => 'صورة البطاقة الضريبية أو السجل التجاري';

  @override
  String get uploadDocHint => 'انقر لرفع الصورة';

  @override
  String get invalidCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح';

  @override
  String get demoAccountsLabel => 'حسابات تجريبية';

  @override
  String get fieldRequiredError => 'هذا الحقل مطلوب';

  @override
  String get invalidEmailError => 'البريد الإلكتروني غير صحيح';

  @override
  String get passwordTooShortError =>
      'كلمة المرور يجب أن تكون 8 أحرف على الأقل';

  @override
  String get passwordAllNumericError =>
      'كلمة المرور لا يمكن أن تكون أرقاماً فقط';

  @override
  String get passwordsDoNotMatchError => 'كلمتا المرور غير متطابقتين';

  @override
  String get passwordSameAsUsernameError =>
      'كلمة المرور لا يمكن أن تطابق اسم المستخدم أو تحتويه';

  @override
  String get invalidPhoneError => 'رقم الهاتف غير صحيح';

  @override
  String get usernameTooShortError =>
      'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';

  @override
  String get usernameTooLongError => 'اسم المستخدم لا يتجاوز 150 حرفاً';

  @override
  String get usernameInvalidCharsError =>
      'يُسمح فقط بالحروف والأرقام والرموز: . @ + - _';

  @override
  String get usernameNoSpacesError =>
      'لا يُسمح بوجود مسافات في اسم المستخدم، ويُسمح بالحروف والأرقام والرموز: . @ + - _';

  @override
  String get paymentMethodBankTransfer => 'تحويل بنكي';

  @override
  String get paymentMethodInstapay => 'إنستاباي';

  @override
  String get paymentMethodCashWallet => 'محفظة إلكترونية';

  @override
  String get failurePolicyReopen => 'إعادة فتح المزاد لمدة 6 ساعات';

  @override
  String get failurePolicySecondBidder => 'ترسية الطير على المزايد السابق';

  @override
  String get countryHint => 'اختر دولتك';

  @override
  String get currency => 'العملة';

  @override
  String get currencyHint => 'اختر عملتك';

  @override
  String get pedigreeEnterRingNumberError => 'أدخل رقم الحلقة';

  @override
  String get pedigreeAddPhotoError => 'يرجى إضافة صورة الطائر';

  @override
  String get pedigreeSoldFieldsRequiredError =>
      'عند اختيار \"مباع\" يجب إدخال ثمن البيع واسم المشترى ورقمه';

  @override
  String get pedigreeOlrPointNameRequiredError =>
      'عند اختيار \"نشط في OLR\" أو \"مفقود في OLR\" يجب إدخال اسم النقطة';

  @override
  String get pedigreeParentBirthdayInvalidError =>
      'يجب أن يكون تاريخ الميلاد بعد تاريخ ميلاد الأب/الأم المحدد';

  @override
  String get pedigreeAncestorBirthdayInvalidError =>
      'يجب أن يكون تاريخ الميلاد بعد تاريخ ميلاد كل الأجداد المسجلين في شجرة النسب';

  @override
  String get pedigreeDescendantBirthdayInvalidError =>
      'لا يمكن تعديل تاريخ الميلاد إلى تاريخ لاحق لتاريخ ميلاد أحد الأبناء المسجلين بالفعل';

  @override
  String get pedigreeOwnerNameRequiredError => 'أدخل اسم المالك';

  @override
  String get pedigreeGenderRequiredError => 'يرجى اختيار جنس الطائر';

  @override
  String get pedigreeGenderLabel => 'الجنس *';

  @override
  String get pedigreeSiblingsButton => 'الإخوة';

  @override
  String get pedigreeOffspringButton => 'الأبناء';

  @override
  String get pedigreePhotoUploadFailedError => 'فشل رفع الصورة، حاول مرة أخرى';

  @override
  String get pedigreeSaveFailedError => 'تعذّر الحفظ';

  @override
  String get pedigreeEditBirdTitle => 'تعديل الطائر';

  @override
  String get pedigreeAddBirdTitle => 'إضافة طائر';

  @override
  String get pedigreeBirdPhotoLabel => 'صورة الطائر';

  @override
  String get pedigreeNameLabel => 'الاسم';

  @override
  String get pedigreeNameHint => 'اسم الطائر';

  @override
  String get pedigreeRingNumberLabel => 'رقم الحلقة *';

  @override
  String get pedigreeRingColourLabel => 'لون الحلقة';

  @override
  String get pedigreeStatusLabel => 'الحالة';

  @override
  String get pedigreeSalePriceLabel => 'ثمن البيع';

  @override
  String get pedigreeApproximatePriceLabel => 'السعر التقريبي';

  @override
  String get pedigreeBuyerNameLabel => 'اسم المشترى';

  @override
  String get pedigreeBuyerPhoneLabel => 'رقم المشترى';

  @override
  String get pedigreeBuyerPhoneHint => 'رقم هاتف المشترى';

  @override
  String get pedigreePointNameLabel => 'اسم النقطة';

  @override
  String get pedigreeOwnerLabel => 'المالك';

  @override
  String get pedigreeOwnerHint => 'اسم المالك';

  @override
  String get pedigreeBirthdayLabel => 'تاريخ الميلاد';

  @override
  String get pedigreeRecordDateLabel => 'تاريخ التحليق';

  @override
  String get pedigreeColourLabel => 'اللون';

  @override
  String get pedigreeFatherLabel => 'الأب';

  @override
  String get pedigreeMotherLabel => 'الأم';

  @override
  String get pedigreeParentInheritHint =>
      'عند اختيار أب أو أم من طيورك، سيرث الطائر شجرة نسبه تلقائيًا.';

  @override
  String get pedigreeAddNewBirdOption => 'إضافة طائر جديد';

  @override
  String get pedigreeQuickAddFatherTitle => 'إضافة أب جديد';

  @override
  String get pedigreeQuickAddMotherTitle => 'إضافة أم جديدة';

  @override
  String get pedigreeSaveChangesButton => 'حفظ التعديلات';

  @override
  String get pedigreeSaveBirdButton => 'حفظ الطائر';

  @override
  String get pedigreeChooseDateHint => 'اختر التاريخ';

  @override
  String get pedigreeDeleteBirdTitle => 'حذف الطائر';

  @override
  String get pedigreeDeleteBirdConfirm => 'هل أنت متأكد من حذف هذا الطائر؟';

  @override
  String get pedigreeDeleteNodeTitle => 'حذف الطائر وأسلافه';

  @override
  String get pedigreeDeleteNodeConfirm =>
      'سيتم حذف هذا الطائر مع أبيه وأمه وكل سلف يسبقه في هذه الشجرة. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get pedigreeViewTreeButton => 'شجرة النسب';

  @override
  String get pedigreeMedicationsTitle => 'ما تم تقديمه من علاج للطائر ';

  @override
  String get pedigreeAddButton => 'إضافة';

  @override
  String get pedigreeNoMedicationsMessage => 'لا توجد أدوية مسجلة بعد';

  @override
  String get pedigreeDeleteMedicationTitle => 'حذف السجل';

  @override
  String get pedigreeDeleteMedicationConfirm =>
      'هل أنت متأكد من حذف سجل العلاج هذا؟';

  @override
  String get pedigreeAddMedicationTitle => 'إضافة دواء';

  @override
  String get pedigreeEditMedicationTitle => 'تعديل الدواء';

  @override
  String get pedigreeTreatmentDateLabel => 'تاريخ العلاج';

  @override
  String get pedigreeTreatmentTypeLabel => 'نوع العلاج';

  @override
  String get pedigreeTreatmentTypeHint => 'مثال: مضاد حيوي';

  @override
  String get pedigreeDosageLabel => 'الجرعة';

  @override
  String get pedigreeDosageHint => 'مثال: 5 مل مرتين يومياً';

  @override
  String get pedigreeMedicationNotesLabel => 'ملاحظات (اختياري)';

  @override
  String pedigreeMedicationSummary(String date, String dosage) {
    return 'التاريخ: $date   •   الجرعة: $dosage';
  }

  @override
  String get pedigreeCertRingNumberRequiredError => 'أدخل رقم حلقة الطائر';

  @override
  String get pedigreeCertGenericError => 'حدث خطأ، حاول مجدداً';

  @override
  String get pedigreeCertAddTitle => 'إضافة شهادة نسب';

  @override
  String get pedigreeCertInfoBanner =>
      'أدخل بيانات نسب الطائر لإضافتها إلى سجله';

  @override
  String get pedigreeCertDataSectionTitle => 'بيانات النسب';

  @override
  String get pedigreeCertRingNumberLabel => 'رقم حلقة الطائر *';

  @override
  String get pedigreeCertRingNumberHint => 'أدخل رقم الدبلة';

  @override
  String get pedigreeCertDescriptionLabel => 'وصف النسب';

  @override
  String get pedigreeCertDescriptionHint => 'أدخل وصفاً للنسب (اختياري)';

  @override
  String get pedigreeCertSavingLabel => 'جارٍ الحفظ...';

  @override
  String get pedigreeCertSaveButton => 'حفظ شهادة النسب';

  @override
  String get almalwmatAlasasya => 'المعلومات الأساسية';

  @override
  String get mthalSbyd => 'مثال: سبيد';

  @override
  String get mtlwb => 'مطلوب';

  @override
  String get mthal => 'مثال: EG-2024-123456';

  @override
  String get mtlwb2 => 'مطلوب';

  @override
  String get mthalAbyd => 'مثال: أبيض';

  @override
  String get mtlwb3 => 'مطلوب';

  @override
  String get mthalHwmr => 'مثال: هومر';

  @override
  String get mtlwb4 => 'مطلوب';

  @override
  String get mwasfatIdafyaAnAltayr => 'مواصفات إضافية عن الطائر...';

  @override
  String get racingType5 => 'بيانات السباق';

  @override
  String get altsnyfAkhtyary => 'التصنيف (اختياري)';

  @override
  String get previous2 => 'سجل السباقات السابقة (اختياري)';

  @override
  String swrAltayrMtlwbSwrAla(Object _minImages) {
    return 'صور الطائر (الأولى إلزامية، و3 صور إضافية اختيارية)';
  }

  @override
  String get lmYtmMnhIthnAlwswl => 'لم يتم منح إذن الوصول إلى الصور';

  @override
  String get fydywAlzajlMtlwb => 'فيديو الزاجل (اختياري)';

  @override
  String get iaadaTswyrAlfydyw => 'إعادة تصوير الفيديو';

  @override
  String get tswyrFydywAlzajl => 'تصوير فيديو الزاجل';

  @override
  String get yrjaIdkhalAlwsf => 'يرجى إدخال الوصف';

  @override
  String get no30 => 'يرجى رفع صورة الغلاف';

  @override
  String get no31 => 'يرجى تحديد وقتي البدء والانتهاء';

  @override
  String get no32 => 'يجب أن يكون وقت الانتهاء بعد وقت البدء';

  @override
  String get minimumBid4 => 'يرجى إدخال الحد الأدنى للزيادة';

  @override
  String get add5 => 'يجب إضافة طائرين على الأقل';

  @override
  String multipleType2(Object _maxBirds) {
    return 'الحد الأقصى لعدد الطيور في المزاد المتعدد هو $_maxBirds';
  }

  @override
  String get no33 => 'لا يمكن إضافة نفس رقم الحلقة أكثر من مرة في نفس المزاد';

  @override
  String get yrjaIdkhalAsaarShyhaLjmya => 'يرجى إدخال أسعار صحيحة لجميع الطيور';

  @override
  String get almhlaYjbAnTkwnByn => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn => 'يرجى اختيار مدة سداد العربون';

  @override
  String get yrjaThdydAlijraAndAdm => 'يرجى تحديد الإجراء عند عدم دفع العربون';

  @override
  String get add6 => 'يرجى إضافة طريقة دفع واحدة على الأقل';

  @override
  String fshlRfaSwrTayr(Object name) {
    return 'فشل رفع صور طائر \"$name\"، يرجى المحاولة مجدداً';
  }

  @override
  String get multipleType3 => 'مزاد متعدد';

  @override
  String get auction13 => 'معلومات المزاد';

  @override
  String get no34 => 'صورة الغلاف';

  @override
  String get no35 => 'صورة الغلاف';

  @override
  String get altwqyt => 'التوقيت';

  @override
  String get wqtAlbd => 'وقت البدء';

  @override
  String get akhtrWqtAlbd => 'اختر وقت البدء';

  @override
  String get no36 => 'وقت الانتهاء';

  @override
  String get no37 => 'اختر وقت الانتهاء';

  @override
  String get iadadatAlmzayda => 'إعدادات المزايدة';

  @override
  String get minimumBid5 => 'الحد الأدنى للزيادة';

  @override
  String get yrjaIdkhalQymaShyha => 'يرجى إدخال قيمة صحيحة';

  @override
  String get alwswmAkhtyary => 'الوسوم (اختياري)';

  @override
  String get mthalNadrMmyz => 'مثال: نادر، مميز';

  @override
  String tayr(Object value) {
    return 'طائر $value';
  }

  @override
  String get no38 => 'السعر الابتدائي';

  @override
  String get altmdydAltlqayy => 'التمديد التلقائي';

  @override
  String get no39 => 'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء';

  @override
  String get mdaAltmdydBaldqayq => 'مدة التمديد (بالدقائق)';

  @override
  String get almhlaYjbAnTkwnByn2 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get shrwtAldfa => 'شروط الدفع';

  @override
  String get auction14 => 'مزاد مشروط';

  @override
  String get auction15 => 'تفعيل شروط دفع خاصة للمزاد';

  @override
  String get ok =>
      'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…';

  @override
  String get yrjaIdkhalAlwsf2 => 'يرجى إدخال الوصف';

  @override
  String get no40 => 'يرجى رفع صورة الغلاف';

  @override
  String get no41 => 'يجب أن يكون وقت الانتهاء بعد وقت البدء';

  @override
  String get minimumBid6 => 'يرجى إدخال الحد الأدنى للزيادة';

  @override
  String get no42 => 'يرجى إدخال السعر الابتدائي للزوج';

  @override
  String get almhlaYjbAnTkwnByn3 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn2 => 'يرجى اختيار مدة سداد العربون';

  @override
  String get yrjaThdydAlijraAndAdm2 => 'يرجى تحديد الإجراء عند عدم دفع العربون';

  @override
  String get add8 => 'يرجى إضافة طريقة دفع واحدة على الأقل';

  @override
  String get add10 => 'يرجى إضافة الطائر الأول';

  @override
  String get add11 => 'يرجى إضافة الطائر الثاني';

  @override
  String get no43 => 'لا يمكن اختيار نفس الطائر (نفس رقم الحلقة) مرتين';

  @override
  String get fshlRfaSwrAltayrAlawl =>
      'فشل رفع صور الطائر الأول، يرجى المحاولة مجدداً';

  @override
  String get fshlRfaSwrAltayrAlthany =>
      'فشل رفع صور الطائر الثاني، يرجى المحاولة مجدداً';

  @override
  String get altayrAlawl => 'الطائر الأول';

  @override
  String get altayrAlthany => 'الطائر الثاني';

  @override
  String get auction17 => 'معلومات المزاد';

  @override
  String get no44 => 'صورة الغلاف';

  @override
  String get no45 => 'صورة الغلاف';

  @override
  String get altwqyt2 => 'التوقيت';

  @override
  String get wqtAlbd2 => 'وقت البدء';

  @override
  String get akhtrWqtAlbd2 => 'اختر وقت البدء';

  @override
  String get no46 => 'وقت الانتهاء';

  @override
  String get no47 => 'اختر وقت الانتهاء';

  @override
  String get iadadatAlmzayda2 => 'إعدادات المزايدة';

  @override
  String get minimumBid7 => 'الحد الأدنى للزيادة';

  @override
  String get yrjaIdkhalQymaShyha2 => 'يرجى إدخال قيمة صحيحة';

  @override
  String get alwswmAkhtyary2 => 'الوسوم (اختياري)';

  @override
  String get mthalNadrMmyz2 => 'مثال: نادر، مميز';

  @override
  String get no48 => 'السعر الابتدائي للزوج';

  @override
  String get altmdydAltlqayy2 => 'التمديد التلقائي';

  @override
  String get no49 => 'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء';

  @override
  String get mdaAltmdydBaldqayq2 => 'مدة التمديد (بالدقائق)';

  @override
  String get almhlaYjbAnTkwnByn4 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get shrwtAldfa2 => 'شروط الدفع';

  @override
  String get auction18 => 'مزاد مشروط';

  @override
  String get auction19 => 'تفعيل شروط دفع خاصة للمزاد';

  @override
  String get ok2 =>
      'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…';

  @override
  String get pairType5 => 'مزاد الزوج';

  @override
  String get altayrAlawl2 => 'الطائر الأول';

  @override
  String get altayrAlthany2 => 'الطائر الثاني';

  @override
  String get alasaar => 'الأسعار';

  @override
  String get yrjaIdkhalAlwsf3 => 'يرجى إدخال الوصف';

  @override
  String get no50 => 'يرجى رفع صورة الغلاف';

  @override
  String get no51 => 'يرجى تحديد وقتي البدء والانتهاء';

  @override
  String get no52 => 'يجب أن يكون وقت الانتهاء بعد وقت البدء';

  @override
  String get minimumBid8 => 'يرجى إدخال الحد الأدنى للزيادة';

  @override
  String get add12 => 'يجب إضافة طائرين على الأقل لمزاد السباق';

  @override
  String get no53 => 'لا يمكن إضافة نفس رقم الحلقة أكثر من مرة في نفس المزاد';

  @override
  String get yrjaIdkhalAsaarShyhaLjmya2 =>
      'يرجى إدخال أسعار صحيحة لجميع الطيور';

  @override
  String get almhlaYjbAnTkwnByn5 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get yrjaAkhtyarMdaSdadAlarbwn3 => 'يرجى اختيار مدة سداد العربون';

  @override
  String get yrjaThdydAlijraAndAdm3 => 'يرجى تحديد الإجراء عند عدم دفع العربون';

  @override
  String get add13 => 'يرجى إضافة طريقة دفع واحدة على الأقل';

  @override
  String fshlRfaSwrTayr2(Object name) {
    return 'فشل رفع صور طائر \"$name\"، يرجى المحاولة مجدداً';
  }

  @override
  String get racingType6 => 'مزاد سباق (One Loft Race)';

  @override
  String get racingType7 => 'طيور السباق';

  @override
  String get auction21 => 'معلومات المزاد';

  @override
  String get no54 => 'صورة الغلاف';

  @override
  String get no55 => 'صورة الغلاف';

  @override
  String get altwqyt3 => 'التوقيت';

  @override
  String get wqtAlbd3 => 'وقت البدء';

  @override
  String get akhtrWqtAlbd3 => 'اختر وقت البدء';

  @override
  String get no56 => 'وقت الانتهاء';

  @override
  String get no57 => 'اختر وقت الانتهاء';

  @override
  String get iadadatAlmzayda3 => 'إعدادات المزايدة';

  @override
  String get minimumBid9 => 'الحد الأدنى للزيادة';

  @override
  String get yrjaIdkhalQymaShyha3 => 'يرجى إدخال قيمة صحيحة';

  @override
  String get alwswmAkhtyary3 => 'الوسوم (اختياري)';

  @override
  String get racingType8 => 'مثال: سباق، بطولة';

  @override
  String tayr2(Object value) {
    return 'طائر $value';
  }

  @override
  String get no58 => 'السعر الابتدائي';

  @override
  String get altmdydAltlqayy3 => 'التمديد التلقائي';

  @override
  String get no59 => 'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء';

  @override
  String get mdaAltmdydBaldqayq3 => 'مدة التمديد (بالدقائق)';

  @override
  String get almhlaYjbAnTkwnByn6 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get shrwtAldfa3 => 'شروط الدفع';

  @override
  String get auction22 => 'مزاد مشروط';

  @override
  String get auction23 => 'تفعيل شروط دفع خاصة للمزاد';

  @override
  String get ok3 =>
      'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…';

  @override
  String get singleType2 => 'مزاد فردي';

  @override
  String get altayr => 'الطائر';

  @override
  String get altayr2 => 'الطائر';

  @override
  String get no60 => 'سعر الابتداء';

  @override
  String get no61 => 'سعر الابتداء *';

  @override
  String get yrjaIdkhalQymaShyha4 => 'يرجى إدخال قيمة صحيحة';

  @override
  String get altwqyt4 => 'التوقيت';

  @override
  String get wqtAlbdaya => 'وقت البداية';

  @override
  String get akhtrWqtAlbdaya => 'اختر وقت البداية';

  @override
  String get wqtAlnhaya => 'وقت النهاية';

  @override
  String get akhtrWqtAlnhaya => 'اختر وقت النهاية';

  @override
  String get iadadatAlmzayda4 => 'إعدادات المزايدة';

  @override
  String get yrjaIdkhalQymaShyha5 => 'يرجى إدخال قيمة صحيحة';

  @override
  String get alwswmAkhtyary4 => 'الوسوم (اختياري)';

  @override
  String get mthalNadrSrya => 'مثال: نادر، سريع';

  @override
  String get altmdydAltlqayy4 => 'التمديد التلقائي';

  @override
  String get auction25 => 'تمديد المزاد عند وجود مزايدة في اللحظات الأخيرة';

  @override
  String get mdaAltmdydBaldqayq4 => 'مدة التمديد بالدقائق';

  @override
  String get almhlaYjbAnTkwnByn7 => 'المهلة يجب أن تكون بين 3 و 5 دقائق';

  @override
  String get auction26 => 'شروط المزاد';

  @override
  String get auction27 => 'مزاد مشروط بعربون';

  @override
  String get no62 =>
      'الفائز يدفع عربوناً خلال 60 دقيقة ثم يسدد الباقي خلال المدة المختارة';

  @override
  String get ok4 =>
      'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…';

  @override
  String get now4 => 'فزت بالمزاد — ادفع العربون الآن';

  @override
  String get altyrMhjwzLkAkmlAlsdad => 'الطير محجوز لك — أكمل السداد';

  @override
  String get auction29 => 'فزت بالمزاد — أكمل الشراء';

  @override
  String auction30(int length) {
    return 'سيتم إنهاء المزاد فوراً وترسية جميع الطيور ($length) على أعلى مز…';
  }

  @override
  String get auction31 =>
      'سيتم إنهاء المزاد فوراً وترسيته على أعلى مزايد. إذا لم توجد مزايدات سيُعتبر الطي…';

  @override
  String no63(Object percent, Object days) {
    return 'عند الفوز: ادفع عربون $percent% خلال 60 دقيقة، ثم الباقي خلال $days يوم';
  }

  @override
  String get no64 =>
      'عند الفوز: ادفع العربون خلال 60 دقيقة، ثم الباقي خلال المدة التي حددها البائع';

  @override
  String get mzaydaAadya => 'مزايدة عادية';

  @override
  String get no65 => 'سداد كامل القيمة خلال 48 ساعة عند الفوز';

  @override
  String get mzaydaMshrwtaBarbwn => 'مزايدة مشروطة بعربون';

  @override
  String get no66 =>
      'ساعة عند الفوز) أو مزايدة مشروطة بعربون (سداد عربون خلال 60 دقيقة';

  @override
  String get no67 => 'لحجز الطير، ثم الباقي خلال المدة الآتية).';

  @override
  String get singleType3 => 'مزاد فردي';

  @override
  String get tayrWahdAlsarYbdaMn =>
      'طائر واحد — السعر يبدأ من تسعيرتك ويرتفع بالمزايدات';

  @override
  String get multipleType4 => 'مزاد متعدد';

  @override
  String get multipleType5 =>
      'طيور متعددة في مزاد واحد — كل طائر له سعر ومزايدات مستقلة';

  @override
  String get pairType6 => 'مزاد الزوج';

  @override
  String get tayranBsarWahdMshtrkThkran =>
      'طائران بسعر واحد مشترك — ذكران أو أنثيان أو مختلطان';

  @override
  String get racingType9 => 'مزاد سباق (One Loft Race)';

  @override
  String get view =>
      'عدة طيور سباق — مزايدة مستقلة لكل طائر، مع عرض نتائج وتصنيف السباقات السابقة';

  @override
  String get auction32 => 'نتيجة المزاد';

  @override
  String get active4 => 'لم يعد هذا الفوز نشطاً';

  @override
  String get anthtMhlaSdadAlmblghAlmtbqy =>
      'انتهت مهلة سداد المبلغ المتبقي وتم خصم العربون بالكامل لصالح البائع.';

  @override
  String get cancel3 =>
      'تم إلغاء الفوز أو ترسية المزاد على مزايد آخر. راجع الإشعارات لمزيد من التفاصيل.';

  @override
  String get alarbwnQydAlmrajaa => 'العربون قيد المراجعة';

  @override
  String get tmRfdIthbatAlarbwn => 'تم رفض إثبات العربون';

  @override
  String submit2(Object rejectionReason) {
    return 'السبب: $rejectionReason يمكنك إعادة الإرسال قبل انتهاء المهلة.';
  }

  @override
  String get submit3 => 'يمكنك إعادة إرسال إثبات صحيح قبل انتهاء المهلة.';

  @override
  String get altyrMhjwzBasmk => 'الطير محجوز باسمك 🎉';

  @override
  String get tmQbwlAlarbwnWqflAltyr =>
      'تم قبول العربون وقفل الطير من أي مزايدة أخرى. أكمل سداد المبلغ المتبقي قبل انتها…';

  @override
  String get view2 => 'عرض تفاصيل طلب الدفع';

  @override
  String get sdadAlmblghAlmtbqy => 'سداد المبلغ المتبقي';

  @override
  String get tmItmamAlshra => 'تم إتمام الشراء 🎉';

  @override
  String get tmAatmadAldfaWnqlMlkya =>
      'تم اعتماد الدفع ونقل ملكية الطير إليك. مبروك!';

  @override
  String get view3 => 'عرض تفاصيل طلب الدفع';

  @override
  String get submit4 => 'دفع المبلغ كاملاً وإرسال الإثبات';

  @override
  String get notAvailable3 => 'حالة غير متاحة';

  @override
  String get no68 => 'لا يمكن عرض حالة هذا العنصر حالياً. حاول التحديث.';

  @override
  String get mzaydtkAlfayza => 'مزايدتك الفائزة:';

  @override
  String get auction33 =>
      'مدة السداد ونسبة العربون ثابتتان — حددهما البائع عند إنشاء المزاد.';

  @override
  String get nsbaAlarbwnTatmdAlaAlmda =>
      'نسبة العربون تعتمد على المدة التي تختارها — المدد يحددها البائع مسبقاً.';

  @override
  String get no69 => 'اضغط لاختيار صورة أو ملف الإثبات';

  @override
  String get mzaydtkAlfayza2 => 'مزايدتك الفائزة';

  @override
  String get almblghAlmtbqy => 'المبلغ المتبقي';

  @override
  String get almblghAlmtlwb => 'المبلغ المطلوب:';

  @override
  String get no70 => 'ملاحظة (اختياري)';

  @override
  String get auction34 => 'مزاداتي الفائزة';

  @override
  String get auction35 => 'مزاداتي الفائزة';

  @override
  String get bantzarAlarbwnDqyqa => 'بانتظار العربون — 60 دقيقة';

  @override
  String get mhjwzBantzarSdadAlmtbqy => 'محجوز — بانتظار سداد المتبقي';

  @override
  String get mktmlTmNqlAlmlkya => 'مكتمل — تم نقل الملكية';

  @override
  String get bantzarMrajaaAldfa => 'بانتظار مراجعة الدفع';

  @override
  String get bantzarAldfaAlkaml => 'بانتظار الدفع الكامل';

  @override
  String get shrwtAlbaya => 'شروط البائع';

  @override
  String get edit4 => 'تعديل الشرط';

  @override
  String get add15 => 'إضافة شرط جديد';

  @override
  String get alanwan => 'العنوان';

  @override
  String get mtlwb5 => 'مطلوب';

  @override
  String get mthalSyasaAlirjaa => 'مثال: سياسة الإرجاع';

  @override
  String get mtlwb6 => 'مطلوب';

  @override
  String get aktbTfasylAlshrtHna => 'اكتب تفاصيل الشرط هنا...';

  @override
  String get add16 => 'إضافة الشرط';

  @override
  String get rqmAlaybanAwAlhsab => 'رقم الآيبان أو الحساب';

  @override
  String get instaBay => 'إنستا باي';

  @override
  String get save6 => 'محفظة نقدية';

  @override
  String get save7 => 'رقم المحفظة';

  @override
  String get mwadSdadAlwdyaa => 'موعد سداد الوديعة';

  @override
  String get no71 => 'اختر موعد الاستحقاق';

  @override
  String get mdaSdadAlarbwn => 'مدة سداد العربون';

  @override
  String get no72 => 'في حال عدم دفع الفائز للعربون خلال 60 دقيقة';

  @override
  String get auction36 => 'إعادة فتح المزاد لمدة قصيرة (6 ساعات)';

  @override
  String get previous3 => 'ترسية الطير على المزايد السابق (بنفس سعره)';

  @override
  String get fwdafwn => 'فودافون';

  @override
  String get no73 => 'اتصالات';

  @override
  String get awrnj => 'أورنج';

  @override
  String get sbbAlrfdAkhtyary2 => 'سبب الرفض (اختياري)';

  @override
  String get bantzarMrajatk => 'بانتظار مراجعتك';

  @override
  String get matmdAltyrMhjwzLlfayz => 'معتمد — الطير محجوز للفائز';

  @override
  String get mrfwd2 => 'مرفوض';

  @override
  String km2(Object value, Object distanceKm) {
    return '$value · $distanceKm كم';
  }

  @override
  String get racingType10 => 'اسم السباق/المحطة';

  @override
  String get mtlwb7 => 'مطلوب';

  @override
  String get racingType11 => 'تاريخ السباق';

  @override
  String get almsafaKmAkhtyary => 'المسافة (كم) - اختياري';

  @override
  String get altrtybAlmrkz => 'الترتيب/المركز';

  @override
  String get enterValidNumber3 => 'أدخل رقمًا صحيحًا أكبر من صفر';

  @override
  String get tlbTwkyl => 'طلب توكيل';

  @override
  String get shrwtAltwkyl => 'شروط التوكيل';

  @override
  String get btqdymHthaAltlbAqrBan =>
      'بتقديم هذا الطلب، أقر بأن جميع البيانات والمستندات المقدمة صحيحة';

  @override
  String get cancel4 =>
      'وكاملة، وأتفهم أن أي معلومات مضللة قد تؤدي إلى رفض الطلب أو إلغاء';

  @override
  String get no74 => 'التوكيل لاحقاً. أوافق على التقيد بسياسات وأنظمة منصة PP';

  @override
  String get no75 =>
      'الخاصة بالوكلاء، وأتحمل المسؤولية الكاملة عن الأنشطة التي تجري';

  @override
  String get basmyFyAlmhafzaAlmkhssa => 'باسمي في المحافظة المخصصة.';

  @override
  String get akhtyarMlf => 'اختيار ملف';

  @override
  String get alswraAlshkhsya => 'الصورة الشخصية';

  @override
  String get asmAlwkyl => 'اسم الوكيل';

  @override
  String get rqmWatsab => 'رقم واتساب';

  @override
  String get asmAlnadyAltabaLh => 'اسم النادي التابع له';

  @override
  String get mthalJmayaAlabtalAlmhtrfynBasywt =>
      'مثال: جمعية الأبطال المحترفين بأسيوط';

  @override
  String get nbthaTaryfya => 'نبذة تعريفية';

  @override
  String get aktbNbthaMkhtsraAnKhbrtk =>
      'اكتب نبذة مختصرة عن خبرتك وسبب تقديمك لهذا الطلب...';

  @override
  String get aljnsyaAldwla => 'الجنسية / الدولة';

  @override
  String get almhafza => 'المحافظة';

  @override
  String get no76 => 'لا توجد محافظات متاحة';

  @override
  String get akhtrAlmhafza => 'اختر المحافظة';

  @override
  String get yrjaAkhtyarAlmhafza => 'يرجى اختيار المحافظة';

  @override
  String get hsabBnky => 'حساب بنكي';

  @override
  String get nfthAlmkhzwn => 'نفذ المخزون';

  @override
  String get now6 => 'اطلب الآن';

  @override
  String get nfthAlmkhzwn2 => 'نفذ المخزون';

  @override
  String get errorOccurred9 => 'حدث خطأ أثناء الطلب';

  @override
  String get qtaa2 => '/ قطعة';

  @override
  String get no77 => 'ملاحظة (اختياري)';

  @override
  String get no78 => 'ملاحظة للإدارة (اختياري)';

  @override
  String get alsaaat => 'الساعات';

  @override
  String get no79 => 'الوكلاء';

  @override
  String get klAlmarkat => 'كل الماركات';

  @override
  String get alsaaatAlilktrwnya => 'الساعات الإلكترونية';

  @override
  String get search5 => 'ابحث عن ساعة...';

  @override
  String view4(int shown, int total) {
    return 'عرض $shown من $total ساعة';
  }

  @override
  String get no80 => 'لا توجد ساعات متاحة حالياً';

  @override
  String get no81 => 'لا توجد ساعات مطابقة';

  @override
  String get klAldwl => 'كل الدول';

  @override
  String view5(int shown, int total) {
    return 'عرض $shown من $total غرفة';
  }

  @override
  String get pointsLabel2 => 'ربح نقاط';

  @override
  String get pointsLabel3 => 'صرف نقاط';

  @override
  String get no82 => 'انتهاء صلاحية';

  @override
  String get tsjylHsab => 'تسجيل حساب';

  @override
  String get auction37 => 'إتمام مزاد';

  @override
  String get mkafaaQymaAltlb => 'مكافأة قيمة الطلب';

  @override
  String get mkafaaItmamAltlb => 'مكافأة إتمام الطلب';

  @override
  String get auction38 => 'نشر مزاد';

  @override
  String get rating2 => 'تقييم مستلم';

  @override
  String get qbwlIhala => 'قبول إحالة';

  @override
  String get awlMzaydaMktmla => 'أول مزايدة مكتملة';

  @override
  String get fayzBalmwsm => 'فائز بالموسم';

  @override
  String get thwylKashbak => 'تحويل كاشباك';

  @override
  String get shraShara => 'شراء شارة';

  @override
  String get edit5 => 'تعديل إداري';

  @override
  String get notSpecified2 => 'مصدر غير محدد';

  @override
  String get nqta => 'نقطة';

  @override
  String get mkafaaTrhybyaBadTsjylAlhsab => 'مكافأة ترحيبية بعد تسجيل الحساب.';

  @override
  String get pointsLabel4 => 'نقاط فزت بها من عجلة الحظ.';

  @override
  String get auction39 => 'مكافأة مرتبطة بإتمام عملية مزاد.';

  @override
  String get mkafaaMhswbaBnaAlaQyma => 'مكافأة محسوبة بناء على قيمة الطلب.';

  @override
  String get mkafaaIdafyaBsbbItmamAltlb => 'مكافأة إضافية بسبب إتمام الطلب.';

  @override
  String get pointsLabel5 => 'نقاط تمت إضافتها بسبب نشر مزاد.';

  @override
  String get pointsLabel6 => 'نقاط بسبب تقييم مرتبط بحسابك.';

  @override
  String get mkafaaBsbbQbwlIhalaAw => 'مكافأة بسبب قبول إحالة أو دعوة.';

  @override
  String get mkafaaAwlMzaydaMktmla => 'مكافأة أول مزايدة مكتملة.';

  @override
  String get mkafaaMrtbtaBntyjaAwFwz => 'مكافأة مرتبطة بنتيجة أو فوز في موسم.';

  @override
  String get pointsLabel7 => 'تحويل من رصيد الكاشباك إلى نقاط.';

  @override
  String get pointsLabel8 => 'خصم نقاط لشراء شارة.';

  @override
  String get edit6 => 'تعديل تم إجراؤه من الإدارة.';

  @override
  String get save8 => 'تم تسجيل هذه الحركة في محفظة النقاط.';

  @override
  String add17(Object points, Object value) {
    return 'تمت إضافة $points نقطة إلى رصيدك. السبب: $value. بعد هذه العملي…';
  }

  @override
  String tmKhsmNqtaMnRsydk(Object points, Object value) {
    return 'تم خصم $points نقطة من رصيدك. السبب: $value. بعد هذه العملية أص…';
  }

  @override
  String tghyrRsydkBqymaNqtaAlsbb(Object points, Object value) {
    return 'تغير رصيدك بقيمة $points نقطة. السبب: $value. الرصيد بعد العملي…';
  }

  @override
  String get pointsLabel9 => 'تفاصيل حركة النقاط';

  @override
  String get mathaYanyHtha => 'ماذا يعني هذا؟';

  @override
  String get tfasylAlamlya => 'تفاصيل العملية';

  @override
  String get alsbb => 'السبب';

  @override
  String get nwaAlhrka => 'نوع الحركة';

  @override
  String get pointsLabel10 => 'عدد النقاط';

  @override
  String get alrsydBadAlamlya => 'الرصيد بعد العملية';

  @override
  String get almsdr => 'المصدر';

  @override
  String get shrhAlmsdr => 'شرح المصدر';

  @override
  String get kwdAlmsdr => 'كود المصدر';

  @override
  String get rqmAlmsdr => 'رقم المصدر';

  @override
  String get rqmAlamlya => 'رقم العملية';

  @override
  String get rqmAlmlf => 'رقم الملف';

  @override
  String get altarykhWalwqt => 'التاريخ والوقت';

  @override
  String view6(Object shown, int length) {
    return 'عرض $shown من $length مزاد';
  }

  @override
  String get no83 => 'لا توجد مزادات مطابقة';

  @override
  String view7(int length) {
    return 'عرض جميع المزادات ($length)';
  }

  @override
  String get no84 => 'ابحث بالاسم أو المنشأ...';

  @override
  String view8(Object shown, int length) {
    return 'عرض $shown من $length مزاد';
  }

  @override
  String get no85 => 'لا توجد مزادات مطابقة';

  @override
  String get klAldwl2 => 'كل الدول';

  @override
  String get no86 => 'ابحث بالاسم أو الدولة...';

  @override
  String view9(Object shown, int length) {
    return 'عرض $shown من $length مربي';
  }

  @override
  String get no87 => 'لا يوجد مربيون مطابقون';

  @override
  String get search6 => 'ابحث بالعنوان أو الوصف أو رقم الحلقة...';

  @override
  String view10(Object shown, int length) {
    return 'عرض $shown من $length مزاد قادم';
  }

  @override
  String get no88 => 'لا توجد مزادات قادمة مطابقة';

  @override
  String view11(int length) {
    return 'عرض جميع المزادات ($length)';
  }

  @override
  String get search7 => 'ابحث في المزادات...';

  @override
  String get no89 => 'لا توجد مزادات مطابقة';

  @override
  String get search8 => 'ابحث في منتجاتك...';

  @override
  String get no90 => 'لا توجد منتجات بعد';

  @override
  String get no91 => 'لا توجد منتجات مطابقة';

  @override
  String get search9 => 'ابحث باسم الطائر أو رقم الدبلة...';

  @override
  String view12(int shown, int total) {
    return 'عرض $shown من $total طائر';
  }

  @override
  String get no92 => 'لا توجد طيور في المتجر';

  @override
  String get no93 => 'لا توجد طيور مطابقة';

  @override
  String view13(int length) {
    return 'عرض جميع الطيور ($length)';
  }

  @override
  String get qymaAlfwzAlkamla => 'قيمة الفوز الكاملة';

  @override
  String alarbwnAlmdfwaYwm(Object depositTierDays) {
    return 'العربون المدفوع ($depositTierDays يوم)';
  }

  @override
  String get alarbwnAlmdfwa2 => 'العربون المدفوع';

  @override
  String get tarykhDfaAlarbwn => 'تاريخ دفع العربون';

  @override
  String get almtbqyHthaAltlb => 'المتبقي (هذا الطلب)';

  @override
  String get alajyal => 'الأجيال';

  @override
  String get no94 => 'الأسلاف';

  @override
  String get altayr3 => 'الطائر';

  @override
  String get tathrtAlqraa => 'تعذّرت القراءة';

  @override
  String get save9 => 'تعذّر حفظ الشجرة';

  @override
  String get edit7 => 'تعديل شجرة النسب';

  @override
  String get add18 => 'إضافة شجرة النسب';

  @override
  String get altayrAlaslyRqmAldblaMtlwb => 'الطائر الأصلي — رقم الدبلة مطلوب';

  @override
  String get save10 => 'حفظ الشجرة';

  @override
  String get altayrFqt => 'الطائر فقط';

  @override
  String hta(Object value) {
    return 'حتى $value';
  }

  @override
  String shhadaNsb2(Object exportKey) {
    return 'شهادة نسب $exportKey';
  }

  @override
  String get fshlTsdyrAlswra => 'فشل تصدير الصورة';

  @override
  String get fshlTsdyrMlf => 'فشل تصدير ملف PDF';

  @override
  String get pedigreeImageSaved => 'تم حفظ الصورة في معرض الصور';

  @override
  String get pedigreeImageSaveFailed =>
      'تعذر حفظ الصورة في المعرض، تحقق من إذن الوصول للصور';

  @override
  String get pedigreePdfSaved => 'تم حفظ ملف PDF في الموقع الذي اخترته';

  @override
  String get pedigreeExportImageTitle => 'تصدير صورة شهادة النسب';

  @override
  String get pedigreeExportPdfTitle => 'تصدير ملف PDF لشهادة النسب';

  @override
  String get pedigreeExportFileNameLabel => 'اسم الملف';

  @override
  String get pedigreeExportFileNameRequiredError => 'أدخل اسم الملف';

  @override
  String get pedigreeExportShareHint =>
      'بعد حفظ الاسم، اختر الحفظ في الملفات أو إنستغرام أو فيسبوك أو واتساب أو أي تطبيق آخر متوافق.';

  @override
  String get pedigreeChooseTemplateTitle => 'اختر قالب الشهادة';

  @override
  String get pedigreeChooseTemplateHint =>
      'اضغط على أيقونة العين لمعاينة شكل الشهادة، ثم اضغط \"اضغط للاختيار\" لاختيار القالب';

  @override
  String get pedigreeTemplatesMaxGenerationsNotice =>
      'جميع القوالب تدعم حتى 7 أجيال';

  @override
  String get pedigreeTemplateDetailed => 'التفصيلي';

  @override
  String get pedigreeTemplateDetailedDescription =>
      'صورة الطائر وبيانات التواصل الكاملة للمالك مع شجرة أجيال قابلة لتغيير الألوان';

  @override
  String get pedigreeTemplateClassicFrame => 'الإطار الكلاسيكي';

  @override
  String get pedigreeTemplateClassicFrameDescription =>
      'إطار ذهبي مع بطاقات مظللة مرتبطة بخطوط النسب';

  @override
  String get pedigreeTemplateModernBadge => 'الشارة الحديثة';

  @override
  String get pedigreeTemplateModernBadgeDescription =>
      'بطاقة دائرية الحواف بصورة مستديرة وشعار الحظيرة';

  @override
  String get pedigreeTemplateMaroonLedger => 'السجل الكستنائي';

  @override
  String get pedigreeTemplateMaroonLedgerDescription =>
      'سجل بحدود كستنائية مع تسميات ذكر/أنثى';

  @override
  String get pedigreeTemplateOriginLedger => 'سجل المنشأ';

  @override
  String get pedigreeTemplateOriginLedgerDescription =>
      'سجل بسيط مع عنوان فرعي لمنشأ الحظيرة';

  @override
  String get akhtrMrbaaWahdaAlaAlaql =>
      'اختر مربعاً واحداً على الأقل وحدد موضعه';

  @override
  String get yjbThdydAhdAlmrbaatBaatbarh =>
      'يجب تحديد أحد المربعات باعتباره الطائر نفسه';

  @override
  String get no95 => 'لا يمكن اختيار نفس الموضع لأكثر من مربع';

  @override
  String get adkhlRqmAlhlqaLklMrba => 'أدخل رقم الحلقة لكل مربع محدد';

  @override
  String get mrajaaAlshjraAlkamla => 'مراجعة الشجرة الكاملة';

  @override
  String get almwdaFyAlshjra => 'الموضع في الشجرة';

  @override
  String get rqmAlhlqa => 'رقم الحلقة *';

  @override
  String get no96 => 'الاسم (اختياري)';

  @override
  String get lmYtmRfaShhadaNsb => 'لم يتم رفع شهادة نسب لهذا الطائر بعد';

  @override
  String get no97 => 'لا توجد شهادات نسب لهذا الطائر بعد';

  @override
  String get auction40 => 'من تفاصيل المزاد';

  @override
  String get view14 => 'افتح تفاصيل أي مزاد واضغط على زر \"عرض شهادة النسب\"';

  @override
  String get mnBtaqaAltayr => 'من بطاقة الطائر';

  @override
  String get afthBtaqaAltayrWadghtAla =>
      'افتح بطاقة الطائر واضغط على زر \"شهادة النسب\"';

  @override
  String get altywrAlmwthqa => 'الطيور الموثّقة';

  @override
  String get shhadatAlnsbAlmwthqaTzhrBshara =>
      'شهادات النسب الموثّقة تظهر بشارة خضراء على بطاقة الطائر';

  @override
  String get save11 => 'تعذر حفظ التعديلات';

  @override
  String get mthal2 => 'مثال: EG 3603-2022';

  @override
  String get asmAltayrAkhtyary => 'اسم الطائر (اختياري)';

  @override
  String get asmAlmalkAkhtyary => 'اسم المالك (اختياري)';

  @override
  String get no98 => 'نوع السلالة (اختياري)';

  @override
  String get racingType12 => 'نتائج السباق';

  @override
  String get mthal3 => 'مثال: 30th 200km 1602p';

  @override
  String get akhtrMnTywrk => 'اختر من طيورك';

  @override
  String get no99 => 'ابحث برقم الحلقة أو الاسم';

  @override
  String get no100 => 'الاتحاد';

  @override
  String get alsna => 'السنة';

  @override
  String get alrqm => 'الرقم';

  @override
  String get search10 => 'ابحث عن الدولة';

  @override
  String get submit5 => 'تم إرسال طلب شراء النقاط، بانتظار مراجعة الإدارة';

  @override
  String get adkhlMdyntk => 'أدخل مدينتك';

  @override
  String get alrqmAlqwmy => 'الرقم القومي';

  @override
  String get adkhlAlrqmAlqwmy => 'أدخل الرقم القومي';

  @override
  String get alanwan2 => 'العنوان';

  @override
  String get adkhlAnwank => 'أدخل عنوانك';

  @override
  String get tnzylKswra => 'تنزيل كصورة';

  @override
  String get exportAsPdf => 'تنزيل PDF';

  @override
  String get chooseExportFormat => 'اختر صيغة التنزيل';

  @override
  String get saveSuccess => 'تم الحفظ بنجاح';

  @override
  String get saveFailed => 'تعذر الحفظ';

  @override
  String get saveCancelled => 'تم إلغاء عملية الحفظ';

  @override
  String get selectResults => 'تحديد';

  @override
  String get cancelSelection => 'إلغاء التحديد';

  @override
  String downloadSelectedCount(int count) {
    return 'تحميل المحدد ($count)';
  }

  @override
  String get selectAllResults => 'تحديد الكل';

  @override
  String get nqlAlmlkya => 'نقل الملكية';

  @override
  String get nqlAlmlkya2 => 'نقل الملكية';

  @override
  String get search11 => 'ابحث باسم البائع أو رقم الهاتف';

  @override
  String get no101 => 'أضف ملاحظة للنقل...';

  @override
  String tfasylAlnql(Object id) {
    return 'تفاصيل النقل #$id';
  }

  @override
  String get malkAsly => 'مالك أصلي';

  @override
  String get rqmAlnql => 'رقم النقل';

  @override
  String get nwaAlnql => 'نوع النقل';

  @override
  String get rqmAlasl => 'رقم الأصل';

  @override
  String get auction41 => 'رقم الطير (مزاد)';

  @override
  String get hatfAlmrsl => 'هاتف المرسل';

  @override
  String get hatfAlmstlm => 'هاتف المستلم';

  @override
  String get tarykhAlnql => 'تاريخ النقل';

  @override
  String sjlMlkya(Object assetTitle) {
    return 'سجل ملكية: $assetTitle';
  }

  @override
  String get sjlNqlAlmlkya => 'سجل نقل الملكية';

  @override
  String get malkAsly2 => 'مالك أصلي';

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
    return 'الفائز: $winner • المدة: $days يوم • العربون: $amount';
  }

  @override
  String get agentConsentText =>
      'بتقديم هذا الطلب، أقر بأن جميع البيانات والمستندات المقدمة صحيحة وكاملة، وأتفهم أن أي معلومات مضللة قد تؤدي إلى رفض الطلب أو إلغاء التوكيل لاحقاً. أوافق على التقيد بسياسات وأنظمة منصة PP الخاصة بالوكلاء، وأتحمل المسؤولية الكاملة عن الأنشطة التي تجري باسمي في المحافظة المخصصة.';

  @override
  String get conditionalAuctionExplanation =>
      'لا توجد أي دفعة أثناء المزايدة. في المزاد المشروط يمكنك الاختيار بين مزايدة عادية (سداد كامل خلال 48 ساعة بعد الفوز) أو مزايدة مشروطة بعربون (سداد العربون خلال 60 دقيقة بعد الفوز لحجز الطير، ثم الباقي خلال المدة التي حددها البائع).';

  @override
  String auctionNumberLabel(Object id) {
    return 'مزاد رقم $id';
  }

  @override
  String depositProofPendingApproval(Object amount, Object days) {
    return 'تم إرسال إثبات دفع العربون ($amount — سداد خلال $days يوم). بانتظار موافقة البائع.';
  }

  @override
  String get deadlineExpired => 'انتهت المهلة';

  @override
  String durationDaysHours(int days, int hours) {
    return '$days يوم و $hours ساعة';
  }

  @override
  String distanceInKm(Object distance) {
    return '$distance كم';
  }

  @override
  String get migratedText001 => 'يجب تصوير فيديو الزاجل';

  @override
  String get migratedText002 => 'اختر التصنيف';

  @override
  String get migratedText003 => 'إضافة سجل سباق سابق';

  @override
  String get migratedText004 => 'إضافة صور';

  @override
  String get migratedText005 => 'يرجى تفعيل الإذن من إعدادات التطبيق للمتابعة';

  @override
  String get migratedText006 => 'لم تتم إضافة أي طيور بعد';

  @override
  String get migratedText007 => 'أضف طائر';

  @override
  String get migratedText008 =>
      'عند الفوز بالمزاد العادي، يجب على الفائز سداد قيمة الطير كاملة خلال 48 ساعة.';

  @override
  String get migratedText010 => 'أضف الطائر الأول للزوج';

  @override
  String get migratedText011 => 'أضف الطائر الأول';

  @override
  String get migratedText012 => 'أضف الطائر الثاني للزوج';

  @override
  String get migratedText013 => 'أضف الطائر الثاني';

  @override
  String get migratedText014 => 'لم تتم إضافة أي طيور سباق بعد';

  @override
  String get migratedText015 => 'مزاد السباق يتطلب طائرين على الأقل';

  @override
  String get migratedText016 => 'أضف طائر سباق';

  @override
  String get migratedText017 => 'لا يوجد سجل سباقات رسمي لهذا الطائر';

  @override
  String get migratedText018 => 'يرجى إضافة الطائر أولاً';

  @override
  String get migratedText019 => 'يرجى إدخال سعر ابتداء صحيح';

  @override
  String get migratedText020 => 'يرجى تحديد وقت البداية والنهاية';

  @override
  String get migratedText021 => 'وقت البداية يجب أن يكون في المستقبل';

  @override
  String get auctionStartHourInPastError =>
      'لا يمكن اختيار الساعة الحالية أو وقت سابق لبدء المزاد، يرجى اختيار وقت بعد ساعة على الأقل';

  @override
  String get migratedText022 => 'وقت النهاية يجب أن يكون بعد وقت البداية';

  @override
  String get migratedText023 => 'فشل رفع الصور، يرجى المحاولة مجدداً';

  @override
  String get migratedText024 => 'تم إنهاء المزاد وترسية النتائج';

  @override
  String get migratedText025 => 'إنهاء المزاد الآن';

  @override
  String get migratedText026 =>
      'سيتم إنهاء المزاد فوراً وترسيته على أعلى مزايد. إذا لم توجد مزايدات سيُعتبر الطير غير مباع. هل أنت متأكد؟';

  @override
  String get migratedText027 => 'إنهاء المزاد';

  @override
  String get migratedText028 => 'اختر نوع المزايدة';

  @override
  String get migratedText029 => 'سجل السباقات كما ذكره البائع';

  @override
  String get migratedText030 => 'اختر نوع المزاد';

  @override
  String get migratedText031 => 'حدد نوع المزاد الذي تريد إنشاءه';

  @override
  String get migratedText032 =>
      'تم إرسال إثبات العربون — بانتظار مراجعة البائع';

  @override
  String get migratedText033 =>
      'تم قبول العربون وقفل الطير من أي مزايدة أخرى. أكمل سداد المبلغ المتبقي قبل انتهاء المدة.';

  @override
  String get migratedText034 => 'المتبقي لدفع العربون';

  @override
  String get migratedText035 =>
      'عدم دفع العربون خلال المهلة يؤدي إلى إلغاء الفوز والحظر من المزايدة';

  @override
  String get migratedText036 => 'المتبقي لإتمام الدفع';

  @override
  String get migratedText037 => '1. مدة سداد المبلغ المتبقي';

  @override
  String get migratedText038 => '2. ادفع عبر إحدى طرق الدفع';

  @override
  String get migratedText039 => '3. ارفع إثبات الدفع';

  @override
  String get migratedText040 => 'إرسال إثبات العربون';

  @override
  String get migratedText041 => 'تم نسخ رقم الحساب';

  @override
  String get migratedText042 => 'طرق الدفع المتاحة';

  @override
  String get migratedText043 => 'المتبقي للسداد:';

  @override
  String get migratedText044 =>
      'عدم سداد المبلغ المتبقي خلال المدة = خسارة العربون بالكامل (100%) لصالح البائع.';

  @override
  String get migratedText045 => 'مزاد فوري — المطلوب دفع المبلغ كاملاً';

  @override
  String get migratedText046 => 'إرسال إثبات الدفع';

  @override
  String get migratedText050 => 'تعذر عرض صورة الإثبات';

  @override
  String get migratedText052 => 'لم تفز بأي مزاد بعد';

  @override
  String get migratedText053 => 'لا توجد شروط بعد';

  @override
  String get migratedText054 => 'أضف شروطك كبائع وستظهر على جميع مزاداتك';

  @override
  String get migratedText055 => 'أضف شرطاً';

  @override
  String get migratedText056 => 'اختر صورة الغلاف';

  @override
  String get migratedText057 =>
      'اختر مدة واحدة فقط — نسبة العربون ثابتة لكل مدة، ولا يمكن للمشتري تغييرها.';

  @override
  String get migratedText058 => 'تم إنشاء المزاد بنجاح!';

  @override
  String get migratedText059 => 'سيظهر مزادك للمشترين فور انتهاء مراجعته';

  @override
  String get migratedText060 => 'الذهاب للرئيسية';

  @override
  String get migratedText061 => 'PIGEON PLANET';

  @override
  String get migratedText062 => 'رفض إثبات العربون';

  @override
  String get migratedText063 => 'العربون (عربون المزاد المشروط)';

  @override
  String get migratedText064 => 'قبول وحجز الطير';

  @override
  String get migratedText067 => 'يرجى اختيار تاريخ السباق';

  @override
  String get migratedText068 => 'سجل سباق سابق';

  @override
  String get migratedText069 => 'يجب متابعة البائع أولاً';

  @override
  String get migratedText070 => 'تابع هذا البائع لتتمكن من التواصل معه';

  @override
  String get migratedText071 => 'العودة';

  @override
  String get migratedText072 => 'ابدأ المحادثة بإرسال رسالة';

  @override
  String get migratedText073 => 'لا توجد محادثات بعد';

  @override
  String get migratedText074 => 'تواصل مع البائعين من صفحة ملفاتهم الشخصية';

  @override
  String get migratedText075 => 'لا توجد شكاوى حتى الآن';

  @override
  String get migratedText076 => 'ملاحظة الإدارة';

  @override
  String get migratedText077 => 'تم إرسال طلبك بنجاح، سيتم المراجعة قريباً';

  @override
  String get migratedText078 =>
      'يرجى قراءة الشروط والمتطلبات التالية بعناية قبل تقديم طلب التوكيل';

  @override
  String get migratedText079 => 'أوافق على الشروط وأكمل الطلب';

  @override
  String get migratedText080 =>
      'لم يتم تحديد شروط بعد. يمكنك المتابعة وتقديم الطلب.';

  @override
  String get migratedText081 => 'إقرار الموافقة';

  @override
  String get migratedText082 => 'فشل رفع الملف، حاول مرة أخرى';

  @override
  String get migratedText083 => 'يرجى رفع صورة شخصية أولاً';

  @override
  String get migratedText084 => 'يرجى رفع وثيقة الهوية أولاً';

  @override
  String get migratedText085 => 'اختر الدولة';

  @override
  String get migratedText086 => 'تم الرفع بنجاح';

  @override
  String get migratedText087 => 'اضغط لاختيار صورة';

  @override
  String get migratedText088 => 'وثيقة الهوية / المستند';

  @override
  String get migratedText089 => 'اضغط لرفع صورة الهوية أو المستند';

  @override
  String get migratedText090 => 'تم إرسال إثبات الدفع، سيتم المراجعة قريباً';

  @override
  String get migratedText091 => 'رجوع';

  @override
  String get migratedText092 => 'اضغط لتشغيل الفيديو';

  @override
  String get migratedText093 => 'أرسل المبلغ وارفق صورة إيصال الدفع';

  @override
  String get migratedText094 =>
      'لا توجد وسائل دفع متاحة لهذه الساعة حالياً، تواصل مع الإدارة';

  @override
  String get migratedText095 => 'اختر وسيلة الدفع';

  @override
  String get migratedText096 => 'تم الرفع';

  @override
  String get migratedText097 => 'اضغط لإضافة صورة الإيصال';

  @override
  String get migratedText098 => 'كاميرا أو معرض الصور';

  @override
  String get migratedText099 => 'يرجى اختيار وسيلة الدفع أولاً';

  @override
  String get migratedText100 => 'الرجاء رفع صورة الإيصال أولاً';

  @override
  String get migratedText101 => 'تم نسخ البيانات';

  @override
  String get migratedText102 => 'اطلب أن تصبح وكيلاً';

  @override
  String get migratedText103 => 'المتاح فقط';

  @override
  String get migratedText104 => 'الساعة الإلكترونية';

  @override
  String get migratedText105 => 'لا يوجد وكلاء متاحون';

  @override
  String get migratedText106 => 'نفذ';

  @override
  String get migratedText107 => 'لا تتابع أحداً بعد';

  @override
  String get migratedText108 =>
      'ابحث عن مربيين وتابعهم لترى مزاداتهم ومنتجاتهم أولاً';

  @override
  String get migratedText109 => 'لا توجد اقتراحات حالياً';

  @override
  String get migratedText110 => 'تابع بائعين لتحصل على اقتراحات مشابهة';

  @override
  String get migratedText111 => 'اكتشف الحسابات النشطة والمميزة';

  @override
  String get migratedText112 => 'تعذّر تحميل الغرف';

  @override
  String get migratedText113 => 'تحقق من الاتصال وحاول مرة أخرى';

  @override
  String get migratedText114 => 'تحكم الغرف';

  @override
  String get migratedText115 => 'اعرض جميع الاحصائيات';

  @override
  String get migratedText116 => 'لا توجد لفات بعد';

  @override
  String get migratedText117 => 'ستظهر هنا نتائج لفات عجلة الحظ الخاصة بك';

  @override
  String get migratedText118 => 'جارٍ التحميل…';

  @override
  String get migratedText119 => 'قراءة الكل';

  @override
  String get migratedText120 => 'تفاصيل العربون';

  @override
  String get migratedText121 => 'تعديل النسب';

  @override
  String get migratedText122 => 'لم يتم العثور على شجرة النسب';

  @override
  String get migratedText123 => 'عرض شجرة النسب كاملة';

  @override
  String get migratedText124 => 'كل الحالات';

  @override
  String get migratedText125 => 'كل الألوان';

  @override
  String get migratedText126 => 'لا توجد شهادات نسب';

  @override
  String get migratedText127 => 'البيانات المستخرجة (OCR)';

  @override
  String get migratedText128 => 'لم يتم اكتشاف أي مربعات في الصورة بعد';

  @override
  String get migratedText129 => 'المراجعة اليدوية';

  @override
  String get migratedText130 => 'أدخل رقم حلقة الطائر الأصلي';

  @override
  String get migratedText131 => 'اختياري — اضغط للإضافة';

  @override
  String get migratedText132 => 'السابق';

  @override
  String get migratedText133 => 'عدد الأجيال المطلوب تصديرها';

  @override
  String get migratedText134 => 'حفظ كصورة';

  @override
  String get migratedText135 => 'رؤية شهادة النسب';

  @override
  String get migratedText136 => 'تعديل الشجرة';

  @override
  String get migratedText137 => 'شهادة نسب الحمام';

  @override
  String get migratedText138 => 'صورة الطائر غير متاحة';

  @override
  String get migratedText139 => 'بيانات مالك شهادة النسب';

  @override
  String get migratedText140 => 'لا توجد بيانات متاحة';

  @override
  String get migratedText141 => 'LOFT-Manager • PP';

  @override
  String get migratedText142 =>
      'حدد لكل مربع مكانه في شجرة النسب (الطائر، الأب، الأم...) وصحّح رقم الحلقة إن لزم. مربع واحد فقط يجب أن يكون \"الطائر نفسه\".';

  @override
  String get migratedText143 => 'حفظ الشجرة الكاملة';

  @override
  String get migratedText144 => 'تعذّرت قراءة هذا المربع';

  @override
  String get migratedText145 => 'تجاهل هذا المربع';

  @override
  String get migratedText146 => 'عرض النسب';

  @override
  String get migratedText147 => 'اكتشف الطيور الموثّقة';

  @override
  String get migratedText148 =>
      'يمكنك الاطلاع على شهادة نسب أي طائر من خلال صفحة تفاصيله';

  @override
  String get migratedText149 => 'كيفية الوصول';

  @override
  String get migratedText150 => 'إضافة سلف';

  @override
  String get migratedText151 => 'تعديل البيانات';

  @override
  String get migratedText152 => 'أدخل رقم الدبلة قبل الحفظ';

  @override
  String get migratedText153 => 'تعديل بيانات بطاقة النسب';

  @override
  String get migratedText154 => 'إضافة نتيجة سباق';

  @override
  String get migratedText155 => 'أضف صورة الطائر';

  @override
  String get migratedText156 => 'لا توجد طيور';

  @override
  String get migratedText157 => 'أضف طيورك وأشجار نسبها لعرضها هنا';

  @override
  String get migratedText158 =>
      'يحتاج التطبيق إذن الوصول إلى الكاميرا لمسح الرمز';

  @override
  String get migratedText159 => 'PP';

  @override
  String get migratedText160 => 'امسح للتحقق';

  @override
  String get migratedText161 => 'هوية رقمية موثّقة — PP';

  @override
  String get migratedText162 => 'العودة لطيوري';

  @override
  String get migratedText163 => 'وثائق النسب';

  @override
  String get migratedText164 => 'لا توجد وثائق نسب مرفوعة لهذا الطائر';

  @override
  String get migratedText165 => 'الصور';

  @override
  String get migratedText166 => 'EG-2024-001';

  @override
  String get migratedText167 =>
      'يجب إضافة ٤ صور على الأقل (حد أقصى ٨ صور) من زوايا مختلفة: جانبي، أمامي، من فوق، الحلقة';

  @override
  String get migratedText168 => 'اكتمل الحد الأدنى';

  @override
  String get migratedText169 => 'رمز التحقق الرقمي';

  @override
  String get migratedText170 => 'اضغط زر التسجيل للبدء';

  @override
  String get migratedText171 => 'جاري دمج مقاطع الفيديو...';

  @override
  String get migratedText172 => 'هذا قد يستغرق بضع ثوانٍ';

  @override
  String get migratedText173 => 'تخطي الفيديو والمتابعة';

  @override
  String get migratedText174 => 'تم التصوير بنجاح!';

  @override
  String get migratedText175 => 'تم دمج الفيديو وإضافة العلامة المائية';

  @override
  String get migratedText176 => 'عرض المعاينة';

  @override
  String get migratedText177 => 'اشترِ النقاط';

  @override
  String get migratedText178 => 'اختر باقة نقاط لشرائها نقداً';

  @override
  String get migratedText179 => 'لا توجد باقات نقاط متاحة حالياً';

  @override
  String get migratedText180 => 'طلب شراء نقاط معلق';

  @override
  String get migratedText181 => 'اشترِ الآن';

  @override
  String get migratedText182 =>
      'يمكنك إرفاق صورة أو ملف إثبات الدفع ليتمكن المشرف من مراجعته';

  @override
  String get migratedText183 =>
      'تم إنشاء الغرفة بنجاح، يمكنك التبديل إليها الآن';

  @override
  String get migratedText184 => 'تعديل رقم الهاتف';

  @override
  String get migratedText185 => 'حذف الملف الشخصي';

  @override
  String get migratedText186 =>
      'هل أنت متأكد من حذف هذا الملف الشخصي؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get migratedText187 => 'تم تحديث الملف الشخصي';

  @override
  String get migratedText188 => 'تم تحديث صورة الملف الشخصي';

  @override
  String get migratedText189 => 'تم تحديث رقم الهاتف';

  @override
  String get migratedText190 => 'حفظ التغييرات';

  @override
  String get migratedText191 => 'سيتم تعطيل هذا الحساب نهائياً';

  @override
  String get migratedText192 => 'تم تحديث الغرفة بنجاح';

  @override
  String get migratedText193 => 'تعديل الصورة';

  @override
  String get migratedText194 => 'الحالية';

  @override
  String get migratedText195 => 'حذف الغرفة';

  @override
  String get migratedText196 => 'لا توجد عروض متاحة الآن';

  @override
  String get migratedText197 => 'تابعنا للحصول على أحدث العروض والتخفيضات';

  @override
  String get migratedText198 => 'تم حفظ الصورة بنجاح';

  @override
  String get migratedText199 => 'تعذّر حفظ الصورة';

  @override
  String get migratedText200 => 'لا توجد نتائج لهذا السباق بعد';

  @override
  String get migratedText201 => 'المتسابق / الحلقة';

  @override
  String get migratedText202 => 'السرعة / المسافة';

  @override
  String get migratedText203 => 'لا توجد تقييمات أو تعليقات بعد';

  @override
  String get migratedText204 => 'أضف تقييمك';

  @override
  String get migratedText205 => 'أضف تعليقك';

  @override
  String get migratedText206 => 'تم استخدام كود الإحالة بنجاح! 🎉';

  @override
  String get migratedText207 => 'كود الإحالة الخاص بك';

  @override
  String get migratedText208 =>
      'شارك هذا الكود مع أصدقائك وأرباح مكافآت عند تسجيلهم';

  @override
  String get migratedText209 => 'تم نسخ رابط المشاركة';

  @override
  String get migratedText210 => 'نسخ رابط المشاركة';

  @override
  String get migratedText211 => 'تم نسخ الكود';

  @override
  String get migratedText212 => 'استخدام كود إحالة';

  @override
  String get migratedText213 => 'أدخل كود إحالة صديق للحصول على مكافأة';

  @override
  String get migratedText214 => 'استخدام الكود';

  @override
  String get migratedText215 => 'إضافة منتج';

  @override
  String get migratedText216 => 'اضغط + لإضافة منتجك الأول';

  @override
  String get migratedText217 => 'جاري رفع الصور...';

  @override
  String get migratedText218 => 'سيظهر المنتج للمشترين في المتجر';

  @override
  String get migratedText219 => 'لا توجد باقة نشطة — ستُرفض عملية النشر';

  @override
  String get migratedText220 => 'حذف المنتج';

  @override
  String get migratedText221 => 'معروض';

  @override
  String get migratedText222 => 'اختر باقتك';

  @override
  String get migratedText223 => 'اشترك لتتمكن من إنشاء المزادات';

  @override
  String get migratedText224 => 'لا توجد باقات متاحة حالياً';

  @override
  String get migratedText225 => 'الباقات المتاحة';

  @override
  String get migratedText226 => 'طلب اشتراك معلق';

  @override
  String get migratedText227 => 'النقاط المتبقية';

  @override
  String get migratedText228 => 'نقاطك على وشك النفاد، جدد اشتراكك قريباً';

  @override
  String get migratedText229 => 'تم نقل الملكية بنجاح';

  @override
  String get migratedText230 => 'الطير المراد نقله';

  @override
  String get migratedText231 => 'طير';

  @override
  String get migratedText232 => 'المستلم';

  @override
  String get migratedText233 => 'تأكيد نقل الملكية';

  @override
  String get migratedText234 => 'لا يوجد سجل نقل ملكية بعد';

  @override
  String get migratedText235 =>
      'فشل رفع فيديو الزاجل، تحقق من الاتصال بالإنترنت وحاول مرة أخرى';

  @override
  String fileSizeKilobytes(Object name, Object size) {
    return '$name ($size ك.ب)';
  }

  @override
  String get sellerLoftNameLabel => 'اسم اللوفت';

  @override
  String get sellerLoftNameHint => 'أدخل اسم اللوفت';

  @override
  String get sellerLoftNameHelper =>
      'الاسم الذي يظهر للمشترين للوفت أو المتجر الخاص بك';

  @override
  String get sellerLoftNameRequiredError => 'اسم اللوفت مطلوب';

  @override
  String loftNameEditDaysRemaining(int count) {
    return 'لا يزال بإمكانك تغيير اسم اللوفت — متبقي $count يومًا';
  }

  @override
  String get loftNameEditLastDay => 'اليوم الأخير لتغيير اسم اللوفت';

  @override
  String get loftNameEditLocked =>
      'انتهت مهلة الـ60 يومًا لتغيير اسم اللوفت. تواصل مع الدعم إذا كنت بحاجة لتعديله.';

  @override
  String get loftDrawerAllPigeons => 'حمامي';

  @override
  String get loftDrawerStock => 'ستوك';

  @override
  String get loftDrawerFlying => 'طيران';

  @override
  String get loftDrawerStatusSection => 'حالة الطيور';

  @override
  String get loftDrawerDead => 'مات';

  @override
  String get loftDrawerLost => 'مفقود';

  @override
  String get loftDrawerSold => 'مباع';

  @override
  String get loftDrawerLostOlr => 'مفقود في OLR';

  @override
  String get loftDrawerActiveRace => 'موجود في OLR';

  @override
  String get loftDrawerMedicationLog => 'جدول الادويه لحمامي';

  @override
  String get loftDrawerProfile => 'الملف الشخصي';

  @override
  String get loftDrawerPackages => 'خطه اشتراك الباقة';

  @override
  String get pedigreePackagesTitle => 'باقات النسب';

  @override
  String get pedigreePackagesSubtitle => 'اشترك لتتمكن من إضافة طيور للنسب';

  @override
  String get pedigreePackagesEmptyCatalog => 'لا توجد باقات نسب متاحة حالياً';

  @override
  String pedigreePackagesQuotaFeature(Object limit) {
    return 'حتى $limit طائر';
  }

  @override
  String get pedigreePackagesRemainingBirdsLabel => 'الطيور المتبقية';

  @override
  String get pedigreePackagesLowQuotaWarning =>
      'حصة الطيور في باقتك على وشك النفاد، جدد قريباً';

  @override
  String get pedigreePackagesExhaustedWarning =>
      'نفدت حصة الطيور في باقتك. جدد الباقة لإضافة المزيد من الطيور.';

  @override
  String get pedigreePackagesNoActiveMessage =>
      'لا توجد باقة نسب نشطة. اشترك بالأسفل لتبدأ في إضافة الطيور.';

  @override
  String get pedigreePackagesRenewCta => 'تجديد';

  @override
  String get close => 'إغلاق';

  @override
  String get addBirdToMyLoft => 'إضافة الطائر إلى لوفتي';

  @override
  String get loftRequestPendingLabel => 'طلب الإضافة قيد الانتظار';

  @override
  String get loftRequestSentSuccessMessage =>
      'تم إرسال طلب الإضافة، بانتظار موافقة المالك';

  @override
  String get loftAdditionRequestsTitle => 'طلبات إضافة الطيور للوفت';

  @override
  String get loftAdditionRequestsIncomingTab => 'واردة';

  @override
  String get loftAdditionRequestsSentTab => 'مرسلة';

  @override
  String loftAdditionRequestFrom(Object name) {
    return 'طلب من $name';
  }

  @override
  String loftAdditionRequestOwner(Object name) {
    return 'المالك: $name';
  }

  @override
  String get approve => 'موافقة';

  @override
  String get rejectLoftAdditionRequestTitle => 'رفض طلب الإضافة';

  @override
  String get rejectionReasonOptional => 'سبب الرفض (اختياري)';

  @override
  String get noIncomingLoftRequests =>
      'لا توجد طلبات واردة لإضافة طيور إلى لوفتك';

  @override
  String get noSentLoftRequests => 'لم ترسل أي طلبات إضافة إلى لوفت';

  @override
  String get scanBirdQrDrawerTile => 'مسح QR الطائر';

  @override
  String get auctionUrgencyFiveMin =>
      'آخر 5 دقائق! كل مزايدة تمنحك نقاط ذهبية ووسام \"يشعل النهاية\"';

  @override
  String get auctionUrgencyTenMin =>
      'آخر 10 دقائق! يمكنك تحدي أحد المنافسين الآن';

  @override
  String get challengeBidderButton => 'تحدي';

  @override
  String get challengeBidderTitle => 'تحدي مزايد';

  @override
  String get challengeBidderPrompt => 'اختر مزايداً لتتحداه على هذا الطائر';

  @override
  String get challengeBidderSent => 'تم إرسال التحدي!';

  @override
  String get challengeBidderNoRivals =>
      'لا يوجد مزايدون آخرون على هذا العنصر حالياً';

  @override
  String get challengeReceivedBanner =>
      'تم تحديك من مزايد آخر! قدّم عرضاً أقوى قبل انتهاء الوقت.';

  @override
  String get pickRivalButton => 'اختر خصماً';

  @override
  String get pickRivalTitle => 'اختيار خصم';

  @override
  String get pickRivalPrompt =>
      'اختر مزايداً ليكون خصمك — سنُخطرك عند مزايدته من جديد، وستحصل على مكافأة إذا فزت عليه';

  @override
  String get pickRivalSent => 'تم اختيار الخصم!';

  @override
  String get pickRivalNoRivals => 'لا يوجد مزايدون آخرون على هذا العنصر حالياً';

  @override
  String get pickRivalChooseTab => 'اختيار خصم';

  @override
  String get pickRivalMyPickTab => 'خصمي الحالي';

  @override
  String pickRivalCurrentLabel(Object name) {
    return 'خصمك الحالي: $name';
  }

  @override
  String get pickRivalNonePickedYet => 'لم تختر خصماً بعد على هذا العنصر';

  @override
  String get pickRivalChangeHint => 'افتح تبويب \"اختيار خصم\" لتغيير اختيارك';

  @override
  String get roomPrivacyTitle => 'خصوصية المزاد';

  @override
  String get roomPrivacyToggleLabel => 'مشتركي غرفتي فقط';

  @override
  String get roomPrivacyToggleSubtitle =>
      'عند التفعيل، لن يرى هذا المزاد إلا العملاء المتابعون لك. اتركه مغلقاً ليكون المزاد عاماً للجميع.';

  @override
  String get auctionTargetLabel => 'هدف الإدارة';

  @override
  String get auctionTargetReachedLabel => 'تم الوصول للهدف!';

  @override
  String get auctionTargetPrizeTypeBadge => 'شارة مميزة';

  @override
  String get auctionTargetPrizeTypeDiscount => 'كوبون خصم';

  @override
  String get auctionTargetPrizeTypeAmount => 'جائزة نقدية';

  @override
  String auctionTargetPrizeInfo(Object prizeType) {
    return 'الجائزة: $prizeType';
  }

  @override
  String get ignitesTheEndingBadgeLabel => 'يشعل النهاية';

  @override
  String goldenPointsEarnedToast(Object points) {
    return 'حصلت على $points نقاط ذهبية ووسام \"يشعل النهاية\"!';
  }

  @override
  String get advertiseDrawerTitle => 'الإعلانات';

  @override
  String get advertiseHeroEyebrow => 'Pigeon Planet · إعلانات';

  @override
  String get advertiseHeroTitleLine1 => 'أعلن معنا في';

  @override
  String get advertiseHeroSubtitle =>
      'اجعل علامتك التجارية أمام جمهور يهتم فعلًا بالحمام الزاجل وسباقاته ومنتجاته وخدماته.';

  @override
  String get advertiseStatUsers => '50K+';

  @override
  String get advertiseStatUsersLabel => 'مستخدم';

  @override
  String get advertiseStatPlacements => '4';

  @override
  String get advertiseStatPlacementsLabel => 'مواقع إعلانية';

  @override
  String get advertiseStatEngagement => '98%';

  @override
  String get advertiseStatEngagementLabel => 'تفاعل';

  @override
  String get advertiseStatSupport => '24/7';

  @override
  String get advertiseStatSupportLabel => 'دعم';

  @override
  String get advertiseIntro =>
      'في Pigeon Planet، لا تصل إلى جمهور عشوائي. علامتك التجارية تظهر داخل مجتمع متخصص يجمع المهتمين بالحمام الزاجل، السباقات، المزادات، والمنتجات المرتبطة بهذا المجال.';

  @override
  String get advertiseWhyEyebrow => 'الفرصة';

  @override
  String get advertiseWhyTitle => 'لماذا تعلن معنا؟';

  @override
  String get advertiseWhySubtitle =>
      'لأن الوصول إلى الجمهور المناسب أهم من مجرد الوصول إلى جمهور أكبر.';

  @override
  String get advertiseWhyCard1Title => 'جمهور متخصص';

  @override
  String get advertiseWhyCard1Desc =>
      'وصل إلى أشخاص لديهم اهتمام حقيقي بالحمام الزاجل وسباقاته ومنتجاته.';

  @override
  String get advertiseWhyCard2Title => 'ظهور في أماكن مهمة';

  @override
  String get advertiseWhyCard2Desc =>
      'ضع علامتك داخل الصفحات التي يستخدمها جمهور Pigeon Planet باستمرار.';

  @override
  String get advertiseWhyCard3Title => 'حضور أقوى لعلامتك';

  @override
  String get advertiseWhyCard3Desc =>
      'اجعل منتجاتك وخدماتك حاضرة أمام جمهورك في المكان والوقت المناسبين.';

  @override
  String get advertiseWhyCard4Title => 'فريق متخصص';

  @override
  String get advertiseWhyCard4Desc =>
      'سنساعدك في اختيار الطريقة الأنسب لعرض علامتك التجارية بفاعلية.';

  @override
  String get advertisePlacementsEyebrow => 'المواقع الإعلانية';

  @override
  String get advertisePlacementsTitle => 'أين سيظهر إعلانك؟';

  @override
  String get advertisePlacementsSubtitle =>
      'أربع مساحات إعلانية مصممة لتمنح علامتك التجارية حضورًا واضحًا داخل تجربة Pigeon Planet.';

  @override
  String get advertisePlacementBannerLabel => 'الشريط الإعلاني';

  @override
  String get advertisePlacementBannerSub => 'ظهور مستمر داخل صفحات التطبيق';

  @override
  String get advertisePlacementBannerDesc =>
      'اجعل رسالتك الإعلانية حاضرة أمام المستخدم أثناء تصفحه لتجربة Pigeon Planet.';

  @override
  String get advertisePlacementAuctionsLabel => 'إعلان داخل قسم المزادات';

  @override
  String get advertisePlacementAuctionsSub => 'كن حاضرًا حيث تبدأ المنافسة';

  @override
  String get advertisePlacementAuctionsDesc =>
      'ضع علامتك التجارية داخل قسم المزادات لتصل إلى جمهور شديد الاهتمام بالحمام الزاجل.';

  @override
  String get advertisePlacementStoreLabel => 'إعلان داخل قسم المنتجات';

  @override
  String get advertisePlacementStoreSub => 'ضع منتجاتك أمام من يبحث عنها';

  @override
  String get advertisePlacementStoreDesc =>
      'مساحة مثالية للمتاجر والشركات لعرض منتجاتهم أمام جمهور مهتم بالحمام الزاجل.';

  @override
  String get advertisePlacementHomeLabel => 'إعلان بصري في الصفحة الرئيسية';

  @override
  String get advertisePlacementHomeSub => 'واجهة علامتك التجارية أمام الجميع';

  @override
  String get advertisePlacementHomeDesc =>
      'مساحة بصرية مميزة تمنح علامتك التجارية حضورًا واضحًا منذ اللحظة الأولى لدخول المستخدم.';

  @override
  String get advertiseBrandEyebrow => 'رسالتك';

  @override
  String get advertiseBrandTitle => 'اجعل علامتك تُرى بالطريقة التي تستحقها';

  @override
  String get advertiseBrandSubtitle =>
      'سواء كنت متجرًا، شركة، مزرعة، لوفت، مقدم خدمة أو علامة تجارية متخصصة — فريق الإعلانات يساعدك في الوصول إلى الطريقة الأنسب.';

  @override
  String get advertiseBrandCard1Title => 'صورة';

  @override
  String get advertiseBrandCard1Desc => 'اعرض علامتك بصورة قوية وملفتة.';

  @override
  String get advertiseBrandCard2Title => 'رسالة';

  @override
  String get advertiseBrandCard2Desc => 'وصّل عرضك مباشرة لجمهورك.';

  @override
  String get advertiseBrandCard3Title => 'حضور متكامل';

  @override
  String get advertiseBrandCard3Desc => 'اجمع الصورة والرسالة معًا.';

  @override
  String get advertiseAudienceEyebrow => 'الجمهور';

  @override
  String get advertiseAudienceTitle => 'إعلانك أمام جمهور يعرف ما يريد';

  @override
  String get advertiseAudienceHighlight =>
      'لا تبحث عن جمهورك... هو هنا بالفعل.';

  @override
  String get advertiseAudienceDesc =>
      'Pigeon Planet يجمع مجتمعًا متخصصًا في الحمام الزاجل وسباقاته ومستلزماته في مكان واحد.';

  @override
  String get advertiseAudienceCat1 => '🏆 مستلزمات الحمام الزاجل';

  @override
  String get advertiseAudienceCat2 => '🏁 سباقات الحمام';

  @override
  String get advertiseAudienceCat3 => '🏪 المتاجر';

  @override
  String get advertiseAudienceCat4 => '🧬 المزارع واللوفتات';

  @override
  String get advertiseAudienceCat5 => '💊 المنتجات والمكملات';

  @override
  String get advertiseAudienceCat6 => '📦 الشحن والخدمات';

  @override
  String get advertiseAudienceCat7 => '🏢 الشركات والعلامات';

  @override
  String get advertiseAudienceCat8 => '👤 الخدمات المتخصصة';

  @override
  String get advertiseEmotionalTitleLine1 => 'كل ظهور هو فرصة جديدة';

  @override
  String get advertiseEmotionalTitleAccent => 'لعلامتك التجارية';

  @override
  String get advertiseEmotionalDesc1 =>
      'عندما يكون إعلانك أمام الأشخاص المهتمين فعلًا بما تقدمه، يصبح الظهور أكثر قيمة.';

  @override
  String get advertiseEmotionalDesc2 =>
      'اجعل Pigeon Planet جزءًا من استراتيجية نمو علامتك التجارية.';

  @override
  String get advertiseCtaTitle => 'مستعد تجعل علامتك التجارية أكثر حضورًا؟';

  @override
  String get advertiseCtaDesc =>
      'تحدث مع فريق إعلانات Pigeon Planet واكتشف أفضل فرصة لعرض علامتك التجارية أمام جمهور متخصص يهتم بما تقدمه.';

  @override
  String get advertiseCtaButton => 'تحدث مع فريق الإعلانات';

  @override
  String get advertiseCtaDisclaimer =>
      'التواصل يتم داخل التطبيق فقط · بدون واتساب أو روابط خارجية';

  @override
  String get advertiseChatTeamName => 'فريق الإعلانات';

  @override
  String get advertiseChatOnline => 'متصل الآن';

  @override
  String get advertiseChatPrompt => 'اختر موضوع محادثتك';

  @override
  String get advertiseChatOpt1 => 'أريد الإعلان لأول مرة';

  @override
  String get advertiseChatOpt2 => 'أريد معرفة الأسعار';

  @override
  String get advertiseChatOpt3 => 'أريد تجديد إعلان سابق';

  @override
  String get advertiseChatOpt4 => 'أريد عرضًا إعلانيًا مخصصًا';

  @override
  String get advertiseChatOpt5 => 'لدي تصميم جاهز';

  @override
  String get advertiseChatOpt6 => 'أحتاج مساعدة في التصميم';

  @override
  String get advertiseChatPlaceholder => 'أو اكتب رسالتك هنا...';

  @override
  String get advertiseChatSend => 'إرسال';

  @override
  String get advertiseChatSentTitle => 'تم الإرسال!';

  @override
  String get advertiseChatSentSubtitle =>
      'سيتواصل معك فريق الإعلانات في أقرب وقت';

  @override
  String get advertiseChatInquiryTitle => 'طلب إعلان';

  @override
  String get advertiseMockupPromoBanner =>
      '🏆 خصم خاص على مستلزمات سباقات الحمام — اطلب الآن';

  @override
  String get advertiseMockupAdLabel => 'إعلان';

  @override
  String get advertiseMockupYourAdHere => 'إعلانك هنا';

  @override
  String get advertiseMockupActiveAuctions => '🏆 المزادات النشطة';

  @override
  String get advertiseMockupSupplementTitle => 'مكملات الطيور الاحترافية';

  @override
  String get advertiseMockupSupplementSub => 'أفضل المنتجات لسباقاتك';

  @override
  String get advertiseMockupProducts => '🛒 المنتجات';

  @override
  String get advertiseMockupMedicineTitle => 'أدوية البيت الجوالة الصح';

  @override
  String get advertiseMockupMedicineSub => 'متوفر الآن في التطبيق';

  @override
  String get advertiseMockupStationTitle => 'محطة الطيور الاحترافية';

  @override
  String get advertiseMockupStationSub => 'كل ما تحتاجه لسباقاتك في مكان واحد';

  @override
  String get advertiseMockupPrice1 => '2,500 ج.م';

  @override
  String get advertiseMockupPrice2 => '4,800 ج.م';

  @override
  String get packageScopeTitle => 'نطاق الباقة';

  @override
  String get sellerAccountScopeLabel => 'حساب البائع';

  @override
  String get sellerAccountScopeDesc => 'المزادات والمنتجات والمتجر';

  @override
  String get loftManagerScopeDesc => 'إدارة اللوفت';

  @override
  String get scopeIncludedBadge => 'متضمنة';

  @override
  String get scopeSeparatePackageBadge => 'باقة منفصلة';

  @override
  String get packagesIndependenceNote =>
      'كل باقة (نقاط - Loft Manager) مستقلة عن الاخري';

  @override
  String get loftManagerSeparatePackageNote =>
      'باقة Loft Manager منفصلة عن باقة البائع';

  @override
  String get drawerHotlineLabel => 'خط الساخن';

  @override
  String get drawerFollowUsTitle => 'تابعنا';

  @override
  String get facebookLabel => 'فيسبوك';

  @override
  String get instagramLabel => 'إنستجرام';

  @override
  String get chooseExportScope => 'اختر نطاق التصدير';

  @override
  String get exportScopeTopTen => 'أفضل 10 فقط';

  @override
  String get exportScopeCurrentTable => 'الجدول الحالي';

  @override
  String get marketCategorySupplies => 'مستلزمات الحمام';

  @override
  String get marketCategoryAccessories => 'إكسسوارات';

  @override
  String get marketCategorySupplements => 'المكملات الغذائية';

  @override
  String get marketCategoryFeeds => 'الأعلاف والحبوب';

  @override
  String get marketCategoryBirdsForSale => 'حمام للبيع';

  @override
  String get sellerCategoryBirds => 'طيور';

  @override
  String get sellerCategorySupplies => 'مستلزمات';

  @override
  String get sellerStatusSold => 'مباع';

  @override
  String get pigeonPlanetStoreLabel => 'متجر بيجن بلانيت';

  @override
  String get paymentMethodsForBuyersLabel => 'طرق الدفع المتاحة للشراء';

  @override
  String packageRemainingPointsInfo(int remaining, int cost) {
    return '$remaining نقطة متبقية · تكلفة المنتج: $cost نقطة';
  }

  @override
  String showingProductsCount(int shown, int total) {
    return 'عرض $shown من $total منتج';
  }

  @override
  String showAllProductsCount(int count) {
    return 'عرض جميع المنتجات ($count)';
  }

  @override
  String deleteProductConfirm(String title) {
    return 'هل تريد حذف \"$title\"؟';
  }

  @override
  String get otherRoomsTab => 'الغرف الأخرى';

  @override
  String get activeProductsStatLabel => 'منتجات نشطة';

  @override
  String get activeBirdsStatLabel => 'حمام نشط';

  @override
  String get activeBirdsBreakdownTitle => 'تفاصيل الحمام النشط';

  @override
  String get totalBirdsStatLabel => 'إجمالي الحمام';

  @override
  String get marketBirdsStatLabel => 'حمام السوق';

  @override
  String get auctionBirdsStatLabel => 'حمام المزادات';

  @override
  String get myAgencyStatusEntryButton => 'حالة طلب التوكيل';

  @override
  String get myAgencyStatusTitle => 'حالة طلب التوكيل';

  @override
  String get agentRequestStatusPending => 'قيد المراجعة';

  @override
  String get agentRequestStatusApproved => 'مقبول — أنت وكيل معتمد';

  @override
  String get agentRequestStatusRejected => 'مرفوض';

  @override
  String get agentRequestStatusRevoked => 'تم إنهاء التوكيل';

  @override
  String get agentRequestAdminNoteLabel => 'ملاحظة الإدارة';

  @override
  String get withdrawAgentRequestButton => 'سحب الطلب';

  @override
  String get endAgencyButton => 'إنهاء التوكيل';

  @override
  String get withdrawAgentRequestConfirm => 'هل تريد سحب طلب التوكيل؟';

  @override
  String get endAgencyConfirm =>
      'هل أنت متأكد أنك تريد إنهاء هذا التوكيل؟ يمكنك التقدم بطلب جديد لاحقاً.';

  @override
  String get agentRequestRevokedSuccess => 'تم إنهاء الطلب بنجاح';

  @override
  String get noAgentRequestsYet => 'لا يوجد طلب توكيل حالياً';

  @override
  String get alreadyAgentTitle => 'أنت وكيل بالفعل';

  @override
  String alreadyAgentMessage(String governorate) {
    return 'تم قبول طلب توكيلك لمحافظة $governorate. لا يمكنك إرسال طلب توكيل آخر.';
  }

  @override
  String get agentRequestAlreadySentTitle => 'طلبك مُرسل بالفعل';

  @override
  String agentRequestAlreadySentMessage(String governorate) {
    return 'طلب توكيلك لمحافظة $governorate قيد المراجعة. سيتم إشعارك فور الرد عليه.';
  }

  @override
  String get myClockOrdersEntryButton => 'طلباتي من الساعات';

  @override
  String get noClockOrdersYet => 'لا توجد طلبات ساعات حتى الآن';

  @override
  String get clockOrderStatusAwaitingPayment => 'في انتظار الدفع';

  @override
  String get clockPaymentStatusApproved => 'مقبول';

  @override
  String get clockPaymentStatusRejected => 'مرفوض';

  @override
  String get clockPaymentStatusPending => 'قيد المراجعة';

  @override
  String get clockOrderPaymentRequestLabel => 'طلب الدفع';

  @override
  String get deleteCommentConfirmTitle => 'حذف التعليق';

  @override
  String get deleteCommentConfirmBody =>
      'هل تريد حذف هذا التعليق؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get clockOrderCompletePaymentButton => 'أكمل الدفع وأرسل الإثبات';

  @override
  String get clockOrderResubmitPaymentButton => 'أعد إرسال إثبات الدفع';

  @override
  String get sendForReview => 'إرسال للمراجعة';

  @override
  String get birdEditRequiresApprovalNote =>
      'هذا الطائر معروض في السوق. ستُرسل تعديلاتك إلى الإدارة للمراجعة، وتبقى البيانات الحالية ظاهرة للمشترين حتى تتم الموافقة.';

  @override
  String get birdEditRequestSent =>
      'تم إرسال التعديلات للمراجعة. سنُعلمك عند موافقة الإدارة.';

  @override
  String get birdEditRequestPendingNote =>
      'تعديلاتك على هذا الطائر قيد مراجعة الإدارة. البيانات الحالية تبقى ظاهرة حتى تتم الموافقة.';

  @override
  String get birdEditRequestRejectedNote =>
      'رفضت الإدارة آخر تعديل طلبته على هذا الطائر.';

  @override
  String birdEditRequestRejectedWithReason(String reason) {
    return 'رفضت الإدارة آخر تعديل طلبته على هذا الطائر.\nالسبب: $reason';
  }

  @override
  String get birdEditRequestCancel => 'إلغاء الطلب';

  @override
  String get auctionTermsTitle => 'شروط المزاد';

  @override
  String get auctionTermsHint => 'اكتب شروط المزاد التي تريدها...';

  @override
  String get editBirdPhotos => 'تعديل الصور';

  @override
  String get birdPhotosDone => 'تم';

  @override
  String get birdDeleteLockedNote =>
      'لا يمكن حذف هذا الطائر لأنه معروض في السوق أو تم بيعه أو عليه طلب شراء. تواصل مع فريق الدعم.';

  @override
  String priceWithCurrency(String currency) {
    return 'السعر ($currency)';
  }

  @override
  String get noEarnRulesYet => 'لا توجد طرق لكسب النقاط متاحة حالياً.';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountConfirm =>
      'سيتم فتح صفحة طلب حذف الحساب. ستحتاج إلى رقم هاتفك وكلمة المرور لتأكيد الطلب، ويتم حذف الحساب وبياناتك الشخصية نهائيًا خلال 30 يومًا.';

  @override
  String get deleteAccountContinue => 'متابعة';

  @override
  String get browseAsGuest => 'تصفح كضيف';

  @override
  String get guestRestrictedTitle => 'سجّل حساب للمتابعة';

  @override
  String get guestRestrictedBody =>
      'أنت تتصفح كضيف. لإتمام هذا الإجراء (المزايدة، الشراء، المحادثة أو إضافة طيور) يجب إنشاء حساب أو تسجيل الدخول.';

  @override
  String get guestSignUpOrLogin => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get guestNotNow => 'ليس الآن';

  @override
  String get guestName => 'ضيف';

  @override
  String get forgotPasswordSheetTitle => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordSheetBody =>
      'تواصل مع فريق العمل عبر واتساب لاسترداد كلمة المرور، وسيساعدك الفريق خطوة بخطوة.';

  @override
  String get forgotPasswordWhatsappButton => 'تواصل معنا على واتساب';

  @override
  String get forgotPasswordWhatsappMessage =>
      'مرحبًا، نسيت كلمة المرور الخاصة بحسابي في تطبيق بيجن بلانيت وأحتاج المساعدة في استردادها.';

  @override
  String get forgotPasswordContactUnavailable =>
      'رقم الدعم غير متاح حاليًا. حاول مرة أخرى لاحقًا.';

  @override
  String get paymentMethodPaypal => 'باي بال';

  @override
  String get paymentMethodWesternUnion => 'ويسترن يونيون';

  @override
  String get paymentMethodUsdt => 'عملة رقمية (USDT)';

  @override
  String get paymentMethodAccountDetails =>
      'بيانات الحساب (البريد أو الرقم أو العنوان)';

  @override
  String get searchAllBreeders => 'البحث في كل المربّين';

  @override
  String get pointsEarnedOnCompletionNote =>
      'تُكسب النقاط عند إتمام مزاد أو شراء منتج، وتبقى مسجّلة في رصيد نقاطك.';

  @override
  String get noSellerPackageGateTitle => 'أنت غير مشترك في باقة البائع';

  @override
  String get noSellerPackageGateMessage =>
      'اشترك في إحدى باقات البائع أولًا لتتمكن من إضافة مزاد أو منتج، ثم ارجع وأكمل.';

  @override
  String get buyerRedeemPackageTitle => 'استبدال النقاط بباقة بائع';

  @override
  String get buyerRedeemPackageMessage =>
      'باقات البائع تُفعَّل على حساب البائع، ونقاط كل حساب منفصلة عن الآخر. لاستبدال نقاطك بباقة: انتقل إلى حساب البائع، ثم افتح شاشة النقاط واختر «استبدال النقاط بباقة».';

  @override
  String get autoExtendOnMultiHint =>
      'في حالة المزايدة آخر 10 دقائق يتم تمديد المزاد 5 دقائق في كل مرة. المزاد المتعدد له مؤقت واحد، فيشمل التمديد كل الطيور فيه.';

  @override
  String get unpaidWinTitle => 'الفائز لم يدفع — اختر ما تريد';

  @override
  String get unpaidWinMessage =>
      'انتهت مهلة الدفع وأُلغي فوز المشتري. حدّد ما تريد فعله بهذا الطير.';

  @override
  String get unpaidWinSecondBidder => 'عرضه على المزايد التالي';

  @override
  String get unpaidWinSecondBidderHint =>
      'يُرسى على صاحب أعلى عرض متبقٍّ بنفس سعره، وتُعطى له مهلة دفع جديدة.';

  @override
  String get unpaidWinRelist => 'إعادة النشر';

  @override
  String get unpaidWinRelistHint =>
      'الطير متاح الآن، وستنتقل لإنشاء مزاد جديد له.';

  @override
  String get unpaidWinArchive => 'أرشفة';

  @override
  String get unpaidWinArchiveHint =>
      'إغلاق الموضوع وإخفاء المزاد من القوائم عند انتهاء كل عناصره.';

  @override
  String get unpaidWinDone => 'تم حفظ قرارك';
}
