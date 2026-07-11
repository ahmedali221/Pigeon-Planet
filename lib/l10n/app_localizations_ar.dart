// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'pp';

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
  String birdNumber(int number) {
    return 'طائر $number';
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
  String get auctionDescriptionLabel => 'وصف المزاد';

  @override
  String get startingPriceLabel => 'سعر البداية';

  @override
  String get currentPrice => 'السعر الحالي';

  @override
  String get details => 'التفاصيل';

  @override
  String get auctionDetails => 'تفاصيل المزاد';

  @override
  String get buyNowDialogTitle => 'شراء فوري';

  @override
  String buyNowConfirm(String price) {
    return 'هل تريد شراء هذا الطائر فوراً بسعر $price ج.م؟';
  }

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
  String get buyNowBeforeItsTooLate => 'اشتري الآن قبل فوات الفرصة!';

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
  String get invalidQrCode => 'رمز QR غير صالح — لا ينتمي لطائر في كوكب الحمام';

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
      'يمكن تعديل العنوان والوصف والوسوم فقط، ولا يمكن تعديل الأسعار أو الطيور بعد إنشاء المزاد.';

  @override
  String get myBids => 'مزايداتي';

  @override
  String get noBidsYet => 'لا توجد مزايدات بعد';

  @override
  String get winningBid => 'مزايدة فائزة';

  @override
  String get bidders => 'المزايدون';

  @override
  String get unknown => 'مجهول';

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
  String get speedUnit => 'م/ث';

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
  String get arrivalsCountLabel => 'الواصلين';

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
  String get passwordHint => '8 أحرف على الأقل، أرقام وحروف';

  @override
  String get confirmPasswordHint => 'أعد كتابة كلمة المرور للتأكيد';

  @override
  String get personalAccount => 'حساب شخصي';

  @override
  String get personalAccountSub => 'للمربين والمشترين';

  @override
  String get phoneHint => 'مثال: +201xxxxxxxxx أو +966xxxxxxxxx';

  @override
  String get phoneHelper => 'يجب إدخال رمز الدولة (+) بدون صفر في البداية';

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
  String get autoExtend => 'تمديد تلقائي';

  @override
  String get autoExtendDesc =>
      'تمديد المزاد تلقائياً عند وجود مزايدات في آخر الدقائق';

  @override
  String get extensionDuration => 'مدة التمديد';

  @override
  String get buyNowDesc => 'السماح بالشراء الفوري';

  @override
  String get buyNowPriceField => 'سعر الشراء الفوري';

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
  String buyNowConfirmMessage(Object arg0) {
    return 'هل تريد الشراء الآن بسعر $arg0 ج.م؟';
  }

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
  String get redeemableOffersSection => 'استبدل نقاطك بقسيمة';

  @override
  String get noRedeemableOffers =>
      'لا توجد عروض قابلة للاستبدال بالنقاط حالياً';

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
  String get alntayj => 'النتائج';

  @override
  String get alsaaa => 'الساعة';

  @override
  String get brnamjAlwft => 'PP';

  @override
  String get brnamjAlloft => 'Loft M';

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
      'تمت إضافة قسيمة خصم إلى حسابك. استخدمها في عملية الشراء القادمة.';

  @override
  String get prizeUsageCashbackOffer =>
      'تمت إضافة كاش باك إلى محفظتك. استخدمه في طلباتك القادمة أو حوّله إلى عملات PP.';

  @override
  String get prizeUsageBadge =>
      'تمت إضافة شارة جديدة إلى ملفك الشخصي. ستظهر لجميع المستخدمين على المنصة.';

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
  String get wheelTurnAvailable => '🎰 دورتك متاحة!';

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
  String get buyer2 => 'رقم المشتري';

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
  String get notesTitle => 'الملاحظات';

  @override
  String get paymentProofTitle => 'إثبات الدفع';

  @override
  String get sellerActionTitle => 'إجراء البائع';

  @override
  String paymentRequestNum(Object id) {
    return 'طلب #$id';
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
}
