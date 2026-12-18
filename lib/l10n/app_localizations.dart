import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name
  ///
  /// In ar, this message translates to:
  /// **'PP'**
  String get appName;

  /// Login button / page title
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// Register button / page title
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get register;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// No description provided for @country.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get country;

  /// No description provided for @city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get city;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك'**
  String get welcomeBack;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @auctions.
  ///
  /// In ar, this message translates to:
  /// **'المزادات'**
  String get auctions;

  /// No description provided for @market.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get market;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @digitalId.
  ///
  /// In ar, this message translates to:
  /// **'الهوية الرقمية'**
  String get digitalId;

  /// No description provided for @ringNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدبلة'**
  String get ringNumber;

  /// No description provided for @breed.
  ///
  /// In ar, this message translates to:
  /// **'السلالة'**
  String get breed;

  /// No description provided for @gender.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get male;

  /// No description provided for @female.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get female;

  /// No description provided for @unknownGender.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get unknownGender;

  /// No description provided for @hatchDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الفقس'**
  String get hatchDate;

  /// No description provided for @raceResults.
  ///
  /// In ar, this message translates to:
  /// **'نتائج السباقات'**
  String get raceResults;

  /// No description provided for @addPhotos.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الصور'**
  String get addPhotos;

  /// No description provided for @recordVideo.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الفيديو'**
  String get recordVideo;

  /// No description provided for @preview.
  ///
  /// In ar, this message translates to:
  /// **'المعاينة'**
  String get preview;

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get publish;

  /// No description provided for @addToCart.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى السلة'**
  String get addToCart;

  /// No description provided for @buyNow.
  ///
  /// In ar, this message translates to:
  /// **'اشتري الآن'**
  String get buyNow;

  /// No description provided for @price.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get quantity;

  /// No description provided for @verifyOtp.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من الرمز'**
  String get verifyOtp;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get resendCode;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @categories.
  ///
  /// In ar, this message translates to:
  /// **'الفئات'**
  String get categories;

  /// No description provided for @products.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get products;

  /// No description provided for @activeAuctions.
  ///
  /// In ar, this message translates to:
  /// **'المزادات النشطة'**
  String get activeAuctions;

  /// No description provided for @sellerDashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة البائع'**
  String get sellerDashboard;

  /// No description provided for @buyerMode.
  ///
  /// In ar, this message translates to:
  /// **'مشترٍ'**
  String get buyerMode;

  /// No description provided for @sellerMode.
  ///
  /// In ar, this message translates to:
  /// **'مقدم خدمة'**
  String get sellerMode;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get back;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get send;

  /// No description provided for @accept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get total;

  /// No description provided for @viewDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get viewDetails;

  /// No description provided for @change.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get change;

  /// No description provided for @description.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get description;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// No description provided for @errorOccurred.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorOccurred;

  /// No description provided for @share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get share;

  /// No description provided for @follow.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get follow;

  /// No description provided for @followed.
  ///
  /// In ar, this message translates to:
  /// **'متابع'**
  String get followed;

  /// No description provided for @unfollow.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المتابعة'**
  String get unfollow;

  /// No description provided for @unfollowConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء متابعة {name}؟'**
  String unfollowConfirmTitle(String name);

  /// No description provided for @unfollowConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'لن تتمكن من إرسال رسائل لهذا البائع بعد إلغاء المتابعة، ولن تظهر مزاداته في قائمة متابعاتك.'**
  String get unfollowConfirmBody;

  /// No description provided for @newAuction.
  ///
  /// In ar, this message translates to:
  /// **'مزاد جديد'**
  String get newAuction;

  /// No description provided for @myAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي'**
  String get myAuctions;

  /// No description provided for @endingSoon.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي قريباً'**
  String get endingSoon;

  /// No description provided for @searchAuctionHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مزاد...'**
  String get searchAuctionHint;

  /// No description provided for @noAuctions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات'**
  String get noAuctions;

  /// No description provided for @auctionCreatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء المزاد بنجاح'**
  String get auctionCreatedSuccess;

  /// No description provided for @addBirdLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طائر'**
  String get addBirdLabel;

  /// No description provided for @noBirdsAdded.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة طيور بعد'**
  String get noBirdsAdded;

  /// No description provided for @addBirdBtn.
  ///
  /// In ar, this message translates to:
  /// **'+ إضافة طائر'**
  String get addBirdBtn;

  /// No description provided for @birdNumber.
  ///
  /// In ar, this message translates to:
  /// **'طير #{number}'**
  String birdNumber(Object number);

  /// No description provided for @pairedBird.
  ///
  /// In ar, this message translates to:
  /// **'الطائر المزاوج'**
  String get pairedBird;

  /// No description provided for @addPairedBird.
  ///
  /// In ar, this message translates to:
  /// **'+ أضف طائراً مزاوجاً'**
  String get addPairedBird;

  /// No description provided for @startingPriceField.
  ///
  /// In ar, this message translates to:
  /// **'سعر البدء *'**
  String get startingPriceField;

  /// No description provided for @startTimeField.
  ///
  /// In ar, this message translates to:
  /// **'وقت البدء *'**
  String get startTimeField;

  /// No description provided for @endTimeField.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتهاء *'**
  String get endTimeField;

  /// No description provided for @chooseCoverImage.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة غلاف للمزاد'**
  String get chooseCoverImage;

  /// No description provided for @cancelAuctionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المزاد'**
  String get cancelAuctionTitle;

  /// No description provided for @cancelAuctionConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من إلغاء هذا المزاد؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get cancelAuctionConfirm;

  /// No description provided for @auctionCancelledSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء المزاد'**
  String get auctionCancelledSuccess;

  /// No description provided for @auctionUpdatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث المزاد بنجاح'**
  String get auctionUpdatedSuccess;

  /// No description provided for @editAuction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المزاد'**
  String get editAuction;

  /// No description provided for @reactivateAuction.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تفعيل المزاد'**
  String get reactivateAuction;

  /// No description provided for @reactivateAuctionHint.
  ///
  /// In ar, this message translates to:
  /// **'حدد وقت بدء ونهاية جديدين في المستقبل لإعادة نشر هذا المزاد.'**
  String get reactivateAuctionHint;

  /// No description provided for @auctionReactivatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إعادة تفعيل المزاد بنجاح'**
  String get auctionReactivatedSuccess;

  /// No description provided for @auctionDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف المزاد'**
  String get auctionDescriptionLabel;

  /// No description provided for @startingPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر البداية'**
  String get startingPriceLabel;

  /// No description provided for @currentPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر الحالي'**
  String get currentPrice;

  /// No description provided for @silentAuctionBadge.
  ///
  /// In ar, this message translates to:
  /// **'مزاد صامت'**
  String get silentAuctionBadge;

  /// No description provided for @silentPriceHiddenLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر مخفي'**
  String get silentPriceHiddenLabel;

  /// No description provided for @yourOfferLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرضك'**
  String get yourOfferLabel;

  /// No description provided for @silentBidsHiddenMessage.
  ///
  /// In ar, this message translates to:
  /// **'العروض سرية في هذا المزاد الصامت — سيتم إعلان الفائز عند انتهاء المزاد.'**
  String get silentBidsHiddenMessage;

  /// No description provided for @silentEqualBidRule.
  ///
  /// In ar, this message translates to:
  /// **'تُقبل العروض المتساوية، لكن يفوز العرض المتساوي الأسبق. أدخل أعلى عرض حقيقي لديك.'**
  String get silentEqualBidRule;

  /// No description provided for @silentNoOfferYetMessage.
  ///
  /// In ar, this message translates to:
  /// **'لم تقدم عرضاً بعد على هذا العنصر.'**
  String get silentNoOfferYetMessage;

  /// No description provided for @silentAuctionToggleLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزاد صامت'**
  String get silentAuctionToggleLabel;

  /// No description provided for @silentAuctionToggleDesc.
  ///
  /// In ar, this message translates to:
  /// **'لا يرى المزايدون السعر الحالي أو عروض الآخرين — يُعلن الفائز فقط عند انتهاء المزاد.'**
  String get silentAuctionToggleDesc;

  /// No description provided for @silentReservePriceField.
  ///
  /// In ar, this message translates to:
  /// **'السعر الاحتياطي السري (اختياري)'**
  String get silentReservePriceField;

  /// No description provided for @silentReservePriceTooLowError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون السعر الاحتياطي أكبر من أو يساوي سعر البداية'**
  String get silentReservePriceTooLowError;

  /// No description provided for @raffleToggleLabel.
  ///
  /// In ar, this message translates to:
  /// **'السحب الإلكتروني بعد المزاد'**
  String get raffleToggleLabel;

  /// No description provided for @raffleBadge.
  ///
  /// In ar, this message translates to:
  /// **'سحب إلكتروني'**
  String get raffleBadge;

  /// No description provided for @raffleToggleDesc.
  ///
  /// In ar, this message translates to:
  /// **'سحب عشوائي بين كل من زايد على المزاد — تُمنح الجائزة فور انتهاء المزاد.'**
  String get raffleToggleDesc;

  /// No description provided for @rafflePrizeTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الجائزة'**
  String get rafflePrizeTypeLabel;

  /// No description provided for @rafflePrizeDiscountNextAuction.
  ///
  /// In ar, this message translates to:
  /// **'خصم 10% على مشتريات يقدمها التطبيق فقط'**
  String get rafflePrizeDiscountNextAuction;

  /// No description provided for @rafflePrizeDiscountGiftNote.
  ///
  /// In ar, this message translates to:
  /// **'وهذه هدية من التطبيق لمتابعينك 🎀'**
  String get rafflePrizeDiscountGiftNote;

  /// No description provided for @rafflePrizeCashbackLastWin.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع 10% من آخر مزاد فاز به'**
  String get rafflePrizeCashbackLastWin;

  /// No description provided for @rafflePrizeTypeRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار نوع الجائزة عند تفعيل السحب الإلكتروني'**
  String get rafflePrizeTypeRequiredError;

  /// No description provided for @freeAuctionCreditOptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مجاني'**
  String get freeAuctionCreditOptionLabel;

  /// No description provided for @freeAuctionCreditOptionDesc.
  ///
  /// In ar, this message translates to:
  /// **'جائزة من عجلة الحظ — بدون خصم من أي باقة'**
  String get freeAuctionCreditOptionDesc;

  /// No description provided for @prizeUsageFreeAuction.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إنشاء مزاد واحد مجانًا بدون خصم من باقتك.'**
  String get prizeUsageFreeAuction;

  /// No description provided for @useMyDiscountLabel.
  ///
  /// In ar, this message translates to:
  /// **'استخدام خصم من عروضي'**
  String get useMyDiscountLabel;

  /// No description provided for @noDiscountOptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'بدون خصم'**
  String get noDiscountOptionLabel;

  /// No description provided for @discountGrantsPersonalHint.
  ///
  /// In ar, this message translates to:
  /// **'هذه مكافآت شخصية خاصة بحسابك (من عجلة الحظ أو السحوبات أو الجوائز)، وليست خصمًا حدده البائع لهذا العنصر. تُستخدم فقط على: الساعة الإلكترونية - الباقات والاشتراكات. لا يمكن استخدامها في السوق أو المزادات أو أي عملية شراء أخرى. كل مكافأة تُستخدم لمرة واحدة فقط.'**
  String get discountGrantsPersonalHint;

  /// No description provided for @discountOfferValueOff.
  ///
  /// In ar, this message translates to:
  /// **'خصم {value}'**
  String discountOfferValueOff(String value);

  /// No description provided for @raffleWonTitle.
  ///
  /// In ar, this message translates to:
  /// **'🎉 فزت بالسحب الإلكتروني!'**
  String get raffleWonTitle;

  /// No description provided for @raffleResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة السحب الإلكتروني'**
  String get raffleResultTitle;

  /// No description provided for @raffleWinnerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفائز'**
  String get raffleWinnerLabel;

  /// No description provided for @raffleYouWon.
  ///
  /// In ar, this message translates to:
  /// **'أنت الفائز بهذا السحب 🎉'**
  String get raffleYouWon;

  /// No description provided for @raffleBetterLuck.
  ///
  /// In ar, this message translates to:
  /// **'لقد دخلت السحب العشوائي — حظ أوفر في المرة القادمة!'**
  String get raffleBetterLuck;

  /// No description provided for @discountNonStackableNote.
  ///
  /// In ar, this message translates to:
  /// **'غير قابل للتجميع مع خصومات أخرى — خصم واحد فقط لكل عملية شراء، ويُستخدم كل خصم بشكل مستقل على منتجات التطبيق.'**
  String get discountNonStackableNote;

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get details;

  /// No description provided for @auctionDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المزاد'**
  String get auctionDetails;

  /// No description provided for @sendPaymentRequestBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب دفع'**
  String get sendPaymentRequestBtn;

  /// No description provided for @sendPaymentRequestTitle.
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب دفع'**
  String get sendPaymentRequestTitle;

  /// No description provided for @amountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ: {amount} ج.م'**
  String amountLabel(String amount);

  /// No description provided for @bidSuccessful.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزايدة بنجاح'**
  String get bidSuccessful;

  /// No description provided for @bidNowBtn.
  ///
  /// In ar, this message translates to:
  /// **'زايد الآن'**
  String get bidNowBtn;

  /// No description provided for @placeBidTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقديم مزايدة'**
  String get placeBidTitle;

  /// No description provided for @bidCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المزايدات'**
  String get bidCount;

  /// No description provided for @limitedOffer.
  ///
  /// In ar, this message translates to:
  /// **'عرض محدود'**
  String get limitedOffer;

  /// No description provided for @limitedOfferRareOpportunity.
  ///
  /// In ar, this message translates to:
  /// **'عرض محدود - فرصة نادرة'**
  String get limitedOfferRareOpportunity;

  /// No description provided for @ownTodaysChampionWinTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'اقتني بطل اليوم - حقق انتصارات الغد'**
  String get ownTodaysChampionWinTomorrow;

  /// No description provided for @tapToWatchVideo.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لعرض الفيديو'**
  String get tapToWatchVideo;

  /// No description provided for @officialAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'إعلان رسمي'**
  String get officialAnnouncement;

  /// No description provided for @noCommentsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تعليقات بعد'**
  String get noCommentsYet;

  /// No description provided for @chatDisabled.
  ///
  /// In ar, this message translates to:
  /// **'الشات غير مفعل حالياً'**
  String get chatDisabled;

  /// No description provided for @breeder.
  ///
  /// In ar, this message translates to:
  /// **'المربي'**
  String get breeder;

  /// No description provided for @interestedInquiries.
  ///
  /// In ar, this message translates to:
  /// **'استفسارات المهتمين'**
  String get interestedInquiries;

  /// No description provided for @beFirstToInquire.
  ///
  /// In ar, this message translates to:
  /// **'كن أول من يستفسر!'**
  String get beFirstToInquire;

  /// No description provided for @specialPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر الخاص'**
  String get specialPrice;

  /// No description provided for @freeDelivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل مجاني لجميع المحافظات 🚚'**
  String get freeDelivery;

  /// No description provided for @cashOnDelivery.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عند الاستلام متاح 💳'**
  String get cashOnDelivery;

  /// No description provided for @buyerReviews.
  ///
  /// In ar, this message translates to:
  /// **'تجارب المشترين'**
  String get buyerReviews;

  /// No description provided for @sponsored.
  ///
  /// In ar, this message translates to:
  /// **'برعاية'**
  String get sponsored;

  /// No description provided for @presentedBy.
  ///
  /// In ar, this message translates to:
  /// **'مقدم من'**
  String get presentedBy;

  /// No description provided for @mySponsors.
  ///
  /// In ar, this message translates to:
  /// **'رعاتي'**
  String get mySponsors;

  /// No description provided for @mySponsorsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الرعاة'**
  String get mySponsorsLoadError;

  /// No description provided for @noSponsorsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رعاة متاحون لك حاليًا'**
  String get noSponsorsYet;

  /// No description provided for @show.
  ///
  /// In ar, this message translates to:
  /// **'إظهار'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get hide;

  /// No description provided for @selectAll.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء تحديد الكل'**
  String get deselectAll;

  /// No description provided for @deleteBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الطائر'**
  String get deleteBirdTitle;

  /// No description provided for @deleteBirdConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا الطائر؟ لا يمكن التراجع.'**
  String get deleteBirdConfirm;

  /// No description provided for @birdDeletedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الطائر بنجاح'**
  String get birdDeletedSuccess;

  /// No description provided for @addedToCart.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإضافة إلى السلة'**
  String get addedToCart;

  /// No description provided for @noteForSellerLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للبائع (اختياري)'**
  String get noteForSellerLabel;

  /// No description provided for @pleaseEnterAuctionTitle.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال عنوان المزاد'**
  String get pleaseEnterAuctionTitle;

  /// No description provided for @pleaseSelectStartTime.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد وقت البدء'**
  String get pleaseSelectStartTime;

  /// No description provided for @startTimeMustBeFuture.
  ///
  /// In ar, this message translates to:
  /// **'وقت البدء يجب أن يكون في المستقبل'**
  String get startTimeMustBeFuture;

  /// No description provided for @pleaseSelectEndTime.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد وقت الانتهاء'**
  String get pleaseSelectEndTime;

  /// No description provided for @endTimeAfterStartTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتهاء يجب أن يكون بعد وقت البدء'**
  String get endTimeAfterStartTime;

  /// No description provided for @pleaseEnterValidMinBid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال حد أدنى صحيح للمزايدة'**
  String get pleaseEnterValidMinBid;

  /// No description provided for @pleaseAddAtLeastOneBird.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة طائر واحد على الأقل'**
  String get pleaseAddAtLeastOneBird;

  /// No description provided for @pleaseSelectAtLeastOnePaymentMethod.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار طريقة دفع واحدة على الأقل'**
  String get pleaseSelectAtLeastOnePaymentMethod;

  /// No description provided for @disableChat.
  ///
  /// In ar, this message translates to:
  /// **'تعطيل الشات'**
  String get disableChat;

  /// No description provided for @enableChat.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الشات'**
  String get enableChat;

  /// No description provided for @auctionChatTooltip.
  ///
  /// In ar, this message translates to:
  /// **'شات المزاد'**
  String get auctionChatTooltip;

  /// No description provided for @sellerBlockedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حظر هذا البائع'**
  String get sellerBlockedSuccess;

  /// No description provided for @sellerUnblockedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الحظر'**
  String get sellerUnblockedSuccess;

  /// No description provided for @mustFollowFirst.
  ///
  /// In ar, this message translates to:
  /// **'يجب متابعة البائع أولاً للتواصل معه'**
  String get mustFollowFirst;

  /// No description provided for @notifyWhenAvailable.
  ///
  /// In ar, this message translates to:
  /// **'أخبرني عند النزول'**
  String get notifyWhenAvailable;

  /// No description provided for @expectedPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر المتوقع'**
  String get expectedPrice;

  /// No description provided for @myConversations.
  ///
  /// In ar, this message translates to:
  /// **'محادثاتي'**
  String get myConversations;

  /// No description provided for @switchProfile.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الملف الشخصي'**
  String get switchProfile;

  /// No description provided for @myPackage.
  ///
  /// In ar, this message translates to:
  /// **'باقتي'**
  String get myPackage;

  /// No description provided for @myBadges.
  ///
  /// In ar, this message translates to:
  /// **'أوسمتي'**
  String get myBadges;

  /// No description provided for @customerOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات العملاء'**
  String get customerOrders;

  /// No description provided for @paymentRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الدفع'**
  String get paymentRequests;

  /// No description provided for @shoppingCart.
  ///
  /// In ar, this message translates to:
  /// **'سلة الشراء'**
  String get shoppingCart;

  /// No description provided for @myOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myOrders;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @myPrizes.
  ///
  /// In ar, this message translates to:
  /// **'جوائزي'**
  String get myPrizes;

  /// No description provided for @challenges.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get challenges;

  /// No description provided for @accountVerification.
  ///
  /// In ar, this message translates to:
  /// **'توثيق الحساب'**
  String get accountVerification;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد أنك تريد تسجيل الخروج؟'**
  String get logoutConfirm;

  /// No description provided for @ownershipRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجل الملكية'**
  String get ownershipRecord;

  /// No description provided for @ownershipRecordDesc.
  ///
  /// In ar, this message translates to:
  /// **'نظام محمي وغير قابل للتلاعب'**
  String get ownershipRecordDesc;

  /// No description provided for @rewardsProgram.
  ///
  /// In ar, this message translates to:
  /// **'برنامج المكافآت'**
  String get rewardsProgram;

  /// No description provided for @inviteFriendsEarn.
  ///
  /// In ar, this message translates to:
  /// **'ادعُ أصدقاءك واكسب'**
  String get inviteFriendsEarn;

  /// No description provided for @inviteCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الدعوة'**
  String get inviteCode;

  /// No description provided for @whatsapp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get whatsapp;

  /// No description provided for @notifyMe.
  ///
  /// In ar, this message translates to:
  /// **'أخبرني'**
  String get notifyMe;

  /// No description provided for @pointsRedemptionComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً — ميزة الاستبدال قيد التطوير'**
  String get pointsRedemptionComingSoon;

  /// No description provided for @browseMarket.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح السوق'**
  String get browseMarket;

  /// No description provided for @searchActiveAuctionsHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالحلقة أو السلالة أو الوصف...'**
  String get searchActiveAuctionsHint;

  /// No description provided for @cartTitle.
  ///
  /// In ar, this message translates to:
  /// **'عربة التسوق'**
  String get cartTitle;

  /// No description provided for @clearCartBtn.
  ///
  /// In ar, this message translates to:
  /// **'إفراغ'**
  String get clearCartBtn;

  /// No description provided for @productCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المنتجات'**
  String get productCount;

  /// No description provided for @customerPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف العميل'**
  String get customerPhone;

  /// No description provided for @checkoutError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء إتمام الطلب'**
  String get checkoutError;

  /// No description provided for @noOrdersYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get noOrdersYet;

  /// No description provided for @noOrdersCurrently.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات حالياً'**
  String get noOrdersCurrently;

  /// No description provided for @sendingPaymentRequest.
  ///
  /// In ar, this message translates to:
  /// **'جاري إرسال طلب الدفع…'**
  String get sendingPaymentRequest;

  /// No description provided for @activityLogTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل النشاط'**
  String get activityLogTitle;

  /// No description provided for @noActivityYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نشاط حتى الآن'**
  String get noActivityYet;

  /// No description provided for @profileDeletedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الملف الشخصي'**
  String get profileDeletedSuccess;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get editProfile;

  /// No description provided for @conversationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات'**
  String get conversationsTitle;

  /// No description provided for @messageInputHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالتك...'**
  String get messageInputHint;

  /// No description provided for @notificationUpdateError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث حالة الإشعار'**
  String get notificationUpdateError;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @marketSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن فئة أو منتج...'**
  String get marketSearchHint;

  /// No description provided for @productSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المنتجات...'**
  String get productSearchHint;

  /// No description provided for @badgesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة'**
  String get badgesTitle;

  /// No description provided for @myAwards.
  ///
  /// In ar, this message translates to:
  /// **'جوائزي'**
  String get myAwards;

  /// No description provided for @luckyWheelTitle.
  ///
  /// In ar, this message translates to:
  /// **'عجلة الحظ'**
  String get luckyWheelTitle;

  /// No description provided for @availablePrizes.
  ///
  /// In ar, this message translates to:
  /// **'الجوائز المتاحة'**
  String get availablePrizes;

  /// No description provided for @myPerks.
  ///
  /// In ar, this message translates to:
  /// **'امتيازاتي'**
  String get myPerks;

  /// No description provided for @noPerksAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا امتيازات متاحة حالياً'**
  String get noPerksAvailable;

  /// No description provided for @spinWheelForPerks.
  ///
  /// In ar, this message translates to:
  /// **'أدر عجلة الحظ للحصول على امتيازات'**
  String get spinWheelForPerks;

  /// No description provided for @auctionIdHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل ID المزاد'**
  String get auctionIdHint;

  /// No description provided for @messageIdHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل ID الرسالة'**
  String get messageIdHint;

  /// No description provided for @auctionIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم المزاد'**
  String get auctionIdLabel;

  /// No description provided for @messageIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الرسالة'**
  String get messageIdLabel;

  /// No description provided for @activatePerks.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل {name}'**
  String activatePerks(String name);

  /// No description provided for @pinMessage.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت رسالة'**
  String get pinMessage;

  /// No description provided for @pinMessageDesc.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الرسالة التي تريد تثبيتها لمدة دقيقة'**
  String get pinMessageDesc;

  /// No description provided for @pin.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت'**
  String get pin;

  /// No description provided for @viewMyPerks.
  ///
  /// In ar, this message translates to:
  /// **'عرض امتيازاتي واستخدامها'**
  String get viewMyPerks;

  /// No description provided for @paymentRequestSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الدفع بنجاح'**
  String get paymentRequestSentSuccess;

  /// No description provided for @noPaymentRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات دفع حتى الآن'**
  String get noPaymentRequests;

  /// No description provided for @operationSuccessful.
  ///
  /// In ar, this message translates to:
  /// **'تمت العملية بنجاح'**
  String get operationSuccessful;

  /// No description provided for @saveNote.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الملاحظة'**
  String get saveNote;

  /// No description provided for @imageUploadError.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع الصورة، حاول مجدداً'**
  String get imageUploadError;

  /// No description provided for @paymentProofSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات الدفع بنجاح'**
  String get paymentProofSentSuccess;

  /// No description provided for @paymentProcessStepsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات التالية'**
  String get paymentProcessStepsTitle;

  /// No description provided for @paymentProcessStep1.
  ///
  /// In ar, this message translates to:
  /// **'يراجع البائع إثبات الدفع الذي أرسلته'**
  String get paymentProcessStep1;

  /// No description provided for @paymentProcessStep2.
  ///
  /// In ar, this message translates to:
  /// **'ستصلك رسالة فور الموافقة أو الرفض'**
  String get paymentProcessStep2;

  /// No description provided for @paymentProcessStep3.
  ///
  /// In ar, this message translates to:
  /// **'بعد الموافقة، تواصل مع البائع عبر الدردشة لتنسيق الاستلام أو الشحن'**
  String get paymentProcessStep3;

  /// No description provided for @paymentSupportTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تحتاج مساعدة في إكمال الدفع؟'**
  String get paymentSupportTitle;

  /// No description provided for @paymentSupportDescription.
  ///
  /// In ar, this message translates to:
  /// **'إذا تأخرت مراجعة الإثبات أو واجهتك مشكلة في إكمال الصفقة، تواصل مع فريق الدعم وسيتم إرسال رقم طلب الدفع تلقائياً.'**
  String get paymentSupportDescription;

  /// No description provided for @contactSupportAboutPayment.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم بخصوص الطلب'**
  String get contactSupportAboutPayment;

  /// No description provided for @paymentSupportPrefill.
  ///
  /// In ar, this message translates to:
  /// **'أحتاج مساعدة بخصوص طلب الدفع رقم #{requestId}.'**
  String paymentSupportPrefill(int requestId);

  /// No description provided for @approvePaymentBtn.
  ///
  /// In ar, this message translates to:
  /// **'قبول الدفع'**
  String get approvePaymentBtn;

  /// No description provided for @orderAndProofSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات الدفع • بانتظار موافقة البائع'**
  String get orderAndProofSentSuccess;

  /// No description provided for @addImageBtn.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addImageBtn;

  /// No description provided for @sendProofBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الإثبات'**
  String get sendProofBtn;

  /// No description provided for @rejectionNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الرفض (اختياري)'**
  String get rejectionNoteLabel;

  /// No description provided for @rejectionNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض إن وجد…'**
  String get rejectionNoteHint;

  /// No description provided for @noteForBuyerLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظتك للبائع'**
  String get noteForBuyerLabel;

  /// No description provided for @noteForBuyerHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف أي تعليق أو توضيح…'**
  String get noteForBuyerHint;

  /// No description provided for @complaintValidation.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوان الشكوى ووصفها'**
  String get complaintValidation;

  /// No description provided for @complaintSubmittedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تقديم الشكوى بنجاح'**
  String get complaintSubmittedSuccess;

  /// No description provided for @afterSaleComplaint.
  ///
  /// In ar, this message translates to:
  /// **'ما بعد البيع'**
  String get afterSaleComplaint;

  /// No description provided for @rejectedPaymentComplaint.
  ///
  /// In ar, this message translates to:
  /// **'دفع مرفوض'**
  String get rejectedPaymentComplaint;

  /// No description provided for @otherComplaint.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get otherComplaint;

  /// No description provided for @complaintCancelledSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الشكوى'**
  String get complaintCancelledSuccess;

  /// No description provided for @cancelComplaintTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الشكوى'**
  String get cancelComplaintTitle;

  /// No description provided for @cancelComplaintConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء هذه الشكوى؟'**
  String get cancelComplaintConfirm;

  /// No description provided for @complaintTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الشكوى'**
  String get complaintTitleLabel;

  /// No description provided for @complaintTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الشكوى'**
  String get complaintTypeLabel;

  /// No description provided for @complaintDescLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف المشكلة'**
  String get complaintDescLabel;

  /// No description provided for @complaintDescHint.
  ///
  /// In ar, this message translates to:
  /// **'اشرح ما حدث بوضوح...'**
  String get complaintDescHint;

  /// No description provided for @enterRingNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الدبلة'**
  String get enterRingNumber;

  /// No description provided for @reviewSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت المراجعة بنجاح'**
  String get reviewSuccess;

  /// No description provided for @pedigreeRingLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم حلقة الطائر'**
  String get pedigreeRingLabel;

  /// No description provided for @pedigreeRingHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: EG-2024-12345'**
  String get pedigreeRingHint;

  /// No description provided for @pedigreeDescHint.
  ///
  /// In ar, this message translates to:
  /// **'وصف إضافي من شهادة النسب'**
  String get pedigreeDescHint;

  /// No description provided for @pdfFile.
  ///
  /// In ar, this message translates to:
  /// **'ملف PDF'**
  String get pdfFile;

  /// No description provided for @ratingSubmittedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم الإرسال بنجاح'**
  String get ratingSubmittedSuccess;

  /// No description provided for @rateDealTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم الصفقة'**
  String get rateDealTitle;

  /// No description provided for @dealCompletedRateHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفقة اكتملت ✅ شاركنا رأيك في تجربتك'**
  String get dealCompletedRateHint;

  /// No description provided for @ratingLabel.
  ///
  /// In ar, this message translates to:
  /// **'تقييم'**
  String get ratingLabel;

  /// No description provided for @commentLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get commentLabel;

  /// No description provided for @submitRatingBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقييم'**
  String get submitRatingBtn;

  /// No description provided for @submitCommentBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التعليق'**
  String get submitCommentBtn;

  /// No description provided for @addCommentHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقاً (اختياري)'**
  String get addCommentHint;

  /// No description provided for @writeYourComment.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تعليقك هنا...'**
  String get writeYourComment;

  /// No description provided for @rateProductTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم المنتج'**
  String get rateProductTitle;

  /// No description provided for @rateSellerTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم البائع'**
  String get rateSellerTitle;

  /// No description provided for @rateBuyerTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيّم المشتري'**
  String get rateBuyerTitle;

  /// No description provided for @commentOnProductTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقاً على المنتج'**
  String get commentOnProductTitle;

  /// No description provided for @commentOnSellerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقاً على البائع'**
  String get commentOnSellerTitle;

  /// No description provided for @commentOnBuyerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقاً على المشتري'**
  String get commentOnBuyerTitle;

  /// No description provided for @rateBuyerDealHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفقة اكتملت ✅ هذا التقييم للمشتري نفسه وليس لمنتجك'**
  String get rateBuyerDealHint;

  /// No description provided for @rateSellerDealHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفقة اكتملت ✅ هذا التقييم للبائع نفسه'**
  String get rateSellerDealHint;

  /// No description provided for @ratedBuyerName.
  ///
  /// In ar, this message translates to:
  /// **'المشتري: {name}'**
  String ratedBuyerName(String name);

  /// No description provided for @ratedSellerName.
  ///
  /// In ar, this message translates to:
  /// **'البائع: {name}'**
  String ratedSellerName(String name);

  /// No description provided for @buyerPastRatings.
  ///
  /// In ar, this message translates to:
  /// **'تقييمات هذا المشتري'**
  String get buyerPastRatings;

  /// No description provided for @sellerPastRatings.
  ///
  /// In ar, this message translates to:
  /// **'تقييمات هذا البائع'**
  String get sellerPastRatings;

  /// No description provided for @myProductsRatingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييمات منتجاتي'**
  String get myProductsRatingsTitle;

  /// No description provided for @myRatingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييماتي'**
  String get myRatingsTitle;

  /// No description provided for @receivedRatingTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقييم المستلم'**
  String get receivedRatingTitle;

  /// No description provided for @ratingOnProduct.
  ///
  /// In ar, this message translates to:
  /// **'على: {title}'**
  String ratingOnProduct(String title);

  /// No description provided for @invalidQrCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR غير صالح — لا ينتمي لطائر في PP'**
  String get invalidQrCode;

  /// No description provided for @pigeonFormValidation.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم الدبلة والسلالة والإنجازات'**
  String get pigeonFormValidation;

  /// No description provided for @birdDataUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تعديل بيانات الطائر بنجاح'**
  String get birdDataUpdated;

  /// No description provided for @capturePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get capturePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get chooseFromGallery;

  /// No description provided for @uploadPedigreeDocument.
  ///
  /// In ar, this message translates to:
  /// **'رفع شهادة نسب'**
  String get uploadPedigreeDocument;

  /// No description provided for @pedigreeScanAi.
  ///
  /// In ar, this message translates to:
  /// **'مسح النسب الذكي'**
  String get pedigreeScanAi;

  /// No description provided for @uploadingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الرفع...'**
  String get uploadingLabel;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'إلزامي'**
  String requiredField(Object label);

  /// No description provided for @noPhotos.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صور'**
  String get noPhotos;

  /// No description provided for @printFeatureComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إضافة الطباعة قريباً'**
  String get printFeatureComingSoon;

  /// No description provided for @printBtn.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get printBtn;

  /// No description provided for @shareFeatureComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إضافة المشاركة قريباً'**
  String get shareFeatureComingSoon;

  /// No description provided for @birdDescBriefHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفاً مختصراً للطير'**
  String get birdDescBriefHint;

  /// No description provided for @birdPublishedInMarket.
  ///
  /// In ar, this message translates to:
  /// **'تم نشر الطير في السوق بنجاح'**
  String get birdPublishedInMarket;

  /// No description provided for @birdListedInMarket.
  ///
  /// In ar, this message translates to:
  /// **'الطير منشور في السوق'**
  String get birdListedInMarket;

  /// No description provided for @publishPigeon.
  ///
  /// In ar, this message translates to:
  /// **'نشر الحمامة'**
  String get publishPigeon;

  /// No description provided for @publishLinkComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'سيتم ربط النشر في الخطوة القادمة'**
  String get publishLinkComingSoon;

  /// No description provided for @viewPedigreeCertificate.
  ///
  /// In ar, this message translates to:
  /// **'عرض شهادة النسب'**
  String get viewPedigreeCertificate;

  /// No description provided for @processingLabel.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل...'**
  String get processingLabel;

  /// No description provided for @reprocessBtn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المعالجة'**
  String get reprocessBtn;

  /// No description provided for @otpNewCodeSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رمز جديد'**
  String get otpNewCodeSent;

  /// No description provided for @automatic.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get automatic;

  /// No description provided for @useBtn.
  ///
  /// In ar, this message translates to:
  /// **'استخدام'**
  String get useBtn;

  /// No description provided for @later.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get later;

  /// No description provided for @auctionTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المزاد'**
  String get auctionTitleLabel;

  /// No description provided for @auctionTitleRequired.
  ///
  /// In ar, this message translates to:
  /// **'العنوان مطلوب'**
  String get auctionTitleRequired;

  /// No description provided for @auctionTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوان المزاد'**
  String get auctionTitleHint;

  /// No description provided for @auctionDescHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل وصف المزاد'**
  String get auctionDescHint;

  /// No description provided for @tagsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم (Tags)'**
  String get tagsLabel;

  /// No description provided for @tagsHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حمام, سباق, نادر'**
  String get tagsHint;

  /// No description provided for @auctionEditNote.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تعديل العنوان والوصف والوسوم ووقتي البدء والنهاية، ولا يمكن تعديل الأسعار أو الطيور بعد إنشاء المزاد.'**
  String get auctionEditNote;

  /// No description provided for @auctionEditTeamOnlyNote.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تعديل هذا المزاد أو حذفه فقط قبل بدء موعده. بعد بدء المزاد، أي تعديل يتم من خلال فريق الدعم فقط.'**
  String get auctionEditTeamOnlyNote;

  /// No description provided for @auctionLockedAfterStartNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا المزاد بدأ بالفعل — التعديل والحذف متاحان فقط من خلال فريق الدعم.'**
  String get auctionLockedAfterStartNote;

  /// No description provided for @sellerChangesLockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم لإجراء التعديلات'**
  String get sellerChangesLockedTitle;

  /// No description provided for @marketBirdLockedAfterListingNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطائر معروض في السوق — الحذف متاح فقط من خلال فريق الدعم. يمكنك تعديل بياناته وإرسال التعديل للإدارة للمراجعة.'**
  String get marketBirdLockedAfterListingNote;

  /// No description provided for @deleteAuctionTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المزاد'**
  String get deleteAuctionTitle;

  /// No description provided for @deleteAuctionConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا المزاد؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteAuctionConfirm;

  /// No description provided for @auctionDeletedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المزاد'**
  String get auctionDeletedSuccess;

  /// No description provided for @myAuctionBirds.
  ///
  /// In ar, this message translates to:
  /// **'طيور المزاد الخاصة بي'**
  String get myAuctionBirds;

  /// No description provided for @editBirdLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطائر'**
  String get editBirdLabel;

  /// No description provided for @noAuctionBirdsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بإضافة أي طيور مزاد بعد'**
  String get noAuctionBirdsYet;

  /// No description provided for @birdUpdatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث بيانات الطائر'**
  String get birdUpdatedSuccess;

  /// No description provided for @birdLockedAfterAuctionStartNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطائر مدرج في مزاد بدأ بالفعل — التعديل والحذف متاحان فقط من خلال فريق الدعم.'**
  String get birdLockedAfterAuctionStartNote;

  /// No description provided for @myBids.
  ///
  /// In ar, this message translates to:
  /// **'مزايداتي'**
  String get myBids;

  /// No description provided for @noBidsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزايدات بعد'**
  String get noBidsYet;

  /// No description provided for @winningBid.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة فائزة'**
  String get winningBid;

  /// No description provided for @bidderChampionName.
  ///
  /// In ar, this message translates to:
  /// **'البطل {arg0}'**
  String bidderChampionName(Object arg0);

  /// No description provided for @bidders.
  ///
  /// In ar, this message translates to:
  /// **'المزايدون'**
  String get bidders;

  /// No description provided for @unknown.
  ///
  /// In ar, this message translates to:
  /// **'مجهول'**
  String get unknown;

  /// No description provided for @myCurrentBidLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزايدتك الحالية'**
  String get myCurrentBidLabel;

  /// No description provided for @myPreviousBidsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزايداتك السابقة'**
  String get myPreviousBidsLabel;

  /// No description provided for @highestBid.
  ///
  /// In ar, this message translates to:
  /// **'أعلى مزايدة'**
  String get highestBid;

  /// No description provided for @now.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get now;

  /// No description provided for @youLabel.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get youLabel;

  /// No description provided for @minutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {minutes} دقيقة'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {hours} ساعة'**
  String hoursAgo(int hours);

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {days} يوم'**
  String daysAgo(int days);

  /// No description provided for @managePedigreeCertificate.
  ///
  /// In ar, this message translates to:
  /// **'إدارة شهادة النسب'**
  String get managePedigreeCertificate;

  /// No description provided for @verifiedPedigree.
  ///
  /// In ar, this message translates to:
  /// **'نسب موثقة'**
  String get verifiedPedigree;

  /// No description provided for @healthGuarantee.
  ///
  /// In ar, this message translates to:
  /// **'ضمان صحي'**
  String get healthGuarantee;

  /// No description provided for @racesAndResults.
  ///
  /// In ar, this message translates to:
  /// **'النتائج والسباقات'**
  String get racesAndResults;

  /// No description provided for @races.
  ///
  /// In ar, this message translates to:
  /// **'السباقات'**
  String get races;

  /// No description provided for @searchResults.
  ///
  /// In ar, this message translates to:
  /// **'بحث النتائج'**
  String get searchResults;

  /// No description provided for @racesSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث في السباقات...'**
  String get racesSearchHint;

  /// No description provided for @noRacesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سباقات بعد'**
  String get noRacesYet;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResults;

  /// No description provided for @noMatchingResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة'**
  String get noMatchingResults;

  /// No description provided for @season.
  ///
  /// In ar, this message translates to:
  /// **'الموسم'**
  String get season;

  /// No description provided for @station.
  ///
  /// In ar, this message translates to:
  /// **'المحطة'**
  String get station;

  /// No description provided for @applyFilter.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق الفلتر'**
  String get applyFilter;

  /// No description provided for @clear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clear;

  /// No description provided for @raceSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدبلة أو اسم المتسابق...'**
  String get raceSearchHint;

  /// No description provided for @raceSearchDesc.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم حلقة الحمام أو اسم المتسابق'**
  String get raceSearchDesc;

  /// No description provided for @bird.
  ///
  /// In ar, this message translates to:
  /// **'طائر'**
  String get bird;

  /// No description provided for @racer.
  ///
  /// In ar, this message translates to:
  /// **'متسابق'**
  String get racer;

  /// No description provided for @ringLabel.
  ///
  /// In ar, this message translates to:
  /// **'حلقة: {ring}'**
  String ringLabel(String ring);

  /// No description provided for @loadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loadMore;

  /// No description provided for @clubRaces.
  ///
  /// In ar, this message translates to:
  /// **'سباقات الأندية'**
  String get clubRaces;

  /// No description provided for @olrRaces.
  ///
  /// In ar, this message translates to:
  /// **'سباقات O.L.R'**
  String get olrRaces;

  /// No description provided for @rankLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز'**
  String get rankLabel;

  /// No description provided for @clubNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم النادي'**
  String get clubNameLabel;

  /// No description provided for @competitorNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المتسابق'**
  String get competitorNameLabel;

  /// No description provided for @birdRingLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطير'**
  String get birdRingLabel;

  /// No description provided for @pointNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم النقطة'**
  String get pointNameLabel;

  /// No description provided for @hobbyistNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الهاوي'**
  String get hobbyistNameLabel;

  /// No description provided for @filterSearchPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر الفلاتر واضغط بحث لعرض النتائج'**
  String get filterSearchPrompt;

  /// No description provided for @requiredFieldsError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى ملء الحقول الإلزامية: الدولة والنادي والسيزون'**
  String get requiredFieldsError;

  /// No description provided for @clearData.
  ///
  /// In ar, this message translates to:
  /// **'مسح البيانات'**
  String get clearData;

  /// No description provided for @chooseSeason.
  ///
  /// In ar, this message translates to:
  /// **'اختر السيزون'**
  String get chooseSeason;

  /// No description provided for @speedUnit.
  ///
  /// In ar, this message translates to:
  /// **'م/د'**
  String get speedUnit;

  /// No description provided for @distanceKmUnit.
  ///
  /// In ar, this message translates to:
  /// **'كم'**
  String get distanceKmUnit;

  /// No description provided for @racePointsLabel.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get racePointsLabel;

  /// No description provided for @totalBirdsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي عدد الطيور'**
  String get totalBirdsLabel;

  /// No description provided for @resultLine1Label.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة 1'**
  String get resultLine1Label;

  /// No description provided for @resultLine2Label.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة 2'**
  String get resultLine2Label;

  /// No description provided for @baskLabel.
  ///
  /// In ar, this message translates to:
  /// **'Bask'**
  String get baskLabel;

  /// No description provided for @seasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'السيزون'**
  String get seasonLabel;

  /// No description provided for @arrivalDateTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ ووقت الوصول'**
  String get arrivalDateTimeLabel;

  /// No description provided for @timeDifferenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'فرق التوقيت'**
  String get timeDifferenceLabel;

  /// No description provided for @olrStationNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المحطة'**
  String get olrStationNameLabel;

  /// No description provided for @olrSeasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'السيزون'**
  String get olrSeasonLabel;

  /// No description provided for @returningBirdsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطيور العائدة'**
  String get returningBirdsCountLabel;

  /// No description provided for @participatingBirdsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطيور المشاركة'**
  String get participatingBirdsCountLabel;

  /// Upload box file size/type hint
  ///
  /// In ar, this message translates to:
  /// **'PNG, JPG حتى 10MB'**
  String get uploadSizeHint;

  /// Service provider registration subtitle
  ///
  /// In ar, this message translates to:
  /// **'للشركات والموردين'**
  String get serviceProviderSubtitle;

  /// No description provided for @mustAgreeToTerms.
  ///
  /// In ar, this message translates to:
  /// **'يجب الموافقة على الشروط والأحكام'**
  String get mustAgreeToTerms;

  /// No description provided for @registerSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب بنجاح'**
  String get registerSuccess;

  /// No description provided for @username.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم المستخدم (بدون مسافات)'**
  String get usernameHint;

  /// Username persistent helper text clarifying required format
  ///
  /// In ar, this message translates to:
  /// **'من 3 إلى 150 حرفًا، ويُسمح فقط بالحروف والأرقام والرموز: . @ + - _'**
  String get usernameHelper;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل، أرقام وحروف'**
  String get passwordHint;

  /// Password persistent helper text clarifying required format
  ///
  /// In ar, this message translates to:
  /// **'• 8 أحرف على الأقل\n• ليست أرقامًا فقط\n• غير مطابقة لاسم المستخدم'**
  String get passwordHelper;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'أعد كتابة كلمة المرور للتأكيد'**
  String get confirmPasswordHint;

  /// Confirm password persistent helper text
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تتطابق مع كلمة المرور أعلاه'**
  String get confirmPasswordHelper;

  /// Personal account type label
  ///
  /// In ar, this message translates to:
  /// **'حساب شخصي'**
  String get personalAccount;

  /// Personal account type subtitle
  ///
  /// In ar, this message translates to:
  /// **'للمربين والمشترين'**
  String get personalAccountSub;

  /// Note on the account type screen clarifying Loft Manager requires a subscription for personal accounts
  ///
  /// In ar, this message translates to:
  /// **'(برنامج Loft Manager يتطلب اشتراك)'**
  String get personalAccountLoftManagerNote;

  /// Phone number input hint
  ///
  /// In ar, this message translates to:
  /// **'مثال: +201xxxxxxxxx أو +966xxxxxxxxx'**
  String get phoneHint;

  /// Phone number persistent helper text clarifying required format
  ///
  /// In ar, this message translates to:
  /// **'يجب إدخال رمز الدولة (+) بدون صفر في البداية'**
  String get phoneHelper;

  /// Signup phone number input hint — local digits only, dial code comes from the country prefix
  ///
  /// In ar, this message translates to:
  /// **'مثال: 5xxxxxxxx (بدون صفر في البداية)'**
  String get signupPhoneHint;

  /// Signup phone helper telling the user to tap the flag prefix to pick the dial code
  ///
  /// In ar, this message translates to:
  /// **'اضغط على العلم لاختيار رمز الدولة'**
  String get signupPhoneHelper;

  /// Validation error when the phone prefix country doesn't match the selected signup country
  ///
  /// In ar, this message translates to:
  /// **'رمز الدولة في رقم الهاتف يجب أن يطابق الدولة المختارة'**
  String get phoneCountryMismatchError;

  /// Age label
  ///
  /// In ar, this message translates to:
  /// **'العمر'**
  String get age;

  /// Location label
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get location;

  /// Flying speed label
  ///
  /// In ar, this message translates to:
  /// **'السرعة'**
  String get flyingSpeed;

  /// Kilometres per hour unit abbreviation
  ///
  /// In ar, this message translates to:
  /// **'كم/س'**
  String get kmPerHour;

  /// Stamina label
  ///
  /// In ar, this message translates to:
  /// **'التحمل'**
  String get stamina;

  /// Achievements label
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievements;

  /// Stamina level: excellent
  ///
  /// In ar, this message translates to:
  /// **'ممتاز'**
  String get staminaExcellent;

  /// Stamina level: very good
  ///
  /// In ar, this message translates to:
  /// **'جيد جداً'**
  String get staminaVeryGood;

  /// Stamina level: good
  ///
  /// In ar, this message translates to:
  /// **'جيد'**
  String get staminaGood;

  /// Gender/age label: young (chick)
  ///
  /// In ar, this message translates to:
  /// **'صغير'**
  String get genderYoung;

  /// Gender label: unspecified
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get genderUnspecified;

  /// Label shown when an auction countdown has expired
  ///
  /// In ar, this message translates to:
  /// **'انتهى'**
  String get auctionEnded;

  /// No description provided for @priceEgpFormat.
  ///
  /// In ar, this message translates to:
  /// **'ج.م {amount}'**
  String priceEgpFormat(String amount);

  /// Value is unspecified / unknown
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get unspecified;

  /// Age label: less than one year old
  ///
  /// In ar, this message translates to:
  /// **'أقل من سنة'**
  String get lessThanAYear;

  /// Location or field not available
  ///
  /// In ar, this message translates to:
  /// **'غير متاح'**
  String get notAvailable;

  /// Fallback when no description is provided
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وصف.'**
  String get noDescription;

  /// AppBar title for the bird detail page
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحمام'**
  String get pigeonDetails;

  /// No description provided for @savingsAmount.
  ///
  /// In ar, this message translates to:
  /// **'توفير {amount} ج.م'**
  String savingsAmount(String amount);

  /// No description provided for @switchedToLoft.
  ///
  /// In ar, this message translates to:
  /// **'تم التبديل إلى {name}'**
  String switchedToLoft(String name);

  /// No description provided for @discountPercent.
  ///
  /// In ar, this message translates to:
  /// **'خصم {percent}%'**
  String discountPercent(Object percent);

  /// No description provided for @liveViewersCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} شخص يشاهدون الآن'**
  String liveViewersCount(Object count);

  /// No description provided for @todayRequestsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلب اليوم'**
  String todayRequestsCount(Object count);

  /// Button label shown to the owner instead of buy now
  ///
  /// In ar, this message translates to:
  /// **'هذا الطائر ملكك'**
  String get thisBirdIsYours;

  /// Button label shown to the owner instead of buy now/add to cart on a market product
  ///
  /// In ar, this message translates to:
  /// **'هذا المنتج ملكك'**
  String get thisProductIsYours;

  /// Shown to buyer instead of the payment method selector when the seller hasn't configured any payment methods
  ///
  /// In ar, this message translates to:
  /// **'لم يقم البائع بتحديد طريقة دفع بعد'**
  String get sellerHasNoPaymentMethod;

  /// Buy now button label with limited offer note
  ///
  /// In ar, this message translates to:
  /// **'🛒 اشتري الآن - عرض لفترة محدودة!'**
  String get buyNowLimitedOffer;

  /// DNA registered verification chip label
  ///
  /// In ar, this message translates to:
  /// **'DNA مسجل'**
  String get dnaRegistered;

  /// Label for the bird photo thumbnail
  ///
  /// In ar, this message translates to:
  /// **'صورة الطير'**
  String get birdPhoto;

  /// Label for the wing photo thumbnail
  ///
  /// In ar, this message translates to:
  /// **'الجناح'**
  String get birdWing;

  /// Label for the eye photo thumbnail
  ///
  /// In ar, this message translates to:
  /// **'العين'**
  String get birdEye;

  /// Label for the ring number photo thumbnail
  ///
  /// In ar, this message translates to:
  /// **'رقم الدبلة'**
  String get ringNumberThumbnail;

  /// No description provided for @photoNumber.
  ///
  /// In ar, this message translates to:
  /// **'صورة {number}'**
  String photoNumber(int number);

  /// Label for the bird video thumbnail
  ///
  /// In ar, this message translates to:
  /// **'فيديو الطير'**
  String get birdVideo;

  /// View count badge showing zero views on media
  ///
  /// In ar, this message translates to:
  /// **'0 مشاهدة'**
  String get zeroViews;

  /// Empty state when there are no reviews
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات بعد'**
  String get noReviewsYet;

  /// Button to view all reviews with count
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع التقييمات ({count})'**
  String viewAllReviews(int count);

  /// No description provided for @emptyCartTitle.
  ///
  /// In ar, this message translates to:
  /// **'عربتك فارغة'**
  String get emptyCartTitle;

  /// No description provided for @emptyCartSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح السوق وأضف منتجات إلى عربتك'**
  String get emptyCartSubtitle;

  /// No description provided for @completeOrder.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الطلب'**
  String get completeOrder;

  /// No description provided for @paymentProofSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الدفع'**
  String get paymentProofSheetTitle;

  /// No description provided for @paymentProofSheetSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إرفاق صورة إثبات الدفع قبل إتمام الطلب'**
  String get paymentProofSheetSubtitle;

  /// No description provided for @attachProofBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق إثبات الدفع'**
  String get attachProofBtn;

  /// No description provided for @changeProofBtn.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الملف'**
  String get changeProofBtn;

  /// No description provided for @proofRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب إرفاق إثبات الدفع للمتابعة'**
  String get proofRequired;

  /// No description provided for @proofAttached.
  ///
  /// In ar, this message translates to:
  /// **'تم إرفاق إثبات الدفع'**
  String get proofAttached;

  /// No description provided for @confirmAndCheckout.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وإتمام الطلب'**
  String get confirmAndCheckout;

  /// No description provided for @placeOrderBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get placeOrderBtn;

  /// No description provided for @submitProofBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال إثبات الدفع'**
  String get submitProofBtn;

  /// No description provided for @proofSubmittedForSeller.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات الدفع'**
  String get proofSubmittedForSeller;

  /// No description provided for @uploadProofPerSellerHint.
  ///
  /// In ar, this message translates to:
  /// **'ارفع إثبات الدفع لكل بائع على حدة بالأسفل'**
  String get uploadProofPerSellerHint;

  /// Section header listing the birds in a given auction
  ///
  /// In ar, this message translates to:
  /// **'الطيور في هذا المزاد'**
  String get birdsInThisAuction;

  /// Countdown: days remaining
  ///
  /// In ar, this message translates to:
  /// **'{count} يوم متبقي'**
  String daysRemaining(int count);

  /// Countdown: hours remaining
  ///
  /// In ar, this message translates to:
  /// **'{count} ساعة متبقية'**
  String hoursRemaining(int count);

  /// Countdown: minutes remaining
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة متبقية'**
  String minutesRemaining(int count);

  /// Countdown to auction start: days
  ///
  /// In ar, this message translates to:
  /// **'يبدأ خلال {count} يوم'**
  String auctionStartsInDays(int count);

  /// Countdown to auction start: hours
  ///
  /// In ar, this message translates to:
  /// **'يبدأ خلال {count} ساعة'**
  String auctionStartsInHours(int count);

  /// Countdown to auction start: minutes
  ///
  /// In ar, this message translates to:
  /// **'يبدأ خلال {count} دقيقة'**
  String auctionStartsInMinutes(int count);

  /// Countdown to auction start: less than a minute
  ///
  /// In ar, this message translates to:
  /// **'يبدأ خلال لحظات'**
  String get auctionStartsInMoments;

  /// Auction/item status: active
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActive;

  /// Auction/item status: ended
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get statusEnded;

  /// Auction/item status: upcoming
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get statusUpcoming;

  /// Item status: sold
  ///
  /// In ar, this message translates to:
  /// **'مُباع'**
  String get statusSold;

  /// Item status: unsold
  ///
  /// In ar, this message translates to:
  /// **'غير مُباع'**
  String get statusUnsold;

  /// Item status: reserved (deposit approved, awaiting balance)
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get statusReservedItem;

  /// Item status: awaiting deposit
  ///
  /// In ar, this message translates to:
  /// **'بانتظار العربون'**
  String get statusAwaitingDeposit;

  /// Seller section: auctions that have finished
  ///
  /// In ar, this message translates to:
  /// **'المزادات المنتهية'**
  String get finishedAuctions;

  /// No description provided for @winnerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفائز: {arg0}'**
  String winnerLabel(Object arg0);

  /// Shown when a finished auction item has no winner
  ///
  /// In ar, this message translates to:
  /// **'بدون فائز'**
  String get noWinner;

  /// No description provided for @finalPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر النهائي'**
  String get finalPriceLabel;

  /// No description provided for @priceInYourCurrency.
  ///
  /// In ar, this message translates to:
  /// **'السعر التقريبي بعملتك'**
  String get priceInYourCurrency;

  /// No description provided for @auctionItemsAndWinners.
  ///
  /// In ar, this message translates to:
  /// **'عناصر المزاد والفائزون'**
  String get auctionItemsAndWinners;

  /// No description provided for @endedOnDate.
  ///
  /// In ar, this message translates to:
  /// **'انتهى في {arg0}'**
  String endedOnDate(Object arg0);

  /// Item status: cancelled
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get statusCancelled;

  /// Auction status: closed by admin
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get statusClosed;

  /// No description provided for @auctionTypeSingle.
  ///
  /// In ar, this message translates to:
  /// **'طائر واحد'**
  String get auctionTypeSingle;

  /// No description provided for @auctionTypeMulti.
  ///
  /// In ar, this message translates to:
  /// **'متعدد الطيور'**
  String get auctionTypeMulti;

  /// No description provided for @auctionTypePair.
  ///
  /// In ar, this message translates to:
  /// **'زوج (ذكر وأنثى)'**
  String get auctionTypePair;

  /// No description provided for @auctionTypeBreeding.
  ///
  /// In ar, this message translates to:
  /// **'زوج تربية'**
  String get auctionTypeBreeding;

  /// No description provided for @auctionTypeRacing.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة سباق'**
  String get auctionTypeRacing;

  /// Minimum bid increment label with amount
  ///
  /// In ar, this message translates to:
  /// **'حد أدنى: {amount}'**
  String minBidLabel(String amount);

  /// Number of birds in the auction
  ///
  /// In ar, this message translates to:
  /// **'{count} طائر'**
  String birdCount(int count);

  /// Number of bids on an auction item
  ///
  /// In ar, this message translates to:
  /// **'{count} مزايدة'**
  String bidCountLabel(int count);

  /// No description provided for @byProceedingYouAgree.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة، أنت توافق على '**
  String get byProceedingYouAgree;

  /// No description provided for @andConnector.
  ///
  /// In ar, this message translates to:
  /// **' و'**
  String get andConnector;

  /// No description provided for @auctionBidAmountEgp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String auctionBidAmountEgp(String amount);

  /// No description provided for @viewAllReviewsText.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع التقييمات'**
  String get viewAllReviewsText;

  /// No description provided for @blockSeller.
  ///
  /// In ar, this message translates to:
  /// **'حظر البائع'**
  String get blockSeller;

  /// No description provided for @unblockSeller.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحظر'**
  String get unblockSeller;

  /// No description provided for @followingNow.
  ///
  /// In ar, this message translates to:
  /// **'تتابع الآن'**
  String get followingNow;

  /// No description provided for @contactSeller.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع البائع'**
  String get contactSeller;

  /// No description provided for @followSellerToContact.
  ///
  /// In ar, this message translates to:
  /// **'تابع هذا البائع للتواصل معه'**
  String get followSellerToContact;

  /// No description provided for @aboutBreeder.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عن المربي'**
  String get aboutBreeder;

  /// No description provided for @noAdditionalInfo.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معلومات إضافية'**
  String get noAdditionalInfo;

  /// No description provided for @breederAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات المربي'**
  String get breederAuctions;

  /// No description provided for @reviews.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get reviews;

  /// No description provided for @averageRating.
  ///
  /// In ar, this message translates to:
  /// **'متوسط التقييم'**
  String get averageRating;

  /// No description provided for @activeAuction.
  ///
  /// In ar, this message translates to:
  /// **'مزاد نشط'**
  String get activeAuction;

  /// No description provided for @outOfFive.
  ///
  /// In ar, this message translates to:
  /// **'من 5'**
  String get outOfFive;

  /// No description provided for @whatDoYouWantToAdd.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تضيف؟'**
  String get whatDoYouWantToAdd;

  /// No description provided for @addAuctionBirds.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طيور للمزاد'**
  String get addAuctionBirds;

  /// No description provided for @startAuctionForBirds.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ مزاد على حمامك الزاجل'**
  String get startAuctionForBirds;

  /// No description provided for @addFixedPriceBirds.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طيور بسعر ثابت'**
  String get addFixedPriceBirds;

  /// No description provided for @directSaleFixedPrice.
  ///
  /// In ar, this message translates to:
  /// **'بيع مباشر بسعر محدد مسبقاً'**
  String get directSaleFixedPrice;

  /// No description provided for @addProducts.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتجات'**
  String get addProducts;

  /// No description provided for @productsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوية، مكملات، مستلزمات وأكثر'**
  String get productsSubtitle;

  /// No description provided for @manageSubscriptions.
  ///
  /// In ar, this message translates to:
  /// **'إدارة اشتراكاتي'**
  String get manageSubscriptions;

  /// No description provided for @subscribeToCreateAuctions.
  ///
  /// In ar, this message translates to:
  /// **'اشترك في باقة لتتمكن من إنشاء المزادات'**
  String get subscribeToCreateAuctions;

  /// No description provided for @dataLoadError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل البيانات'**
  String get dataLoadError;

  /// No description provided for @discoverAuctionsAndBreeders.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف أحدث المزادات والمربين'**
  String get discoverAuctionsAndBreeders;

  /// No description provided for @bestSeller.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر مبيعاً'**
  String get bestSeller;

  /// No description provided for @browseProducts.
  ///
  /// In ar, this message translates to:
  /// **'تصفح المنتجات'**
  String get browseProducts;

  /// No description provided for @free.
  ///
  /// In ar, this message translates to:
  /// **'مجاني'**
  String get free;

  /// No description provided for @homeDelivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل للمنزل'**
  String get homeDelivery;

  /// No description provided for @availableProduct.
  ///
  /// In ar, this message translates to:
  /// **'منتج متاح'**
  String get availableProduct;

  /// No description provided for @allProductsHighQuality.
  ///
  /// In ar, this message translates to:
  /// **'جميع المنتجات عالية الجودة'**
  String get allProductsHighQuality;

  /// No description provided for @certifiedOriginalProducts.
  ///
  /// In ar, this message translates to:
  /// **'منتجات أصلية معتمدة لصحة حمامك'**
  String get certifiedOriginalProducts;

  /// No description provided for @activeOffers.
  ///
  /// In ar, this message translates to:
  /// **'عروض نشطة'**
  String get activeOffers;

  /// No description provided for @suggestedForYou.
  ///
  /// In ar, this message translates to:
  /// **'مقترح لك'**
  String get suggestedForYou;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

  /// No description provided for @followedAlt.
  ///
  /// In ar, this message translates to:
  /// **'متابَع'**
  String get followedAlt;

  /// No description provided for @noProducts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات'**
  String get noProducts;

  /// No description provided for @productsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} منتج'**
  String productsCount(int count);

  /// No description provided for @newest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get newest;

  /// No description provided for @priceLowToHigh.
  ///
  /// In ar, this message translates to:
  /// **'السعر: الأقل أولاً'**
  String get priceLowToHigh;

  /// No description provided for @priceHighToLow.
  ///
  /// In ar, this message translates to:
  /// **'السعر: الأعلى أولاً'**
  String get priceHighToLow;

  /// No description provided for @sort.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب'**
  String get sort;

  /// No description provided for @reviewsCount.
  ///
  /// In ar, this message translates to:
  /// **'({count} تقييم)'**
  String reviewsCount(int count);

  /// No description provided for @benefits.
  ///
  /// In ar, this message translates to:
  /// **'الفوائد'**
  String get benefits;

  /// No description provided for @myInsights.
  ///
  /// In ar, this message translates to:
  /// **'إحصائياتي'**
  String get myInsights;

  /// No description provided for @insightsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'فشل تحميل الإحصائيات'**
  String get insightsLoadError;

  /// No description provided for @closedAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات مغلقة'**
  String get closedAuctions;

  /// No description provided for @totalOffersReceived.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي العروض المستلمة'**
  String get totalOffersReceived;

  /// No description provided for @uniqueBidders.
  ///
  /// In ar, this message translates to:
  /// **'مزايدون فريدون'**
  String get uniqueBidders;

  /// No description provided for @completedSales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات مكتملة'**
  String get completedSales;

  /// No description provided for @pendingPaymentRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات دفع معلقة'**
  String get pendingPaymentRequests;

  /// No description provided for @listedProducts.
  ///
  /// In ar, this message translates to:
  /// **'منتجات معروضة'**
  String get listedProducts;

  /// No description provided for @pendingOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات معلقة'**
  String get pendingOrders;

  /// No description provided for @lowStock.
  ///
  /// In ar, this message translates to:
  /// **'مخزون منخفض'**
  String get lowStock;

  /// No description provided for @engagement.
  ///
  /// In ar, this message translates to:
  /// **'التفاعل'**
  String get engagement;

  /// No description provided for @totalFollowers.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المتابعين'**
  String get totalFollowers;

  /// No description provided for @newFollowers7Days.
  ///
  /// In ar, this message translates to:
  /// **'متابعون جدد (7 أيام)'**
  String get newFollowers7Days;

  /// No description provided for @activeConversations.
  ///
  /// In ar, this message translates to:
  /// **'محادثات نشطة'**
  String get activeConversations;

  /// No description provided for @unreadMessages.
  ///
  /// In ar, this message translates to:
  /// **'رسائل غير مقروءة'**
  String get unreadMessages;

  /// No description provided for @profileViews7Days.
  ///
  /// In ar, this message translates to:
  /// **'مشاهدات الملف (7 أيام)'**
  String get profileViews7Days;

  /// No description provided for @auctionViews7Days.
  ///
  /// In ar, this message translates to:
  /// **'مشاهدات المزادات (7 أيام)'**
  String get auctionViews7Days;

  /// No description provided for @marketViews7Days.
  ///
  /// In ar, this message translates to:
  /// **'مشاهدات المتجر (7 أيام)'**
  String get marketViews7Days;

  /// No description provided for @trust.
  ///
  /// In ar, this message translates to:
  /// **'الموثوقية'**
  String get trust;

  /// No description provided for @ratingsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد التقييمات'**
  String get ratingsCount;

  /// No description provided for @newReviews7Days.
  ///
  /// In ar, this message translates to:
  /// **'مراجعات جديدة (7 أيام)'**
  String get newReviews7Days;

  /// No description provided for @badges.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة'**
  String get badges;

  /// No description provided for @package.
  ///
  /// In ar, this message translates to:
  /// **'الباقة'**
  String get package;

  /// No description provided for @currentPackage.
  ///
  /// In ar, this message translates to:
  /// **'الباقة الحالية'**
  String get currentPackage;

  /// No description provided for @packageNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الباقة'**
  String get packageNumber;

  /// No description provided for @subscriptionStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الاشتراك'**
  String get subscriptionStatus;

  /// No description provided for @inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get inactive;

  /// No description provided for @remainingAuctionQuota.
  ///
  /// In ar, this message translates to:
  /// **'حصة المزادات المتبقية'**
  String get remainingAuctionQuota;

  /// No description provided for @remainingMarketQuota.
  ///
  /// In ar, this message translates to:
  /// **'حصة المتجر المتبقية'**
  String get remainingMarketQuota;

  /// No description provided for @remainingPackagePoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الباقة المتبقية'**
  String get remainingPackagePoints;

  /// No description provided for @promotedAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات مروجة'**
  String get promotedAuctions;

  /// No description provided for @promotedProducts.
  ///
  /// In ar, this message translates to:
  /// **'منتجات مروجة'**
  String get promotedProducts;

  /// No description provided for @packageExpiryDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ انتهاء الباقة'**
  String get packageExpiryDate;

  /// No description provided for @activeOnly.
  ///
  /// In ar, this message translates to:
  /// **'النشطة فقط'**
  String get activeOnly;

  /// No description provided for @previous.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get previous;

  /// No description provided for @badgesLoadError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل الأوسمة'**
  String get badgesLoadError;

  /// No description provided for @noBadgesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أوسمة بعد'**
  String get noBadgesYet;

  /// No description provided for @completeDealsForBadges.
  ///
  /// In ar, this message translates to:
  /// **'أكمل صفقاتك وتفاعل مع المنصة لتحصل على أوسمة'**
  String get completeDealsForBadges;

  /// No description provided for @expired.
  ///
  /// In ar, this message translates to:
  /// **'منتهٍ'**
  String get expired;

  /// No description provided for @enterValidPrice.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال سعر صحيح'**
  String get enterValidPrice;

  /// No description provided for @viewPackages.
  ///
  /// In ar, this message translates to:
  /// **'عرض الباقات'**
  String get viewPackages;

  /// No description provided for @createNewAuction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مزاد جديد'**
  String get createNewAuction;

  /// No description provided for @auctionData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المزاد'**
  String get auctionData;

  /// No description provided for @auctionTitleFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المزاد *'**
  String get auctionTitleFieldLabel;

  /// No description provided for @auctionTitleExample.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حمام زاجل مميز'**
  String get auctionTitleExample;

  /// No description provided for @auctionDescBriefHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفاً مختصراً للمزاد'**
  String get auctionDescBriefHint;

  /// No description provided for @auctionImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة المزاد'**
  String get auctionImage;

  /// No description provided for @auctionTypeField.
  ///
  /// In ar, this message translates to:
  /// **'نوع المزاد'**
  String get auctionTypeField;

  /// No description provided for @chooseStartDateTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ ووقت البدء'**
  String get chooseStartDateTime;

  /// No description provided for @chooseEndDateTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ ووقت الانتهاء'**
  String get chooseEndDateTime;

  /// No description provided for @minBidField.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للمزايدة'**
  String get minBidField;

  /// No description provided for @tagsFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم'**
  String get tagsFieldLabel;

  /// No description provided for @auctionSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المزاد'**
  String get auctionSettings;

  /// No description provided for @additionalFeaturesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميزات إضافية'**
  String get additionalFeaturesTitle;

  /// No description provided for @auctionModeNormalTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزاد عادي'**
  String get auctionModeNormalTitle;

  /// No description provided for @auctionModeNormalDesc.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة مفتوحة، وسداد القيمة كاملة خلال 48 ساعة بعد الفوز.'**
  String get auctionModeNormalDesc;

  /// No description provided for @auctionModeConditionalTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مشروط'**
  String get auctionModeConditionalTitle;

  /// No description provided for @auctionModeConditionalDesc.
  ///
  /// In ar, this message translates to:
  /// **'عند المزايدة يمكنك الاختيار بين مزايدة عادية (سداد كامل خلال 48 ساعة عند الفوز) أو مزايدة مشروطة بعربون (سداد عربون خلال 60 دقيقة لحجز الطير، ثم الباقي خلال المدة الآتية).'**
  String get auctionModeConditionalDesc;

  /// No description provided for @auctionModeSilentTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزاد صامت'**
  String get auctionModeSilentTitle;

  /// No description provided for @auctionModeSilentDesc.
  ///
  /// In ar, this message translates to:
  /// **'لا يرى المزايدون السعر الحالي أو عروض الآخرين — يُعلن الفائز فقط عند انتهاء المزاد.'**
  String get auctionModeSilentDesc;

  /// No description provided for @auctionModeRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار نوع المزاد'**
  String get auctionModeRequiredError;

  /// No description provided for @autoExtend.
  ///
  /// In ar, this message translates to:
  /// **'تمديد تلقائي'**
  String get autoExtend;

  /// No description provided for @autoExtendDesc.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد تلقائياً عند وجود مزايدات في آخر الدقائق'**
  String get autoExtendDesc;

  /// No description provided for @autoExtendOnHint.
  ///
  /// In ar, this message translates to:
  /// **'في حالة المزايدة آخر 10 دقائق يتم تمديد المزاد 5 دقائق في كل مرة'**
  String get autoExtendOnHint;

  /// No description provided for @autoExtendOffHint.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد غير مفعل'**
  String get autoExtendOffHint;

  /// No description provided for @extensionDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة التمديد'**
  String get extensionDuration;

  /// No description provided for @depositRequired.
  ///
  /// In ar, this message translates to:
  /// **'العربون مطلوب'**
  String get depositRequired;

  /// No description provided for @depositRequiredDesc.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب المزاد دفع عربون لتأكيد المزايدة'**
  String get depositRequiredDesc;

  /// No description provided for @paymentDeadlineDays.
  ///
  /// In ar, this message translates to:
  /// **'مهلة الدفع بالأيام'**
  String get paymentDeadlineDays;

  /// No description provided for @birdsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطيور: {arg0}'**
  String birdsCount(Object arg0);

  /// No description provided for @createAuction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء المزاد'**
  String get createAuction;

  /// No description provided for @nextArrow.
  ///
  /// In ar, this message translates to:
  /// **'التالي ←'**
  String get nextArrow;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @birds.
  ///
  /// In ar, this message translates to:
  /// **'الطيور'**
  String get birds;

  /// No description provided for @chick.
  ///
  /// In ar, this message translates to:
  /// **'فرخ'**
  String get chick;

  /// No description provided for @amountDisplay.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ: {arg0} ج.م'**
  String amountDisplay(Object arg0);

  /// No description provided for @viewPaymentDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض تفاصيل الدفع'**
  String get viewPaymentDetails;

  /// No description provided for @minBidDisplay.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى: {arg0}'**
  String minBidDisplay(Object arg0);

  /// No description provided for @myBidDisplay.
  ///
  /// In ar, this message translates to:
  /// **'عرضك الحالي: {arg0}'**
  String myBidDisplay(Object arg0);

  /// No description provided for @yourAuctionCannotBid.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك المزايدة على مزادك'**
  String get yourAuctionCannotBid;

  /// No description provided for @auctionNotStartedYet.
  ///
  /// In ar, this message translates to:
  /// **'المزاد لم يبدأ بعد'**
  String get auctionNotStartedYet;

  /// No description provided for @wonAuction.
  ///
  /// In ar, this message translates to:
  /// **'فزت بالمزاد #{arg0}'**
  String wonAuction(Object arg0);

  /// No description provided for @enterValidNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً صحيحاً'**
  String get enterValidNumber;

  /// No description provided for @minBidValidation.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا تقل المزايدة عن {arg0}'**
  String minBidValidation(Object arg0);

  /// No description provided for @minimumLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى'**
  String get minimumLabel;

  /// No description provided for @orderConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get orderConfirmationTitle;

  /// No description provided for @orderSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب بنجاح'**
  String get orderSentSuccess;

  /// No description provided for @awaitingSellerApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار موافقة البائع'**
  String get awaitingSellerApproval;

  /// No description provided for @orderNumber.
  ///
  /// In ar, this message translates to:
  /// **'طلب #{arg0}'**
  String orderNumber(Object arg0);

  /// No description provided for @statusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get statusLabel;

  /// No description provided for @backToHome.
  ///
  /// In ar, this message translates to:
  /// **'العودة للرئيسية'**
  String get backToHome;

  /// No description provided for @quantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية: {arg0}'**
  String quantityLabel(Object arg0);

  /// No description provided for @orderDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get orderDetails;

  /// No description provided for @sellerName.
  ///
  /// In ar, this message translates to:
  /// **'البائع: {arg0}'**
  String sellerName(Object arg0);

  /// No description provided for @cashbackEarned.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك مكتسب: {arg0}'**
  String cashbackEarned(Object arg0);

  /// No description provided for @cashbackRedeemed.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك مستخدم: {arg0}'**
  String cashbackRedeemed(Object arg0);

  /// No description provided for @statusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get statusPending;

  /// No description provided for @statusProcessing.
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get statusProcessing;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get statusCompleted;

  /// No description provided for @statusApproved.
  ///
  /// In ar, this message translates to:
  /// **'موافق عليه'**
  String get statusApproved;

  /// No description provided for @orderItemRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض من البائع'**
  String get orderItemRejected;

  /// No description provided for @paymentUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'الدفع قيد المراجعة'**
  String get paymentUnderReview;

  /// No description provided for @statusPartialRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض جزئياً'**
  String get statusPartialRejected;

  /// No description provided for @orderSummary.
  ///
  /// In ar, this message translates to:
  /// **'{arg0} منتجات - {arg1}'**
  String orderSummary(Object arg0, Object arg1);

  /// No description provided for @orderItemSummary.
  ///
  /// In ar, this message translates to:
  /// **'{arg0} × {arg1}'**
  String orderItemSummary(Object arg0, Object arg1);

  /// No description provided for @orderTotalSar.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي: {arg0} ر.س'**
  String orderTotalSar(Object arg0);

  /// No description provided for @pointsLoyaltyLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات الولاء من الخادم'**
  String get pointsLoyaltyLoadError;

  /// No description provided for @pointsSystemTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظام PP Coins'**
  String get pointsSystemTitle;

  /// No description provided for @pointsSystemSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اكسب نقاطاً واستبدلها بجوائز حصرية'**
  String get pointsSystemSubtitle;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك الحالي'**
  String get currentBalance;

  /// No description provided for @pointsAmount.
  ///
  /// In ar, this message translates to:
  /// **'{count} نقطة'**
  String pointsAmount(Object count);

  /// No description provided for @pointsTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'🪙  النقاط'**
  String get pointsTabLabel;

  /// No description provided for @rewardsTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'🎁  الجوائز'**
  String get rewardsTabLabel;

  /// No description provided for @totalPoints.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي النقاط'**
  String get totalPoints;

  /// No description provided for @loyaltyPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الولاء'**
  String get loyaltyPoints;

  /// No description provided for @packagePoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الباقة'**
  String get packagePoints;

  /// No description provided for @pointsLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل النقاط'**
  String get pointsLog;

  /// No description provided for @noPointTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات نقاط بعد'**
  String get noPointTransactions;

  /// No description provided for @viewAllTransactions.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل المعاملات'**
  String get viewAllTransactions;

  /// No description provided for @howEarnPoints.
  ///
  /// In ar, this message translates to:
  /// **'كيف تكسب نقاطاً؟'**
  String get howEarnPoints;

  /// No description provided for @pointsValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة النقاط'**
  String get pointsValue;

  /// No description provided for @pointsExpiryNote.
  ///
  /// In ar, this message translates to:
  /// **'النقاط صالحة لمدة سنة من تاريخ الكسب. تُضاف تلقائياً بعد إتمام كل عملية.'**
  String get pointsExpiryNote;

  /// No description provided for @earnCompleteSalePurchase.
  ///
  /// In ar, this message translates to:
  /// **'إتمام بيع أو شراء'**
  String get earnCompleteSalePurchase;

  /// No description provided for @earnCompleteSalePurchaseSub.
  ///
  /// In ar, this message translates to:
  /// **'لكل صفقة مكتملة'**
  String get earnCompleteSalePurchaseSub;

  /// No description provided for @earnPayOnTime.
  ///
  /// In ar, this message translates to:
  /// **'سداد في الوقت المحدد'**
  String get earnPayOnTime;

  /// No description provided for @earnPayOnTimeSub.
  ///
  /// In ar, this message translates to:
  /// **'خلال مهلة الدفع'**
  String get earnPayOnTimeSub;

  /// No description provided for @earnFiveStarRating.
  ///
  /// In ar, this message translates to:
  /// **'تقييم 5 نجوم'**
  String get earnFiveStarRating;

  /// No description provided for @earnFiveStarRatingSub.
  ///
  /// In ar, this message translates to:
  /// **'من المشتري أو البائع'**
  String get earnFiveStarRatingSub;

  /// No description provided for @earnInviteFriend.
  ///
  /// In ar, this message translates to:
  /// **'دعوة صديق'**
  String get earnInviteFriend;

  /// No description provided for @earnInviteFriendSub.
  ///
  /// In ar, this message translates to:
  /// **'عند تسجيله وإتمام أول صفقة'**
  String get earnInviteFriendSub;

  /// No description provided for @earnAddDigitalId.
  ///
  /// In ar, this message translates to:
  /// **'إضافة هوية رقمية للطائر'**
  String get earnAddDigitalId;

  /// No description provided for @earnAddDigitalIdSub.
  ///
  /// In ar, this message translates to:
  /// **'أول مرة لكل طائر'**
  String get earnAddDigitalIdSub;

  /// No description provided for @earnShareAuction.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة مزاد'**
  String get earnShareAuction;

  /// No description provided for @earnShareAuctionSub.
  ///
  /// In ar, this message translates to:
  /// **'عبر واتساب أو تويتر'**
  String get earnShareAuctionSub;

  /// No description provided for @earnDailyLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول اليومي'**
  String get earnDailyLogin;

  /// No description provided for @earnDailyLoginSub.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة يومياً'**
  String get earnDailyLoginSub;

  /// No description provided for @pointsForCustomer.
  ///
  /// In ar, this message translates to:
  /// **'نقاط المشتري'**
  String get pointsForCustomer;

  /// No description provided for @pointsForSeller.
  ///
  /// In ar, this message translates to:
  /// **'نقاط البائع'**
  String get pointsForSeller;

  /// No description provided for @earnCompletePurchase.
  ///
  /// In ar, this message translates to:
  /// **'إتمام عملية شراء'**
  String get earnCompletePurchase;

  /// No description provided for @earnCompletePurchaseSub.
  ///
  /// In ar, this message translates to:
  /// **'لكل صفقة شراء مكتملة'**
  String get earnCompletePurchaseSub;

  /// No description provided for @earnCompleteSale.
  ///
  /// In ar, this message translates to:
  /// **'إتمام عملية بيع'**
  String get earnCompleteSale;

  /// No description provided for @earnCompleteSaleSub.
  ///
  /// In ar, this message translates to:
  /// **'لكل صفقة بيع مكتملة'**
  String get earnCompleteSaleSub;

  /// No description provided for @pointsValueDiscountPublish5.
  ///
  /// In ar, this message translates to:
  /// **'خصم 5 ريال على رسوم النشر'**
  String get pointsValueDiscountPublish5;

  /// No description provided for @pointsValueDiscountDeal10.
  ///
  /// In ar, this message translates to:
  /// **'خصم 10 ريال على أي صفقة'**
  String get pointsValueDiscountDeal10;

  /// No description provided for @pointsValueFreeWeek.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك مجاني لمدة أسبوع'**
  String get pointsValueFreeWeek;

  /// No description provided for @pointsValueAdUpgrade2.
  ///
  /// In ar, this message translates to:
  /// **'ترقية إعلان مجانية × 2'**
  String get pointsValueAdUpgrade2;

  /// No description provided for @pointsValueTrustedSellerBadge.
  ///
  /// In ar, this message translates to:
  /// **'شارة \"بائع موثوق\" لمدة شهر'**
  String get pointsValueTrustedSellerBadge;

  /// No description provided for @pointsValueFreeMonth.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك مجاني لمدة شهر كامل'**
  String get pointsValueFreeMonth;

  /// No description provided for @pointsValueHomepageFeaturedAd.
  ///
  /// In ar, this message translates to:
  /// **'إعلان مميز على الصفحة الرئيسية'**
  String get pointsValueHomepageFeaturedAd;

  /// No description provided for @pointsValueVipThreeMonths.
  ///
  /// In ar, this message translates to:
  /// **'عضوية VIP لمدة 3 أشهر'**
  String get pointsValueVipThreeMonths;

  /// No description provided for @myBadgesSection.
  ///
  /// In ar, this message translates to:
  /// **'أوسمتي'**
  String get myBadgesSection;

  /// No description provided for @noEarnedBadges.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شارات مكتسبة بعد'**
  String get noEarnedBadges;

  /// No description provided for @availableBadges.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة المتاحة'**
  String get availableBadges;

  /// No description provided for @howGetReward.
  ///
  /// In ar, this message translates to:
  /// **'كيف تحصل على جائزة؟'**
  String get howGetReward;

  /// No description provided for @membershipLevels.
  ///
  /// In ar, this message translates to:
  /// **'مستويات العضوية'**
  String get membershipLevels;

  /// No description provided for @rewardAuctionFeeDiscount.
  ///
  /// In ar, this message translates to:
  /// **'تخفيض على رسوم المزاد'**
  String get rewardAuctionFeeDiscount;

  /// No description provided for @rewardAuctionFeeDiscountSub.
  ///
  /// In ar, this message translates to:
  /// **'خصم 10% على رسوم نشر أي مزاد'**
  String get rewardAuctionFeeDiscountSub;

  /// No description provided for @rewardDiscountsCategory.
  ///
  /// In ar, this message translates to:
  /// **'خصومات'**
  String get rewardDiscountsCategory;

  /// No description provided for @rewardFreeWeeklySubscription.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك أسبوعي مجاني'**
  String get rewardFreeWeeklySubscription;

  /// No description provided for @rewardFreeWeeklySubscriptionSub.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك في باقة البائع الأساسية لمدة 7 أيام'**
  String get rewardFreeWeeklySubscriptionSub;

  /// No description provided for @rewardSubscriptionsCategory.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكات'**
  String get rewardSubscriptionsCategory;

  /// No description provided for @rewardAdUpgrade.
  ///
  /// In ar, this message translates to:
  /// **'ترقية إعلان'**
  String get rewardAdUpgrade;

  /// No description provided for @rewardAdUpgradeSub.
  ///
  /// In ar, this message translates to:
  /// **'ظهور إعلانك في أعلى نتائج البحث لمدة 3 أيام'**
  String get rewardAdUpgradeSub;

  /// No description provided for @rewardPromotionCategory.
  ///
  /// In ar, this message translates to:
  /// **'ترويج'**
  String get rewardPromotionCategory;

  /// No description provided for @rewardTrustedSellerBadge.
  ///
  /// In ar, this message translates to:
  /// **'شارة البائع الموثوق'**
  String get rewardTrustedSellerBadge;

  /// No description provided for @rewardTrustedSellerBadgeSub.
  ///
  /// In ar, this message translates to:
  /// **'شارة زرقاء تظهر بجانب اسمك لمدة شهر'**
  String get rewardTrustedSellerBadgeSub;

  /// No description provided for @rewardFeaturesCategory.
  ///
  /// In ar, this message translates to:
  /// **'مميزات'**
  String get rewardFeaturesCategory;

  /// No description provided for @rewardFreeMonthlySubscription.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك شهري مجاني'**
  String get rewardFreeMonthlySubscription;

  /// No description provided for @rewardFreeMonthlySubscriptionSub.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك في باقة البائع الاحترافية لمدة شهر'**
  String get rewardFreeMonthlySubscriptionSub;

  /// No description provided for @rewardFeaturedHomepageAd.
  ///
  /// In ar, this message translates to:
  /// **'إعلان مميز - الصفحة الرئيسية'**
  String get rewardFeaturedHomepageAd;

  /// No description provided for @rewardFeaturedHomepageAdSub.
  ///
  /// In ar, this message translates to:
  /// **'ظهور مزادك في بانر الصفحة الرئيسية لمدة يوم'**
  String get rewardFeaturedHomepageAdSub;

  /// No description provided for @rewardVipMembership.
  ///
  /// In ar, this message translates to:
  /// **'عضوية VIP'**
  String get rewardVipMembership;

  /// No description provided for @rewardVipMembershipSub.
  ///
  /// In ar, this message translates to:
  /// **'جميع المزايا + دعم أولوية + خصم دائم 15%'**
  String get rewardVipMembershipSub;

  /// No description provided for @redeem.
  ///
  /// In ar, this message translates to:
  /// **'استبدال'**
  String get redeem;

  /// No description provided for @howRedeemEarnPoints.
  ///
  /// In ar, this message translates to:
  /// **'اكسب نقاطاً من خلال إتمام الصفقات والأنشطة اليومية'**
  String get howRedeemEarnPoints;

  /// No description provided for @howRedeemChooseReward.
  ///
  /// In ar, this message translates to:
  /// **'اختر الجائزة التي تريدها من الكتالوج أدناه'**
  String get howRedeemChooseReward;

  /// No description provided for @howRedeemTapRedeem.
  ///
  /// In ar, this message translates to:
  /// **'اضغط \"استبدال\" وسيتم خصم النقاط وتفعيل الجائزة فوراً'**
  String get howRedeemTapRedeem;

  /// No description provided for @howRedeemRewardAppears.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الجائزة تلقائياً في حسابك خلال دقائق'**
  String get howRedeemRewardAppears;

  /// No description provided for @tierBronze.
  ///
  /// In ar, this message translates to:
  /// **'برونزي'**
  String get tierBronze;

  /// No description provided for @tierBronzeRange.
  ///
  /// In ar, this message translates to:
  /// **'0 – 499 نقطة'**
  String get tierBronzeRange;

  /// No description provided for @tierSilver.
  ///
  /// In ar, this message translates to:
  /// **'فضي'**
  String get tierSilver;

  /// No description provided for @tierSilverRange.
  ///
  /// In ar, this message translates to:
  /// **'500 – 1,999 نقطة'**
  String get tierSilverRange;

  /// No description provided for @tierGold.
  ///
  /// In ar, this message translates to:
  /// **'ذهبي'**
  String get tierGold;

  /// No description provided for @tierGoldRange.
  ///
  /// In ar, this message translates to:
  /// **'2,000 – 4,999 نقطة'**
  String get tierGoldRange;

  /// No description provided for @tierVipRange.
  ///
  /// In ar, this message translates to:
  /// **'5,000+ نقطة'**
  String get tierVipRange;

  /// No description provided for @redeemableOffersSection.
  ///
  /// In ar, this message translates to:
  /// **'جوائز النقاط'**
  String get redeemableOffersSection;

  /// No description provided for @pointsPrizeSectionEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جوائز متاحة للاستبدال بالنقاط حالياً'**
  String get pointsPrizeSectionEmpty;

  /// No description provided for @pointsPrizeConfirmMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم خصم {cost} نقطة من رصيدك للحصول على هذه الجائزة.'**
  String pointsPrizeConfirmMessage(Object cost);

  /// No description provided for @pointsPrizeSuccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الحصول على الجائزة!'**
  String get pointsPrizeSuccessTitle;

  /// No description provided for @pointsPrizeNewBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الجديد: {balance} نقطة'**
  String pointsPrizeNewBalance(Object balance);

  /// No description provided for @pointsPrizeRemainingLeft.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ {count}'**
  String pointsPrizeRemainingLeft(Object count);

  /// No description provided for @pointsPrizeUsageBadge.
  ///
  /// In ar, this message translates to:
  /// **'ستُضاف شارة جديدة إلى ملفك الشخصي فور الاستبدال.'**
  String get pointsPrizeUsageBadge;

  /// No description provided for @pointsPrizeUsageDiscount.
  ///
  /// In ar, this message translates to:
  /// **'ستحصل على قسيمة خصم جاهزة للاستخدام في مشتريات التطبيق فقط.'**
  String get pointsPrizeUsageDiscount;

  /// No description provided for @pointsPrizeUsageFreeScan.
  ///
  /// In ar, this message translates to:
  /// **'ستحصل على رصيد مسح نسب مجاني — لن تُخصم عملية المسح القادمة من باقتك.'**
  String get pointsPrizeUsageFreeScan;

  /// No description provided for @pointsPrizeUsageFreeUpload.
  ///
  /// In ar, this message translates to:
  /// **'ستحصل على رصيد إضافة طائر يدوي مجاني — لن تُخصم الإضافة القادمة من باقتك.'**
  String get pointsPrizeUsageFreeUpload;

  /// No description provided for @redeemDiscountVoucherCta.
  ///
  /// In ar, this message translates to:
  /// **'استبدل {cost} نقطة بهذا الخصم'**
  String redeemDiscountVoucherCta(Object cost);

  /// No description provided for @redeemCashbackVoucherCta.
  ///
  /// In ar, this message translates to:
  /// **'استبدل {cost} نقطة بهذا الكاش باك'**
  String redeemCashbackVoucherCta(Object cost);

  /// No description provided for @confirmRedeemOfferMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم خصم {cost} نقطة من رصيدك لتفعيل هذه القسيمة.'**
  String confirmRedeemOfferMessage(Object cost);

  /// No description provided for @redeemOfferSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم استبدال {cost} نقطة بنجاح'**
  String redeemOfferSuccess(Object cost);

  /// No description provided for @redeemPackageWithPointsBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'استبدل باقة مجانية بالنقاط'**
  String get redeemPackageWithPointsBannerTitle;

  /// No description provided for @redeemPackageWithPointsBannerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استخدم نقاطك بدلاً من الدفع اليدوي'**
  String get redeemPackageWithPointsBannerSubtitle;

  /// No description provided for @membershipLevelSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستوى عضويتك'**
  String get membershipLevelSectionTitle;

  /// No description provided for @membershipLevelOrdersToNext.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلبات مكتملة إضافية للوصول إلى {label}'**
  String membershipLevelOrdersToNext(Object count, Object label);

  /// No description provided for @membershipLevelMaxReached.
  ///
  /// In ar, this message translates to:
  /// **'لقد وصلت إلى أعلى مستوى'**
  String get membershipLevelMaxReached;

  /// No description provided for @membershipDiscountPerk.
  ///
  /// In ar, this message translates to:
  /// **'خصم {percent}% على الطلبات المكتملة'**
  String membershipDiscountPerk(Object percent);

  /// No description provided for @membershipCashbackPerk.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك {percent}% على الطلبات المكتملة'**
  String membershipCashbackPerk(Object percent);

  /// No description provided for @levelBasic.
  ///
  /// In ar, this message translates to:
  /// **'أساسي'**
  String get levelBasic;

  /// No description provided for @levelVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get levelVerified;

  /// No description provided for @levelReliable.
  ///
  /// In ar, this message translates to:
  /// **'موثوق'**
  String get levelReliable;

  /// No description provided for @levelGolden.
  ///
  /// In ar, this message translates to:
  /// **'ذهبي'**
  String get levelGolden;

  /// No description provided for @levelElite.
  ///
  /// In ar, this message translates to:
  /// **'النخبة'**
  String get levelElite;

  /// No description provided for @levelLegendary.
  ///
  /// In ar, this message translates to:
  /// **'أسطوري'**
  String get levelLegendary;

  /// No description provided for @manualPaymentWithProofOption.
  ///
  /// In ar, this message translates to:
  /// **'دفع يدوي بإثبات'**
  String get manualPaymentWithProofOption;

  /// No description provided for @paidWithPointsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع بالنقاط'**
  String get paidWithPointsLabel;

  /// No description provided for @orderItemBreakdownTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل السعر'**
  String get orderItemBreakdownTitle;

  /// No description provided for @grossTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر الأصلي'**
  String get grossTotalLabel;

  /// No description provided for @discountAppliedLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخصم المطبق'**
  String get discountAppliedLabel;

  /// No description provided for @convertCashbackToPoints.
  ///
  /// In ar, this message translates to:
  /// **'حوّل كاش باك إلى نقاط PP'**
  String get convertCashbackToPoints;

  /// No description provided for @cashbackConversionRate.
  ///
  /// In ar, this message translates to:
  /// **'كل 1 كاش باك = 20 نقطة PP'**
  String get cashbackConversionRate;

  /// No description provided for @cashbackConversionSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم! حصلت على {count} نقطة PP'**
  String cashbackConversionSuccess(Object count);

  /// No description provided for @tryAgainError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، حاول مرة أخرى'**
  String get tryAgainError;

  /// No description provided for @cashbackBalanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الكاش باك:'**
  String get cashbackBalanceLabel;

  /// No description provided for @cashbackAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل المبلغ (كاش باك)'**
  String get cashbackAmountHint;

  /// No description provided for @convertNow.
  ///
  /// In ar, this message translates to:
  /// **'تحويل الآن'**
  String get convertNow;

  /// No description provided for @pointsTransactionFallback.
  ///
  /// In ar, this message translates to:
  /// **'معاملة نقاط'**
  String get pointsTransactionFallback;

  /// No description provided for @balanceAfterTransaction.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد العملية: {balance}'**
  String balanceAfterTransaction(Object balance);

  /// No description provided for @revoked.
  ///
  /// In ar, this message translates to:
  /// **'مُلغى'**
  String get revoked;

  /// No description provided for @thresholdLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحد: {value}'**
  String thresholdLabel(Object value);

  /// No description provided for @earnedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مكتسبة ✓'**
  String get earnedBadge;

  /// No description provided for @available.
  ///
  /// In ar, this message translates to:
  /// **'متاحة'**
  String get available;

  /// No description provided for @welcomeBackGeneric.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك! 👋'**
  String get welcomeBackGeneric;

  /// No description provided for @welcomeWithName.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {name} 👋'**
  String welcomeWithName(String name);

  /// No description provided for @homeTickerWelcomeToApp.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك في تطبيق PP'**
  String get homeTickerWelcomeToApp;

  /// No description provided for @homeTickerCustomerMarket.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف المزادات المباشرة والمربين الموثوقين وطيور الأبطال'**
  String get homeTickerCustomerMarket;

  /// No description provided for @homeTickerSellerTools.
  ///
  /// In ar, this message translates to:
  /// **'أدر طيورك ومزاداتك وإعلاناتك وأدوات البائع'**
  String get homeTickerSellerTools;

  /// No description provided for @homeTickerTrustedCommunity.
  ///
  /// In ar, this message translates to:
  /// **'مجتمع موثوق لمحبي الحمام'**
  String get homeTickerTrustedCommunity;

  /// No description provided for @noPackage.
  ///
  /// In ar, this message translates to:
  /// **'بدون باقة'**
  String get noPackage;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @activitySummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص نشاطك'**
  String get activitySummary;

  /// No description provided for @viewAllStats.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل الإحصائيات'**
  String get viewAllStats;

  /// No description provided for @myListedBirds.
  ///
  /// In ar, this message translates to:
  /// **'طيوري المعروضة'**
  String get myListedBirds;

  /// No description provided for @noAuctionsAddedYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات مضافة بعد'**
  String get noAuctionsAddedYet;

  /// No description provided for @noBirdsAddedYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور مضافة بعد'**
  String get noBirdsAddedYet;

  /// No description provided for @endsInDays.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي خلال {count} يوم'**
  String endsInDays(int count);

  /// No description provided for @endsInHours.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي خلال {count} ساعة'**
  String endsInHours(int count);

  /// No description provided for @endsInMinutes.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي خلال {count} دقيقة'**
  String endsInMinutes(int count);

  /// No description provided for @fixedPriceBirds.
  ///
  /// In ar, this message translates to:
  /// **'طيور بسعر ثابت'**
  String get fixedPriceBirds;

  /// No description provided for @kmUnit.
  ///
  /// In ar, this message translates to:
  /// **'كم'**
  String get kmUnit;

  /// No description provided for @platformFeatures.
  ///
  /// In ar, this message translates to:
  /// **'مميزات المنصة'**
  String get platformFeatures;

  /// No description provided for @auctionSystem.
  ///
  /// In ar, this message translates to:
  /// **'نظام المزايدات'**
  String get auctionSystem;

  /// No description provided for @auctionSystemSub.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة حية ومتقدمة'**
  String get auctionSystemSub;

  /// No description provided for @ownershipRecordProtected.
  ///
  /// In ar, this message translates to:
  /// **'محمي وغير قابل للتلاعب'**
  String get ownershipRecordProtected;

  /// No description provided for @marketSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'علف، أدوية، مستلزمات'**
  String get marketSubtitle;

  /// No description provided for @pointsAndLoyalty.
  ///
  /// In ar, this message translates to:
  /// **'نقاط وولاء'**
  String get pointsAndLoyalty;

  /// No description provided for @pointsAndLoyaltySub.
  ///
  /// In ar, this message translates to:
  /// **'اكسب مع كل عملية'**
  String get pointsAndLoyaltySub;

  /// No description provided for @referralCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'كود: PIGEON123'**
  String get referralCodeHint;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @sellerRole.
  ///
  /// In ar, this message translates to:
  /// **'بائع'**
  String get sellerRole;

  /// No description provided for @buyerRole.
  ///
  /// In ar, this message translates to:
  /// **'مشتري'**
  String get buyerRole;

  /// No description provided for @breedersYouMayKnow.
  ///
  /// In ar, this message translates to:
  /// **'مربيون قد تعرفهم'**
  String get breedersYouMayKnow;

  /// No description provided for @auctionCountUnit.
  ///
  /// In ar, this message translates to:
  /// **'مزاد'**
  String get auctionCountUnit;

  /// No description provided for @upcomingAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات قادمة'**
  String get upcomingAuctions;

  /// No description provided for @auctionsComingSoonBanner.
  ///
  /// In ar, this message translates to:
  /// **'سوف تنزل المزادات قريباً - كن مستعداً!'**
  String get auctionsComingSoonBanner;

  /// No description provided for @countdownSecond.
  ///
  /// In ar, this message translates to:
  /// **'ثانية'**
  String get countdownSecond;

  /// No description provided for @countdownMinute.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة'**
  String get countdownMinute;

  /// No description provided for @countdownHour.
  ///
  /// In ar, this message translates to:
  /// **'ساعة'**
  String get countdownHour;

  /// No description provided for @countdownDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم'**
  String get countdownDay;

  /// No description provided for @providerFeatures.
  ///
  /// In ar, this message translates to:
  /// **'مميزات مقدمي الخدمة'**
  String get providerFeatures;

  /// No description provided for @sellerActivationRequired.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: تفعيل حساب البائع مطلوب قبل النشر الكامل.'**
  String get sellerActivationRequired;

  /// No description provided for @digitalIdVideoRequired.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: الهوية الرقمية والفيديو الإلزاميان قبل نشر أي مزاد'**
  String get digitalIdVideoRequired;

  /// No description provided for @addAuctionWithDigitalId.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مزاد بالهوية الرقمية'**
  String get addAuctionWithDigitalId;

  /// No description provided for @addAuctionWithDigitalIdSub.
  ///
  /// In ar, this message translates to:
  /// **'ربط الطائر بهوية رقمية موثقة'**
  String get addAuctionWithDigitalIdSub;

  /// No description provided for @viewDigitalId.
  ///
  /// In ar, this message translates to:
  /// **'عرض الهوية الرقمية'**
  String get viewDigitalId;

  /// No description provided for @viewDigitalIdSub.
  ///
  /// In ar, this message translates to:
  /// **'QR Code + رقم الدبلة'**
  String get viewDigitalIdSub;

  /// No description provided for @mandatoryVideo.
  ///
  /// In ar, this message translates to:
  /// **'الفيديو الإلزامي'**
  String get mandatoryVideo;

  /// No description provided for @mandatoryVideoSub.
  ///
  /// In ar, this message translates to:
  /// **'4 مراحل مطلوبة'**
  String get mandatoryVideoSub;

  /// No description provided for @importantNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات مهمة'**
  String get importantNotifications;

  /// No description provided for @newCountBadge.
  ///
  /// In ar, this message translates to:
  /// **'{count} جديدة'**
  String newCountBadge(int count);

  /// No description provided for @noRecentNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات حديثة'**
  String get noRecentNotifications;

  /// No description provided for @newBadge.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get newBadge;

  /// No description provided for @myBirds.
  ///
  /// In ar, this message translates to:
  /// **'طيوري'**
  String get myBirds;

  /// No description provided for @addProductToStore.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتج للمتجر'**
  String get addProductToStore;

  /// No description provided for @followers.
  ///
  /// In ar, this message translates to:
  /// **'متابع'**
  String get followers;

  /// No description provided for @manageFollowers.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المتابعين'**
  String get manageFollowers;

  /// No description provided for @noFollowersYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد متابعون بعد'**
  String get noFollowersYet;

  /// No description provided for @removeFollower.
  ///
  /// In ar, this message translates to:
  /// **'إزالة متابع'**
  String get removeFollower;

  /// No description provided for @removeFollowerConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إزالة {username} من متابعي غرفتك؟'**
  String removeFollowerConfirm(String username);

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get remove;

  /// No description provided for @bidsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة'**
  String get bidsLabel;

  /// No description provided for @myToolsAndFeatures.
  ///
  /// In ar, this message translates to:
  /// **'أدواتي ومميزاتي'**
  String get myToolsAndFeatures;

  /// No description provided for @toolsPageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات · متطلبات النشر · أدوات متقدمة'**
  String get toolsPageSubtitle;

  /// No description provided for @sellerProviderTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات مقدم الخدمة'**
  String get sellerProviderTools;

  /// No description provided for @multiRoomManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الغرف المتعددة'**
  String get multiRoomManagement;

  /// No description provided for @newBadgeLabel.
  ///
  /// In ar, this message translates to:
  /// **'NEW'**
  String get newBadgeLabel;

  /// No description provided for @multiRoomDesc.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء وإدارة عدة غرف مزادات'**
  String get multiRoomDesc;

  /// No description provided for @threePackages.
  ///
  /// In ar, this message translates to:
  /// **'3 باقات مختلفة'**
  String get threePackages;

  /// No description provided for @fullCustomization.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص كامل'**
  String get fullCustomization;

  /// No description provided for @unlimited.
  ///
  /// In ar, this message translates to:
  /// **'غير محدود'**
  String get unlimited;

  /// No description provided for @viewOwnershipRecord.
  ///
  /// In ar, this message translates to:
  /// **'عرض سجل الملكية'**
  String get viewOwnershipRecord;

  /// No description provided for @ownershipRecordFull.
  ///
  /// In ar, this message translates to:
  /// **'سجل كامل لجميع عمليات النقل'**
  String get ownershipRecordFull;

  /// No description provided for @ownershipTransfer.
  ///
  /// In ar, this message translates to:
  /// **'عملية نقل الملكية'**
  String get ownershipTransfer;

  /// No description provided for @ownershipTransferStages.
  ///
  /// In ar, this message translates to:
  /// **'3 مراحل: سداد ← تسليم ← تأكيد'**
  String get ownershipTransferStages;

  /// No description provided for @recordProtectionLabel.
  ///
  /// In ar, this message translates to:
  /// **'حماية السجل:'**
  String get recordProtectionLabel;

  /// No description provided for @tamperProof.
  ///
  /// In ar, this message translates to:
  /// **'غير قابل للتلاعب'**
  String get tamperProof;

  /// No description provided for @visibleToSellerBuyerOnly.
  ///
  /// In ar, this message translates to:
  /// **'يظهر فقط للبائع والمشتري'**
  String get visibleToSellerBuyerOnly;

  /// No description provided for @autoDeleteAfter7Days.
  ///
  /// In ar, this message translates to:
  /// **'حذف تلقائي بعد 7 أيام'**
  String get autoDeleteAfter7Days;

  /// No description provided for @manualDeleteAfterMonth.
  ///
  /// In ar, this message translates to:
  /// **'حذف يدوي بعد شهر (للبائع)'**
  String get manualDeleteAfterMonth;

  /// No description provided for @perInviteLabel.
  ///
  /// In ar, this message translates to:
  /// **'لكل دعوة'**
  String get perInviteLabel;

  /// No description provided for @earningsLabel.
  ///
  /// In ar, this message translates to:
  /// **'أرباح'**
  String get earningsLabel;

  /// No description provided for @invitesLabel.
  ///
  /// In ar, this message translates to:
  /// **'دعوات'**
  String get invitesLabel;

  /// No description provided for @scanBirdCardTooltip.
  ///
  /// In ar, this message translates to:
  /// **'مسح بطاقة طائر'**
  String get scanBirdCardTooltip;

  /// No description provided for @serviceProvider.
  ///
  /// In ar, this message translates to:
  /// **'مقدم الخدمة'**
  String get serviceProvider;

  /// No description provided for @statsPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get statsPageTitle;

  /// No description provided for @fullPerformanceDashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الأداء الكاملة'**
  String get fullPerformanceDashboard;

  /// No description provided for @loftSubscribersLabel.
  ///
  /// In ar, this message translates to:
  /// **'المشتركين'**
  String get loftSubscribersLabel;

  /// No description provided for @loftTotalBirdsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطيور'**
  String get loftTotalBirdsLabel;

  /// No description provided for @miniKpiAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات'**
  String get miniKpiAuctions;

  /// No description provided for @miniKpiSales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات'**
  String get miniKpiSales;

  /// No description provided for @miniKpiOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلبات'**
  String get miniKpiOrders;

  /// No description provided for @miniKpiListings.
  ///
  /// In ar, this message translates to:
  /// **'قوائم'**
  String get miniKpiListings;

  /// No description provided for @todayStats.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات اليوم'**
  String get todayStats;

  /// No description provided for @activeAuctionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزادات نشطة'**
  String get activeAuctionsLabel;

  /// No description provided for @trendFromYesterday.
  ///
  /// In ar, this message translates to:
  /// **'+2 من الأمس'**
  String get trendFromYesterday;

  /// No description provided for @totalSalesLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المبيعات'**
  String get totalSalesLabel;

  /// No description provided for @auctionPlusStore.
  ///
  /// In ar, this message translates to:
  /// **'المزاد + المتجر'**
  String get auctionPlusStore;

  /// No description provided for @needsReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مراجعة'**
  String get needsReview;

  /// No description provided for @activeListingsLabel.
  ///
  /// In ar, this message translates to:
  /// **'قوائم نشطة'**
  String get activeListingsLabel;

  /// No description provided for @totalPublished.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المنشورات'**
  String get totalPublished;

  /// No description provided for @balanceAndPoints.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد والنقاط'**
  String get balanceAndPoints;

  /// No description provided for @currentBalanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalanceLabel;

  /// No description provided for @loyaltyPointsLabel.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الولاء'**
  String get loyaltyPointsLabel;

  /// No description provided for @weeklyPerformance.
  ///
  /// In ar, this message translates to:
  /// **'الأداء الأسبوعي'**
  String get weeklyPerformance;

  /// No description provided for @last7DaysSales.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات خلال آخر 7 أيام'**
  String get last7DaysSales;

  /// No description provided for @accountHealth.
  ///
  /// In ar, this message translates to:
  /// **'صحة الحساب'**
  String get accountHealth;

  /// No description provided for @accountActivation.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get accountActivation;

  /// No description provided for @basicPublishingRequirement.
  ///
  /// In ar, this message translates to:
  /// **'شرط أساسي للنشر'**
  String get basicPublishingRequirement;

  /// No description provided for @digitalIdSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'QR Code + رقم الدبلة'**
  String get digitalIdSubtitle;

  /// No description provided for @mandatoryVideoLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفيديو الإلزامي'**
  String get mandatoryVideoLabel;

  /// No description provided for @fourStagesRequired.
  ///
  /// In ar, this message translates to:
  /// **'4 مراحل مطلوبة'**
  String get fourStagesRequired;

  /// No description provided for @addAuctionLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مزاد'**
  String get addAuctionLabel;

  /// No description provided for @firstAuctionOnPlatform.
  ///
  /// In ar, this message translates to:
  /// **'أول مزاد لك على المنصة'**
  String get firstAuctionOnPlatform;

  /// No description provided for @recentActivities.
  ///
  /// In ar, this message translates to:
  /// **'آخر النشاطات'**
  String get recentActivities;

  /// No description provided for @controlCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز التحكم'**
  String get controlCenter;

  /// No description provided for @toolsPageTagline.
  ///
  /// In ar, this message translates to:
  /// **'إشعاراتك • مميزاتك • أدواتك في مكان واحد'**
  String get toolsPageTagline;

  /// No description provided for @featuresChip.
  ///
  /// In ar, this message translates to:
  /// **'المميزات'**
  String get featuresChip;

  /// No description provided for @toolsChip.
  ///
  /// In ar, this message translates to:
  /// **'الأدوات'**
  String get toolsChip;

  /// No description provided for @myProducts.
  ///
  /// In ar, this message translates to:
  /// **'منتجاتي'**
  String get myProducts;

  /// No description provided for @manageProductsInStore.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وإدارة منتجاتك في المتجر'**
  String get manageProductsInStore;

  /// No description provided for @myAuctionsWithCount.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي ({count})'**
  String myAuctionsWithCount(int count);

  /// No description provided for @activeTabWithCount.
  ///
  /// In ar, this message translates to:
  /// **'نشطة ({count})'**
  String activeTabWithCount(int count);

  /// No description provided for @endedTabWithCount.
  ///
  /// In ar, this message translates to:
  /// **'منتهية ({count})'**
  String endedTabWithCount(int count);

  /// No description provided for @noEndedAuctions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات منتهية'**
  String get noEndedAuctions;

  /// No description provided for @noActiveAuctions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات نشطة'**
  String get noActiveAuctions;

  /// No description provided for @endedAuctionsWillAppearHere.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا المزادات بعد انتهائها'**
  String get endedAuctionsWillAppearHere;

  /// No description provided for @createFirstAuction.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ مزادك الأول لعرض طيورك'**
  String get createFirstAuction;

  /// No description provided for @timeLabelDaysHours.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم و{hours} ساعة'**
  String timeLabelDaysHours(int days, int hours);

  /// No description provided for @timeLabelHoursMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{hours} ساعة و{minutes} دقيقة'**
  String timeLabelHoursMinutes(int hours, int minutes);

  /// No description provided for @timeLabelMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String timeLabelMinutes(int minutes);

  /// No description provided for @auctionTypeDefault.
  ///
  /// In ar, this message translates to:
  /// **'مزاد'**
  String get auctionTypeDefault;

  /// No description provided for @availableForAuction.
  ///
  /// In ar, this message translates to:
  /// **'متاح للمزاد'**
  String get availableForAuction;

  /// No description provided for @inAuction.
  ///
  /// In ar, this message translates to:
  /// **'في مزاد'**
  String get inAuction;

  /// No description provided for @noBirdsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور بعد'**
  String get noBirdsYet;

  /// No description provided for @addBirdsToAuctionsAndMarket.
  ///
  /// In ar, this message translates to:
  /// **'أضف طيورك لعرضها في المزادات والسوق'**
  String get addBirdsToAuctionsAndMarket;

  /// No description provided for @noBirdsWithFilter.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور بهذا الفلتر'**
  String get noBirdsWithFilter;

  /// No description provided for @clearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get clearFilters;

  /// No description provided for @availableBadge.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get availableBadge;

  /// No description provided for @daySun.
  ///
  /// In ar, this message translates to:
  /// **'أحد'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In ar, this message translates to:
  /// **'اثن'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ar, this message translates to:
  /// **'ثلا'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ar, this message translates to:
  /// **'أرب'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ar, this message translates to:
  /// **'خمي'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ar, this message translates to:
  /// **'جمع'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In ar, this message translates to:
  /// **'سبت'**
  String get daySat;

  /// No description provided for @bidsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} مزايدة'**
  String bidsCountLabel(int count);

  /// No description provided for @usedPackageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الباقة المستخدمة'**
  String get usedPackageLabel;

  /// No description provided for @addNewBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طائر جديد'**
  String get addNewBirdTitle;

  /// No description provided for @addNewBirdSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ بيانات طائر جديد وأضفه إلى المزاد'**
  String get addNewBirdSubtitle;

  /// No description provided for @chooseFromMyBirds.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من طيوري'**
  String get chooseFromMyBirds;

  /// No description provided for @chooseFromMyBirdsSub.
  ///
  /// In ar, this message translates to:
  /// **'اختر طائراً موجوداً لم يُدرج في مزاد أو متجر'**
  String get chooseFromMyBirdsSub;

  /// No description provided for @selectBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر طائراً'**
  String get selectBirdTitle;

  /// No description provided for @myBirdsAvailableForAuction.
  ///
  /// In ar, this message translates to:
  /// **'طيوري المتاحة للإضافة في المزاد'**
  String get myBirdsAvailableForAuction;

  /// No description provided for @noBirdsAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور متاحة'**
  String get noBirdsAvailable;

  /// No description provided for @allBirdsListed.
  ///
  /// In ar, this message translates to:
  /// **'جميع طيورك مدرجة في مزادات أو المتجر'**
  String get allBirdsListed;

  /// No description provided for @noActivePackageWarning.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقة نشطة — ستُرفض عملية الإنشاء'**
  String get noActivePackageWarning;

  /// No description provided for @subscribeBtn.
  ///
  /// In ar, this message translates to:
  /// **'اشترك'**
  String get subscribeBtn;

  /// No description provided for @packagePointsInfo.
  ///
  /// In ar, this message translates to:
  /// **'{remaining} نقطة متبقية · تكلفة المزاد: {cost} نقطة'**
  String packagePointsInfo(int remaining, int cost);

  /// No description provided for @endingSoonFilter.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي قريباً 🕐'**
  String get endingSoonFilter;

  /// No description provided for @myAuctionsFilter.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي ✈️'**
  String get myAuctionsFilter;

  /// No description provided for @activeAuctionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مزاد نشط'**
  String activeAuctionsCount(int count);

  /// No description provided for @loadingMore.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل...'**
  String get loadingMore;

  /// No description provided for @auctionCountBadge.
  ///
  /// In ar, this message translates to:
  /// **'{count} مزاد'**
  String auctionCountBadge(int count);

  /// No description provided for @allAuctionsLoaded.
  ///
  /// In ar, this message translates to:
  /// **'تم عرض كل المزادات ({count})'**
  String allAuctionsLoaded(int count);

  /// No description provided for @myBidsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'مزايداتي'**
  String get myBidsTooltip;

  /// No description provided for @refreshTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refreshTooltip;

  /// No description provided for @noResultsFor.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج لـ \"{query}\"'**
  String noResultsFor(String query);

  /// No description provided for @pointsHistoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل النقاط'**
  String get pointsHistoryTitle;

  /// No description provided for @pointsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل السجل. تحقق من اتصالك وحاول مجدداً.'**
  String get pointsLoadError;

  /// No description provided for @pointsPaginationLabel.
  ///
  /// In ar, this message translates to:
  /// **'{from}–{to} من {count}'**
  String pointsPaginationLabel(int from, int to, int count);

  /// No description provided for @pointsBalanceAfter.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد: {balance}'**
  String pointsBalanceAfter(int balance);

  /// No description provided for @noPointsTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات نقاط بعد'**
  String get noPointsTransactions;

  /// No description provided for @cashbackHistoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الكاش باك'**
  String get cashbackHistoryTitle;

  /// No description provided for @cashbackBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الكاش باك'**
  String get cashbackBalanceTitle;

  /// No description provided for @egpCurrency.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get egpCurrency;

  /// No description provided for @discount.
  ///
  /// In ar, this message translates to:
  /// **'خصم'**
  String get discount;

  /// No description provided for @cashback.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك'**
  String get cashback;

  /// No description provided for @sellerLabel.
  ///
  /// In ar, this message translates to:
  /// **'البائع'**
  String get sellerLabel;

  /// No description provided for @noCashbackTransactionsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات حتى الآن'**
  String get noCashbackTransactionsYet;

  /// No description provided for @cashbackTransactionsWillAppear.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا معاملات الكاش باك عند إتمام عمليات الشراء'**
  String get cashbackTransactionsWillAppear;

  /// No description provided for @followersAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات المتابعين'**
  String get followersAuctions;

  /// No description provided for @whoIFollow.
  ///
  /// In ar, this message translates to:
  /// **'من أتابعهم'**
  String get whoIFollow;

  /// No description provided for @suggestions.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات'**
  String get suggestions;

  /// No description provided for @noFollowedAuctionsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات بعد'**
  String get noFollowedAuctionsYet;

  /// No description provided for @followSellersToSeeAuctions.
  ///
  /// In ar, this message translates to:
  /// **'تابع بائعين لترى مزاداتهم هنا أولاً'**
  String get followSellersToSeeAuctions;

  /// No description provided for @discoverSellers.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف بائعين'**
  String get discoverSellers;

  /// No description provided for @compactHoursMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String compactHoursMinutes(int hours, int minutes);

  /// No description provided for @compactMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String compactMinutes(int minutes);

  /// No description provided for @packageFollowing.
  ///
  /// In ar, this message translates to:
  /// **'باقة متابعة'**
  String get packageFollowing;

  /// No description provided for @discovery.
  ///
  /// In ar, this message translates to:
  /// **'اكتشاف'**
  String get discovery;

  /// No description provided for @editBird.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطائر'**
  String get editBird;

  /// No description provided for @pigeonBasicData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الطائر الأساسية'**
  String get pigeonBasicData;

  /// No description provided for @ringNumberRequired.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدبلة *'**
  String get ringNumberRequired;

  /// No description provided for @breedRequired.
  ///
  /// In ar, this message translates to:
  /// **'السلالة *'**
  String get breedRequired;

  /// No description provided for @breedHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حمام زاجل'**
  String get breedHint;

  /// No description provided for @genderRequired.
  ///
  /// In ar, this message translates to:
  /// **'الجنس *'**
  String get genderRequired;

  /// No description provided for @optionalData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات اختيارية'**
  String get optionalData;

  /// No description provided for @chooseHatchDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ الفقس'**
  String get chooseHatchDate;

  /// No description provided for @achievementsRequired.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات *'**
  String get achievementsRequired;

  /// No description provided for @achievementsHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أهم إنجازات الطائر'**
  String get achievementsHint;

  /// No description provided for @staminaRequired.
  ///
  /// In ar, this message translates to:
  /// **'قدرة التحمل *'**
  String get staminaRequired;

  /// No description provided for @saleData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات البيع'**
  String get saleData;

  /// No description provided for @displayName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العرض'**
  String get displayName;

  /// No description provided for @displayNameHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الظاهر للمشترين'**
  String get displayNameHint;

  /// No description provided for @priceEgpRequired.
  ///
  /// In ar, this message translates to:
  /// **'السعر (ج.م) *'**
  String get priceEgpRequired;

  /// No description provided for @priceHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 1500'**
  String get priceHint;

  /// No description provided for @flyingSpeedKmh.
  ///
  /// In ar, this message translates to:
  /// **'سرعة الطيران (كم/س)'**
  String get flyingSpeedKmh;

  /// No description provided for @flyingSpeedHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 75.5'**
  String get flyingSpeedHint;

  /// No description provided for @birdStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطائر'**
  String get birdStatus;

  /// No description provided for @pedigreeData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات النسب'**
  String get pedigreeData;

  /// No description provided for @fatherRingOptional.
  ///
  /// In ar, this message translates to:
  /// **'رقم الأب (اختياري)'**
  String get fatherRingOptional;

  /// No description provided for @motherRingOptional.
  ///
  /// In ar, this message translates to:
  /// **'رقم الأم (اختياري)'**
  String get motherRingOptional;

  /// No description provided for @birdIdHint.
  ///
  /// In ar, this message translates to:
  /// **'معرّف الطائر'**
  String get birdIdHint;

  /// No description provided for @saving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ...'**
  String get saving;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get saveChanges;

  /// No description provided for @nextAddPhotos.
  ///
  /// In ar, this message translates to:
  /// **'التالي - إضافة الصور'**
  String get nextAddPhotos;

  /// No description provided for @listInMarket.
  ///
  /// In ar, this message translates to:
  /// **'عرض في المتجر'**
  String get listInMarket;

  /// No description provided for @listInMarketDesc.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر الطائر للمشترين في المتجر'**
  String get listInMarketDesc;

  /// No description provided for @auction.
  ///
  /// In ar, this message translates to:
  /// **'هذا المزاد يقبل طائراً واحداً فقط'**
  String get auction;

  /// No description provided for @adfMnIla.
  ///
  /// In ar, this message translates to:
  /// **'أضف من ٢ إلى ١٠ طيور — كل طائر يُزايد عليه بشكل مستقل'**
  String get adfMnIla;

  /// No description provided for @pairType.
  ///
  /// In ar, this message translates to:
  /// **'أضف طائراً واحداً ثم اختر زوجه من بطاقة الطائر (ذكر + أنثى)'**
  String get pairType;

  /// No description provided for @pairType2.
  ///
  /// In ar, this message translates to:
  /// **'مزاد تناسل — طائر واحد مع زوجه (ذكر + أنثى) من بطاقة الطائر'**
  String get pairType2;

  /// No description provided for @racingType.
  ///
  /// In ar, this message translates to:
  /// **'أضف طائرين على الأقل لمجموعة السباق'**
  String get racingType;

  /// No description provided for @packageLabel.
  ///
  /// In ar, this message translates to:
  /// **'باقة'**
  String get packageLabel;

  /// No description provided for @pointsLabel.
  ///
  /// In ar, this message translates to:
  /// **'نقاط'**
  String get pointsLabel;

  /// No description provided for @singleType.
  ///
  /// In ar, this message translates to:
  /// **'فردي'**
  String get singleType;

  /// No description provided for @multipleType.
  ///
  /// In ar, this message translates to:
  /// **'متعدد'**
  String get multipleType;

  /// No description provided for @pairType3.
  ///
  /// In ar, this message translates to:
  /// **'زوج'**
  String get pairType3;

  /// No description provided for @breedingType.
  ///
  /// In ar, this message translates to:
  /// **'تناسل'**
  String get breedingType;

  /// No description provided for @racingType2.
  ///
  /// In ar, this message translates to:
  /// **'سباق'**
  String get racingType2;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طائر جديد'**
  String get add;

  /// No description provided for @auction2.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ بيانات طائر جديد وأضفه إلى المزاد'**
  String get auction2;

  /// No description provided for @chooseBird.
  ///
  /// In ar, this message translates to:
  /// **'اختر طائراً موجوداً لم يُدرج في مزاد أو متجر'**
  String get chooseBird;

  /// No description provided for @notSpecified.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get notSpecified;

  /// No description provided for @sna.
  ///
  /// In ar, this message translates to:
  /// **'{years} سنة'**
  String sna(Object years);

  /// No description provided for @aqlMnSna.
  ///
  /// In ar, this message translates to:
  /// **'أقل من سنة'**
  String get aqlMnSna;

  /// No description provided for @notAvailable2.
  ///
  /// In ar, this message translates to:
  /// **'غير متاح'**
  String get notAvailable2;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وصف.'**
  String get no;

  /// No description provided for @no2.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للبائع (اختياري)'**
  String get no2;

  /// No description provided for @no3.
  ///
  /// In ar, this message translates to:
  /// **'هذا مزادك — لا يمكنك المزايدة'**
  String get no3;

  /// No description provided for @auctionEnded2.
  ///
  /// In ar, this message translates to:
  /// **'انتهى المزاد'**
  String get auctionEnded2;

  /// No description provided for @auctionNotStarted.
  ///
  /// In ar, this message translates to:
  /// **'المزاد لم يبدأ بعد'**
  String get auctionNotStarted;

  /// No description provided for @sold.
  ///
  /// In ar, this message translates to:
  /// **'مُباع'**
  String get sold;

  /// No description provided for @sold2.
  ///
  /// In ar, this message translates to:
  /// **'غير مُباع'**
  String get sold2;

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get active;

  /// No description provided for @expired2.
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get expired2;

  /// No description provided for @upcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get upcoming;

  /// No description provided for @enterValidNumber2.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا'**
  String get enterValidNumber2;

  /// No description provided for @minimumBid.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى {value}'**
  String minimumBid(Object value);

  /// No description provided for @minimumBid2.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى'**
  String get minimumBid2;

  /// No description provided for @currentPrice2.
  ///
  /// In ar, this message translates to:
  /// **'السعر الحالي'**
  String get currentPrice2;

  /// No description provided for @jM.
  ///
  /// In ar, this message translates to:
  /// **'{value} ج.م'**
  String jM(Object value);

  /// No description provided for @minimumBid3.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى'**
  String get minimumBid3;

  /// No description provided for @jM2.
  ///
  /// In ar, this message translates to:
  /// **'{value} ج.م'**
  String jM2(Object value);

  /// No description provided for @jM3.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get jM3;

  /// No description provided for @all2.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all2;

  /// No description provided for @ynthyQryba.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي قريباً 🕐'**
  String get ynthyQryba;

  /// No description provided for @auction3.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي ✈️'**
  String get auction3;

  /// No description provided for @no4.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج لـ \"{_searchQuery}\"'**
  String no4(Object _searchQuery);

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loading;

  /// No description provided for @loading2.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل...'**
  String get loading2;

  /// No description provided for @myBids2.
  ///
  /// In ar, this message translates to:
  /// **'مزايداتي'**
  String get myBids2;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @sna2.
  ///
  /// In ar, this message translates to:
  /// **'{years} سنة'**
  String sna2(Object years);

  /// No description provided for @buyer.
  ///
  /// In ar, this message translates to:
  /// **'مشتري'**
  String get buyer;

  /// No description provided for @user.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get user;

  /// No description provided for @shhr.
  ///
  /// In ar, this message translates to:
  /// **'{floor} شهر'**
  String shhr(int floor);

  /// No description provided for @ywm.
  ///
  /// In ar, this message translates to:
  /// **'{inDays} يوم'**
  String ywm(int inDays);

  /// No description provided for @saaa.
  ///
  /// In ar, this message translates to:
  /// **'{inHours} ساعة'**
  String saaa(int inHours);

  /// No description provided for @now2.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get now2;

  /// No description provided for @loading3.
  ///
  /// In ar, this message translates to:
  /// **'فشل تحميل الرسائل'**
  String get loading3;

  /// No description provided for @errorOccurred2.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorOccurred2;

  /// No description provided for @now3.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get now3;

  /// No description provided for @mnthD.
  ///
  /// In ar, this message translates to:
  /// **'منذ {inMinutes} د'**
  String mnthD(int inMinutes);

  /// No description provided for @mnthS.
  ///
  /// In ar, this message translates to:
  /// **'منذ {inHours} س'**
  String mnthS(int inHours);

  /// No description provided for @mnthAyam.
  ///
  /// In ar, this message translates to:
  /// **'منذ {inDays} أيام'**
  String mnthAyam(int inDays);

  /// No description provided for @paymentRejectionDispute.
  ///
  /// In ar, this message translates to:
  /// **'اعتراض على رفض الدفع'**
  String get paymentRejectionDispute;

  /// No description provided for @postSaleComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى ما بعد البيع'**
  String get postSaleComplaint;

  /// No description provided for @submitComplaint.
  ///
  /// In ar, this message translates to:
  /// **'تقديم شكوى'**
  String get submitComplaint;

  /// No description provided for @submit.
  ///
  /// In ar, this message translates to:
  /// **'جاري الإرسال...'**
  String get submit;

  /// No description provided for @submitComplaintAction.
  ///
  /// In ar, this message translates to:
  /// **'تقديم الشكوى'**
  String get submitComplaintAction;

  /// No description provided for @shkwa.
  ///
  /// In ar, this message translates to:
  /// **'شكوى #{id}'**
  String shkwa(Object id);

  /// No description provided for @complaintNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الشكوى'**
  String get complaintNumber;

  /// No description provided for @paymentRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب الدفع'**
  String get paymentRequest;

  /// No description provided for @type.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get type;

  /// No description provided for @creationDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإنشاء'**
  String get creationDate;

  /// No description provided for @resolutionDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الحل'**
  String get resolutionDate;

  /// No description provided for @cancel2.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإلغاء'**
  String get cancel2;

  /// No description provided for @no5.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وصف'**
  String get no5;

  /// No description provided for @complaints.
  ///
  /// In ar, this message translates to:
  /// **'الشكاوى'**
  String get complaints;

  /// No description provided for @following.
  ///
  /// In ar, this message translates to:
  /// **'من أتابع'**
  String get following;

  /// No description provided for @almrbwnAlmtabawn.
  ///
  /// In ar, this message translates to:
  /// **'المربّون المتابَعون ({length})'**
  String almrbwnAlmtabawn(int length);

  /// No description provided for @albaqatAlmtabaa.
  ///
  /// In ar, this message translates to:
  /// **'الباقات المتابَعة ({length})'**
  String albaqatAlmtabaa(int length);

  /// No description provided for @peopleMayKnow.
  ///
  /// In ar, this message translates to:
  /// **'مربيون قد تعرفهم'**
  String get peopleMayKnow;

  /// No description provided for @refresh2.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh2;

  /// No description provided for @room.
  ///
  /// In ar, this message translates to:
  /// **'غرفة'**
  String get room;

  /// No description provided for @listed.
  ///
  /// In ar, this message translates to:
  /// **'معروضة'**
  String get listed;

  /// No description provided for @search2.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الغرفة أو الدولة'**
  String get search2;

  /// No description provided for @auction4.
  ///
  /// In ar, this message translates to:
  /// **'مزاد'**
  String get auction4;

  /// No description provided for @item.
  ///
  /// In ar, this message translates to:
  /// **'عنصر'**
  String get item;

  /// No description provided for @rating.
  ///
  /// In ar, this message translates to:
  /// **'تقييم'**
  String get rating;

  /// No description provided for @no6.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد غرف حالياً'**
  String get no6;

  /// No description provided for @no7.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة'**
  String get no7;

  /// No description provided for @search3.
  ///
  /// In ar, this message translates to:
  /// **'جرّب البحث باسم آخر أو دولة مختلفة'**
  String get search3;

  /// No description provided for @refresh3.
  ///
  /// In ar, this message translates to:
  /// **'اسحب للأسفل للتحديث والمحاولة مجدداً'**
  String get refresh3;

  /// No description provided for @room2.
  ///
  /// In ar, this message translates to:
  /// **'غرفة'**
  String get room2;

  /// No description provided for @mrbyMhtrfMn.
  ///
  /// In ar, this message translates to:
  /// **'مربي محترف من {country}'**
  String mrbyMhtrfMn(String country);

  /// No description provided for @hmamZajl.
  ///
  /// In ar, this message translates to:
  /// **'حمام زاجل'**
  String get hmamZajl;

  /// No description provided for @mrbyMhtrf.
  ///
  /// In ar, this message translates to:
  /// **'مربي محترف'**
  String get mrbyMhtrf;

  /// No description provided for @auction5.
  ///
  /// In ar, this message translates to:
  /// **'مزادات'**
  String get auction5;

  /// No description provided for @pairType4.
  ///
  /// In ar, this message translates to:
  /// **'مزاد زوج تربية'**
  String get pairType4;

  /// No description provided for @auction6.
  ///
  /// In ar, this message translates to:
  /// **'مزاد زاجل بلجيكي'**
  String get auction6;

  /// No description provided for @sarMbdyyJM.
  ///
  /// In ar, this message translates to:
  /// **'سعر مبدئي: ج.م 5,000'**
  String get sarMbdyyJM;

  /// No description provided for @sarMbdyyJM2.
  ///
  /// In ar, this message translates to:
  /// **'سعر مبدئي: ج.م 12,000'**
  String get sarMbdyyJM2;

  /// No description provided for @klAlanwaa.
  ///
  /// In ar, this message translates to:
  /// **'كل الأنواع'**
  String get klAlanwaa;

  /// No description provided for @thanya.
  ///
  /// In ar, this message translates to:
  /// **'ثانية'**
  String get thanya;

  /// No description provided for @dqyqa.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة'**
  String get dqyqa;

  /// No description provided for @saaa2.
  ///
  /// In ar, this message translates to:
  /// **'ساعة'**
  String get saaa2;

  /// No description provided for @ywm2.
  ///
  /// In ar, this message translates to:
  /// **'يوم'**
  String get ywm2;

  /// No description provided for @alryysya.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get alryysya;

  /// No description provided for @auction7.
  ///
  /// In ar, this message translates to:
  /// **'المزادات'**
  String get auction7;

  /// No description provided for @almtjr.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get almtjr;

  /// No description provided for @rooms.
  ///
  /// In ar, this message translates to:
  /// **'الغرف'**
  String get rooms;

  /// No description provided for @sellersNavLabel.
  ///
  /// In ar, this message translates to:
  /// **'البائعين'**
  String get sellersNavLabel;

  /// No description provided for @alntayj.
  ///
  /// In ar, this message translates to:
  /// **'النتائج'**
  String get alntayj;

  /// No description provided for @alsaaa.
  ///
  /// In ar, this message translates to:
  /// **'الساعة'**
  String get alsaaa;

  /// No description provided for @brnamjAlwft.
  ///
  /// In ar, this message translates to:
  /// **'الساعة الإلكترونية'**
  String get brnamjAlwft;

  /// No description provided for @brnamjAlloft.
  ///
  /// In ar, this message translates to:
  /// **'LOFT M'**
  String get brnamjAlloft;

  /// No description provided for @active2.
  ///
  /// In ar, this message translates to:
  /// **'مزادات نشطة'**
  String get active2;

  /// No description provided for @tnthyQryba.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي قريباً'**
  String get tnthyQryba;

  /// No description provided for @alawsma.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة ({length})'**
  String alawsma(int length);

  /// No description provided for @mlgha.
  ///
  /// In ar, this message translates to:
  /// **'مُلغى'**
  String get mlgha;

  /// No description provided for @sjlAjlaAlhz.
  ///
  /// In ar, this message translates to:
  /// **'سجل عجلة الحظ'**
  String get sjlAjlaAlhz;

  /// No description provided for @tmAlfwz.
  ///
  /// In ar, this message translates to:
  /// **'تم الفوز'**
  String get tmAlfwz;

  /// No description provided for @lmTfz.
  ///
  /// In ar, this message translates to:
  /// **'لم تفز'**
  String get lmTfz;

  /// No description provided for @loading4.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل العجلة'**
  String get loading4;

  /// No description provided for @auction8.
  ///
  /// In ar, this message translates to:
  /// **'حصلت على دورة مجانية بعد انتهاء مزادك بعملية بيع مدفوعة'**
  String get auction8;

  /// No description provided for @auction9.
  ///
  /// In ar, this message translates to:
  /// **'حصلت على دورة مجانية بعد مشاركتك في المزاد'**
  String get auction9;

  /// No description provided for @thanyna.
  ///
  /// In ar, this message translates to:
  /// **'🎉 تهانينا!'**
  String get thanyna;

  /// No description provided for @jrbHzkMraAkhra.
  ///
  /// In ar, this message translates to:
  /// **'🎲 جرّب حظك مرة أخرى!'**
  String get jrbHzkMraAkhra;

  /// No description provided for @betterLuckNextTime.
  ///
  /// In ar, this message translates to:
  /// **'🍀 حظ أوفر المرة القادمة'**
  String get betterLuckNextTime;

  /// No description provided for @rayaAstlmJayztk.
  ///
  /// In ar, this message translates to:
  /// **'رائع! استلم جائزتك'**
  String get rayaAstlmJayztk;

  /// No description provided for @upcoming2.
  ///
  /// In ar, this message translates to:
  /// **'حسناً، في المرة القادمة'**
  String get upcoming2;

  /// No description provided for @spinAgain.
  ///
  /// In ar, this message translates to:
  /// **'🎰 أدر مرة أخرى!'**
  String get spinAgain;

  /// No description provided for @spinAttemptsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} محاولة متبقية'**
  String spinAttemptsRemaining(int count);

  /// No description provided for @prizeUsagePpCoins.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة عملات PP إلى رصيدك — استخدمها للحصول على خصومات ومكافآت والمزيد.'**
  String get prizeUsagePpCoins;

  /// No description provided for @prizeUsageDiscountOffer.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة قسيمة خصم إلى حسابك. استخدمها في مشتريات التطبيق فقط.'**
  String get prizeUsageDiscountOffer;

  /// No description provided for @prizeUsageBadge.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة شارة جديدة إلى ملفك الشخصي. ستظهر لجميع المستخدمين على المنصة.'**
  String get prizeUsageBadge;

  /// No description provided for @prizeUsageFreePedigreeUpload.
  ///
  /// In ar, this message translates to:
  /// **'لقد فزت برفع نسب مجاني — الطائر القادم الذي تضيفه يدويًا لن يستهلك رصيد باقة النسب.'**
  String get prizeUsageFreePedigreeUpload;

  /// No description provided for @prizeUsageFreePedigreeScan.
  ///
  /// In ar, this message translates to:
  /// **'لقد فزت بمسح نسب مجاني — عملية المسح الضوئي القادمة لن تستهلك رصيد باقة النسب.'**
  String get prizeUsageFreePedigreeScan;

  /// No description provided for @spinNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'أدر الآن'**
  String get spinNowLabel;

  /// No description provided for @spinningLabel.
  ///
  /// In ar, this message translates to:
  /// **'جاري الدوران...'**
  String get spinningLabel;

  /// No description provided for @noAttemptsLabel.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محاولات متاحة'**
  String get noAttemptsLabel;

  /// No description provided for @noPrizesLabel.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جوائز مُعدّة'**
  String get noPrizesLabel;

  /// No description provided for @availableAttemptsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحاولات المتاحة'**
  String get availableAttemptsTitle;

  /// No description provided for @canSpinNowHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الآن تدوير عجلة الحظ.'**
  String get canSpinNowHint;

  /// No description provided for @earnAttemptsHint.
  ///
  /// In ar, this message translates to:
  /// **'احصل على محاولات من خلال نشاطك في المزادات.'**
  String get earnAttemptsHint;

  /// No description provided for @noPrizesConfiguredHint.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين جوائز لعجلة الحظ بعد.'**
  String get noPrizesConfiguredHint;

  /// No description provided for @wheelSpinsAvailableCount.
  ///
  /// In ar, this message translates to:
  /// **'🎰 لديك {count} دورة متاحة!'**
  String wheelSpinsAvailableCount(int count);

  /// No description provided for @noPrizesWheelEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جوائز'**
  String get noPrizesWheelEmpty;

  /// No description provided for @addPrizesToShowWheel.
  ///
  /// In ar, this message translates to:
  /// **'أضف جوائز عجلة الحظ النشطة لعرض عناصر العجلة.'**
  String get addPrizesToShowWheel;

  /// No description provided for @noPrizesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جوائز بعد'**
  String get noPrizesYet;

  /// No description provided for @prizesListEmptyRefresh.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الجوائز فارغة حالياً. حدّث الصفحة للمحاولة مجدداً.'**
  String get prizesListEmptyRefresh;

  /// No description provided for @loading5.
  ///
  /// In ar, this message translates to:
  /// **'فشل تحميل الإشعارات'**
  String get loading5;

  /// No description provided for @tlbDfa.
  ///
  /// In ar, this message translates to:
  /// **'طلب دفع #{id}'**
  String tlbDfa(Object id);

  /// No description provided for @rqmAltlb.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get rqmAltlb;

  /// No description provided for @type2.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get type2;

  /// No description provided for @almntj.
  ///
  /// In ar, this message translates to:
  /// **'المنتج'**
  String get almntj;

  /// No description provided for @alfya.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get alfya;

  /// No description provided for @buyer2.
  ///
  /// In ar, this message translates to:
  /// **'اسم المشتري'**
  String get buyer2;

  /// No description provided for @auction10.
  ///
  /// In ar, this message translates to:
  /// **'رقم قطعة المزاد'**
  String get auction10;

  /// No description provided for @item2.
  ///
  /// In ar, this message translates to:
  /// **'رقم عنصر الطلب'**
  String get item2;

  /// No description provided for @creationDate2.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإنشاء'**
  String get creationDate2;

  /// No description provided for @tarykhAlqbwl.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ القبول'**
  String get tarykhAlqbwl;

  /// No description provided for @tarykhAlrfd.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الرفض'**
  String get tarykhAlrfd;

  /// No description provided for @no8.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المشتري'**
  String get no8;

  /// No description provided for @no9.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة البائع'**
  String get no9;

  /// No description provided for @fthAlswra.
  ///
  /// In ar, this message translates to:
  /// **'فتح الصورة'**
  String get fthAlswra;

  /// No description provided for @irfaqIthbatAldfa.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق إثبات الدفع'**
  String get irfaqIthbatAldfa;

  /// No description provided for @resubmitPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال طلب الدفع'**
  String get resubmitPaymentTitle;

  /// No description provided for @resubmitPaymentSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يجب إرفاق إثبات الدفع لإعادة الإرسال'**
  String get resubmitPaymentSubtitle;

  /// No description provided for @proofRequiredHint.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق إثبات الدفع مطلوب'**
  String get proofRequiredHint;

  /// No description provided for @resubmit.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get resubmit;

  /// No description provided for @shhadaNsb.
  ///
  /// In ar, this message translates to:
  /// **'شهادة نسب #{id}'**
  String shhadaNsb(Object id);

  /// No description provided for @tmtAlmrajaa.
  ///
  /// In ar, this message translates to:
  /// **'تمت المراجعة'**
  String get tmtAlmrajaa;

  /// No description provided for @save2.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ البيانات المُراجَعة بنجاح.'**
  String get save2;

  /// No description provided for @tmtAlmaalja.
  ///
  /// In ar, this message translates to:
  /// **'تمت المعالجة'**
  String get tmtAlmaalja;

  /// No description provided for @tmAstkhrajAlbyanatRajahaAdnah.
  ///
  /// In ar, this message translates to:
  /// **'تم استخراج البيانات. راجعها أدناه.'**
  String get tmAstkhrajAlbyanatRajahaAdnah;

  /// No description provided for @fshlAltarfAltlqayy.
  ///
  /// In ar, this message translates to:
  /// **'فشل التعرف التلقائي'**
  String get fshlAltarfAltlqayy;

  /// No description provided for @lmYtmAltarfTlqayyaYmknk.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم التعرف تلقائياً، يمكنك المراجعة اليدوية.'**
  String get lmYtmAltarfTlqayyaYmknk;

  /// No description provided for @mrfwa.
  ///
  /// In ar, this message translates to:
  /// **'مرفوع'**
  String get mrfwa;

  /// No description provided for @jaryMaaljaAlmlf.
  ///
  /// In ar, this message translates to:
  /// **'جاري معالجة الملف.'**
  String get jaryMaaljaAlmlf;

  /// No description provided for @save3.
  ///
  /// In ar, this message translates to:
  /// **'جاري الحفظ...'**
  String get save3;

  /// No description provided for @save4.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المراجعة'**
  String get save4;

  /// No description provided for @shhadatAlnsb.
  ///
  /// In ar, this message translates to:
  /// **'شهادات النسب'**
  String get shhadatAlnsb;

  /// No description provided for @rfaShhada.
  ///
  /// In ar, this message translates to:
  /// **'رفع شهادة'**
  String get rfaShhada;

  /// No description provided for @jaryAlrfa.
  ///
  /// In ar, this message translates to:
  /// **'جاري الرفع...'**
  String get jaryAlrfa;

  /// No description provided for @tmtAlmrajaa2.
  ///
  /// In ar, this message translates to:
  /// **'تمت المراجعة'**
  String get tmtAlmrajaa2;

  /// No description provided for @tmtAlmaalja2.
  ///
  /// In ar, this message translates to:
  /// **'تمت المعالجة'**
  String get tmtAlmaalja2;

  /// No description provided for @fshlMrajaaYdwya.
  ///
  /// In ar, this message translates to:
  /// **'OCR فشل — مراجعة يدوية'**
  String get fshlMrajaaYdwya;

  /// No description provided for @mrfwa2.
  ///
  /// In ar, this message translates to:
  /// **'مرفوع'**
  String get mrfwa2;

  /// No description provided for @mshRmz.
  ///
  /// In ar, this message translates to:
  /// **'مسح رمز QR'**
  String get mshRmz;

  /// No description provided for @no10.
  ///
  /// In ar, this message translates to:
  /// **'الفلاش'**
  String get no10;

  /// No description provided for @loading6.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل بيانات الطائر...'**
  String get loading6;

  /// No description provided for @wjhAlkamyraNhwRmzAla.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا نحو رمز QR على بطاقة الطائر'**
  String get wjhAlkamyraNhwRmzAla;

  /// No description provided for @delete2.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء الحذف'**
  String get delete2;

  /// No description provided for @alhala.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get alhala;

  /// No description provided for @mwthq.
  ///
  /// In ar, this message translates to:
  /// **'موثّق ✓'**
  String get mwthq;

  /// No description provided for @loading7.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل وثائق النسب'**
  String get loading7;

  /// No description provided for @jarAlmaalja.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المعالجة'**
  String get jarAlmaalja;

  /// No description provided for @tmtAlmaalja3.
  ///
  /// In ar, this message translates to:
  /// **'تمت المعالجة'**
  String get tmtAlmaalja3;

  /// No description provided for @mraja.
  ///
  /// In ar, this message translates to:
  /// **'مراجع'**
  String get mraja;

  /// No description provided for @fshl.
  ///
  /// In ar, this message translates to:
  /// **'فشل'**
  String get fshl;

  /// No description provided for @wthyqa.
  ///
  /// In ar, this message translates to:
  /// **'وثيقة #{id}'**
  String wthyqa(Object id);

  /// No description provided for @swrAlhmama.
  ///
  /// In ar, this message translates to:
  /// **'صور الحمامة'**
  String get swrAlhmama;

  /// No description provided for @next2.
  ///
  /// In ar, this message translates to:
  /// **'التالي — تسجيل فيديو زاجل'**
  String get next2;

  /// No description provided for @akhtyary.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get akhtyary;

  /// No description provided for @mrajaaAlbyanat.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة البيانات'**
  String get mrajaaAlbyanat;

  /// No description provided for @almrajaaAlnhayya.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة النهائية'**
  String get almrajaaAlnhayya;

  /// No description provided for @albyanatAlasasya.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية'**
  String get albyanatAlasasya;

  /// No description provided for @thkr.
  ///
  /// In ar, this message translates to:
  /// **'ذكر 🔵'**
  String get thkr;

  /// No description provided for @antha.
  ///
  /// In ar, this message translates to:
  /// **'أنثى 🔴'**
  String get antha;

  /// No description provided for @alswr.
  ///
  /// In ar, this message translates to:
  /// **'الصور ({length})'**
  String alswr(int length);

  /// No description provided for @fydywZajl.
  ///
  /// In ar, this message translates to:
  /// **'فيديو زاجل'**
  String get fydywZajl;

  /// No description provided for @tmTsjylFydywZajlBnjah.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل فيديو زاجل بنجاح ✓'**
  String get tmTsjylFydywZajlBnjah;

  /// No description provided for @lmYtmTsjylAlfydywBad.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل الفيديو بعد'**
  String get lmYtmTsjylAlfydywBad;

  /// No description provided for @racingType3.
  ///
  /// In ar, this message translates to:
  /// **'نتائج السباقات ({length})'**
  String racingType3(int length);

  /// No description provided for @inshaAlhwyaAlrqmya.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الهوية الرقمية'**
  String get inshaAlhwyaAlrqmya;

  /// No description provided for @mktml.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get mktml;

  /// No description provided for @naqs.
  ///
  /// In ar, this message translates to:
  /// **'ناقص'**
  String get naqs;

  /// No description provided for @btaqaAltayr.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة الطائر'**
  String get btaqaAltayr;

  /// No description provided for @sraaAltyran.
  ///
  /// In ar, this message translates to:
  /// **'سرعة الطيران'**
  String get sraaAltyran;

  /// No description provided for @alqdraAlaAlthml.
  ///
  /// In ar, this message translates to:
  /// **'القدرة على التحمل'**
  String get alqdraAlaAlthml;

  /// No description provided for @almrby.
  ///
  /// In ar, this message translates to:
  /// **'المربّي'**
  String get almrby;

  /// No description provided for @no11.
  ///
  /// In ar, this message translates to:
  /// **'الجسم كاملاً'**
  String get no11;

  /// No description provided for @no12.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا لالتقاط الحمامة بالكامل من الجانب'**
  String get no12;

  /// No description provided for @aljnahYmynYsar.
  ///
  /// In ar, this message translates to:
  /// **'الجناح (يمين / يسار)'**
  String get aljnahYmynYsar;

  /// No description provided for @afrdAljnahWqrbhMnAlkamyra.
  ///
  /// In ar, this message translates to:
  /// **'افرد الجناح وقربه من الكاميرا'**
  String get afrdAljnahWqrbhMnAlkamyra;

  /// No description provided for @alaynMakrw.
  ///
  /// In ar, this message translates to:
  /// **'العين (ماكرو)'**
  String get alaynMakrw;

  /// No description provided for @no13.
  ///
  /// In ar, this message translates to:
  /// **'قرّب الكاميرا من العين لالتقاط التفاصيل'**
  String get no13;

  /// No description provided for @takdMnWdwhArqamAldbla.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من وضوح أرقام الدبلة في المربع أسفل الشاشة'**
  String get takdMnWdwhArqamAldbla;

  /// No description provided for @rqmAldbla.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدبلة'**
  String get rqmAldbla;

  /// No description provided for @mtlwbIthnAlkamyra.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب إذن الكاميرا'**
  String get mtlwbIthnAlkamyra;

  /// No description provided for @no14.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد كاميرا متاحة'**
  String get no14;

  /// No description provided for @tathrTshghylAlkamyra.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الكاميرا'**
  String get tathrTshghylAlkamyra;

  /// No description provided for @fshlDmjAlfydyw.
  ///
  /// In ar, this message translates to:
  /// **'فشل دمج الفيديو'**
  String get fshlDmjAlfydyw;

  /// No description provided for @fshlDmjAlfydyw2.
  ///
  /// In ar, this message translates to:
  /// **'فشل دمج الفيديو'**
  String get fshlDmjAlfydyw2;

  /// No description provided for @thabtSybdaAltsjylTlqayya.
  ///
  /// In ar, this message translates to:
  /// **'ثابت ✓ — سيبدأ التسجيل تلقائياً'**
  String get thabtSybdaAltsjylTlqayya;

  /// No description provided for @thbtAlkamyraLbdAltsjyl.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت الكاميرا لبدء التسجيل'**
  String get thbtAlkamyraLbdAltsjyl;

  /// No description provided for @add2.
  ///
  /// In ar, this message translates to:
  /// **'إضافة غرفة جديدة'**
  String get add2;

  /// No description provided for @errorOccurred3.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، حاول مجدداً'**
  String get errorOccurred3;

  /// No description provided for @mthalHmamAlzajlAlthhby.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حمام الزاجل الذهبي'**
  String get mthalHmamAlzajlAlthhby;

  /// No description provided for @rooms2.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم الغرفة'**
  String get rooms2;

  /// No description provided for @no15.
  ///
  /// In ar, this message translates to:
  /// **'الاسم قصير جداً'**
  String get no15;

  /// No description provided for @no16.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المعروض'**
  String get no16;

  /// No description provided for @asmkFyAlmnsa.
  ///
  /// In ar, this message translates to:
  /// **'اسمك في المنصة'**
  String get asmkFyAlmnsa;

  /// No description provided for @no17.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get no17;

  /// No description provided for @akhtrDwltk.
  ///
  /// In ar, this message translates to:
  /// **'اختر دولتك'**
  String get akhtrDwltk;

  /// No description provided for @alamla.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get alamla;

  /// No description provided for @akhtrAlamla.
  ///
  /// In ar, this message translates to:
  /// **'اختر العملة'**
  String get akhtrAlamla;

  /// No description provided for @mntqaAlkhtr.
  ///
  /// In ar, this message translates to:
  /// **'منطقة الخطر'**
  String get mntqaAlkhtr;

  /// No description provided for @msr.
  ///
  /// In ar, this message translates to:
  /// **'مصر'**
  String get msr;

  /// No description provided for @alsawdya.
  ///
  /// In ar, this message translates to:
  /// **'السعودية'**
  String get alsawdya;

  /// No description provided for @alimarat.
  ///
  /// In ar, this message translates to:
  /// **'الإمارات'**
  String get alimarat;

  /// No description provided for @alkwyt.
  ///
  /// In ar, this message translates to:
  /// **'الكويت'**
  String get alkwyt;

  /// No description provided for @qtr.
  ///
  /// In ar, this message translates to:
  /// **'قطر'**
  String get qtr;

  /// No description provided for @albhryn.
  ///
  /// In ar, this message translates to:
  /// **'البحرين'**
  String get albhryn;

  /// No description provided for @aman.
  ///
  /// In ar, this message translates to:
  /// **'عُمان'**
  String get aman;

  /// No description provided for @alardn.
  ///
  /// In ar, this message translates to:
  /// **'الأردن'**
  String get alardn;

  /// No description provided for @alaraq.
  ///
  /// In ar, this message translates to:
  /// **'العراق'**
  String get alaraq;

  /// No description provided for @lbnan.
  ///
  /// In ar, this message translates to:
  /// **'لبنان'**
  String get lbnan;

  /// No description provided for @swrya.
  ///
  /// In ar, this message translates to:
  /// **'سوريا'**
  String get swrya;

  /// No description provided for @flstyn.
  ///
  /// In ar, this message translates to:
  /// **'فلسطين'**
  String get flstyn;

  /// No description provided for @alymn.
  ///
  /// In ar, this message translates to:
  /// **'اليمن'**
  String get alymn;

  /// No description provided for @almghrb.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get almghrb;

  /// No description provided for @twns.
  ///
  /// In ar, this message translates to:
  /// **'تونس'**
  String get twns;

  /// No description provided for @aljzayr.
  ///
  /// In ar, this message translates to:
  /// **'الجزائر'**
  String get aljzayr;

  /// No description provided for @lybya.
  ///
  /// In ar, this message translates to:
  /// **'ليبيا'**
  String get lybya;

  /// No description provided for @alswdan.
  ///
  /// In ar, this message translates to:
  /// **'السودان'**
  String get alswdan;

  /// No description provided for @trkya.
  ///
  /// In ar, this message translates to:
  /// **'تركيا'**
  String get trkya;

  /// No description provided for @errorOccurred4.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، حاول مجدداً'**
  String get errorOccurred4;

  /// No description provided for @edit2.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الغرفة'**
  String get edit2;

  /// No description provided for @rooms3.
  ///
  /// In ar, this message translates to:
  /// **'اسم الغرفة'**
  String get rooms3;

  /// No description provided for @mthalHmamAlzajlAlthhby2.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حمام الزاجل الذهبي'**
  String get mthalHmamAlzajlAlthhby2;

  /// No description provided for @rooms4.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم الغرفة'**
  String get rooms4;

  /// No description provided for @no18.
  ///
  /// In ar, this message translates to:
  /// **'الاسم قصير جداً'**
  String get no18;

  /// No description provided for @aldwla.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get aldwla;

  /// No description provided for @loading8.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل الملف الشخصي'**
  String get loading8;

  /// No description provided for @buyer3.
  ///
  /// In ar, this message translates to:
  /// **'مشتري'**
  String get buyer3;

  /// No description provided for @baya.
  ///
  /// In ar, this message translates to:
  /// **'بائع'**
  String get baya;

  /// No description provided for @ghyrMfal.
  ///
  /// In ar, this message translates to:
  /// **'غير مفعّل'**
  String get ghyrMfal;

  /// No description provided for @mfal.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل'**
  String get mfal;

  /// No description provided for @salh.
  ///
  /// In ar, this message translates to:
  /// **'صالح'**
  String get salh;

  /// No description provided for @ghyrSalh.
  ///
  /// In ar, this message translates to:
  /// **'غير صالح'**
  String get ghyrSalh;

  /// No description provided for @rsydAlkashbak.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الكاشباك'**
  String get rsydAlkashbak;

  /// No description provided for @alamla2.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get alamla2;

  /// No description provided for @no19.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانضمام'**
  String get no19;

  /// No description provided for @altlbatAlmktmla.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المكتملة'**
  String get altlbatAlmktmla;

  /// No description provided for @aldawatAlnajha.
  ///
  /// In ar, this message translates to:
  /// **'الدعوات الناجحة'**
  String get aldawatAlnajha;

  /// No description provided for @khsmAlmstwa.
  ///
  /// In ar, this message translates to:
  /// **'خصم المستوى'**
  String get khsmAlmstwa;

  /// No description provided for @kashBakAlmstwa.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك المستوى'**
  String get kashBakAlmstwa;

  /// No description provided for @alarwdWaltkhfydat.
  ///
  /// In ar, this message translates to:
  /// **'العروض والتخفيضات'**
  String get alarwdWaltkhfydat;

  /// No description provided for @arwdkAlkhasa.
  ///
  /// In ar, this message translates to:
  /// **'عروضك الخاصة'**
  String get arwdkAlkhasa;

  /// No description provided for @arwdAltkhfyd.
  ///
  /// In ar, this message translates to:
  /// **'عروض التخفيض'**
  String get arwdAltkhfyd;

  /// No description provided for @arwdAlkashBak.
  ///
  /// In ar, this message translates to:
  /// **'عروض الكاش باك'**
  String get arwdAlkashBak;

  /// No description provided for @tkhfyd.
  ///
  /// In ar, this message translates to:
  /// **'تخفيض'**
  String get tkhfyd;

  /// No description provided for @kashBak.
  ///
  /// In ar, this message translates to:
  /// **'كاش باك'**
  String get kashBak;

  /// No description provided for @racingType4.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل السباق'**
  String get racingType4;

  /// No description provided for @loading9.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل السباق'**
  String get loading9;

  /// No description provided for @no20.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإطلاق'**
  String get no20;

  /// No description provided for @addAltywr.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطيور'**
  String get addAltywr;

  /// No description provided for @addAlmtsabqyn.
  ///
  /// In ar, this message translates to:
  /// **'عدد المتسابقين'**
  String get addAlmtsabqyn;

  /// No description provided for @almsafaAlmkhtta.
  ///
  /// In ar, this message translates to:
  /// **'المسافة المخططة'**
  String get almsafaAlmkhtta;

  /// No description provided for @halaAltqs.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطقس'**
  String get halaAltqs;

  /// No description provided for @no21.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get no21;

  /// No description provided for @errorOccurred5.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorOccurred5;

  /// No description provided for @search4.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم حلقة الحمام أو اسم المتسابق'**
  String get search4;

  /// No description provided for @errorOccurred6.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorOccurred6;

  /// No description provided for @no22.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة'**
  String get no22;

  /// No description provided for @altalyqat.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get altalyqat;

  /// No description provided for @brnamjAlihala.
  ///
  /// In ar, this message translates to:
  /// **'برنامج الإحالة'**
  String get brnamjAlihala;

  /// No description provided for @loading10.
  ///
  /// In ar, this message translates to:
  /// **'فشل في تحميل الكود'**
  String get loading10;

  /// No description provided for @adkhlAlkwdHna.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الكود هنا...'**
  String get adkhlAlkwdHna;

  /// No description provided for @alfya2.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get alfya2;

  /// No description provided for @asmAlmntj.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get asmAlmntj;

  /// No description provided for @mthalAlfHmamBrymks.
  ///
  /// In ar, this message translates to:
  /// **'مثال: علف حمام بريمكس'**
  String get mthalAlfHmamBrymks;

  /// No description provided for @no23.
  ///
  /// In ar, this message translates to:
  /// **'الاسم يجب أن يكون 3 أحرف على الأقل'**
  String get no23;

  /// No description provided for @sfAlmntjBshklWadh.
  ///
  /// In ar, this message translates to:
  /// **'صف المنتج بشكل واضح...'**
  String get sfAlmntjBshklWadh;

  /// No description provided for @alwsfMtlwb.
  ///
  /// In ar, this message translates to:
  /// **'الوصف مطلوب'**
  String get alwsfMtlwb;

  /// No description provided for @alsarJM.
  ///
  /// In ar, this message translates to:
  /// **'السعر (ج.م)'**
  String get alsarJM;

  /// No description provided for @sarGhyrSalh.
  ///
  /// In ar, this message translates to:
  /// **'سعر غير صالح'**
  String get sarGhyrSalh;

  /// No description provided for @kmyaGhyrSalha.
  ///
  /// In ar, this message translates to:
  /// **'كمية غير صالحة'**
  String get kmyaGhyrSalha;

  /// No description provided for @alhala2.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get alhala2;

  /// No description provided for @alswrHta.
  ///
  /// In ar, this message translates to:
  /// **'الصور (حتى 5)'**
  String get alswrHta;

  /// No description provided for @packageLabel2.
  ///
  /// In ar, this message translates to:
  /// **'الباقة المستخدمة'**
  String get packageLabel2;

  /// No description provided for @add3.
  ///
  /// In ar, this message translates to:
  /// **'إضافة المنتج'**
  String get add3;

  /// No description provided for @save5.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get save5;

  /// No description provided for @edit3.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنتج'**
  String get edit3;

  /// No description provided for @add4.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتج جديد'**
  String get add4;

  /// No description provided for @iksswarat.
  ///
  /// In ar, this message translates to:
  /// **'إكسسوارات'**
  String get iksswarat;

  /// No description provided for @no24.
  ///
  /// In ar, this message translates to:
  /// **'أعلاف والحبوب'**
  String get no24;

  /// No description provided for @no25.
  ///
  /// In ar, this message translates to:
  /// **'مكملات غذائية'**
  String get no25;

  /// No description provided for @mtah.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get mtah;

  /// No description provided for @mbaa.
  ///
  /// In ar, this message translates to:
  /// **'مباع'**
  String get mbaa;

  /// No description provided for @active3.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get active3;

  /// No description provided for @errorOccurred7.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get errorOccurred7;

  /// No description provided for @all3.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all3;

  /// No description provided for @iksswarat2.
  ///
  /// In ar, this message translates to:
  /// **'إكسسوارات'**
  String get iksswarat2;

  /// No description provided for @no26.
  ///
  /// In ar, this message translates to:
  /// **'مكملات'**
  String get no26;

  /// No description provided for @no27.
  ///
  /// In ar, this message translates to:
  /// **'أعلاف'**
  String get no27;

  /// No description provided for @lmTdfAyMntjatBad.
  ///
  /// In ar, this message translates to:
  /// **'لم تضف أي منتجات بعد'**
  String get lmTdfAyMntjatBad;

  /// No description provided for @no28.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات في هذه الفئة'**
  String get no28;

  /// No description provided for @loading11.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في تحميل المنتجات'**
  String get loading11;

  /// No description provided for @jM4.
  ///
  /// In ar, this message translates to:
  /// **'{price} ج.م'**
  String jM4(double price);

  /// No description provided for @qtaa.
  ///
  /// In ar, this message translates to:
  /// **'{count} قطعة'**
  String qtaa(int count);

  /// No description provided for @alakthrShabya.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر شعبية'**
  String get alakthrShabya;

  /// No description provided for @shhr2.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get shhr2;

  /// No description provided for @shhran.
  ///
  /// In ar, this message translates to:
  /// **'شهران'**
  String get shhran;

  /// No description provided for @ashhr.
  ///
  /// In ar, this message translates to:
  /// **'{days} أشهر'**
  String ashhr(int days);

  /// No description provided for @ywm3.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم'**
  String ywm3(Object days);

  /// No description provided for @nqtaIjmalya.
  ///
  /// In ar, this message translates to:
  /// **'{points} نقطة إجمالية'**
  String nqtaIjmalya(Object points);

  /// No description provided for @auction11.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مزاد: {auctionCost} نقطة لكل مزاد'**
  String auction11(Object auctionCost);

  /// No description provided for @nshrMntjNqtaLklMntj.
  ///
  /// In ar, this message translates to:
  /// **'نشر منتج: {productCost} نقطة لكل منتج'**
  String nshrMntjNqtaLklMntj(Object productCost);

  /// No description provided for @salhaLmda.
  ///
  /// In ar, this message translates to:
  /// **'صالحة لمدة {value}'**
  String salhaLmda(Object value);

  /// No description provided for @no29.
  ///
  /// In ar, this message translates to:
  /// **'تم تقديم طلب الاشتراك بنجاح سيتم تفعيل الباقة من قِبَل المشرف قريباً'**
  String get no29;

  /// No description provided for @errorOccurred8.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get errorOccurred8;

  /// No description provided for @bantzarTfaylAlmshrf.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تفعيل المشرف'**
  String get bantzarTfaylAlmshrf;

  /// No description provided for @tmIrfaqIthbatAldfa.
  ///
  /// In ar, this message translates to:
  /// **'تم إرفاق إثبات الدفع'**
  String get tmIrfaqIthbatAldfa;

  /// No description provided for @lmYrfqIthbatAldfa.
  ///
  /// In ar, this message translates to:
  /// **'لم يُرفق إثبات الدفع'**
  String get lmYrfqIthbatAldfa;

  /// No description provided for @ynayr.
  ///
  /// In ar, this message translates to:
  /// **'يناير'**
  String get ynayr;

  /// No description provided for @ywnyw.
  ///
  /// In ar, this message translates to:
  /// **'يونيو'**
  String get ywnyw;

  /// No description provided for @mayw.
  ///
  /// In ar, this message translates to:
  /// **'مايو'**
  String get mayw;

  /// No description provided for @fbrayr.
  ///
  /// In ar, this message translates to:
  /// **'فبراير'**
  String get fbrayr;

  /// No description provided for @mars.
  ///
  /// In ar, this message translates to:
  /// **'مارس'**
  String get mars;

  /// No description provided for @abryl.
  ///
  /// In ar, this message translates to:
  /// **'أبريل'**
  String get abryl;

  /// No description provided for @dysmbr.
  ///
  /// In ar, this message translates to:
  /// **'ديسمبر'**
  String get dysmbr;

  /// No description provided for @ywlyw.
  ///
  /// In ar, this message translates to:
  /// **'يوليو'**
  String get ywlyw;

  /// No description provided for @aghsts.
  ///
  /// In ar, this message translates to:
  /// **'أغسطس'**
  String get aghsts;

  /// No description provided for @sbtmbr.
  ///
  /// In ar, this message translates to:
  /// **'سبتمبر'**
  String get sbtmbr;

  /// No description provided for @aktwbr.
  ///
  /// In ar, this message translates to:
  /// **'أكتوبر'**
  String get aktwbr;

  /// No description provided for @nwfmbr.
  ///
  /// In ar, this message translates to:
  /// **'نوفمبر'**
  String get nwfmbr;

  /// No description provided for @auction12.
  ///
  /// In ar, this message translates to:
  /// **'مزاد: {auctionCost} نقطة'**
  String auction12(Object auctionCost);

  /// No description provided for @mntjNqta.
  ///
  /// In ar, this message translates to:
  /// **'منتج: {productCost} نقطة'**
  String mntjNqta(Object productCost);

  /// No description provided for @akhtrMlf.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف (JPG / PNG / PDF)'**
  String get akhtrMlf;

  /// No description provided for @jM5.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get jM5;

  /// No description provided for @packageLabel3.
  ///
  /// In ar, this message translates to:
  /// **'اختر هذه الباقة'**
  String get packageLabel3;

  /// No description provided for @subscribe.
  ///
  /// In ar, this message translates to:
  /// **'اشترك الآن'**
  String get subscribe;

  /// No description provided for @racingChampion.
  ///
  /// In ar, this message translates to:
  /// **'racing, champion, ...'**
  String get racingChampion;

  /// No description provided for @writeComment.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تعليقاً'**
  String get writeComment;

  /// No description provided for @replyingTo.
  ///
  /// In ar, this message translates to:
  /// **'الرد على {name}'**
  String replyingTo(String name);

  /// No description provided for @cancelReply.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الرد'**
  String get cancelReply;

  /// No description provided for @replyAction.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get replyAction;

  /// No description provided for @originalCommentDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التعليق الأصلي'**
  String get originalCommentDeleted;

  /// No description provided for @notesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظات'**
  String get notesTitle;

  /// No description provided for @paymentProofTitle.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الدفع'**
  String get paymentProofTitle;

  /// No description provided for @sellerActionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إجراء البائع'**
  String get sellerActionTitle;

  /// No description provided for @paymentRequestNum.
  ///
  /// In ar, this message translates to:
  /// **'طلب دفع #{id}'**
  String paymentRequestNum(Object id);

  /// No description provided for @auctionPaymentRejectedNotice.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلب الدفع من قِبَل البائع. لا يمكن إعادة تقديم طلب دفع لهذا المزاد.'**
  String get auctionPaymentRejectedNotice;

  /// No description provided for @selectBirdSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'طيوري المتاحة للإضافة في المزاد'**
  String get selectBirdSubtitle;

  /// No description provided for @reservePriceField.
  ///
  /// In ar, this message translates to:
  /// **'السعر الاحتياطي'**
  String get reservePriceField;

  /// No description provided for @pickSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر طريقة الرفع'**
  String get pickSourceTitle;

  /// No description provided for @browseFiles.
  ///
  /// In ar, this message translates to:
  /// **'استعراض الملفات'**
  String get browseFiles;

  /// No description provided for @selectFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'الاختيار من المعرض'**
  String get selectFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get takePhoto;

  /// No description provided for @ongoingAuctions.
  ///
  /// In ar, this message translates to:
  /// **'مزادات جارية'**
  String get ongoingAuctions;

  /// No description provided for @noAuctionsInCategory.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات في هذه الفئة حالياً'**
  String get noAuctionsInCategory;

  /// No description provided for @layoutHorizontal.
  ///
  /// In ar, this message translates to:
  /// **'أفقي'**
  String get layoutHorizontal;

  /// No description provided for @layoutGrid.
  ///
  /// In ar, this message translates to:
  /// **'شبكة'**
  String get layoutGrid;

  /// No description provided for @cannotBidSellerBlocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك المزايدة بينما هذا البائع محظور'**
  String get cannotBidSellerBlocked;

  /// No description provided for @wonAuctionBird.
  ///
  /// In ar, this message translates to:
  /// **'فاز في مزاد {birdName}'**
  String wonAuctionBird(String birdName);

  /// No description provided for @discussion.
  ///
  /// In ar, this message translates to:
  /// **'المناقشات'**
  String get discussion;

  /// No description provided for @deleteCommentTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف التعليق'**
  String get deleteCommentTitle;

  /// No description provided for @deleteCommentConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا التعليق؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteCommentConfirm;

  /// No description provided for @auctionClosedLabel.
  ///
  /// In ar, this message translates to:
  /// **'المزاد مغلق'**
  String get auctionClosedLabel;

  /// No description provided for @ownerPill.
  ///
  /// In ar, this message translates to:
  /// **'المالك'**
  String get ownerPill;

  /// No description provided for @auctionClosedComments.
  ///
  /// In ar, this message translates to:
  /// **'هذا المزاد مغلق. لم تعد التعليقات مقبولة.'**
  String get auctionClosedComments;

  /// No description provided for @noAuctionItemComments.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طائر في المزاد للتعليق.'**
  String get noAuctionItemComments;

  /// No description provided for @blocked.
  ///
  /// In ar, this message translates to:
  /// **'محظور'**
  String get blocked;

  /// No description provided for @messageSeller.
  ///
  /// In ar, this message translates to:
  /// **'مراسلة'**
  String get messageSeller;

  /// No description provided for @followFirst.
  ///
  /// In ar, this message translates to:
  /// **'تابع أولاً'**
  String get followFirst;

  /// No description provided for @auctionEventsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأحداث'**
  String get auctionEventsLabel;

  /// No description provided for @badgeDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الوسمة'**
  String get badgeDetailTitle;

  /// No description provided for @badgeAwardedOn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الحصول'**
  String get badgeAwardedOn;

  /// No description provided for @howToEarnThisBadge.
  ///
  /// In ar, this message translates to:
  /// **'كيفية الحصول عليها'**
  String get howToEarnThisBadge;

  /// No description provided for @badgeRequiredCount.
  ///
  /// In ar, this message translates to:
  /// **'العدد المطلوب: {count} مرة'**
  String badgeRequiredCount(int count);

  /// No description provided for @badgeCriteriaOnce.
  ///
  /// In ar, this message translates to:
  /// **'أكملها مرة واحدة فقط'**
  String get badgeCriteriaOnce;

  /// No description provided for @badgeNotYetEarned.
  ///
  /// In ar, this message translates to:
  /// **'لم تُكتسب بعد'**
  String get badgeNotYetEarned;

  /// No description provided for @badgeExpireson.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في'**
  String get badgeExpireson;

  /// No description provided for @openFullPage.
  ///
  /// In ar, this message translates to:
  /// **'فتح الصفحة الكاملة'**
  String get openFullPage;

  /// No description provided for @rewardsProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقدمك نحو المكافآت'**
  String get rewardsProgress;

  /// No description provided for @pointsLeft.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {n} نقطة'**
  String pointsLeft(int n);

  /// No description provided for @readyToRedeem.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للاسترداد ✓'**
  String get readyToRedeem;

  /// No description provided for @viewAllBadges.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع الأوسمة'**
  String get viewAllBadges;

  /// No description provided for @badgePurchasable.
  ///
  /// In ar, this message translates to:
  /// **'قابل للشراء'**
  String get badgePurchasable;

  /// No description provided for @buyBadgeFor.
  ///
  /// In ar, this message translates to:
  /// **'شراء مقابل {cost} نقطة'**
  String buyBadgeFor(int cost);

  /// No description provided for @badgePurchasedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم شراء الشارة بنجاح!'**
  String get badgePurchasedSuccess;

  /// No description provided for @badgePurchaseFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل في شراء الشارة'**
  String get badgePurchaseFailed;

  /// No description provided for @confirmPurchaseTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الشراء'**
  String get confirmPurchaseTitle;

  /// No description provided for @pointsWillBeDeducted.
  ///
  /// In ar, this message translates to:
  /// **'سيتم خصم {cost} نقطة من رصيدك'**
  String pointsWillBeDeducted(int cost);

  /// No description provided for @badgeRequestSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الشراء للمراجعة'**
  String get badgeRequestSubmitted;

  /// No description provided for @badgeRequestSubmitFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل إرسال طلب الشراء'**
  String get badgeRequestSubmitFailed;

  /// No description provided for @badgeRequestPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get badgeRequestPending;

  /// No description provided for @badgeRequestPendingInfo.
  ///
  /// In ar, this message translates to:
  /// **'طلبك قيد مراجعة الإدارة، وسيتم إعلامك فور اتخاذ القرار.'**
  String get badgeRequestPendingInfo;

  /// No description provided for @badgeRequestRejectedBanner.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلبك السابق وتمت إعادة النقاط إلى رصيدك'**
  String get badgeRequestRejectedBanner;

  /// No description provided for @badgeRequestRejectedReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String badgeRequestRejectedReason(String reason);

  /// No description provided for @badgeRequestNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get badgeRequestNoteLabel;

  /// No description provided for @badgeRequestNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف ملاحظة اختيارية لهذا الطلب'**
  String get badgeRequestNoteHint;

  /// No description provided for @submitRequestBtn.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get submitRequestBtn;

  /// No description provided for @howYouEarnedThisBadge.
  ///
  /// In ar, this message translates to:
  /// **'كيف حصلت على هذه الوسمة'**
  String get howYouEarnedThisBadge;

  /// No description provided for @badgeRevokedOn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإلغاء'**
  String get badgeRevokedOn;

  /// No description provided for @pendingBadgeRequestsSection.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get pendingBadgeRequestsSection;

  /// No description provided for @rejectedBadgeRequestsSection.
  ///
  /// In ar, this message translates to:
  /// **'طلبات مرفوضة'**
  String get rejectedBadgeRequestsSection;

  /// No description provided for @myEarnedBadgesSection.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة المكتسبة'**
  String get myEarnedBadgesSection;

  /// No description provided for @badgeRequestedOn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الطلب'**
  String get badgeRequestedOn;

  /// No description provided for @badgeRequestRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get badgeRequestRejected;

  /// No description provided for @badgeRequestNoReasonGiven.
  ///
  /// In ar, this message translates to:
  /// **'لم تُذكر إدارة المنصة سبباً للرفض.'**
  String get badgeRequestNoReasonGiven;

  /// No description provided for @criteriaActivityType.
  ///
  /// In ar, this message translates to:
  /// **'نوع النشاط'**
  String get criteriaActivityType;

  /// No description provided for @birdColour.
  ///
  /// In ar, this message translates to:
  /// **'لون الحمامة'**
  String get birdColour;

  /// No description provided for @birdColourHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أبيض، رمادي...'**
  String get birdColourHint;

  /// No description provided for @birdPriceField.
  ///
  /// In ar, this message translates to:
  /// **'السعر (ج.م)'**
  String get birdPriceField;

  /// No description provided for @irpaSupport.
  ///
  /// In ar, this message translates to:
  /// **'طلب مساعدة IRPA'**
  String get irpaSupport;

  /// No description provided for @irpaSupportHint.
  ///
  /// In ar, this message translates to:
  /// **'فريق IRPA جاهز لمساعدتك في المزادات، اللوقت، والعضويات.'**
  String get irpaSupportHint;

  /// No description provided for @callAction.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get callAction;

  /// No description provided for @whatsappAction.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get whatsappAction;

  /// No description provided for @contactViaWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'تواصل عبر واتساب'**
  String get contactViaWhatsapp;

  /// No description provided for @sendToTeam.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للفريق'**
  String get sendToTeam;

  /// No description provided for @writeYourQuestion.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك أو مشكلتك...'**
  String get writeYourQuestion;

  /// No description provided for @messageSentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالتك بنجاح'**
  String get messageSentSuccess;

  /// No description provided for @noSupportContact.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رقم تواصل متاح حالياً'**
  String get noSupportContact;

  /// No description provided for @contactUs.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get contactUs;

  /// No description provided for @sortBy.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب حسب'**
  String get sortBy;

  /// No description provided for @sortDefault.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضي'**
  String get sortDefault;

  /// No description provided for @sortMostRecent.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get sortMostRecent;

  /// No description provided for @sortMostBidders.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر مزايدين'**
  String get sortMostBidders;

  /// No description provided for @buyPointsCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ نقاط'**
  String get buyPointsCardTitle;

  /// No description provided for @buyPointsCardSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ نقاطاً إضافية نقداً عبر إثبات دفع'**
  String get buyPointsCardSubtitle;

  /// No description provided for @permissionRequiredTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإذن مطلوب'**
  String get permissionRequiredTitle;

  /// No description provided for @openSettingsBtn.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettingsBtn;

  /// No description provided for @galleryPermissionRationale.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج التطبيق إذن الوصول إلى الصور لاختيار صورة من المعرض.'**
  String get galleryPermissionRationale;

  /// No description provided for @cameraPermissionRationale.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج التطبيق إذن الوصول إلى الكاميرا لالتقاط صورة.'**
  String get cameraPermissionRationale;

  /// No description provided for @microphonePermissionRationale.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج التطبيق إذن الوصول إلى الميكروفون لتسجيل الفيديو.'**
  String get microphonePermissionRationale;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك'**
  String get welcome;

  /// No description provided for @appTagline.
  ///
  /// In ar, this message translates to:
  /// **'منصة مزادات الحمام الزاجل'**
  String get appTagline;

  /// No description provided for @chooseAccountType.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع الحساب للبدء'**
  String get chooseAccountType;

  /// No description provided for @orText.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get orText;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get alreadyHaveAccount;

  /// No description provided for @trustedPlatform.
  ///
  /// In ar, this message translates to:
  /// **'منصة آمنة ومعتمدة'**
  String get trustedPlatform;

  /// No description provided for @termsNotice.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة، أنت توافق على الشروط والأحكام وسياسة الخصوصية'**
  String get termsNotice;

  /// No description provided for @termsLink.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsLink;

  /// No description provided for @privacyLink.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyLink;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get noAccount;

  /// No description provided for @createNewAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get createNewAccount;

  /// No description provided for @cityHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدولة أولاً'**
  String get cityHint;

  /// No description provided for @cityHintActive.
  ///
  /// In ar, this message translates to:
  /// **'أدخل المحافظة / المدينة'**
  String get cityHintActive;

  /// No description provided for @agreeToTerms.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط والأحكام و'**
  String get agreeToTerms;

  /// No description provided for @idPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة الهوية أو البطاقة الشخصية'**
  String get idPhoto;

  /// No description provided for @uploadIdHint.
  ///
  /// In ar, this message translates to:
  /// **'انقر لرفع صورة الهوية'**
  String get uploadIdHint;

  /// No description provided for @companyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشركة / المتجر'**
  String get companyName;

  /// No description provided for @companyNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم العمل التجاري'**
  String get companyNameHint;

  /// No description provided for @businessType.
  ///
  /// In ar, this message translates to:
  /// **'نوع النشاط التجاري'**
  String get businessType;

  /// No description provided for @businessTypeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مستلزمات حمام، أدوية، أعلاف'**
  String get businessTypeHint;

  /// No description provided for @commercialReg.
  ///
  /// In ar, this message translates to:
  /// **'رقم السجل التجاري (اختياري)'**
  String get commercialReg;

  /// No description provided for @commercialRegHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم السجل التجاري'**
  String get commercialRegHint;

  /// No description provided for @taxCardPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة البطاقة الضريبية أو السجل التجاري'**
  String get taxCardPhoto;

  /// No description provided for @uploadDocHint.
  ///
  /// In ar, this message translates to:
  /// **'انقر لرفع الصورة'**
  String get uploadDocHint;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة'**
  String get invalidCredentials;

  /// No description provided for @loginSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدخول بنجاح'**
  String get loginSuccess;

  /// No description provided for @demoAccountsLabel.
  ///
  /// In ar, this message translates to:
  /// **'حسابات تجريبية'**
  String get demoAccountsLabel;

  /// No description provided for @fieldRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequiredError;

  /// No description provided for @invalidEmailError.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صحيح'**
  String get invalidEmailError;

  /// No description provided for @passwordTooShortError.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور يجب أن تكون 8 أحرف على الأقل'**
  String get passwordTooShortError;

  /// No description provided for @passwordAllNumericError.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور لا يمكن أن تكون أرقاماً فقط'**
  String get passwordAllNumericError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get passwordsDoNotMatchError;

  /// No description provided for @passwordSameAsUsernameError.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور لا يمكن أن تطابق اسم المستخدم أو تحتويه'**
  String get passwordSameAsUsernameError;

  /// No description provided for @invalidPhoneError.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صحيح'**
  String get invalidPhoneError;

  /// No description provided for @usernameTooShortError.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم يجب أن يكون 3 أحرف على الأقل'**
  String get usernameTooShortError;

  /// No description provided for @usernameTooLongError.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم لا يتجاوز 150 حرفاً'**
  String get usernameTooLongError;

  /// No description provided for @usernameInvalidCharsError.
  ///
  /// In ar, this message translates to:
  /// **'يُسمح فقط بالحروف والأرقام والرموز: . @ + - _'**
  String get usernameInvalidCharsError;

  /// No description provided for @usernameNoSpacesError.
  ///
  /// In ar, this message translates to:
  /// **'لا يُسمح بوجود مسافات في اسم المستخدم، ويُسمح بالحروف والأرقام والرموز: . @ + - _'**
  String get usernameNoSpacesError;

  /// No description provided for @paymentMethodBankTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل بنكي'**
  String get paymentMethodBankTransfer;

  /// No description provided for @paymentMethodInstapay.
  ///
  /// In ar, this message translates to:
  /// **'إنستاباي'**
  String get paymentMethodInstapay;

  /// No description provided for @paymentMethodCashWallet.
  ///
  /// In ar, this message translates to:
  /// **'محفظة إلكترونية'**
  String get paymentMethodCashWallet;

  /// No description provided for @failurePolicyReopen.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح المزاد لمدة 6 ساعات'**
  String get failurePolicyReopen;

  /// No description provided for @failurePolicySecondBidder.
  ///
  /// In ar, this message translates to:
  /// **'ترسية الطير على المزايد السابق'**
  String get failurePolicySecondBidder;

  /// No description provided for @countryHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر دولتك'**
  String get countryHint;

  /// No description provided for @currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get currency;

  /// No description provided for @currencyHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر عملتك'**
  String get currencyHint;

  /// No description provided for @pedigreeEnterRingNumberError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الحلقة'**
  String get pedigreeEnterRingNumberError;

  /// No description provided for @pedigreeAddPhotoError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة صورة الطائر'**
  String get pedigreeAddPhotoError;

  /// No description provided for @pedigreeSoldFieldsRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'عند اختيار \"مباع\" يجب إدخال ثمن البيع واسم المشترى ورقمه'**
  String get pedigreeSoldFieldsRequiredError;

  /// No description provided for @pedigreeOlrPointNameRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'عند اختيار \"نشط في OLR\" أو \"مفقود في OLR\" يجب إدخال اسم النقطة'**
  String get pedigreeOlrPointNameRequiredError;

  /// No description provided for @pedigreeParentBirthdayInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون تاريخ الميلاد بعد تاريخ ميلاد الأب/الأم المحدد'**
  String get pedigreeParentBirthdayInvalidError;

  /// No description provided for @pedigreeAncestorBirthdayInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون تاريخ الميلاد بعد تاريخ ميلاد كل الأجداد المسجلين في شجرة النسب'**
  String get pedigreeAncestorBirthdayInvalidError;

  /// No description provided for @pedigreeDescendantBirthdayInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعديل تاريخ الميلاد إلى تاريخ لاحق لتاريخ ميلاد أحد الأبناء المسجلين بالفعل'**
  String get pedigreeDescendantBirthdayInvalidError;

  /// No description provided for @pedigreeOwnerNameRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم المالك'**
  String get pedigreeOwnerNameRequiredError;

  /// No description provided for @pedigreeGenderRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار جنس الطائر'**
  String get pedigreeGenderRequiredError;

  /// No description provided for @pedigreeGenderLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجنس *'**
  String get pedigreeGenderLabel;

  /// No description provided for @pedigreeSiblingsButton.
  ///
  /// In ar, this message translates to:
  /// **'الإخوة'**
  String get pedigreeSiblingsButton;

  /// No description provided for @pedigreeOffspringButton.
  ///
  /// In ar, this message translates to:
  /// **'الأبناء'**
  String get pedigreeOffspringButton;

  /// No description provided for @pedigreePhotoUploadFailedError.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع الصورة، حاول مرة أخرى'**
  String get pedigreePhotoUploadFailedError;

  /// No description provided for @pedigreeSaveFailedError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ'**
  String get pedigreeSaveFailedError;

  /// No description provided for @pedigreeEditBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الطائر'**
  String get pedigreeEditBirdTitle;

  /// No description provided for @pedigreeAddBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طائر'**
  String get pedigreeAddBirdTitle;

  /// No description provided for @pedigreeBirdPhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'صورة الطائر'**
  String get pedigreeBirdPhotoLabel;

  /// No description provided for @pedigreeNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get pedigreeNameLabel;

  /// No description provided for @pedigreeNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطائر'**
  String get pedigreeNameHint;

  /// No description provided for @pedigreeRingNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحلقة *'**
  String get pedigreeRingNumberLabel;

  /// No description provided for @pedigreeRingColourLabel.
  ///
  /// In ar, this message translates to:
  /// **'لون الحلقة'**
  String get pedigreeRingColourLabel;

  /// No description provided for @pedigreeStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get pedigreeStatusLabel;

  /// No description provided for @pedigreeSalePriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'ثمن البيع'**
  String get pedigreeSalePriceLabel;

  /// No description provided for @pedigreeApproximatePriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر التقريبي'**
  String get pedigreeApproximatePriceLabel;

  /// No description provided for @pedigreeBuyerNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المشترى'**
  String get pedigreeBuyerNameLabel;

  /// No description provided for @pedigreeBuyerPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم المشترى'**
  String get pedigreeBuyerPhoneLabel;

  /// No description provided for @pedigreeBuyerPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف المشترى'**
  String get pedigreeBuyerPhoneHint;

  /// No description provided for @pedigreePointNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم النقطة'**
  String get pedigreePointNameLabel;

  /// No description provided for @pedigreeOwnerLabel.
  ///
  /// In ar, this message translates to:
  /// **'المالك'**
  String get pedigreeOwnerLabel;

  /// No description provided for @pedigreeOwnerHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المالك'**
  String get pedigreeOwnerHint;

  /// No description provided for @pedigreeBirthdayLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get pedigreeBirthdayLabel;

  /// No description provided for @pedigreeRecordDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التحليق'**
  String get pedigreeRecordDateLabel;

  /// No description provided for @pedigreeColourLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get pedigreeColourLabel;

  /// No description provided for @pedigreeFatherLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأب'**
  String get pedigreeFatherLabel;

  /// No description provided for @pedigreeMotherLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأم'**
  String get pedigreeMotherLabel;

  /// No description provided for @pedigreeParentInheritHint.
  ///
  /// In ar, this message translates to:
  /// **'عند اختيار أب أو أم من طيورك، سيرث الطائر شجرة نسبه تلقائيًا.'**
  String get pedigreeParentInheritHint;

  /// No description provided for @pedigreeAddNewBirdOption.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طائر جديد'**
  String get pedigreeAddNewBirdOption;

  /// No description provided for @pedigreeQuickAddFatherTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة أب جديد'**
  String get pedigreeQuickAddFatherTitle;

  /// No description provided for @pedigreeQuickAddMotherTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة أم جديدة'**
  String get pedigreeQuickAddMotherTitle;

  /// No description provided for @pedigreeSaveChangesButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get pedigreeSaveChangesButton;

  /// No description provided for @pedigreeSaveBirdButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الطائر'**
  String get pedigreeSaveBirdButton;

  /// No description provided for @pedigreeChooseDateHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get pedigreeChooseDateHint;

  /// No description provided for @pedigreeDeleteBirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الطائر'**
  String get pedigreeDeleteBirdTitle;

  /// No description provided for @pedigreeDeleteBirdConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا الطائر؟'**
  String get pedigreeDeleteBirdConfirm;

  /// No description provided for @pedigreeDeleteNodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الطائر وأسلافه'**
  String get pedigreeDeleteNodeTitle;

  /// No description provided for @pedigreeDeleteNodeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف هذا الطائر مع أبيه وأمه وكل سلف يسبقه في هذه الشجرة. لا يمكن التراجع عن هذا الإجراء.'**
  String get pedigreeDeleteNodeConfirm;

  /// No description provided for @pedigreeViewTreeButton.
  ///
  /// In ar, this message translates to:
  /// **'شجرة النسب'**
  String get pedigreeViewTreeButton;

  /// No description provided for @pedigreeMedicationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما تم تقديمه من علاج للطائر '**
  String get pedigreeMedicationsTitle;

  /// No description provided for @pedigreeAddButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get pedigreeAddButton;

  /// No description provided for @pedigreeNoMedicationsMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أدوية مسجلة بعد'**
  String get pedigreeNoMedicationsMessage;

  /// No description provided for @pedigreeDeleteMedicationTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف السجل'**
  String get pedigreeDeleteMedicationTitle;

  /// No description provided for @pedigreeDeleteMedicationConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف سجل العلاج هذا؟'**
  String get pedigreeDeleteMedicationConfirm;

  /// No description provided for @pedigreeAddMedicationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دواء'**
  String get pedigreeAddMedicationTitle;

  /// No description provided for @pedigreeEditMedicationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الدواء'**
  String get pedigreeEditMedicationTitle;

  /// No description provided for @pedigreeTreatmentDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ العلاج'**
  String get pedigreeTreatmentDateLabel;

  /// No description provided for @pedigreeTreatmentTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع العلاج'**
  String get pedigreeTreatmentTypeLabel;

  /// No description provided for @pedigreeTreatmentTypeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مضاد حيوي'**
  String get pedigreeTreatmentTypeHint;

  /// No description provided for @pedigreeDosageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجرعة'**
  String get pedigreeDosageLabel;

  /// No description provided for @pedigreeDosageHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 5 مل مرتين يومياً'**
  String get pedigreeDosageHint;

  /// No description provided for @pedigreeMedicationNotesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get pedigreeMedicationNotesLabel;

  /// No description provided for @pedigreeMedicationSummary.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ: {date}   •   الجرعة: {dosage}'**
  String pedigreeMedicationSummary(String date, String dosage);

  /// No description provided for @pedigreeCertRingNumberRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم حلقة الطائر'**
  String get pedigreeCertRingNumberRequiredError;

  /// No description provided for @pedigreeCertGenericError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، حاول مجدداً'**
  String get pedigreeCertGenericError;

  /// No description provided for @pedigreeCertAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شهادة نسب'**
  String get pedigreeCertAddTitle;

  /// No description provided for @pedigreeCertInfoBanner.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بيانات نسب الطائر لإضافتها إلى سجله'**
  String get pedigreeCertInfoBanner;

  /// No description provided for @pedigreeCertDataSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات النسب'**
  String get pedigreeCertDataSectionTitle;

  /// No description provided for @pedigreeCertRingNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم حلقة الطائر *'**
  String get pedigreeCertRingNumberLabel;

  /// No description provided for @pedigreeCertRingNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الدبلة'**
  String get pedigreeCertRingNumberHint;

  /// No description provided for @pedigreeCertDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف النسب'**
  String get pedigreeCertDescriptionLabel;

  /// No description provided for @pedigreeCertDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل وصفاً للنسب (اختياري)'**
  String get pedigreeCertDescriptionHint;

  /// No description provided for @pedigreeCertSavingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ...'**
  String get pedigreeCertSavingLabel;

  /// No description provided for @pedigreeCertSaveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ شهادة النسب'**
  String get pedigreeCertSaveButton;

  /// No description provided for @almalwmatAlasasya.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الأساسية'**
  String get almalwmatAlasasya;

  /// No description provided for @mthalSbyd.
  ///
  /// In ar, this message translates to:
  /// **'مثال: سبيد'**
  String get mthalSbyd;

  /// No description provided for @mtlwb.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb;

  /// No description provided for @mthal.
  ///
  /// In ar, this message translates to:
  /// **'مثال: EG-2024-123456'**
  String get mthal;

  /// No description provided for @mtlwb2.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb2;

  /// No description provided for @mthalAbyd.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أبيض'**
  String get mthalAbyd;

  /// No description provided for @mtlwb3.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb3;

  /// No description provided for @mthalHwmr.
  ///
  /// In ar, this message translates to:
  /// **'مثال: هومر'**
  String get mthalHwmr;

  /// No description provided for @mtlwb4.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb4;

  /// No description provided for @mwasfatIdafyaAnAltayr.
  ///
  /// In ar, this message translates to:
  /// **'مواصفات إضافية عن الطائر...'**
  String get mwasfatIdafyaAnAltayr;

  /// No description provided for @racingType5.
  ///
  /// In ar, this message translates to:
  /// **'بيانات السباق'**
  String get racingType5;

  /// No description provided for @altsnyfAkhtyary.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف (اختياري)'**
  String get altsnyfAkhtyary;

  /// No description provided for @previous2.
  ///
  /// In ar, this message translates to:
  /// **'سجل السباقات السابقة (اختياري)'**
  String get previous2;

  /// No description provided for @swrAltayrMtlwbSwrAla.
  ///
  /// In ar, this message translates to:
  /// **'صور الطائر (الأولى إلزامية، و3 صور إضافية اختيارية)'**
  String swrAltayrMtlwbSwrAla(Object _minImages);

  /// No description provided for @lmYtmMnhIthnAlwswl.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم منح إذن الوصول إلى الصور'**
  String get lmYtmMnhIthnAlwswl;

  /// No description provided for @fydywAlzajlMtlwb.
  ///
  /// In ar, this message translates to:
  /// **'فيديو الزاجل (اختياري)'**
  String get fydywAlzajlMtlwb;

  /// No description provided for @iaadaTswyrAlfydyw.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تصوير الفيديو'**
  String get iaadaTswyrAlfydyw;

  /// No description provided for @tswyrFydywAlzajl.
  ///
  /// In ar, this message translates to:
  /// **'تصوير فيديو الزاجل'**
  String get tswyrFydywAlzajl;

  /// No description provided for @yrjaIdkhalAlwsf.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الوصف'**
  String get yrjaIdkhalAlwsf;

  /// No description provided for @no30.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع صورة الغلاف'**
  String get no30;

  /// No description provided for @no31.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد وقتي البدء والانتهاء'**
  String get no31;

  /// No description provided for @no32.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون وقت الانتهاء بعد وقت البدء'**
  String get no32;

  /// No description provided for @minimumBid4.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الحد الأدنى للزيادة'**
  String get minimumBid4;

  /// No description provided for @add5.
  ///
  /// In ar, this message translates to:
  /// **'يجب إضافة طائرين على الأقل'**
  String get add5;

  /// No description provided for @multipleType2.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى لعدد الطيور في المزاد المتعدد هو {_maxBirds}'**
  String multipleType2(Object _maxBirds);

  /// No description provided for @no33.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إضافة نفس رقم الحلقة أكثر من مرة في نفس المزاد'**
  String get no33;

  /// No description provided for @yrjaIdkhalAsaarShyhaLjmya.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال أسعار صحيحة لجميع الطيور'**
  String get yrjaIdkhalAsaarShyhaLjmya;

  /// No description provided for @almhlaYjbAnTkwnByn.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn;

  /// No description provided for @yrjaAkhtyarMdaSdadAlarbwn.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار مدة سداد العربون'**
  String get yrjaAkhtyarMdaSdadAlarbwn;

  /// No description provided for @yrjaThdydAlijraAndAdm.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد الإجراء عند عدم دفع العربون'**
  String get yrjaThdydAlijraAndAdm;

  /// No description provided for @add6.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة طريقة دفع واحدة على الأقل'**
  String get add6;

  /// No description provided for @fshlRfaSwrTayr.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع صور طائر \"{name}\"، يرجى المحاولة مجدداً'**
  String fshlRfaSwrTayr(Object name);

  /// No description provided for @multipleType3.
  ///
  /// In ar, this message translates to:
  /// **'مزاد متعدد'**
  String get multipleType3;

  /// No description provided for @auction13.
  ///
  /// In ar, this message translates to:
  /// **'معلومات المزاد'**
  String get auction13;

  /// No description provided for @no34.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no34;

  /// No description provided for @no35.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no35;

  /// No description provided for @altwqyt.
  ///
  /// In ar, this message translates to:
  /// **'التوقيت'**
  String get altwqyt;

  /// No description provided for @wqtAlbd.
  ///
  /// In ar, this message translates to:
  /// **'وقت البدء'**
  String get wqtAlbd;

  /// No description provided for @akhtrWqtAlbd.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت البدء'**
  String get akhtrWqtAlbd;

  /// No description provided for @no36.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتهاء'**
  String get no36;

  /// No description provided for @no37.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت الانتهاء'**
  String get no37;

  /// No description provided for @iadadatAlmzayda.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المزايدة'**
  String get iadadatAlmzayda;

  /// No description provided for @minimumBid5.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للزيادة'**
  String get minimumBid5;

  /// No description provided for @yrjaIdkhalQymaShyha.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال قيمة صحيحة'**
  String get yrjaIdkhalQymaShyha;

  /// No description provided for @alwswmAkhtyary.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم (اختياري)'**
  String get alwswmAkhtyary;

  /// No description provided for @mthalNadrMmyz.
  ///
  /// In ar, this message translates to:
  /// **'مثال: نادر، مميز'**
  String get mthalNadrMmyz;

  /// No description provided for @tayr.
  ///
  /// In ar, this message translates to:
  /// **'طائر {value}'**
  String tayr(Object value);

  /// No description provided for @no38.
  ///
  /// In ar, this message translates to:
  /// **'السعر الابتدائي'**
  String get no38;

  /// No description provided for @altmdydAltlqayy.
  ///
  /// In ar, this message translates to:
  /// **'التمديد التلقائي'**
  String get altmdydAltlqayy;

  /// No description provided for @no39.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء'**
  String get no39;

  /// No description provided for @mdaAltmdydBaldqayq.
  ///
  /// In ar, this message translates to:
  /// **'مدة التمديد (بالدقائق)'**
  String get mdaAltmdydBaldqayq;

  /// No description provided for @almhlaYjbAnTkwnByn2.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn2;

  /// No description provided for @shrwtAldfa.
  ///
  /// In ar, this message translates to:
  /// **'شروط الدفع'**
  String get shrwtAldfa;

  /// No description provided for @auction14.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مشروط'**
  String get auction14;

  /// No description provided for @auction15.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل شروط دفع خاصة للمزاد'**
  String get auction15;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…'**
  String get ok;

  /// No description provided for @yrjaIdkhalAlwsf2.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الوصف'**
  String get yrjaIdkhalAlwsf2;

  /// No description provided for @no40.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع صورة الغلاف'**
  String get no40;

  /// No description provided for @no41.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون وقت الانتهاء بعد وقت البدء'**
  String get no41;

  /// No description provided for @minimumBid6.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الحد الأدنى للزيادة'**
  String get minimumBid6;

  /// No description provided for @no42.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال السعر الابتدائي للزوج'**
  String get no42;

  /// No description provided for @almhlaYjbAnTkwnByn3.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn3;

  /// No description provided for @yrjaAkhtyarMdaSdadAlarbwn2.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار مدة سداد العربون'**
  String get yrjaAkhtyarMdaSdadAlarbwn2;

  /// No description provided for @yrjaThdydAlijraAndAdm2.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد الإجراء عند عدم دفع العربون'**
  String get yrjaThdydAlijraAndAdm2;

  /// No description provided for @add8.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة طريقة دفع واحدة على الأقل'**
  String get add8;

  /// No description provided for @add10.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة الطائر الأول'**
  String get add10;

  /// No description provided for @add11.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة الطائر الثاني'**
  String get add11;

  /// No description provided for @no43.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن اختيار نفس الطائر (نفس رقم الحلقة) مرتين'**
  String get no43;

  /// No description provided for @fshlRfaSwrAltayrAlawl.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع صور الطائر الأول، يرجى المحاولة مجدداً'**
  String get fshlRfaSwrAltayrAlawl;

  /// No description provided for @fshlRfaSwrAltayrAlthany.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع صور الطائر الثاني، يرجى المحاولة مجدداً'**
  String get fshlRfaSwrAltayrAlthany;

  /// No description provided for @altayrAlawl.
  ///
  /// In ar, this message translates to:
  /// **'الطائر الأول'**
  String get altayrAlawl;

  /// No description provided for @altayrAlthany.
  ///
  /// In ar, this message translates to:
  /// **'الطائر الثاني'**
  String get altayrAlthany;

  /// No description provided for @auction17.
  ///
  /// In ar, this message translates to:
  /// **'معلومات المزاد'**
  String get auction17;

  /// No description provided for @no44.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no44;

  /// No description provided for @no45.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no45;

  /// No description provided for @altwqyt2.
  ///
  /// In ar, this message translates to:
  /// **'التوقيت'**
  String get altwqyt2;

  /// No description provided for @wqtAlbd2.
  ///
  /// In ar, this message translates to:
  /// **'وقت البدء'**
  String get wqtAlbd2;

  /// No description provided for @akhtrWqtAlbd2.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت البدء'**
  String get akhtrWqtAlbd2;

  /// No description provided for @no46.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتهاء'**
  String get no46;

  /// No description provided for @no47.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت الانتهاء'**
  String get no47;

  /// No description provided for @iadadatAlmzayda2.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المزايدة'**
  String get iadadatAlmzayda2;

  /// No description provided for @minimumBid7.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للزيادة'**
  String get minimumBid7;

  /// No description provided for @yrjaIdkhalQymaShyha2.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال قيمة صحيحة'**
  String get yrjaIdkhalQymaShyha2;

  /// No description provided for @alwswmAkhtyary2.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم (اختياري)'**
  String get alwswmAkhtyary2;

  /// No description provided for @mthalNadrMmyz2.
  ///
  /// In ar, this message translates to:
  /// **'مثال: نادر، مميز'**
  String get mthalNadrMmyz2;

  /// No description provided for @no48.
  ///
  /// In ar, this message translates to:
  /// **'السعر الابتدائي للزوج'**
  String get no48;

  /// No description provided for @altmdydAltlqayy2.
  ///
  /// In ar, this message translates to:
  /// **'التمديد التلقائي'**
  String get altmdydAltlqayy2;

  /// No description provided for @no49.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء'**
  String get no49;

  /// No description provided for @mdaAltmdydBaldqayq2.
  ///
  /// In ar, this message translates to:
  /// **'مدة التمديد (بالدقائق)'**
  String get mdaAltmdydBaldqayq2;

  /// No description provided for @almhlaYjbAnTkwnByn4.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn4;

  /// No description provided for @shrwtAldfa2.
  ///
  /// In ar, this message translates to:
  /// **'شروط الدفع'**
  String get shrwtAldfa2;

  /// No description provided for @auction18.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مشروط'**
  String get auction18;

  /// No description provided for @auction19.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل شروط دفع خاصة للمزاد'**
  String get auction19;

  /// No description provided for @ok2.
  ///
  /// In ar, this message translates to:
  /// **'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…'**
  String get ok2;

  /// No description provided for @pairType5.
  ///
  /// In ar, this message translates to:
  /// **'مزاد الزوج'**
  String get pairType5;

  /// No description provided for @altayrAlawl2.
  ///
  /// In ar, this message translates to:
  /// **'الطائر الأول'**
  String get altayrAlawl2;

  /// No description provided for @altayrAlthany2.
  ///
  /// In ar, this message translates to:
  /// **'الطائر الثاني'**
  String get altayrAlthany2;

  /// No description provided for @alasaar.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get alasaar;

  /// No description provided for @yrjaIdkhalAlwsf3.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الوصف'**
  String get yrjaIdkhalAlwsf3;

  /// No description provided for @no50.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع صورة الغلاف'**
  String get no50;

  /// No description provided for @no51.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد وقتي البدء والانتهاء'**
  String get no51;

  /// No description provided for @no52.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون وقت الانتهاء بعد وقت البدء'**
  String get no52;

  /// No description provided for @minimumBid8.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الحد الأدنى للزيادة'**
  String get minimumBid8;

  /// No description provided for @add12.
  ///
  /// In ar, this message translates to:
  /// **'يجب إضافة طائرين على الأقل لمزاد السباق'**
  String get add12;

  /// No description provided for @no53.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إضافة نفس رقم الحلقة أكثر من مرة في نفس المزاد'**
  String get no53;

  /// No description provided for @yrjaIdkhalAsaarShyhaLjmya2.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال أسعار صحيحة لجميع الطيور'**
  String get yrjaIdkhalAsaarShyhaLjmya2;

  /// No description provided for @almhlaYjbAnTkwnByn5.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn5;

  /// No description provided for @yrjaAkhtyarMdaSdadAlarbwn3.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار مدة سداد العربون'**
  String get yrjaAkhtyarMdaSdadAlarbwn3;

  /// No description provided for @yrjaThdydAlijraAndAdm3.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد الإجراء عند عدم دفع العربون'**
  String get yrjaThdydAlijraAndAdm3;

  /// No description provided for @add13.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة طريقة دفع واحدة على الأقل'**
  String get add13;

  /// No description provided for @fshlRfaSwrTayr2.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع صور طائر \"{name}\"، يرجى المحاولة مجدداً'**
  String fshlRfaSwrTayr2(Object name);

  /// No description provided for @racingType6.
  ///
  /// In ar, this message translates to:
  /// **'مزاد سباق (One Loft Race)'**
  String get racingType6;

  /// No description provided for @racingType7.
  ///
  /// In ar, this message translates to:
  /// **'طيور السباق'**
  String get racingType7;

  /// No description provided for @auction21.
  ///
  /// In ar, this message translates to:
  /// **'معلومات المزاد'**
  String get auction21;

  /// No description provided for @no54.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no54;

  /// No description provided for @no55.
  ///
  /// In ar, this message translates to:
  /// **'صورة الغلاف'**
  String get no55;

  /// No description provided for @altwqyt3.
  ///
  /// In ar, this message translates to:
  /// **'التوقيت'**
  String get altwqyt3;

  /// No description provided for @wqtAlbd3.
  ///
  /// In ar, this message translates to:
  /// **'وقت البدء'**
  String get wqtAlbd3;

  /// No description provided for @akhtrWqtAlbd3.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت البدء'**
  String get akhtrWqtAlbd3;

  /// No description provided for @no56.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتهاء'**
  String get no56;

  /// No description provided for @no57.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت الانتهاء'**
  String get no57;

  /// No description provided for @iadadatAlmzayda3.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المزايدة'**
  String get iadadatAlmzayda3;

  /// No description provided for @minimumBid9.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للزيادة'**
  String get minimumBid9;

  /// No description provided for @yrjaIdkhalQymaShyha3.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال قيمة صحيحة'**
  String get yrjaIdkhalQymaShyha3;

  /// No description provided for @alwswmAkhtyary3.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم (اختياري)'**
  String get alwswmAkhtyary3;

  /// No description provided for @racingType8.
  ///
  /// In ar, this message translates to:
  /// **'مثال: سباق، بطولة'**
  String get racingType8;

  /// No description provided for @tayr2.
  ///
  /// In ar, this message translates to:
  /// **'طائر {value}'**
  String tayr2(Object value);

  /// No description provided for @no58.
  ///
  /// In ar, this message translates to:
  /// **'السعر الابتدائي'**
  String get no58;

  /// No description provided for @altmdydAltlqayy3.
  ///
  /// In ar, this message translates to:
  /// **'التمديد التلقائي'**
  String get altmdydAltlqayy3;

  /// No description provided for @no59.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء'**
  String get no59;

  /// No description provided for @mdaAltmdydBaldqayq3.
  ///
  /// In ar, this message translates to:
  /// **'مدة التمديد (بالدقائق)'**
  String get mdaAltmdydBaldqayq3;

  /// No description provided for @almhlaYjbAnTkwnByn6.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn6;

  /// No description provided for @shrwtAldfa3.
  ///
  /// In ar, this message translates to:
  /// **'شروط الدفع'**
  String get shrwtAldfa3;

  /// No description provided for @auction22.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مشروط'**
  String get auction22;

  /// No description provided for @auction23.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل شروط دفع خاصة للمزاد'**
  String get auction23;

  /// No description provided for @ok3.
  ///
  /// In ar, this message translates to:
  /// **'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…'**
  String get ok3;

  /// No description provided for @singleType2.
  ///
  /// In ar, this message translates to:
  /// **'مزاد فردي'**
  String get singleType2;

  /// No description provided for @altayr.
  ///
  /// In ar, this message translates to:
  /// **'الطائر'**
  String get altayr;

  /// No description provided for @altayr2.
  ///
  /// In ar, this message translates to:
  /// **'الطائر'**
  String get altayr2;

  /// No description provided for @no60.
  ///
  /// In ar, this message translates to:
  /// **'سعر الابتداء'**
  String get no60;

  /// No description provided for @no61.
  ///
  /// In ar, this message translates to:
  /// **'سعر الابتداء *'**
  String get no61;

  /// No description provided for @yrjaIdkhalQymaShyha4.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال قيمة صحيحة'**
  String get yrjaIdkhalQymaShyha4;

  /// No description provided for @altwqyt4.
  ///
  /// In ar, this message translates to:
  /// **'التوقيت'**
  String get altwqyt4;

  /// No description provided for @wqtAlbdaya.
  ///
  /// In ar, this message translates to:
  /// **'وقت البداية'**
  String get wqtAlbdaya;

  /// No description provided for @akhtrWqtAlbdaya.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت البداية'**
  String get akhtrWqtAlbdaya;

  /// No description provided for @wqtAlnhaya.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية'**
  String get wqtAlnhaya;

  /// No description provided for @akhtrWqtAlnhaya.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت النهاية'**
  String get akhtrWqtAlnhaya;

  /// No description provided for @iadadatAlmzayda4.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المزايدة'**
  String get iadadatAlmzayda4;

  /// No description provided for @yrjaIdkhalQymaShyha5.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال قيمة صحيحة'**
  String get yrjaIdkhalQymaShyha5;

  /// No description provided for @alwswmAkhtyary4.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم (اختياري)'**
  String get alwswmAkhtyary4;

  /// No description provided for @mthalNadrSrya.
  ///
  /// In ar, this message translates to:
  /// **'مثال: نادر، سريع'**
  String get mthalNadrSrya;

  /// No description provided for @altmdydAltlqayy4.
  ///
  /// In ar, this message translates to:
  /// **'التمديد التلقائي'**
  String get altmdydAltlqayy4;

  /// No description provided for @auction25.
  ///
  /// In ar, this message translates to:
  /// **'تمديد المزاد عند وجود مزايدة في اللحظات الأخيرة'**
  String get auction25;

  /// No description provided for @mdaAltmdydBaldqayq4.
  ///
  /// In ar, this message translates to:
  /// **'مدة التمديد بالدقائق'**
  String get mdaAltmdydBaldqayq4;

  /// No description provided for @almhlaYjbAnTkwnByn7.
  ///
  /// In ar, this message translates to:
  /// **'المهلة يجب أن تكون بين 3 و 5 دقائق'**
  String get almhlaYjbAnTkwnByn7;

  /// No description provided for @auction26.
  ///
  /// In ar, this message translates to:
  /// **'شروط المزاد'**
  String get auction26;

  /// No description provided for @auction27.
  ///
  /// In ar, this message translates to:
  /// **'مزاد مشروط بعربون'**
  String get auction27;

  /// No description provided for @no62.
  ///
  /// In ar, this message translates to:
  /// **'الفائز يدفع عربوناً خلال 60 دقيقة ثم يسدد الباقي خلال المدة المختارة'**
  String get no62;

  /// No description provided for @ok4.
  ///
  /// In ar, this message translates to:
  /// **'العميل يجب أن يدفع هذا العربون ويحصل على موافقتك قبل أن يتمكن من المزايدة على هذ…'**
  String get ok4;

  /// No description provided for @now4.
  ///
  /// In ar, this message translates to:
  /// **'فزت بالمزاد — ادفع العربون الآن'**
  String get now4;

  /// No description provided for @altyrMhjwzLkAkmlAlsdad.
  ///
  /// In ar, this message translates to:
  /// **'الطير محجوز لك — أكمل السداد'**
  String get altyrMhjwzLkAkmlAlsdad;

  /// No description provided for @auction29.
  ///
  /// In ar, this message translates to:
  /// **'فزت بالمزاد — أكمل الشراء'**
  String get auction29;

  /// No description provided for @auction30.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إنهاء المزاد فوراً وترسية جميع الطيور ({length}) على أعلى مز…'**
  String auction30(int length);

  /// No description provided for @auction31.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إنهاء المزاد فوراً وترسيته على أعلى مزايد. إذا لم توجد مزايدات سيُعتبر الطي…'**
  String get auction31;

  /// No description provided for @no63.
  ///
  /// In ar, this message translates to:
  /// **'عند الفوز: ادفع عربون {percent}% خلال 60 دقيقة، ثم الباقي خلال {days} يوم'**
  String no63(Object percent, Object days);

  /// No description provided for @no64.
  ///
  /// In ar, this message translates to:
  /// **'عند الفوز: ادفع العربون خلال 60 دقيقة، ثم الباقي خلال المدة التي حددها البائع'**
  String get no64;

  /// No description provided for @mzaydaAadya.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة عادية'**
  String get mzaydaAadya;

  /// No description provided for @no65.
  ///
  /// In ar, this message translates to:
  /// **'سداد كامل القيمة خلال 48 ساعة عند الفوز'**
  String get no65;

  /// No description provided for @mzaydaMshrwtaBarbwn.
  ///
  /// In ar, this message translates to:
  /// **'مزايدة مشروطة بعربون'**
  String get mzaydaMshrwtaBarbwn;

  /// No description provided for @no66.
  ///
  /// In ar, this message translates to:
  /// **'ساعة عند الفوز) أو مزايدة مشروطة بعربون (سداد عربون خلال 60 دقيقة'**
  String get no66;

  /// No description provided for @no67.
  ///
  /// In ar, this message translates to:
  /// **'لحجز الطير، ثم الباقي خلال المدة الآتية).'**
  String get no67;

  /// No description provided for @singleType3.
  ///
  /// In ar, this message translates to:
  /// **'مزاد فردي'**
  String get singleType3;

  /// No description provided for @tayrWahdAlsarYbdaMn.
  ///
  /// In ar, this message translates to:
  /// **'طائر واحد — السعر يبدأ من تسعيرتك ويرتفع بالمزايدات'**
  String get tayrWahdAlsarYbdaMn;

  /// No description provided for @multipleType4.
  ///
  /// In ar, this message translates to:
  /// **'مزاد متعدد'**
  String get multipleType4;

  /// No description provided for @multipleType5.
  ///
  /// In ar, this message translates to:
  /// **'طيور متعددة في مزاد واحد — كل طائر له سعر ومزايدات مستقلة'**
  String get multipleType5;

  /// No description provided for @pairType6.
  ///
  /// In ar, this message translates to:
  /// **'مزاد الزوج'**
  String get pairType6;

  /// No description provided for @tayranBsarWahdMshtrkThkran.
  ///
  /// In ar, this message translates to:
  /// **'طائران بسعر واحد مشترك — ذكران أو أنثيان أو مختلطان'**
  String get tayranBsarWahdMshtrkThkran;

  /// No description provided for @racingType9.
  ///
  /// In ar, this message translates to:
  /// **'مزاد سباق (One Loft Race)'**
  String get racingType9;

  /// No description provided for @view.
  ///
  /// In ar, this message translates to:
  /// **'عدة طيور سباق — مزايدة مستقلة لكل طائر، مع عرض نتائج وتصنيف السباقات السابقة'**
  String get view;

  /// No description provided for @auction32.
  ///
  /// In ar, this message translates to:
  /// **'نتيجة المزاد'**
  String get auction32;

  /// No description provided for @active4.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا الفوز نشطاً'**
  String get active4;

  /// No description provided for @anthtMhlaSdadAlmblghAlmtbqy.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة سداد المبلغ المتبقي وتم خصم العربون بالكامل لصالح البائع.'**
  String get anthtMhlaSdadAlmblghAlmtbqy;

  /// No description provided for @cancel3.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الفوز أو ترسية المزاد على مزايد آخر. راجع الإشعارات لمزيد من التفاصيل.'**
  String get cancel3;

  /// No description provided for @alarbwnQydAlmrajaa.
  ///
  /// In ar, this message translates to:
  /// **'العربون قيد المراجعة'**
  String get alarbwnQydAlmrajaa;

  /// No description provided for @tmRfdIthbatAlarbwn.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض إثبات العربون'**
  String get tmRfdIthbatAlarbwn;

  /// No description provided for @submit2.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {rejectionReason} يمكنك إعادة الإرسال قبل انتهاء المهلة.'**
  String submit2(Object rejectionReason);

  /// No description provided for @submit3.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إعادة إرسال إثبات صحيح قبل انتهاء المهلة.'**
  String get submit3;

  /// No description provided for @altyrMhjwzBasmk.
  ///
  /// In ar, this message translates to:
  /// **'الطير محجوز باسمك 🎉'**
  String get altyrMhjwzBasmk;

  /// No description provided for @tmQbwlAlarbwnWqflAltyr.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول العربون وقفل الطير من أي مزايدة أخرى. أكمل سداد المبلغ المتبقي قبل انتها…'**
  String get tmQbwlAlarbwnWqflAltyr;

  /// No description provided for @view2.
  ///
  /// In ar, this message translates to:
  /// **'عرض تفاصيل طلب الدفع'**
  String get view2;

  /// No description provided for @sdadAlmblghAlmtbqy.
  ///
  /// In ar, this message translates to:
  /// **'سداد المبلغ المتبقي'**
  String get sdadAlmblghAlmtbqy;

  /// No description provided for @tmItmamAlshra.
  ///
  /// In ar, this message translates to:
  /// **'تم إتمام الشراء 🎉'**
  String get tmItmamAlshra;

  /// No description provided for @tmAatmadAldfaWnqlMlkya.
  ///
  /// In ar, this message translates to:
  /// **'تم اعتماد الدفع ونقل ملكية الطير إليك. مبروك!'**
  String get tmAatmadAldfaWnqlMlkya;

  /// No description provided for @view3.
  ///
  /// In ar, this message translates to:
  /// **'عرض تفاصيل طلب الدفع'**
  String get view3;

  /// No description provided for @submit4.
  ///
  /// In ar, this message translates to:
  /// **'دفع المبلغ كاملاً وإرسال الإثبات'**
  String get submit4;

  /// No description provided for @notAvailable3.
  ///
  /// In ar, this message translates to:
  /// **'حالة غير متاحة'**
  String get notAvailable3;

  /// No description provided for @no68.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن عرض حالة هذا العنصر حالياً. حاول التحديث.'**
  String get no68;

  /// No description provided for @mzaydtkAlfayza.
  ///
  /// In ar, this message translates to:
  /// **'مزايدتك الفائزة:'**
  String get mzaydtkAlfayza;

  /// No description provided for @auction33.
  ///
  /// In ar, this message translates to:
  /// **'مدة السداد ونسبة العربون ثابتتان — حددهما البائع عند إنشاء المزاد.'**
  String get auction33;

  /// No description provided for @nsbaAlarbwnTatmdAlaAlmda.
  ///
  /// In ar, this message translates to:
  /// **'نسبة العربون تعتمد على المدة التي تختارها — المدد يحددها البائع مسبقاً.'**
  String get nsbaAlarbwnTatmdAlaAlmda;

  /// No description provided for @no69.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لاختيار صورة أو ملف الإثبات'**
  String get no69;

  /// No description provided for @mzaydtkAlfayza2.
  ///
  /// In ar, this message translates to:
  /// **'مزايدتك الفائزة'**
  String get mzaydtkAlfayza2;

  /// No description provided for @almblghAlmtbqy.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المتبقي'**
  String get almblghAlmtbqy;

  /// No description provided for @almblghAlmtlwb.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المطلوب:'**
  String get almblghAlmtlwb;

  /// No description provided for @no70.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get no70;

  /// No description provided for @auction34.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي الفائزة'**
  String get auction34;

  /// No description provided for @auction35.
  ///
  /// In ar, this message translates to:
  /// **'مزاداتي الفائزة'**
  String get auction35;

  /// No description provided for @bantzarAlarbwnDqyqa.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار العربون — 60 دقيقة'**
  String get bantzarAlarbwnDqyqa;

  /// No description provided for @mhjwzBantzarSdadAlmtbqy.
  ///
  /// In ar, this message translates to:
  /// **'محجوز — بانتظار سداد المتبقي'**
  String get mhjwzBantzarSdadAlmtbqy;

  /// No description provided for @mktmlTmNqlAlmlkya.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل — تم نقل الملكية'**
  String get mktmlTmNqlAlmlkya;

  /// No description provided for @bantzarMrajaaAldfa.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار مراجعة الدفع'**
  String get bantzarMrajaaAldfa;

  /// No description provided for @bantzarAldfaAlkaml.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الدفع الكامل'**
  String get bantzarAldfaAlkaml;

  /// No description provided for @shrwtAlbaya.
  ///
  /// In ar, this message translates to:
  /// **'شروط البائع'**
  String get shrwtAlbaya;

  /// No description provided for @edit4.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الشرط'**
  String get edit4;

  /// No description provided for @add15.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شرط جديد'**
  String get add15;

  /// No description provided for @alanwan.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get alanwan;

  /// No description provided for @mtlwb5.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb5;

  /// No description provided for @mthalSyasaAlirjaa.
  ///
  /// In ar, this message translates to:
  /// **'مثال: سياسة الإرجاع'**
  String get mthalSyasaAlirjaa;

  /// No description provided for @mtlwb6.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb6;

  /// No description provided for @aktbTfasylAlshrtHna.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تفاصيل الشرط هنا...'**
  String get aktbTfasylAlshrtHna;

  /// No description provided for @add16.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الشرط'**
  String get add16;

  /// No description provided for @rqmAlaybanAwAlhsab.
  ///
  /// In ar, this message translates to:
  /// **'رقم الآيبان أو الحساب'**
  String get rqmAlaybanAwAlhsab;

  /// No description provided for @instaBay.
  ///
  /// In ar, this message translates to:
  /// **'إنستا باي'**
  String get instaBay;

  /// No description provided for @save6.
  ///
  /// In ar, this message translates to:
  /// **'محفظة نقدية'**
  String get save6;

  /// No description provided for @save7.
  ///
  /// In ar, this message translates to:
  /// **'رقم المحفظة'**
  String get save7;

  /// No description provided for @mwadSdadAlwdyaa.
  ///
  /// In ar, this message translates to:
  /// **'موعد سداد الوديعة'**
  String get mwadSdadAlwdyaa;

  /// No description provided for @no71.
  ///
  /// In ar, this message translates to:
  /// **'اختر موعد الاستحقاق'**
  String get no71;

  /// No description provided for @mdaSdadAlarbwn.
  ///
  /// In ar, this message translates to:
  /// **'مدة سداد العربون'**
  String get mdaSdadAlarbwn;

  /// No description provided for @no72.
  ///
  /// In ar, this message translates to:
  /// **'في حال عدم دفع الفائز للعربون خلال 60 دقيقة'**
  String get no72;

  /// No description provided for @auction36.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح المزاد لمدة قصيرة (6 ساعات)'**
  String get auction36;

  /// No description provided for @previous3.
  ///
  /// In ar, this message translates to:
  /// **'ترسية الطير على المزايد السابق (بنفس سعره)'**
  String get previous3;

  /// No description provided for @fwdafwn.
  ///
  /// In ar, this message translates to:
  /// **'فودافون'**
  String get fwdafwn;

  /// No description provided for @no73.
  ///
  /// In ar, this message translates to:
  /// **'اتصالات'**
  String get no73;

  /// No description provided for @awrnj.
  ///
  /// In ar, this message translates to:
  /// **'أورنج'**
  String get awrnj;

  /// No description provided for @sbbAlrfdAkhtyary2.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض (اختياري)'**
  String get sbbAlrfdAkhtyary2;

  /// No description provided for @bantzarMrajatk.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار مراجعتك'**
  String get bantzarMrajatk;

  /// No description provided for @matmdAltyrMhjwzLlfayz.
  ///
  /// In ar, this message translates to:
  /// **'معتمد — الطير محجوز للفائز'**
  String get matmdAltyrMhjwzLlfayz;

  /// No description provided for @mrfwd2.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get mrfwd2;

  /// No description provided for @km2.
  ///
  /// In ar, this message translates to:
  /// **'{value} · {distanceKm} كم'**
  String km2(Object value, Object distanceKm);

  /// No description provided for @racingType10.
  ///
  /// In ar, this message translates to:
  /// **'اسم السباق/المحطة'**
  String get racingType10;

  /// No description provided for @mtlwb7.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get mtlwb7;

  /// No description provided for @racingType11.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ السباق'**
  String get racingType11;

  /// No description provided for @almsafaKmAkhtyary.
  ///
  /// In ar, this message translates to:
  /// **'المسافة (كم) - اختياري'**
  String get almsafaKmAkhtyary;

  /// No description provided for @altrtybAlmrkz.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب/المركز'**
  String get altrtybAlmrkz;

  /// No description provided for @enterValidNumber3.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا أكبر من صفر'**
  String get enterValidNumber3;

  /// No description provided for @tlbTwkyl.
  ///
  /// In ar, this message translates to:
  /// **'طلب توكيل'**
  String get tlbTwkyl;

  /// No description provided for @shrwtAltwkyl.
  ///
  /// In ar, this message translates to:
  /// **'شروط التوكيل'**
  String get shrwtAltwkyl;

  /// No description provided for @btqdymHthaAltlbAqrBan.
  ///
  /// In ar, this message translates to:
  /// **'بتقديم هذا الطلب، أقر بأن جميع البيانات والمستندات المقدمة صحيحة'**
  String get btqdymHthaAltlbAqrBan;

  /// No description provided for @cancel4.
  ///
  /// In ar, this message translates to:
  /// **'وكاملة، وأتفهم أن أي معلومات مضللة قد تؤدي إلى رفض الطلب أو إلغاء'**
  String get cancel4;

  /// No description provided for @no74.
  ///
  /// In ar, this message translates to:
  /// **'التوكيل لاحقاً. أوافق على التقيد بسياسات وأنظمة منصة PP'**
  String get no74;

  /// No description provided for @no75.
  ///
  /// In ar, this message translates to:
  /// **'الخاصة بالوكلاء، وأتحمل المسؤولية الكاملة عن الأنشطة التي تجري'**
  String get no75;

  /// No description provided for @basmyFyAlmhafzaAlmkhssa.
  ///
  /// In ar, this message translates to:
  /// **'باسمي في المحافظة المخصصة.'**
  String get basmyFyAlmhafzaAlmkhssa;

  /// No description provided for @akhtyarMlf.
  ///
  /// In ar, this message translates to:
  /// **'اختيار ملف'**
  String get akhtyarMlf;

  /// No description provided for @alswraAlshkhsya.
  ///
  /// In ar, this message translates to:
  /// **'الصورة الشخصية'**
  String get alswraAlshkhsya;

  /// No description provided for @asmAlwkyl.
  ///
  /// In ar, this message translates to:
  /// **'اسم الوكيل'**
  String get asmAlwkyl;

  /// No description provided for @rqmWatsab.
  ///
  /// In ar, this message translates to:
  /// **'رقم واتساب'**
  String get rqmWatsab;

  /// No description provided for @asmAlnadyAltabaLh.
  ///
  /// In ar, this message translates to:
  /// **'اسم النادي التابع له'**
  String get asmAlnadyAltabaLh;

  /// No description provided for @mthalJmayaAlabtalAlmhtrfynBasywt.
  ///
  /// In ar, this message translates to:
  /// **'مثال: جمعية الأبطال المحترفين بأسيوط'**
  String get mthalJmayaAlabtalAlmhtrfynBasywt;

  /// No description provided for @nbthaTaryfya.
  ///
  /// In ar, this message translates to:
  /// **'نبذة تعريفية'**
  String get nbthaTaryfya;

  /// No description provided for @aktbNbthaMkhtsraAnKhbrtk.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نبذة مختصرة عن خبرتك وسبب تقديمك لهذا الطلب...'**
  String get aktbNbthaMkhtsraAnKhbrtk;

  /// No description provided for @aljnsyaAldwla.
  ///
  /// In ar, this message translates to:
  /// **'الجنسية / الدولة'**
  String get aljnsyaAldwla;

  /// No description provided for @almhafza.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get almhafza;

  /// No description provided for @no76.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محافظات متاحة'**
  String get no76;

  /// No description provided for @akhtrAlmhafza.
  ///
  /// In ar, this message translates to:
  /// **'اختر المحافظة'**
  String get akhtrAlmhafza;

  /// No description provided for @yrjaAkhtyarAlmhafza.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار المحافظة'**
  String get yrjaAkhtyarAlmhafza;

  /// No description provided for @hsabBnky.
  ///
  /// In ar, this message translates to:
  /// **'حساب بنكي'**
  String get hsabBnky;

  /// No description provided for @nfthAlmkhzwn.
  ///
  /// In ar, this message translates to:
  /// **'نفذ المخزون'**
  String get nfthAlmkhzwn;

  /// No description provided for @now6.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الآن'**
  String get now6;

  /// No description provided for @nfthAlmkhzwn2.
  ///
  /// In ar, this message translates to:
  /// **'نفذ المخزون'**
  String get nfthAlmkhzwn2;

  /// No description provided for @errorOccurred9.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء الطلب'**
  String get errorOccurred9;

  /// No description provided for @qtaa2.
  ///
  /// In ar, this message translates to:
  /// **'/ قطعة'**
  String get qtaa2;

  /// No description provided for @no77.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get no77;

  /// No description provided for @no78.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للإدارة (اختياري)'**
  String get no78;

  /// No description provided for @alsaaat.
  ///
  /// In ar, this message translates to:
  /// **'الساعات'**
  String get alsaaat;

  /// No description provided for @no79.
  ///
  /// In ar, this message translates to:
  /// **'الوكلاء'**
  String get no79;

  /// No description provided for @klAlmarkat.
  ///
  /// In ar, this message translates to:
  /// **'كل الماركات'**
  String get klAlmarkat;

  /// No description provided for @alsaaatAlilktrwnya.
  ///
  /// In ar, this message translates to:
  /// **'الساعات الإلكترونية'**
  String get alsaaatAlilktrwnya;

  /// No description provided for @search5.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ساعة...'**
  String get search5;

  /// No description provided for @view4.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {total} ساعة'**
  String view4(int shown, int total);

  /// No description provided for @no80.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ساعات متاحة حالياً'**
  String get no80;

  /// No description provided for @no81.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ساعات مطابقة'**
  String get no81;

  /// No description provided for @klAldwl.
  ///
  /// In ar, this message translates to:
  /// **'كل الدول'**
  String get klAldwl;

  /// No description provided for @view5.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {total} غرفة'**
  String view5(int shown, int total);

  /// No description provided for @pointsLabel2.
  ///
  /// In ar, this message translates to:
  /// **'ربح نقاط'**
  String get pointsLabel2;

  /// No description provided for @pointsLabel3.
  ///
  /// In ar, this message translates to:
  /// **'صرف نقاط'**
  String get pointsLabel3;

  /// No description provided for @no82.
  ///
  /// In ar, this message translates to:
  /// **'انتهاء صلاحية'**
  String get no82;

  /// No description provided for @tsjylHsab.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حساب'**
  String get tsjylHsab;

  /// No description provided for @auction37.
  ///
  /// In ar, this message translates to:
  /// **'إتمام مزاد'**
  String get auction37;

  /// No description provided for @mkafaaQymaAltlb.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة قيمة الطلب'**
  String get mkafaaQymaAltlb;

  /// No description provided for @mkafaaItmamAltlb.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة إتمام الطلب'**
  String get mkafaaItmamAltlb;

  /// No description provided for @auction38.
  ///
  /// In ar, this message translates to:
  /// **'نشر مزاد'**
  String get auction38;

  /// No description provided for @rating2.
  ///
  /// In ar, this message translates to:
  /// **'تقييم مستلم'**
  String get rating2;

  /// No description provided for @qbwlIhala.
  ///
  /// In ar, this message translates to:
  /// **'قبول إحالة'**
  String get qbwlIhala;

  /// No description provided for @awlMzaydaMktmla.
  ///
  /// In ar, this message translates to:
  /// **'أول مزايدة مكتملة'**
  String get awlMzaydaMktmla;

  /// No description provided for @fayzBalmwsm.
  ///
  /// In ar, this message translates to:
  /// **'فائز بالموسم'**
  String get fayzBalmwsm;

  /// No description provided for @thwylKashbak.
  ///
  /// In ar, this message translates to:
  /// **'تحويل كاشباك'**
  String get thwylKashbak;

  /// No description provided for @shraShara.
  ///
  /// In ar, this message translates to:
  /// **'شراء شارة'**
  String get shraShara;

  /// No description provided for @edit5.
  ///
  /// In ar, this message translates to:
  /// **'تعديل إداري'**
  String get edit5;

  /// No description provided for @notSpecified2.
  ///
  /// In ar, this message translates to:
  /// **'مصدر غير محدد'**
  String get notSpecified2;

  /// No description provided for @nqta.
  ///
  /// In ar, this message translates to:
  /// **'نقطة'**
  String get nqta;

  /// No description provided for @mkafaaTrhybyaBadTsjylAlhsab.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة ترحيبية بعد تسجيل الحساب.'**
  String get mkafaaTrhybyaBadTsjylAlhsab;

  /// No description provided for @pointsLabel4.
  ///
  /// In ar, this message translates to:
  /// **'نقاط فزت بها من عجلة الحظ.'**
  String get pointsLabel4;

  /// No description provided for @auction39.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة مرتبطة بإتمام عملية مزاد.'**
  String get auction39;

  /// No description provided for @mkafaaMhswbaBnaAlaQyma.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة محسوبة بناء على قيمة الطلب.'**
  String get mkafaaMhswbaBnaAlaQyma;

  /// No description provided for @mkafaaIdafyaBsbbItmamAltlb.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة إضافية بسبب إتمام الطلب.'**
  String get mkafaaIdafyaBsbbItmamAltlb;

  /// No description provided for @pointsLabel5.
  ///
  /// In ar, this message translates to:
  /// **'نقاط تمت إضافتها بسبب نشر مزاد.'**
  String get pointsLabel5;

  /// No description provided for @pointsLabel6.
  ///
  /// In ar, this message translates to:
  /// **'نقاط بسبب تقييم مرتبط بحسابك.'**
  String get pointsLabel6;

  /// No description provided for @mkafaaBsbbQbwlIhalaAw.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة بسبب قبول إحالة أو دعوة.'**
  String get mkafaaBsbbQbwlIhalaAw;

  /// No description provided for @mkafaaAwlMzaydaMktmla.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة أول مزايدة مكتملة.'**
  String get mkafaaAwlMzaydaMktmla;

  /// No description provided for @mkafaaMrtbtaBntyjaAwFwz.
  ///
  /// In ar, this message translates to:
  /// **'مكافأة مرتبطة بنتيجة أو فوز في موسم.'**
  String get mkafaaMrtbtaBntyjaAwFwz;

  /// No description provided for @pointsLabel7.
  ///
  /// In ar, this message translates to:
  /// **'تحويل من رصيد الكاشباك إلى نقاط.'**
  String get pointsLabel7;

  /// No description provided for @pointsLabel8.
  ///
  /// In ar, this message translates to:
  /// **'خصم نقاط لشراء شارة.'**
  String get pointsLabel8;

  /// No description provided for @edit6.
  ///
  /// In ar, this message translates to:
  /// **'تعديل تم إجراؤه من الإدارة.'**
  String get edit6;

  /// No description provided for @save8.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل هذه الحركة في محفظة النقاط.'**
  String get save8;

  /// No description provided for @add17.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة {points} نقطة إلى رصيدك. السبب: {value}. بعد هذه العملي…'**
  String add17(Object points, Object value);

  /// No description provided for @tmKhsmNqtaMnRsydk.
  ///
  /// In ar, this message translates to:
  /// **'تم خصم {points} نقطة من رصيدك. السبب: {value}. بعد هذه العملية أص…'**
  String tmKhsmNqtaMnRsydk(Object points, Object value);

  /// No description provided for @tghyrRsydkBqymaNqtaAlsbb.
  ///
  /// In ar, this message translates to:
  /// **'تغير رصيدك بقيمة {points} نقطة. السبب: {value}. الرصيد بعد العملي…'**
  String tghyrRsydkBqymaNqtaAlsbb(Object points, Object value);

  /// No description provided for @pointsLabel9.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل حركة النقاط'**
  String get pointsLabel9;

  /// No description provided for @mathaYanyHtha.
  ///
  /// In ar, this message translates to:
  /// **'ماذا يعني هذا؟'**
  String get mathaYanyHtha;

  /// No description provided for @tfasylAlamlya.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العملية'**
  String get tfasylAlamlya;

  /// No description provided for @alsbb.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get alsbb;

  /// No description provided for @nwaAlhrka.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحركة'**
  String get nwaAlhrka;

  /// No description provided for @pointsLabel10.
  ///
  /// In ar, this message translates to:
  /// **'عدد النقاط'**
  String get pointsLabel10;

  /// No description provided for @alrsydBadAlamlya.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد العملية'**
  String get alrsydBadAlamlya;

  /// No description provided for @almsdr.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get almsdr;

  /// No description provided for @shrhAlmsdr.
  ///
  /// In ar, this message translates to:
  /// **'شرح المصدر'**
  String get shrhAlmsdr;

  /// No description provided for @kwdAlmsdr.
  ///
  /// In ar, this message translates to:
  /// **'كود المصدر'**
  String get kwdAlmsdr;

  /// No description provided for @rqmAlmsdr.
  ///
  /// In ar, this message translates to:
  /// **'رقم المصدر'**
  String get rqmAlmsdr;

  /// No description provided for @rqmAlamlya.
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية'**
  String get rqmAlamlya;

  /// No description provided for @rqmAlmlf.
  ///
  /// In ar, this message translates to:
  /// **'رقم الملف'**
  String get rqmAlmlf;

  /// No description provided for @altarykhWalwqt.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ والوقت'**
  String get altarykhWalwqt;

  /// No description provided for @view6.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {length} مزاد'**
  String view6(Object shown, int length);

  /// No description provided for @no83.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات مطابقة'**
  String get no83;

  /// No description provided for @view7.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع المزادات ({length})'**
  String view7(int length);

  /// No description provided for @no84.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو المنشأ...'**
  String get no84;

  /// No description provided for @view8.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {length} مزاد'**
  String view8(Object shown, int length);

  /// No description provided for @no85.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات مطابقة'**
  String get no85;

  /// No description provided for @klAldwl2.
  ///
  /// In ar, this message translates to:
  /// **'كل الدول'**
  String get klAldwl2;

  /// No description provided for @no86.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الدولة...'**
  String get no86;

  /// No description provided for @view9.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {length} مربي'**
  String view9(Object shown, int length);

  /// No description provided for @no87.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مربيون مطابقون'**
  String get no87;

  /// No description provided for @search6.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالعنوان أو الوصف أو رقم الحلقة...'**
  String get search6;

  /// No description provided for @view10.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {length} مزاد قادم'**
  String view10(Object shown, int length);

  /// No description provided for @no88.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات قادمة مطابقة'**
  String get no88;

  /// No description provided for @view11.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع المزادات ({length})'**
  String view11(int length);

  /// No description provided for @search7.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المزادات...'**
  String get search7;

  /// No description provided for @no89.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مزادات مطابقة'**
  String get no89;

  /// No description provided for @search8.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في منتجاتك...'**
  String get search8;

  /// No description provided for @no90.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات بعد'**
  String get no90;

  /// No description provided for @no91.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات مطابقة'**
  String get no91;

  /// No description provided for @search9.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الطائر أو رقم الدبلة...'**
  String get search9;

  /// No description provided for @view12.
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {total} طائر'**
  String view12(int shown, int total);

  /// No description provided for @no92.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور في المتجر'**
  String get no92;

  /// No description provided for @no93.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور مطابقة'**
  String get no93;

  /// No description provided for @view13.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع الطيور ({length})'**
  String view13(int length);

  /// No description provided for @qymaAlfwzAlkamla.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الفوز الكاملة'**
  String get qymaAlfwzAlkamla;

  /// No description provided for @alarbwnAlmdfwaYwm.
  ///
  /// In ar, this message translates to:
  /// **'العربون المدفوع ({depositTierDays} يوم)'**
  String alarbwnAlmdfwaYwm(Object depositTierDays);

  /// No description provided for @alarbwnAlmdfwa2.
  ///
  /// In ar, this message translates to:
  /// **'العربون المدفوع'**
  String get alarbwnAlmdfwa2;

  /// No description provided for @tarykhDfaAlarbwn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ دفع العربون'**
  String get tarykhDfaAlarbwn;

  /// No description provided for @almtbqyHthaAltlb.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي (هذا الطلب)'**
  String get almtbqyHthaAltlb;

  /// No description provided for @alajyal.
  ///
  /// In ar, this message translates to:
  /// **'الأجيال'**
  String get alajyal;

  /// No description provided for @no94.
  ///
  /// In ar, this message translates to:
  /// **'الأسلاف'**
  String get no94;

  /// No description provided for @altayr3.
  ///
  /// In ar, this message translates to:
  /// **'الطائر'**
  String get altayr3;

  /// No description provided for @tathrtAlqraa.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت القراءة'**
  String get tathrtAlqraa;

  /// No description provided for @save9.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الشجرة'**
  String get save9;

  /// No description provided for @edit7.
  ///
  /// In ar, this message translates to:
  /// **'تعديل شجرة النسب'**
  String get edit7;

  /// No description provided for @add18.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شجرة النسب'**
  String get add18;

  /// No description provided for @altayrAlaslyRqmAldblaMtlwb.
  ///
  /// In ar, this message translates to:
  /// **'الطائر الأصلي — رقم الدبلة مطلوب'**
  String get altayrAlaslyRqmAldblaMtlwb;

  /// No description provided for @save10.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الشجرة'**
  String get save10;

  /// No description provided for @altayrFqt.
  ///
  /// In ar, this message translates to:
  /// **'الطائر فقط'**
  String get altayrFqt;

  /// No description provided for @hta.
  ///
  /// In ar, this message translates to:
  /// **'حتى {value}'**
  String hta(Object value);

  /// No description provided for @shhadaNsb2.
  ///
  /// In ar, this message translates to:
  /// **'شهادة نسب {exportKey}'**
  String shhadaNsb2(Object exportKey);

  /// No description provided for @fshlTsdyrAlswra.
  ///
  /// In ar, this message translates to:
  /// **'فشل تصدير الصورة'**
  String get fshlTsdyrAlswra;

  /// No description provided for @fshlTsdyrMlf.
  ///
  /// In ar, this message translates to:
  /// **'فشل تصدير ملف PDF'**
  String get fshlTsdyrMlf;

  /// No description provided for @pedigreeImageSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الصورة في معرض الصور'**
  String get pedigreeImageSaved;

  /// No description provided for @pedigreeImageSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الصورة في المعرض، تحقق من إذن الوصول للصور'**
  String get pedigreeImageSaveFailed;

  /// No description provided for @pedigreePdfSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ ملف PDF في الموقع الذي اخترته'**
  String get pedigreePdfSaved;

  /// No description provided for @pedigreeExportImageTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصدير صورة شهادة النسب'**
  String get pedigreeExportImageTitle;

  /// No description provided for @pedigreeExportPdfTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصدير ملف PDF لشهادة النسب'**
  String get pedigreeExportPdfTitle;

  /// No description provided for @pedigreeExportFileNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الملف'**
  String get pedigreeExportFileNameLabel;

  /// No description provided for @pedigreeExportFileNameRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم الملف'**
  String get pedigreeExportFileNameRequiredError;

  /// No description provided for @pedigreeExportShareHint.
  ///
  /// In ar, this message translates to:
  /// **'بعد حفظ الاسم، اختر الحفظ في الملفات أو إنستغرام أو فيسبوك أو واتساب أو أي تطبيق آخر متوافق.'**
  String get pedigreeExportShareHint;

  /// No description provided for @pedigreeChooseTemplateTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر قالب الشهادة'**
  String get pedigreeChooseTemplateTitle;

  /// No description provided for @pedigreeChooseTemplateHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أيقونة العين لمعاينة شكل الشهادة، ثم اضغط \"اضغط للاختيار\" لاختيار القالب'**
  String get pedigreeChooseTemplateHint;

  /// No description provided for @pedigreeTemplatesMaxGenerationsNotice.
  ///
  /// In ar, this message translates to:
  /// **'جميع القوالب تدعم حتى 7 أجيال'**
  String get pedigreeTemplatesMaxGenerationsNotice;

  /// No description provided for @pedigreeTemplateDetailed.
  ///
  /// In ar, this message translates to:
  /// **'التفصيلي'**
  String get pedigreeTemplateDetailed;

  /// No description provided for @pedigreeTemplateDetailedDescription.
  ///
  /// In ar, this message translates to:
  /// **'صورة الطائر وبيانات التواصل الكاملة للمالك مع شجرة أجيال قابلة لتغيير الألوان'**
  String get pedigreeTemplateDetailedDescription;

  /// No description provided for @pedigreeTemplateClassicFrame.
  ///
  /// In ar, this message translates to:
  /// **'الإطار الكلاسيكي'**
  String get pedigreeTemplateClassicFrame;

  /// No description provided for @pedigreeTemplateClassicFrameDescription.
  ///
  /// In ar, this message translates to:
  /// **'إطار ذهبي مع بطاقات مظللة مرتبطة بخطوط النسب'**
  String get pedigreeTemplateClassicFrameDescription;

  /// No description provided for @pedigreeTemplateModernBadge.
  ///
  /// In ar, this message translates to:
  /// **'الشارة الحديثة'**
  String get pedigreeTemplateModernBadge;

  /// No description provided for @pedigreeTemplateModernBadgeDescription.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة دائرية الحواف بصورة مستديرة وشعار الحظيرة'**
  String get pedigreeTemplateModernBadgeDescription;

  /// No description provided for @pedigreeTemplateMaroonLedger.
  ///
  /// In ar, this message translates to:
  /// **'السجل الكستنائي'**
  String get pedigreeTemplateMaroonLedger;

  /// No description provided for @pedigreeTemplateMaroonLedgerDescription.
  ///
  /// In ar, this message translates to:
  /// **'سجل بحدود كستنائية مع تسميات ذكر/أنثى'**
  String get pedigreeTemplateMaroonLedgerDescription;

  /// No description provided for @pedigreeTemplateOriginLedger.
  ///
  /// In ar, this message translates to:
  /// **'سجل المنشأ'**
  String get pedigreeTemplateOriginLedger;

  /// No description provided for @pedigreeTemplateOriginLedgerDescription.
  ///
  /// In ar, this message translates to:
  /// **'سجل بسيط مع عنوان فرعي لمنشأ الحظيرة'**
  String get pedigreeTemplateOriginLedgerDescription;

  /// No description provided for @akhtrMrbaaWahdaAlaAlaql.
  ///
  /// In ar, this message translates to:
  /// **'اختر مربعاً واحداً على الأقل وحدد موضعه'**
  String get akhtrMrbaaWahdaAlaAlaql;

  /// No description provided for @yjbThdydAhdAlmrbaatBaatbarh.
  ///
  /// In ar, this message translates to:
  /// **'يجب تحديد أحد المربعات باعتباره الطائر نفسه'**
  String get yjbThdydAhdAlmrbaatBaatbarh;

  /// No description provided for @no95.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن اختيار نفس الموضع لأكثر من مربع'**
  String get no95;

  /// No description provided for @adkhlRqmAlhlqaLklMrba.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الحلقة لكل مربع محدد'**
  String get adkhlRqmAlhlqaLklMrba;

  /// No description provided for @mrajaaAlshjraAlkamla.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الشجرة الكاملة'**
  String get mrajaaAlshjraAlkamla;

  /// No description provided for @almwdaFyAlshjra.
  ///
  /// In ar, this message translates to:
  /// **'الموضع في الشجرة'**
  String get almwdaFyAlshjra;

  /// No description provided for @rqmAlhlqa.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحلقة *'**
  String get rqmAlhlqa;

  /// No description provided for @no96.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (اختياري)'**
  String get no96;

  /// No description provided for @lmYtmRfaShhadaNsb.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم رفع شهادة نسب لهذا الطائر بعد'**
  String get lmYtmRfaShhadaNsb;

  /// No description provided for @no97.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شهادات نسب لهذا الطائر بعد'**
  String get no97;

  /// No description provided for @auction40.
  ///
  /// In ar, this message translates to:
  /// **'من تفاصيل المزاد'**
  String get auction40;

  /// No description provided for @view14.
  ///
  /// In ar, this message translates to:
  /// **'افتح تفاصيل أي مزاد واضغط على زر \"عرض شهادة النسب\"'**
  String get view14;

  /// No description provided for @mnBtaqaAltayr.
  ///
  /// In ar, this message translates to:
  /// **'من بطاقة الطائر'**
  String get mnBtaqaAltayr;

  /// No description provided for @afthBtaqaAltayrWadghtAla.
  ///
  /// In ar, this message translates to:
  /// **'افتح بطاقة الطائر واضغط على زر \"شهادة النسب\"'**
  String get afthBtaqaAltayrWadghtAla;

  /// No description provided for @altywrAlmwthqa.
  ///
  /// In ar, this message translates to:
  /// **'الطيور الموثّقة'**
  String get altywrAlmwthqa;

  /// No description provided for @shhadatAlnsbAlmwthqaTzhrBshara.
  ///
  /// In ar, this message translates to:
  /// **'شهادات النسب الموثّقة تظهر بشارة خضراء على بطاقة الطائر'**
  String get shhadatAlnsbAlmwthqaTzhrBshara;

  /// No description provided for @save11.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ التعديلات'**
  String get save11;

  /// No description provided for @mthal2.
  ///
  /// In ar, this message translates to:
  /// **'مثال: EG 3603-2022'**
  String get mthal2;

  /// No description provided for @asmAltayrAkhtyary.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطائر (اختياري)'**
  String get asmAltayrAkhtyary;

  /// No description provided for @asmAlmalkAkhtyary.
  ///
  /// In ar, this message translates to:
  /// **'اسم المالك (اختياري)'**
  String get asmAlmalkAkhtyary;

  /// No description provided for @no98.
  ///
  /// In ar, this message translates to:
  /// **'نوع السلالة (اختياري)'**
  String get no98;

  /// No description provided for @racingType12.
  ///
  /// In ar, this message translates to:
  /// **'نتائج السباق'**
  String get racingType12;

  /// No description provided for @mthal3.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 30th 200km 1602p'**
  String get mthal3;

  /// No description provided for @akhtrMnTywrk.
  ///
  /// In ar, this message translates to:
  /// **'اختر من طيورك'**
  String get akhtrMnTywrk;

  /// No description provided for @no99.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم الحلقة أو الاسم'**
  String get no99;

  /// No description provided for @no100.
  ///
  /// In ar, this message translates to:
  /// **'الاتحاد'**
  String get no100;

  /// No description provided for @alsna.
  ///
  /// In ar, this message translates to:
  /// **'السنة'**
  String get alsna;

  /// No description provided for @alrqm.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get alrqm;

  /// No description provided for @search10.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن الدولة'**
  String get search10;

  /// No description provided for @submit5.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب شراء النقاط، بانتظار مراجعة الإدارة'**
  String get submit5;

  /// No description provided for @adkhlMdyntk.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مدينتك'**
  String get adkhlMdyntk;

  /// No description provided for @alrqmAlqwmy.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي'**
  String get alrqmAlqwmy;

  /// No description provided for @adkhlAlrqmAlqwmy.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرقم القومي'**
  String get adkhlAlrqmAlqwmy;

  /// No description provided for @alanwan2.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get alanwan2;

  /// No description provided for @adkhlAnwank.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوانك'**
  String get adkhlAnwank;

  /// No description provided for @tnzylKswra.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل كصورة'**
  String get tnzylKswra;

  /// No description provided for @exportAsPdf.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل PDF'**
  String get exportAsPdf;

  /// No description provided for @chooseExportFormat.
  ///
  /// In ar, this message translates to:
  /// **'اختر صيغة التنزيل'**
  String get chooseExportFormat;

  /// No description provided for @saveSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ بنجاح'**
  String get saveSuccess;

  /// No description provided for @saveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الحفظ'**
  String get saveFailed;

  /// No description provided for @saveCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء عملية الحفظ'**
  String get saveCancelled;

  /// No description provided for @selectResults.
  ///
  /// In ar, this message translates to:
  /// **'تحديد'**
  String get selectResults;

  /// No description provided for @cancelSelection.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التحديد'**
  String get cancelSelection;

  /// No description provided for @downloadSelectedCount.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المحدد ({count})'**
  String downloadSelectedCount(int count);

  /// No description provided for @selectAllResults.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get selectAllResults;

  /// No description provided for @nqlAlmlkya.
  ///
  /// In ar, this message translates to:
  /// **'نقل الملكية'**
  String get nqlAlmlkya;

  /// No description provided for @nqlAlmlkya2.
  ///
  /// In ar, this message translates to:
  /// **'نقل الملكية'**
  String get nqlAlmlkya2;

  /// No description provided for @search11.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم البائع أو رقم الهاتف'**
  String get search11;

  /// No description provided for @no101.
  ///
  /// In ar, this message translates to:
  /// **'أضف ملاحظة للنقل...'**
  String get no101;

  /// No description provided for @tfasylAlnql.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل النقل #{id}'**
  String tfasylAlnql(Object id);

  /// No description provided for @malkAsly.
  ///
  /// In ar, this message translates to:
  /// **'مالك أصلي'**
  String get malkAsly;

  /// No description provided for @rqmAlnql.
  ///
  /// In ar, this message translates to:
  /// **'رقم النقل'**
  String get rqmAlnql;

  /// No description provided for @nwaAlnql.
  ///
  /// In ar, this message translates to:
  /// **'نوع النقل'**
  String get nwaAlnql;

  /// No description provided for @rqmAlasl.
  ///
  /// In ar, this message translates to:
  /// **'رقم الأصل'**
  String get rqmAlasl;

  /// No description provided for @auction41.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطير (مزاد)'**
  String get auction41;

  /// No description provided for @hatfAlmrsl.
  ///
  /// In ar, this message translates to:
  /// **'هاتف المرسل'**
  String get hatfAlmrsl;

  /// No description provided for @hatfAlmstlm.
  ///
  /// In ar, this message translates to:
  /// **'هاتف المستلم'**
  String get hatfAlmstlm;

  /// No description provided for @tarykhAlnql.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النقل'**
  String get tarykhAlnql;

  /// No description provided for @sjlMlkya.
  ///
  /// In ar, this message translates to:
  /// **'سجل ملكية: {assetTitle}'**
  String sjlMlkya(Object assetTitle);

  /// No description provided for @sjlNqlAlmlkya.
  ///
  /// In ar, this message translates to:
  /// **'سجل نقل الملكية'**
  String get sjlNqlAlmlkya;

  /// No description provided for @malkAsly2.
  ///
  /// In ar, this message translates to:
  /// **'مالك أصلي'**
  String get malkAsly2;

  /// No description provided for @egpigeonsPigeons.
  ///
  /// In ar, this message translates to:
  /// **'{buyerRole} 1 — EG Pigeons'**
  String egpigeonsPigeons(Object buyerRole);

  /// No description provided for @gulfWings.
  ///
  /// In ar, this message translates to:
  /// **'{buyerRole} 2 — Gulf Wings'**
  String gulfWings(Object buyerRole);

  /// No description provided for @dohaPigeons.
  ///
  /// In ar, this message translates to:
  /// **'{buyerRole} 5 — Doha Pigeons'**
  String dohaPigeons(Object buyerRole);

  /// No description provided for @egpigeonsPigeons2.
  ///
  /// In ar, this message translates to:
  /// **'{sellerRole} 1 — EG Pigeons'**
  String egpigeonsPigeons2(Object sellerRole);

  /// No description provided for @gulfWings2.
  ///
  /// In ar, this message translates to:
  /// **'{sellerRole} 2 — Gulf Wings'**
  String gulfWings2(Object sellerRole);

  /// No description provided for @dohaPigeons2.
  ///
  /// In ar, this message translates to:
  /// **'{sellerRole} 5 — Doha Pigeons'**
  String dohaPigeons2(Object sellerRole);

  /// No description provided for @exampleMailCom.
  ///
  /// In ar, this message translates to:
  /// **'example@mail.com'**
  String get exampleMailCom;

  /// No description provided for @depositReviewSummary.
  ///
  /// In ar, this message translates to:
  /// **'الفائز: {winner} • المدة: {days} يوم • العربون: {amount}'**
  String depositReviewSummary(Object winner, Object days, Object amount);

  /// No description provided for @agentConsentText.
  ///
  /// In ar, this message translates to:
  /// **'بتقديم هذا الطلب، أقر بأن جميع البيانات والمستندات المقدمة صحيحة وكاملة، وأتفهم أن أي معلومات مضللة قد تؤدي إلى رفض الطلب أو إلغاء التوكيل لاحقاً. أوافق على التقيد بسياسات وأنظمة منصة PP الخاصة بالوكلاء، وأتحمل المسؤولية الكاملة عن الأنشطة التي تجري باسمي في المحافظة المخصصة.'**
  String get agentConsentText;

  /// No description provided for @conditionalAuctionExplanation.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أي دفعة أثناء المزايدة. في المزاد المشروط يمكنك الاختيار بين مزايدة عادية (سداد كامل خلال 48 ساعة بعد الفوز) أو مزايدة مشروطة بعربون (سداد العربون خلال 60 دقيقة بعد الفوز لحجز الطير، ثم الباقي خلال المدة التي حددها البائع).'**
  String get conditionalAuctionExplanation;

  /// No description provided for @auctionNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'مزاد رقم {id}'**
  String auctionNumberLabel(Object id);

  /// No description provided for @depositProofPendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات دفع العربون ({amount} — سداد خلال {days} يوم). بانتظار موافقة البائع.'**
  String depositProofPendingApproval(Object amount, Object days);

  /// No description provided for @deadlineExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت المهلة'**
  String get deadlineExpired;

  /// No description provided for @durationDaysHours.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم و {hours} ساعة'**
  String durationDaysHours(int days, int hours);

  /// No description provided for @distanceInKm.
  ///
  /// In ar, this message translates to:
  /// **'{distance} كم'**
  String distanceInKm(Object distance);

  /// No description provided for @migratedText001.
  ///
  /// In ar, this message translates to:
  /// **'يجب تصوير فيديو الزاجل'**
  String get migratedText001;

  /// No description provided for @migratedText002.
  ///
  /// In ar, this message translates to:
  /// **'اختر التصنيف'**
  String get migratedText002;

  /// No description provided for @migratedText003.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سجل سباق سابق'**
  String get migratedText003;

  /// No description provided for @migratedText004.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صور'**
  String get migratedText004;

  /// No description provided for @migratedText005.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تفعيل الإذن من إعدادات التطبيق للمتابعة'**
  String get migratedText005;

  /// No description provided for @migratedText006.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي طيور بعد'**
  String get migratedText006;

  /// No description provided for @migratedText007.
  ///
  /// In ar, this message translates to:
  /// **'أضف طائر'**
  String get migratedText007;

  /// No description provided for @migratedText008.
  ///
  /// In ar, this message translates to:
  /// **'عند الفوز بالمزاد العادي، يجب على الفائز سداد قيمة الطير كاملة خلال 48 ساعة.'**
  String get migratedText008;

  /// No description provided for @migratedText010.
  ///
  /// In ar, this message translates to:
  /// **'أضف الطائر الأول للزوج'**
  String get migratedText010;

  /// No description provided for @migratedText011.
  ///
  /// In ar, this message translates to:
  /// **'أضف الطائر الأول'**
  String get migratedText011;

  /// No description provided for @migratedText012.
  ///
  /// In ar, this message translates to:
  /// **'أضف الطائر الثاني للزوج'**
  String get migratedText012;

  /// No description provided for @migratedText013.
  ///
  /// In ar, this message translates to:
  /// **'أضف الطائر الثاني'**
  String get migratedText013;

  /// No description provided for @migratedText014.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أي طيور سباق بعد'**
  String get migratedText014;

  /// No description provided for @migratedText015.
  ///
  /// In ar, this message translates to:
  /// **'مزاد السباق يتطلب طائرين على الأقل'**
  String get migratedText015;

  /// No description provided for @migratedText016.
  ///
  /// In ar, this message translates to:
  /// **'أضف طائر سباق'**
  String get migratedText016;

  /// No description provided for @migratedText017.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سجل سباقات رسمي لهذا الطائر'**
  String get migratedText017;

  /// No description provided for @migratedText018.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إضافة الطائر أولاً'**
  String get migratedText018;

  /// No description provided for @migratedText019.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال سعر ابتداء صحيح'**
  String get migratedText019;

  /// No description provided for @migratedText020.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد وقت البداية والنهاية'**
  String get migratedText020;

  /// No description provided for @migratedText021.
  ///
  /// In ar, this message translates to:
  /// **'وقت البداية يجب أن يكون في المستقبل'**
  String get migratedText021;

  /// No description provided for @auctionStartHourInPastError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن اختيار الساعة الحالية أو وقت سابق لبدء المزاد، يرجى اختيار وقت بعد ساعة على الأقل'**
  String get auctionStartHourInPastError;

  /// No description provided for @migratedText022.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية يجب أن يكون بعد وقت البداية'**
  String get migratedText022;

  /// No description provided for @migratedText023.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع الصور، يرجى المحاولة مجدداً'**
  String get migratedText023;

  /// No description provided for @migratedText024.
  ///
  /// In ar, this message translates to:
  /// **'تم إنهاء المزاد وترسية النتائج'**
  String get migratedText024;

  /// No description provided for @migratedText025.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء المزاد الآن'**
  String get migratedText025;

  /// No description provided for @migratedText026.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إنهاء المزاد فوراً وترسيته على أعلى مزايد. إذا لم توجد مزايدات سيُعتبر الطير غير مباع. هل أنت متأكد؟'**
  String get migratedText026;

  /// No description provided for @migratedText027.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء المزاد'**
  String get migratedText027;

  /// No description provided for @migratedText028.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع المزايدة'**
  String get migratedText028;

  /// No description provided for @migratedText029.
  ///
  /// In ar, this message translates to:
  /// **'سجل السباقات كما ذكره البائع'**
  String get migratedText029;

  /// No description provided for @migratedText030.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع المزاد'**
  String get migratedText030;

  /// No description provided for @migratedText031.
  ///
  /// In ar, this message translates to:
  /// **'حدد نوع المزاد الذي تريد إنشاءه'**
  String get migratedText031;

  /// No description provided for @migratedText032.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات العربون — بانتظار مراجعة البائع'**
  String get migratedText032;

  /// No description provided for @migratedText033.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول العربون وقفل الطير من أي مزايدة أخرى. أكمل سداد المبلغ المتبقي قبل انتهاء المدة.'**
  String get migratedText033;

  /// No description provided for @migratedText034.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي لدفع العربون'**
  String get migratedText034;

  /// No description provided for @migratedText035.
  ///
  /// In ar, this message translates to:
  /// **'عدم دفع العربون خلال المهلة يؤدي إلى إلغاء الفوز والحظر من المزايدة'**
  String get migratedText035;

  /// No description provided for @migratedText036.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي لإتمام الدفع'**
  String get migratedText036;

  /// No description provided for @migratedText037.
  ///
  /// In ar, this message translates to:
  /// **'1. مدة سداد المبلغ المتبقي'**
  String get migratedText037;

  /// No description provided for @migratedText038.
  ///
  /// In ar, this message translates to:
  /// **'2. ادفع عبر إحدى طرق الدفع'**
  String get migratedText038;

  /// No description provided for @migratedText039.
  ///
  /// In ar, this message translates to:
  /// **'3. ارفع إثبات الدفع'**
  String get migratedText039;

  /// No description provided for @migratedText040.
  ///
  /// In ar, this message translates to:
  /// **'إرسال إثبات العربون'**
  String get migratedText040;

  /// No description provided for @migratedText041.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رقم الحساب'**
  String get migratedText041;

  /// No description provided for @migratedText042.
  ///
  /// In ar, this message translates to:
  /// **'طرق الدفع المتاحة'**
  String get migratedText042;

  /// No description provided for @migratedText043.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي للسداد:'**
  String get migratedText043;

  /// No description provided for @migratedText044.
  ///
  /// In ar, this message translates to:
  /// **'عدم سداد المبلغ المتبقي خلال المدة = خسارة العربون بالكامل (100%) لصالح البائع.'**
  String get migratedText044;

  /// No description provided for @migratedText045.
  ///
  /// In ar, this message translates to:
  /// **'مزاد فوري — المطلوب دفع المبلغ كاملاً'**
  String get migratedText045;

  /// No description provided for @migratedText046.
  ///
  /// In ar, this message translates to:
  /// **'إرسال إثبات الدفع'**
  String get migratedText046;

  /// No description provided for @migratedText050.
  ///
  /// In ar, this message translates to:
  /// **'تعذر عرض صورة الإثبات'**
  String get migratedText050;

  /// No description provided for @migratedText052.
  ///
  /// In ar, this message translates to:
  /// **'لم تفز بأي مزاد بعد'**
  String get migratedText052;

  /// No description provided for @migratedText053.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شروط بعد'**
  String get migratedText053;

  /// No description provided for @migratedText054.
  ///
  /// In ar, this message translates to:
  /// **'أضف شروطك كبائع وستظهر على جميع مزاداتك'**
  String get migratedText054;

  /// No description provided for @migratedText055.
  ///
  /// In ar, this message translates to:
  /// **'أضف شرطاً'**
  String get migratedText055;

  /// No description provided for @migratedText056.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة الغلاف'**
  String get migratedText056;

  /// No description provided for @migratedText057.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدة واحدة فقط — نسبة العربون ثابتة لكل مدة، ولا يمكن للمشتري تغييرها.'**
  String get migratedText057;

  /// No description provided for @migratedText058.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء المزاد بنجاح!'**
  String get migratedText058;

  /// No description provided for @migratedText059.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر مزادك للمشترين فور انتهاء مراجعته'**
  String get migratedText059;

  /// No description provided for @migratedText060.
  ///
  /// In ar, this message translates to:
  /// **'الذهاب للرئيسية'**
  String get migratedText060;

  /// No description provided for @migratedText061.
  ///
  /// In ar, this message translates to:
  /// **'PIGEON PLANET'**
  String get migratedText061;

  /// No description provided for @migratedText062.
  ///
  /// In ar, this message translates to:
  /// **'رفض إثبات العربون'**
  String get migratedText062;

  /// No description provided for @migratedText063.
  ///
  /// In ar, this message translates to:
  /// **'العربون (عربون المزاد المشروط)'**
  String get migratedText063;

  /// No description provided for @migratedText064.
  ///
  /// In ar, this message translates to:
  /// **'قبول وحجز الطير'**
  String get migratedText064;

  /// No description provided for @migratedText067.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار تاريخ السباق'**
  String get migratedText067;

  /// No description provided for @migratedText068.
  ///
  /// In ar, this message translates to:
  /// **'سجل سباق سابق'**
  String get migratedText068;

  /// No description provided for @migratedText069.
  ///
  /// In ar, this message translates to:
  /// **'يجب متابعة البائع أولاً'**
  String get migratedText069;

  /// No description provided for @migratedText070.
  ///
  /// In ar, this message translates to:
  /// **'تابع هذا البائع لتتمكن من التواصل معه'**
  String get migratedText070;

  /// No description provided for @migratedText071.
  ///
  /// In ar, this message translates to:
  /// **'العودة'**
  String get migratedText071;

  /// No description provided for @migratedText072.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المحادثة بإرسال رسالة'**
  String get migratedText072;

  /// No description provided for @migratedText073.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محادثات بعد'**
  String get migratedText073;

  /// No description provided for @migratedText074.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع البائعين من صفحة ملفاتهم الشخصية'**
  String get migratedText074;

  /// No description provided for @migratedText075.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شكاوى حتى الآن'**
  String get migratedText075;

  /// No description provided for @migratedText076.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الإدارة'**
  String get migratedText076;

  /// No description provided for @migratedText077.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلبك بنجاح، سيتم المراجعة قريباً'**
  String get migratedText077;

  /// No description provided for @migratedText078.
  ///
  /// In ar, this message translates to:
  /// **'يرجى قراءة الشروط والمتطلبات التالية بعناية قبل تقديم طلب التوكيل'**
  String get migratedText078;

  /// No description provided for @migratedText079.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على الشروط وأكمل الطلب'**
  String get migratedText079;

  /// No description provided for @migratedText080.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تحديد شروط بعد. يمكنك المتابعة وتقديم الطلب.'**
  String get migratedText080;

  /// No description provided for @migratedText081.
  ///
  /// In ar, this message translates to:
  /// **'إقرار الموافقة'**
  String get migratedText081;

  /// No description provided for @migratedText082.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع الملف، حاول مرة أخرى'**
  String get migratedText082;

  /// No description provided for @migratedText083.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع صورة شخصية أولاً'**
  String get migratedText083;

  /// No description provided for @migratedText084.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع وثيقة الهوية أولاً'**
  String get migratedText084;

  /// No description provided for @migratedText085.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدولة'**
  String get migratedText085;

  /// No description provided for @migratedText086.
  ///
  /// In ar, this message translates to:
  /// **'تم الرفع بنجاح'**
  String get migratedText086;

  /// No description provided for @migratedText087.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لاختيار صورة'**
  String get migratedText087;

  /// No description provided for @migratedText088.
  ///
  /// In ar, this message translates to:
  /// **'وثيقة الهوية / المستند'**
  String get migratedText088;

  /// No description provided for @migratedText089.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لرفع صورة الهوية أو المستند'**
  String get migratedText089;

  /// No description provided for @migratedText090.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إثبات الدفع، سيتم المراجعة قريباً'**
  String get migratedText090;

  /// No description provided for @migratedText091.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get migratedText091;

  /// No description provided for @migratedText092.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتشغيل الفيديو'**
  String get migratedText092;

  /// No description provided for @migratedText093.
  ///
  /// In ar, this message translates to:
  /// **'أرسل المبلغ وارفق صورة إيصال الدفع'**
  String get migratedText093;

  /// No description provided for @migratedText094.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وسائل دفع متاحة لهذه الساعة حالياً، تواصل مع الإدارة'**
  String get migratedText094;

  /// No description provided for @migratedText095.
  ///
  /// In ar, this message translates to:
  /// **'اختر وسيلة الدفع'**
  String get migratedText095;

  /// No description provided for @migratedText096.
  ///
  /// In ar, this message translates to:
  /// **'تم الرفع'**
  String get migratedText096;

  /// No description provided for @migratedText097.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لإضافة صورة الإيصال'**
  String get migratedText097;

  /// No description provided for @migratedText098.
  ///
  /// In ar, this message translates to:
  /// **'كاميرا أو معرض الصور'**
  String get migratedText098;

  /// No description provided for @migratedText099.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار وسيلة الدفع أولاً'**
  String get migratedText099;

  /// No description provided for @migratedText100.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء رفع صورة الإيصال أولاً'**
  String get migratedText100;

  /// No description provided for @migratedText101.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ البيانات'**
  String get migratedText101;

  /// No description provided for @migratedText102.
  ///
  /// In ar, this message translates to:
  /// **'اطلب أن تصبح وكيلاً'**
  String get migratedText102;

  /// No description provided for @migratedText103.
  ///
  /// In ar, this message translates to:
  /// **'المتاح فقط'**
  String get migratedText103;

  /// No description provided for @migratedText104.
  ///
  /// In ar, this message translates to:
  /// **'الساعة الإلكترونية'**
  String get migratedText104;

  /// No description provided for @migratedText105.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وكلاء متاحون'**
  String get migratedText105;

  /// No description provided for @migratedText106.
  ///
  /// In ar, this message translates to:
  /// **'نفذ'**
  String get migratedText106;

  /// No description provided for @migratedText107.
  ///
  /// In ar, this message translates to:
  /// **'لا تتابع أحداً بعد'**
  String get migratedText107;

  /// No description provided for @migratedText108.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مربيين وتابعهم لترى مزاداتهم ومنتجاتهم أولاً'**
  String get migratedText108;

  /// No description provided for @migratedText109.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد اقتراحات حالياً'**
  String get migratedText109;

  /// No description provided for @migratedText110.
  ///
  /// In ar, this message translates to:
  /// **'تابع بائعين لتحصل على اقتراحات مشابهة'**
  String get migratedText110;

  /// No description provided for @migratedText111.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف الحسابات النشطة والمميزة'**
  String get migratedText111;

  /// No description provided for @migratedText112.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الغرف'**
  String get migratedText112;

  /// No description provided for @migratedText113.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال وحاول مرة أخرى'**
  String get migratedText113;

  /// No description provided for @migratedText114.
  ///
  /// In ar, this message translates to:
  /// **'تحكم الغرف'**
  String get migratedText114;

  /// No description provided for @migratedText115.
  ///
  /// In ar, this message translates to:
  /// **'اعرض جميع الاحصائيات'**
  String get migratedText115;

  /// No description provided for @migratedText116.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد لفات بعد'**
  String get migratedText116;

  /// No description provided for @migratedText117.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا نتائج لفات عجلة الحظ الخاصة بك'**
  String get migratedText117;

  /// No description provided for @migratedText118.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get migratedText118;

  /// No description provided for @migratedText119.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الكل'**
  String get migratedText119;

  /// No description provided for @migratedText120.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العربون'**
  String get migratedText120;

  /// No description provided for @migratedText121.
  ///
  /// In ar, this message translates to:
  /// **'تعديل النسب'**
  String get migratedText121;

  /// No description provided for @migratedText122.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على شجرة النسب'**
  String get migratedText122;

  /// No description provided for @migratedText123.
  ///
  /// In ar, this message translates to:
  /// **'عرض شجرة النسب كاملة'**
  String get migratedText123;

  /// No description provided for @migratedText124.
  ///
  /// In ar, this message translates to:
  /// **'كل الحالات'**
  String get migratedText124;

  /// No description provided for @migratedText125.
  ///
  /// In ar, this message translates to:
  /// **'كل الألوان'**
  String get migratedText125;

  /// No description provided for @migratedText126.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شهادات نسب'**
  String get migratedText126;

  /// No description provided for @migratedText127.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المستخرجة (OCR)'**
  String get migratedText127;

  /// No description provided for @migratedText128.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم اكتشاف أي مربعات في الصورة بعد'**
  String get migratedText128;

  /// No description provided for @migratedText129.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة اليدوية'**
  String get migratedText129;

  /// No description provided for @migratedText130.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم حلقة الطائر الأصلي'**
  String get migratedText130;

  /// No description provided for @migratedText131.
  ///
  /// In ar, this message translates to:
  /// **'اختياري — اضغط للإضافة'**
  String get migratedText131;

  /// No description provided for @migratedText132.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get migratedText132;

  /// No description provided for @migratedText133.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأجيال المطلوب تصديرها'**
  String get migratedText133;

  /// No description provided for @migratedText134.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كصورة'**
  String get migratedText134;

  /// No description provided for @migratedText135.
  ///
  /// In ar, this message translates to:
  /// **'رؤية شهادة النسب'**
  String get migratedText135;

  /// No description provided for @migratedText136.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الشجرة'**
  String get migratedText136;

  /// No description provided for @migratedText137.
  ///
  /// In ar, this message translates to:
  /// **'شهادة نسب الحمام'**
  String get migratedText137;

  /// No description provided for @migratedText138.
  ///
  /// In ar, this message translates to:
  /// **'صورة الطائر غير متاحة'**
  String get migratedText138;

  /// No description provided for @migratedText139.
  ///
  /// In ar, this message translates to:
  /// **'بيانات مالك شهادة النسب'**
  String get migratedText139;

  /// No description provided for @migratedText140.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات متاحة'**
  String get migratedText140;

  /// No description provided for @migratedText141.
  ///
  /// In ar, this message translates to:
  /// **'LOFT-Manager • PP'**
  String get migratedText141;

  /// No description provided for @migratedText142.
  ///
  /// In ar, this message translates to:
  /// **'حدد لكل مربع مكانه في شجرة النسب (الطائر، الأب، الأم...) وصحّح رقم الحلقة إن لزم. مربع واحد فقط يجب أن يكون \"الطائر نفسه\".'**
  String get migratedText142;

  /// No description provided for @migratedText143.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الشجرة الكاملة'**
  String get migratedText143;

  /// No description provided for @migratedText144.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة هذا المربع'**
  String get migratedText144;

  /// No description provided for @migratedText145.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل هذا المربع'**
  String get migratedText145;

  /// No description provided for @migratedText146.
  ///
  /// In ar, this message translates to:
  /// **'عرض النسب'**
  String get migratedText146;

  /// No description provided for @migratedText147.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف الطيور الموثّقة'**
  String get migratedText147;

  /// No description provided for @migratedText148.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الاطلاع على شهادة نسب أي طائر من خلال صفحة تفاصيله'**
  String get migratedText148;

  /// No description provided for @migratedText149.
  ///
  /// In ar, this message translates to:
  /// **'كيفية الوصول'**
  String get migratedText149;

  /// No description provided for @migratedText150.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سلف'**
  String get migratedText150;

  /// No description provided for @migratedText151.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get migratedText151;

  /// No description provided for @migratedText152.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الدبلة قبل الحفظ'**
  String get migratedText152;

  /// No description provided for @migratedText153.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات بطاقة النسب'**
  String get migratedText153;

  /// No description provided for @migratedText154.
  ///
  /// In ar, this message translates to:
  /// **'إضافة نتيجة سباق'**
  String get migratedText154;

  /// No description provided for @migratedText155.
  ///
  /// In ar, this message translates to:
  /// **'أضف صورة الطائر'**
  String get migratedText155;

  /// No description provided for @migratedText156.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طيور'**
  String get migratedText156;

  /// No description provided for @migratedText157.
  ///
  /// In ar, this message translates to:
  /// **'أضف طيورك وأشجار نسبها لعرضها هنا'**
  String get migratedText157;

  /// No description provided for @migratedText158.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج التطبيق إذن الوصول إلى الكاميرا لمسح الرمز'**
  String get migratedText158;

  /// No description provided for @migratedText159.
  ///
  /// In ar, this message translates to:
  /// **'PP'**
  String get migratedText159;

  /// No description provided for @migratedText160.
  ///
  /// In ar, this message translates to:
  /// **'امسح للتحقق'**
  String get migratedText160;

  /// No description provided for @migratedText161.
  ///
  /// In ar, this message translates to:
  /// **'هوية رقمية موثّقة — PP'**
  String get migratedText161;

  /// No description provided for @migratedText162.
  ///
  /// In ar, this message translates to:
  /// **'العودة لطيوري'**
  String get migratedText162;

  /// No description provided for @migratedText163.
  ///
  /// In ar, this message translates to:
  /// **'وثائق النسب'**
  String get migratedText163;

  /// No description provided for @migratedText164.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وثائق نسب مرفوعة لهذا الطائر'**
  String get migratedText164;

  /// No description provided for @migratedText165.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get migratedText165;

  /// No description provided for @migratedText166.
  ///
  /// In ar, this message translates to:
  /// **'EG-2024-001'**
  String get migratedText166;

  /// No description provided for @migratedText167.
  ///
  /// In ar, this message translates to:
  /// **'يجب إضافة ٤ صور على الأقل (حد أقصى ٨ صور) من زوايا مختلفة: جانبي، أمامي، من فوق، الحلقة'**
  String get migratedText167;

  /// No description provided for @migratedText168.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الحد الأدنى'**
  String get migratedText168;

  /// No description provided for @migratedText169.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق الرقمي'**
  String get migratedText169;

  /// No description provided for @migratedText170.
  ///
  /// In ar, this message translates to:
  /// **'اضغط زر التسجيل للبدء'**
  String get migratedText170;

  /// No description provided for @migratedText171.
  ///
  /// In ar, this message translates to:
  /// **'جاري دمج مقاطع الفيديو...'**
  String get migratedText171;

  /// No description provided for @migratedText172.
  ///
  /// In ar, this message translates to:
  /// **'هذا قد يستغرق بضع ثوانٍ'**
  String get migratedText172;

  /// No description provided for @migratedText173.
  ///
  /// In ar, this message translates to:
  /// **'تخطي الفيديو والمتابعة'**
  String get migratedText173;

  /// No description provided for @migratedText174.
  ///
  /// In ar, this message translates to:
  /// **'تم التصوير بنجاح!'**
  String get migratedText174;

  /// No description provided for @migratedText175.
  ///
  /// In ar, this message translates to:
  /// **'تم دمج الفيديو وإضافة العلامة المائية'**
  String get migratedText175;

  /// No description provided for @migratedText176.
  ///
  /// In ar, this message translates to:
  /// **'عرض المعاينة'**
  String get migratedText176;

  /// No description provided for @migratedText177.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ النقاط'**
  String get migratedText177;

  /// No description provided for @migratedText178.
  ///
  /// In ar, this message translates to:
  /// **'اختر باقة نقاط لشرائها نقداً'**
  String get migratedText178;

  /// No description provided for @migratedText179.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقات نقاط متاحة حالياً'**
  String get migratedText179;

  /// No description provided for @migratedText180.
  ///
  /// In ar, this message translates to:
  /// **'طلب شراء نقاط معلق'**
  String get migratedText180;

  /// No description provided for @migratedText181.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ الآن'**
  String get migratedText181;

  /// No description provided for @migratedText182.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إرفاق صورة أو ملف إثبات الدفع ليتمكن المشرف من مراجعته'**
  String get migratedText182;

  /// No description provided for @migratedText183.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الغرفة بنجاح، يمكنك التبديل إليها الآن'**
  String get migratedText183;

  /// No description provided for @migratedText184.
  ///
  /// In ar, this message translates to:
  /// **'تعديل رقم الهاتف'**
  String get migratedText184;

  /// No description provided for @migratedText185.
  ///
  /// In ar, this message translates to:
  /// **'حذف الملف الشخصي'**
  String get migratedText185;

  /// No description provided for @migratedText186.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا الملف الشخصي؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get migratedText186;

  /// No description provided for @migratedText187.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الملف الشخصي'**
  String get migratedText187;

  /// No description provided for @migratedText188.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث صورة الملف الشخصي'**
  String get migratedText188;

  /// No description provided for @migratedText189.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث رقم الهاتف'**
  String get migratedText189;

  /// No description provided for @migratedText190.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get migratedText190;

  /// No description provided for @migratedText191.
  ///
  /// In ar, this message translates to:
  /// **'سيتم تعطيل هذا الحساب نهائياً'**
  String get migratedText191;

  /// No description provided for @migratedText192.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الغرفة بنجاح'**
  String get migratedText192;

  /// No description provided for @migratedText193.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصورة'**
  String get migratedText193;

  /// No description provided for @migratedText194.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get migratedText194;

  /// No description provided for @migratedText195.
  ///
  /// In ar, this message translates to:
  /// **'حذف الغرفة'**
  String get migratedText195;

  /// No description provided for @migratedText196.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عروض متاحة الآن'**
  String get migratedText196;

  /// No description provided for @migratedText197.
  ///
  /// In ar, this message translates to:
  /// **'تابعنا للحصول على أحدث العروض والتخفيضات'**
  String get migratedText197;

  /// No description provided for @migratedText198.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الصورة بنجاح'**
  String get migratedText198;

  /// No description provided for @migratedText199.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الصورة'**
  String get migratedText199;

  /// No description provided for @migratedText200.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج لهذا السباق بعد'**
  String get migratedText200;

  /// No description provided for @migratedText201.
  ///
  /// In ar, this message translates to:
  /// **'المتسابق / الحلقة'**
  String get migratedText201;

  /// No description provided for @migratedText202.
  ///
  /// In ar, this message translates to:
  /// **'السرعة / المسافة'**
  String get migratedText202;

  /// No description provided for @migratedText203.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات أو تعليقات بعد'**
  String get migratedText203;

  /// No description provided for @migratedText204.
  ///
  /// In ar, this message translates to:
  /// **'أضف تقييمك'**
  String get migratedText204;

  /// No description provided for @migratedText205.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقك'**
  String get migratedText205;

  /// No description provided for @migratedText206.
  ///
  /// In ar, this message translates to:
  /// **'تم استخدام كود الإحالة بنجاح! 🎉'**
  String get migratedText206;

  /// No description provided for @migratedText207.
  ///
  /// In ar, this message translates to:
  /// **'كود الإحالة الخاص بك'**
  String get migratedText207;

  /// No description provided for @migratedText208.
  ///
  /// In ar, this message translates to:
  /// **'شارك هذا الكود مع أصدقائك وأرباح مكافآت عند تسجيلهم'**
  String get migratedText208;

  /// No description provided for @migratedText209.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ رابط المشاركة'**
  String get migratedText209;

  /// No description provided for @migratedText210.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رابط المشاركة'**
  String get migratedText210;

  /// No description provided for @migratedText211.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الكود'**
  String get migratedText211;

  /// No description provided for @migratedText212.
  ///
  /// In ar, this message translates to:
  /// **'استخدام كود إحالة'**
  String get migratedText212;

  /// No description provided for @migratedText213.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كود إحالة صديق للحصول على مكافأة'**
  String get migratedText213;

  /// No description provided for @migratedText214.
  ///
  /// In ar, this message translates to:
  /// **'استخدام الكود'**
  String get migratedText214;

  /// No description provided for @migratedText215.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتج'**
  String get migratedText215;

  /// No description provided for @migratedText216.
  ///
  /// In ar, this message translates to:
  /// **'اضغط + لإضافة منتجك الأول'**
  String get migratedText216;

  /// No description provided for @migratedText217.
  ///
  /// In ar, this message translates to:
  /// **'جاري رفع الصور...'**
  String get migratedText217;

  /// No description provided for @migratedText218.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر المنتج للمشترين في المتجر'**
  String get migratedText218;

  /// No description provided for @migratedText219.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقة نشطة — ستُرفض عملية النشر'**
  String get migratedText219;

  /// No description provided for @migratedText220.
  ///
  /// In ar, this message translates to:
  /// **'حذف المنتج'**
  String get migratedText220;

  /// No description provided for @migratedText221.
  ///
  /// In ar, this message translates to:
  /// **'معروض'**
  String get migratedText221;

  /// No description provided for @migratedText222.
  ///
  /// In ar, this message translates to:
  /// **'اختر باقتك'**
  String get migratedText222;

  /// No description provided for @migratedText223.
  ///
  /// In ar, this message translates to:
  /// **'اشترك لتتمكن من إنشاء المزادات'**
  String get migratedText223;

  /// No description provided for @migratedText224.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقات متاحة حالياً'**
  String get migratedText224;

  /// No description provided for @migratedText225.
  ///
  /// In ar, this message translates to:
  /// **'الباقات المتاحة'**
  String get migratedText225;

  /// No description provided for @migratedText226.
  ///
  /// In ar, this message translates to:
  /// **'طلب اشتراك معلق'**
  String get migratedText226;

  /// No description provided for @migratedText227.
  ///
  /// In ar, this message translates to:
  /// **'النقاط المتبقية'**
  String get migratedText227;

  /// No description provided for @migratedText228.
  ///
  /// In ar, this message translates to:
  /// **'نقاطك على وشك النفاد، جدد اشتراكك قريباً'**
  String get migratedText228;

  /// No description provided for @migratedText229.
  ///
  /// In ar, this message translates to:
  /// **'تم نقل الملكية بنجاح'**
  String get migratedText229;

  /// No description provided for @migratedText230.
  ///
  /// In ar, this message translates to:
  /// **'الطير المراد نقله'**
  String get migratedText230;

  /// No description provided for @migratedText231.
  ///
  /// In ar, this message translates to:
  /// **'طير'**
  String get migratedText231;

  /// No description provided for @migratedText232.
  ///
  /// In ar, this message translates to:
  /// **'المستلم'**
  String get migratedText232;

  /// No description provided for @migratedText233.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد نقل الملكية'**
  String get migratedText233;

  /// No description provided for @migratedText234.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سجل نقل ملكية بعد'**
  String get migratedText234;

  /// No description provided for @migratedText235.
  ///
  /// In ar, this message translates to:
  /// **'فشل رفع فيديو الزاجل، تحقق من الاتصال بالإنترنت وحاول مرة أخرى'**
  String get migratedText235;

  /// No description provided for @fileSizeKilobytes.
  ///
  /// In ar, this message translates to:
  /// **'{name} ({size} ك.ب)'**
  String fileSizeKilobytes(Object name, Object size);

  /// No description provided for @sellerLoftNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللوفت'**
  String get sellerLoftNameLabel;

  /// No description provided for @sellerLoftNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم اللوفت'**
  String get sellerLoftNameHint;

  /// No description provided for @sellerLoftNameHelper.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الذي يظهر للمشترين للوفت أو المتجر الخاص بك'**
  String get sellerLoftNameHelper;

  /// No description provided for @sellerLoftNameRequiredError.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللوفت مطلوب'**
  String get sellerLoftNameRequiredError;

  /// No description provided for @loftNameEditDaysRemaining.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال بإمكانك تغيير اسم اللوفت — متبقي {count} يومًا'**
  String loftNameEditDaysRemaining(int count);

  /// No description provided for @loftNameEditLastDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم الأخير لتغيير اسم اللوفت'**
  String get loftNameEditLastDay;

  /// No description provided for @loftNameEditLocked.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الـ60 يومًا لتغيير اسم اللوفت. تواصل مع الدعم إذا كنت بحاجة لتعديله.'**
  String get loftNameEditLocked;

  /// No description provided for @loftDrawerAllPigeons.
  ///
  /// In ar, this message translates to:
  /// **'حمامي'**
  String get loftDrawerAllPigeons;

  /// No description provided for @loftDrawerStock.
  ///
  /// In ar, this message translates to:
  /// **'ستوك'**
  String get loftDrawerStock;

  /// No description provided for @loftDrawerFlying.
  ///
  /// In ar, this message translates to:
  /// **'طيران'**
  String get loftDrawerFlying;

  /// No description provided for @loftDrawerStatusSection.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطيور'**
  String get loftDrawerStatusSection;

  /// No description provided for @loftDrawerDead.
  ///
  /// In ar, this message translates to:
  /// **'مات'**
  String get loftDrawerDead;

  /// No description provided for @loftDrawerLost.
  ///
  /// In ar, this message translates to:
  /// **'مفقود'**
  String get loftDrawerLost;

  /// No description provided for @loftDrawerSold.
  ///
  /// In ar, this message translates to:
  /// **'مباع'**
  String get loftDrawerSold;

  /// No description provided for @loftDrawerLostOlr.
  ///
  /// In ar, this message translates to:
  /// **'مفقود في OLR'**
  String get loftDrawerLostOlr;

  /// No description provided for @loftDrawerActiveRace.
  ///
  /// In ar, this message translates to:
  /// **'موجود في OLR'**
  String get loftDrawerActiveRace;

  /// No description provided for @loftDrawerMedicationLog.
  ///
  /// In ar, this message translates to:
  /// **'جدول الادويه لحمامي'**
  String get loftDrawerMedicationLog;

  /// No description provided for @loftDrawerProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get loftDrawerProfile;

  /// No description provided for @loftDrawerPackages.
  ///
  /// In ar, this message translates to:
  /// **'خطه اشتراك الباقة'**
  String get loftDrawerPackages;

  /// No description provided for @pedigreePackagesTitle.
  ///
  /// In ar, this message translates to:
  /// **'باقات النسب'**
  String get pedigreePackagesTitle;

  /// No description provided for @pedigreePackagesSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اشترك لتتمكن من إضافة طيور للنسب'**
  String get pedigreePackagesSubtitle;

  /// No description provided for @pedigreePackagesEmptyCatalog.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقات نسب متاحة حالياً'**
  String get pedigreePackagesEmptyCatalog;

  /// No description provided for @pedigreePackagesQuotaFeature.
  ///
  /// In ar, this message translates to:
  /// **'حتى {limit} طائر'**
  String pedigreePackagesQuotaFeature(Object limit);

  /// No description provided for @pedigreePackagesRemainingBirdsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطيور المتبقية'**
  String get pedigreePackagesRemainingBirdsLabel;

  /// No description provided for @pedigreePackagesLowQuotaWarning.
  ///
  /// In ar, this message translates to:
  /// **'حصة الطيور في باقتك على وشك النفاد، جدد قريباً'**
  String get pedigreePackagesLowQuotaWarning;

  /// No description provided for @pedigreePackagesExhaustedWarning.
  ///
  /// In ar, this message translates to:
  /// **'نفدت حصة الطيور في باقتك. جدد الباقة لإضافة المزيد من الطيور.'**
  String get pedigreePackagesExhaustedWarning;

  /// No description provided for @pedigreePackagesNoActiveMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقة نسب نشطة. اشترك بالأسفل لتبدأ في إضافة الطيور.'**
  String get pedigreePackagesNoActiveMessage;

  /// No description provided for @pedigreePackagesRenewCta.
  ///
  /// In ar, this message translates to:
  /// **'تجديد'**
  String get pedigreePackagesRenewCta;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @addBirdToMyLoft.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الطائر إلى لوفتي'**
  String get addBirdToMyLoft;

  /// No description provided for @loftRequestPendingLabel.
  ///
  /// In ar, this message translates to:
  /// **'طلب الإضافة قيد الانتظار'**
  String get loftRequestPendingLabel;

  /// No description provided for @loftRequestSentSuccessMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الإضافة، بانتظار موافقة المالك'**
  String get loftRequestSentSuccessMessage;

  /// No description provided for @loftAdditionRequestsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات إضافة الطيور للوفت'**
  String get loftAdditionRequestsTitle;

  /// No description provided for @loftAdditionRequestsIncomingTab.
  ///
  /// In ar, this message translates to:
  /// **'واردة'**
  String get loftAdditionRequestsIncomingTab;

  /// No description provided for @loftAdditionRequestsSentTab.
  ///
  /// In ar, this message translates to:
  /// **'مرسلة'**
  String get loftAdditionRequestsSentTab;

  /// No description provided for @loftAdditionRequestFrom.
  ///
  /// In ar, this message translates to:
  /// **'طلب من {name}'**
  String loftAdditionRequestFrom(Object name);

  /// No description provided for @loftAdditionRequestOwner.
  ///
  /// In ar, this message translates to:
  /// **'المالك: {name}'**
  String loftAdditionRequestOwner(Object name);

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get approve;

  /// No description provided for @rejectLoftAdditionRequestTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفض طلب الإضافة'**
  String get rejectLoftAdditionRequestTitle;

  /// No description provided for @rejectionReasonOptional.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض (اختياري)'**
  String get rejectionReasonOptional;

  /// No description provided for @noIncomingLoftRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات واردة لإضافة طيور إلى لوفتك'**
  String get noIncomingLoftRequests;

  /// No description provided for @noSentLoftRequests.
  ///
  /// In ar, this message translates to:
  /// **'لم ترسل أي طلبات إضافة إلى لوفت'**
  String get noSentLoftRequests;

  /// No description provided for @scanBirdQrDrawerTile.
  ///
  /// In ar, this message translates to:
  /// **'مسح QR الطائر'**
  String get scanBirdQrDrawerTile;

  /// No description provided for @auctionUrgencyFiveMin.
  ///
  /// In ar, this message translates to:
  /// **'آخر 5 دقائق! كل مزايدة تمنحك نقاط ذهبية ووسام \"يشعل النهاية\"'**
  String get auctionUrgencyFiveMin;

  /// No description provided for @auctionUrgencyTenMin.
  ///
  /// In ar, this message translates to:
  /// **'آخر 10 دقائق! يمكنك تحدي أحد المنافسين الآن'**
  String get auctionUrgencyTenMin;

  /// No description provided for @challengeBidderButton.
  ///
  /// In ar, this message translates to:
  /// **'تحدي'**
  String get challengeBidderButton;

  /// No description provided for @challengeBidderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحدي مزايد'**
  String get challengeBidderTitle;

  /// No description provided for @challengeBidderPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر مزايداً لتتحداه على هذا الطائر'**
  String get challengeBidderPrompt;

  /// No description provided for @challengeBidderSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال التحدي!'**
  String get challengeBidderSent;

  /// No description provided for @challengeBidderNoRivals.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مزايدون آخرون على هذا العنصر حالياً'**
  String get challengeBidderNoRivals;

  /// No description provided for @challengeReceivedBanner.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديك من مزايد آخر! قدّم عرضاً أقوى قبل انتهاء الوقت.'**
  String get challengeReceivedBanner;

  /// No description provided for @pickRivalButton.
  ///
  /// In ar, this message translates to:
  /// **'اختر خصماً'**
  String get pickRivalButton;

  /// No description provided for @pickRivalTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار خصم'**
  String get pickRivalTitle;

  /// No description provided for @pickRivalPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر مزايداً ليكون خصمك — سنُخطرك عند مزايدته من جديد، وستحصل على مكافأة إذا فزت عليه'**
  String get pickRivalPrompt;

  /// No description provided for @pickRivalSent.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار الخصم!'**
  String get pickRivalSent;

  /// No description provided for @pickRivalNoRivals.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مزايدون آخرون على هذا العنصر حالياً'**
  String get pickRivalNoRivals;

  /// No description provided for @pickRivalChooseTab.
  ///
  /// In ar, this message translates to:
  /// **'اختيار خصم'**
  String get pickRivalChooseTab;

  /// No description provided for @pickRivalMyPickTab.
  ///
  /// In ar, this message translates to:
  /// **'خصمي الحالي'**
  String get pickRivalMyPickTab;

  /// No description provided for @pickRivalCurrentLabel.
  ///
  /// In ar, this message translates to:
  /// **'خصمك الحالي: {name}'**
  String pickRivalCurrentLabel(Object name);

  /// No description provided for @pickRivalNonePickedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تختر خصماً بعد على هذا العنصر'**
  String get pickRivalNonePickedYet;

  /// No description provided for @pickRivalChangeHint.
  ///
  /// In ar, this message translates to:
  /// **'افتح تبويب \"اختيار خصم\" لتغيير اختيارك'**
  String get pickRivalChangeHint;

  /// No description provided for @roomPrivacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'خصوصية المزاد'**
  String get roomPrivacyTitle;

  /// No description provided for @roomPrivacyToggleLabel.
  ///
  /// In ar, this message translates to:
  /// **'مشتركي غرفتي فقط'**
  String get roomPrivacyToggleLabel;

  /// No description provided for @roomPrivacyToggleSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'عند التفعيل، لن يرى هذا المزاد إلا العملاء المتابعون لك. اتركه مغلقاً ليكون المزاد عاماً للجميع.'**
  String get roomPrivacyToggleSubtitle;

  /// No description provided for @auctionTargetLabel.
  ///
  /// In ar, this message translates to:
  /// **'هدف الإدارة'**
  String get auctionTargetLabel;

  /// No description provided for @auctionTargetReachedLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم الوصول للهدف!'**
  String get auctionTargetReachedLabel;

  /// No description provided for @auctionTargetPrizeTypeBadge.
  ///
  /// In ar, this message translates to:
  /// **'شارة مميزة'**
  String get auctionTargetPrizeTypeBadge;

  /// No description provided for @auctionTargetPrizeTypeDiscount.
  ///
  /// In ar, this message translates to:
  /// **'كوبون خصم'**
  String get auctionTargetPrizeTypeDiscount;

  /// No description provided for @auctionTargetPrizeTypeAmount.
  ///
  /// In ar, this message translates to:
  /// **'جائزة نقدية'**
  String get auctionTargetPrizeTypeAmount;

  /// No description provided for @auctionTargetPrizeInfo.
  ///
  /// In ar, this message translates to:
  /// **'الجائزة: {prizeType}'**
  String auctionTargetPrizeInfo(Object prizeType);

  /// No description provided for @ignitesTheEndingBadgeLabel.
  ///
  /// In ar, this message translates to:
  /// **'يشعل النهاية'**
  String get ignitesTheEndingBadgeLabel;

  /// No description provided for @goldenPointsEarnedToast.
  ///
  /// In ar, this message translates to:
  /// **'حصلت على {points} نقاط ذهبية ووسام \"يشعل النهاية\"!'**
  String goldenPointsEarnedToast(Object points);

  /// No description provided for @advertiseDrawerTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات'**
  String get advertiseDrawerTitle;

  /// No description provided for @advertiseHeroEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'Pigeon Planet · إعلانات'**
  String get advertiseHeroEyebrow;

  /// No description provided for @advertiseHeroTitleLine1.
  ///
  /// In ar, this message translates to:
  /// **'أعلن معنا في'**
  String get advertiseHeroTitleLine1;

  /// No description provided for @advertiseHeroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اجعل علامتك التجارية أمام جمهور يهتم فعلًا بالحمام الزاجل وسباقاته ومنتجاته وخدماته.'**
  String get advertiseHeroSubtitle;

  /// No description provided for @advertiseStatUsers.
  ///
  /// In ar, this message translates to:
  /// **'50K+'**
  String get advertiseStatUsers;

  /// No description provided for @advertiseStatUsersLabel.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get advertiseStatUsersLabel;

  /// No description provided for @advertiseStatPlacements.
  ///
  /// In ar, this message translates to:
  /// **'4'**
  String get advertiseStatPlacements;

  /// No description provided for @advertiseStatPlacementsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مواقع إعلانية'**
  String get advertiseStatPlacementsLabel;

  /// No description provided for @advertiseStatEngagement.
  ///
  /// In ar, this message translates to:
  /// **'98%'**
  String get advertiseStatEngagement;

  /// No description provided for @advertiseStatEngagementLabel.
  ///
  /// In ar, this message translates to:
  /// **'تفاعل'**
  String get advertiseStatEngagementLabel;

  /// No description provided for @advertiseStatSupport.
  ///
  /// In ar, this message translates to:
  /// **'24/7'**
  String get advertiseStatSupport;

  /// No description provided for @advertiseStatSupportLabel.
  ///
  /// In ar, this message translates to:
  /// **'دعم'**
  String get advertiseStatSupportLabel;

  /// No description provided for @advertiseIntro.
  ///
  /// In ar, this message translates to:
  /// **'في Pigeon Planet، لا تصل إلى جمهور عشوائي. علامتك التجارية تظهر داخل مجتمع متخصص يجمع المهتمين بالحمام الزاجل، السباقات، المزادات، والمنتجات المرتبطة بهذا المجال.'**
  String get advertiseIntro;

  /// No description provided for @advertiseWhyEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'الفرصة'**
  String get advertiseWhyEyebrow;

  /// No description provided for @advertiseWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تعلن معنا؟'**
  String get advertiseWhyTitle;

  /// No description provided for @advertiseWhySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لأن الوصول إلى الجمهور المناسب أهم من مجرد الوصول إلى جمهور أكبر.'**
  String get advertiseWhySubtitle;

  /// No description provided for @advertiseWhyCard1Title.
  ///
  /// In ar, this message translates to:
  /// **'جمهور متخصص'**
  String get advertiseWhyCard1Title;

  /// No description provided for @advertiseWhyCard1Desc.
  ///
  /// In ar, this message translates to:
  /// **'وصل إلى أشخاص لديهم اهتمام حقيقي بالحمام الزاجل وسباقاته ومنتجاته.'**
  String get advertiseWhyCard1Desc;

  /// No description provided for @advertiseWhyCard2Title.
  ///
  /// In ar, this message translates to:
  /// **'ظهور في أماكن مهمة'**
  String get advertiseWhyCard2Title;

  /// No description provided for @advertiseWhyCard2Desc.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامتك داخل الصفحات التي يستخدمها جمهور Pigeon Planet باستمرار.'**
  String get advertiseWhyCard2Desc;

  /// No description provided for @advertiseWhyCard3Title.
  ///
  /// In ar, this message translates to:
  /// **'حضور أقوى لعلامتك'**
  String get advertiseWhyCard3Title;

  /// No description provided for @advertiseWhyCard3Desc.
  ///
  /// In ar, this message translates to:
  /// **'اجعل منتجاتك وخدماتك حاضرة أمام جمهورك في المكان والوقت المناسبين.'**
  String get advertiseWhyCard3Desc;

  /// No description provided for @advertiseWhyCard4Title.
  ///
  /// In ar, this message translates to:
  /// **'فريق متخصص'**
  String get advertiseWhyCard4Title;

  /// No description provided for @advertiseWhyCard4Desc.
  ///
  /// In ar, this message translates to:
  /// **'سنساعدك في اختيار الطريقة الأنسب لعرض علامتك التجارية بفاعلية.'**
  String get advertiseWhyCard4Desc;

  /// No description provided for @advertisePlacementsEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'المواقع الإعلانية'**
  String get advertisePlacementsEyebrow;

  /// No description provided for @advertisePlacementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أين سيظهر إعلانك؟'**
  String get advertisePlacementsTitle;

  /// No description provided for @advertisePlacementsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أربع مساحات إعلانية مصممة لتمنح علامتك التجارية حضورًا واضحًا داخل تجربة Pigeon Planet.'**
  String get advertisePlacementsSubtitle;

  /// No description provided for @advertisePlacementBannerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الشريط الإعلاني'**
  String get advertisePlacementBannerLabel;

  /// No description provided for @advertisePlacementBannerSub.
  ///
  /// In ar, this message translates to:
  /// **'ظهور مستمر داخل صفحات التطبيق'**
  String get advertisePlacementBannerSub;

  /// No description provided for @advertisePlacementBannerDesc.
  ///
  /// In ar, this message translates to:
  /// **'اجعل رسالتك الإعلانية حاضرة أمام المستخدم أثناء تصفحه لتجربة Pigeon Planet.'**
  String get advertisePlacementBannerDesc;

  /// No description provided for @advertisePlacementAuctionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعلان داخل قسم المزادات'**
  String get advertisePlacementAuctionsLabel;

  /// No description provided for @advertisePlacementAuctionsSub.
  ///
  /// In ar, this message translates to:
  /// **'كن حاضرًا حيث تبدأ المنافسة'**
  String get advertisePlacementAuctionsSub;

  /// No description provided for @advertisePlacementAuctionsDesc.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامتك التجارية داخل قسم المزادات لتصل إلى جمهور شديد الاهتمام بالحمام الزاجل.'**
  String get advertisePlacementAuctionsDesc;

  /// No description provided for @advertisePlacementStoreLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعلان داخل قسم المنتجات'**
  String get advertisePlacementStoreLabel;

  /// No description provided for @advertisePlacementStoreSub.
  ///
  /// In ar, this message translates to:
  /// **'ضع منتجاتك أمام من يبحث عنها'**
  String get advertisePlacementStoreSub;

  /// No description provided for @advertisePlacementStoreDesc.
  ///
  /// In ar, this message translates to:
  /// **'مساحة مثالية للمتاجر والشركات لعرض منتجاتهم أمام جمهور مهتم بالحمام الزاجل.'**
  String get advertisePlacementStoreDesc;

  /// No description provided for @advertisePlacementHomeLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعلان بصري في الصفحة الرئيسية'**
  String get advertisePlacementHomeLabel;

  /// No description provided for @advertisePlacementHomeSub.
  ///
  /// In ar, this message translates to:
  /// **'واجهة علامتك التجارية أمام الجميع'**
  String get advertisePlacementHomeSub;

  /// No description provided for @advertisePlacementHomeDesc.
  ///
  /// In ar, this message translates to:
  /// **'مساحة بصرية مميزة تمنح علامتك التجارية حضورًا واضحًا منذ اللحظة الأولى لدخول المستخدم.'**
  String get advertisePlacementHomeDesc;

  /// No description provided for @advertiseBrandEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'رسالتك'**
  String get advertiseBrandEyebrow;

  /// No description provided for @advertiseBrandTitle.
  ///
  /// In ar, this message translates to:
  /// **'اجعل علامتك تُرى بالطريقة التي تستحقها'**
  String get advertiseBrandTitle;

  /// No description provided for @advertiseBrandSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سواء كنت متجرًا، شركة، مزرعة، لوفت، مقدم خدمة أو علامة تجارية متخصصة — فريق الإعلانات يساعدك في الوصول إلى الطريقة الأنسب.'**
  String get advertiseBrandSubtitle;

  /// No description provided for @advertiseBrandCard1Title.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get advertiseBrandCard1Title;

  /// No description provided for @advertiseBrandCard1Desc.
  ///
  /// In ar, this message translates to:
  /// **'اعرض علامتك بصورة قوية وملفتة.'**
  String get advertiseBrandCard1Desc;

  /// No description provided for @advertiseBrandCard2Title.
  ///
  /// In ar, this message translates to:
  /// **'رسالة'**
  String get advertiseBrandCard2Title;

  /// No description provided for @advertiseBrandCard2Desc.
  ///
  /// In ar, this message translates to:
  /// **'وصّل عرضك مباشرة لجمهورك.'**
  String get advertiseBrandCard2Desc;

  /// No description provided for @advertiseBrandCard3Title.
  ///
  /// In ar, this message translates to:
  /// **'حضور متكامل'**
  String get advertiseBrandCard3Title;

  /// No description provided for @advertiseBrandCard3Desc.
  ///
  /// In ar, this message translates to:
  /// **'اجمع الصورة والرسالة معًا.'**
  String get advertiseBrandCard3Desc;

  /// No description provided for @advertiseAudienceEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور'**
  String get advertiseAudienceEyebrow;

  /// No description provided for @advertiseAudienceTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعلانك أمام جمهور يعرف ما يريد'**
  String get advertiseAudienceTitle;

  /// No description provided for @advertiseAudienceHighlight.
  ///
  /// In ar, this message translates to:
  /// **'لا تبحث عن جمهورك... هو هنا بالفعل.'**
  String get advertiseAudienceHighlight;

  /// No description provided for @advertiseAudienceDesc.
  ///
  /// In ar, this message translates to:
  /// **'Pigeon Planet يجمع مجتمعًا متخصصًا في الحمام الزاجل وسباقاته ومستلزماته في مكان واحد.'**
  String get advertiseAudienceDesc;

  /// No description provided for @advertiseAudienceCat1.
  ///
  /// In ar, this message translates to:
  /// **'🏆 مستلزمات الحمام الزاجل'**
  String get advertiseAudienceCat1;

  /// No description provided for @advertiseAudienceCat2.
  ///
  /// In ar, this message translates to:
  /// **'🏁 سباقات الحمام'**
  String get advertiseAudienceCat2;

  /// No description provided for @advertiseAudienceCat3.
  ///
  /// In ar, this message translates to:
  /// **'🏪 المتاجر'**
  String get advertiseAudienceCat3;

  /// No description provided for @advertiseAudienceCat4.
  ///
  /// In ar, this message translates to:
  /// **'🧬 المزارع واللوفتات'**
  String get advertiseAudienceCat4;

  /// No description provided for @advertiseAudienceCat5.
  ///
  /// In ar, this message translates to:
  /// **'💊 المنتجات والمكملات'**
  String get advertiseAudienceCat5;

  /// No description provided for @advertiseAudienceCat6.
  ///
  /// In ar, this message translates to:
  /// **'📦 الشحن والخدمات'**
  String get advertiseAudienceCat6;

  /// No description provided for @advertiseAudienceCat7.
  ///
  /// In ar, this message translates to:
  /// **'🏢 الشركات والعلامات'**
  String get advertiseAudienceCat7;

  /// No description provided for @advertiseAudienceCat8.
  ///
  /// In ar, this message translates to:
  /// **'👤 الخدمات المتخصصة'**
  String get advertiseAudienceCat8;

  /// No description provided for @advertiseEmotionalTitleLine1.
  ///
  /// In ar, this message translates to:
  /// **'كل ظهور هو فرصة جديدة'**
  String get advertiseEmotionalTitleLine1;

  /// No description provided for @advertiseEmotionalTitleAccent.
  ///
  /// In ar, this message translates to:
  /// **'لعلامتك التجارية'**
  String get advertiseEmotionalTitleAccent;

  /// No description provided for @advertiseEmotionalDesc1.
  ///
  /// In ar, this message translates to:
  /// **'عندما يكون إعلانك أمام الأشخاص المهتمين فعلًا بما تقدمه، يصبح الظهور أكثر قيمة.'**
  String get advertiseEmotionalDesc1;

  /// No description provided for @advertiseEmotionalDesc2.
  ///
  /// In ar, this message translates to:
  /// **'اجعل Pigeon Planet جزءًا من استراتيجية نمو علامتك التجارية.'**
  String get advertiseEmotionalDesc2;

  /// No description provided for @advertiseCtaTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستعد تجعل علامتك التجارية أكثر حضورًا؟'**
  String get advertiseCtaTitle;

  /// No description provided for @advertiseCtaDesc.
  ///
  /// In ar, this message translates to:
  /// **'تحدث مع فريق إعلانات Pigeon Planet واكتشف أفضل فرصة لعرض علامتك التجارية أمام جمهور متخصص يهتم بما تقدمه.'**
  String get advertiseCtaDesc;

  /// No description provided for @advertiseCtaButton.
  ///
  /// In ar, this message translates to:
  /// **'تحدث مع فريق الإعلانات'**
  String get advertiseCtaButton;

  /// No description provided for @advertiseCtaDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'التواصل يتم داخل التطبيق فقط · بدون واتساب أو روابط خارجية'**
  String get advertiseCtaDisclaimer;

  /// No description provided for @advertiseChatTeamName.
  ///
  /// In ar, this message translates to:
  /// **'فريق الإعلانات'**
  String get advertiseChatTeamName;

  /// No description provided for @advertiseChatOnline.
  ///
  /// In ar, this message translates to:
  /// **'متصل الآن'**
  String get advertiseChatOnline;

  /// No description provided for @advertiseChatPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر موضوع محادثتك'**
  String get advertiseChatPrompt;

  /// No description provided for @advertiseChatOpt1.
  ///
  /// In ar, this message translates to:
  /// **'أريد الإعلان لأول مرة'**
  String get advertiseChatOpt1;

  /// No description provided for @advertiseChatOpt2.
  ///
  /// In ar, this message translates to:
  /// **'أريد معرفة الأسعار'**
  String get advertiseChatOpt2;

  /// No description provided for @advertiseChatOpt3.
  ///
  /// In ar, this message translates to:
  /// **'أريد تجديد إعلان سابق'**
  String get advertiseChatOpt3;

  /// No description provided for @advertiseChatOpt4.
  ///
  /// In ar, this message translates to:
  /// **'أريد عرضًا إعلانيًا مخصصًا'**
  String get advertiseChatOpt4;

  /// No description provided for @advertiseChatOpt5.
  ///
  /// In ar, this message translates to:
  /// **'لدي تصميم جاهز'**
  String get advertiseChatOpt5;

  /// No description provided for @advertiseChatOpt6.
  ///
  /// In ar, this message translates to:
  /// **'أحتاج مساعدة في التصميم'**
  String get advertiseChatOpt6;

  /// No description provided for @advertiseChatPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'أو اكتب رسالتك هنا...'**
  String get advertiseChatPlaceholder;

  /// No description provided for @advertiseChatSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get advertiseChatSend;

  /// No description provided for @advertiseChatSentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الإرسال!'**
  String get advertiseChatSentTitle;

  /// No description provided for @advertiseChatSentSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سيتواصل معك فريق الإعلانات في أقرب وقت'**
  String get advertiseChatSentSubtitle;

  /// No description provided for @advertiseChatInquiryTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب إعلان'**
  String get advertiseChatInquiryTitle;

  /// No description provided for @advertiseMockupPromoBanner.
  ///
  /// In ar, this message translates to:
  /// **'🏆 خصم خاص على مستلزمات سباقات الحمام — اطلب الآن'**
  String get advertiseMockupPromoBanner;

  /// No description provided for @advertiseMockupAdLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعلان'**
  String get advertiseMockupAdLabel;

  /// No description provided for @advertiseMockupYourAdHere.
  ///
  /// In ar, this message translates to:
  /// **'إعلانك هنا'**
  String get advertiseMockupYourAdHere;

  /// No description provided for @advertiseMockupActiveAuctions.
  ///
  /// In ar, this message translates to:
  /// **'🏆 المزادات النشطة'**
  String get advertiseMockupActiveAuctions;

  /// No description provided for @advertiseMockupSupplementTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكملات الطيور الاحترافية'**
  String get advertiseMockupSupplementTitle;

  /// No description provided for @advertiseMockupSupplementSub.
  ///
  /// In ar, this message translates to:
  /// **'أفضل المنتجات لسباقاتك'**
  String get advertiseMockupSupplementSub;

  /// No description provided for @advertiseMockupProducts.
  ///
  /// In ar, this message translates to:
  /// **'🛒 المنتجات'**
  String get advertiseMockupProducts;

  /// No description provided for @advertiseMockupMedicineTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوية البيت الجوالة الصح'**
  String get advertiseMockupMedicineTitle;

  /// No description provided for @advertiseMockupMedicineSub.
  ///
  /// In ar, this message translates to:
  /// **'متوفر الآن في التطبيق'**
  String get advertiseMockupMedicineSub;

  /// No description provided for @advertiseMockupStationTitle.
  ///
  /// In ar, this message translates to:
  /// **'محطة الطيور الاحترافية'**
  String get advertiseMockupStationTitle;

  /// No description provided for @advertiseMockupStationSub.
  ///
  /// In ar, this message translates to:
  /// **'كل ما تحتاجه لسباقاتك في مكان واحد'**
  String get advertiseMockupStationSub;

  /// No description provided for @advertiseMockupPrice1.
  ///
  /// In ar, this message translates to:
  /// **'2,500 ج.م'**
  String get advertiseMockupPrice1;

  /// No description provided for @advertiseMockupPrice2.
  ///
  /// In ar, this message translates to:
  /// **'4,800 ج.م'**
  String get advertiseMockupPrice2;

  /// Title of the info card clarifying what a seller package covers
  ///
  /// In ar, this message translates to:
  /// **'نطاق الباقة'**
  String get packageScopeTitle;

  /// Label for the seller account row in the package scope card
  ///
  /// In ar, this message translates to:
  /// **'حساب البائع'**
  String get sellerAccountScopeLabel;

  /// Description of what the seller account covers
  ///
  /// In ar, this message translates to:
  /// **'المزادات والمنتجات والمتجر'**
  String get sellerAccountScopeDesc;

  /// Description of what Loft Manager covers
  ///
  /// In ar, this message translates to:
  /// **'إدارة اللوفت'**
  String get loftManagerScopeDesc;

  /// Badge shown next to an item included in the package
  ///
  /// In ar, this message translates to:
  /// **'متضمنة'**
  String get scopeIncludedBadge;

  /// Badge shown next to an item not covered, needing its own package
  ///
  /// In ar, this message translates to:
  /// **'باقة منفصلة'**
  String get scopeSeparatePackageBadge;

  /// Note clarifying points, pedigree, and Loft Manager packages are independent
  ///
  /// In ar, this message translates to:
  /// **'كل باقة (نقاط - Loft Manager) مستقلة عن الاخري'**
  String get packagesIndependenceNote;

  /// Note on the account type screen clarifying Loft Manager has its own package
  ///
  /// In ar, this message translates to:
  /// **'باقة Loft Manager منفصلة عن باقة البائع'**
  String get loftManagerSeparatePackageNote;

  /// Label before the hotline phone number in the drawer footer
  ///
  /// In ar, this message translates to:
  /// **'خط الساخن'**
  String get drawerHotlineLabel;

  /// Heading above the social media links in the drawer footer
  ///
  /// In ar, this message translates to:
  /// **'تابعنا'**
  String get drawerFollowUsTitle;

  /// Facebook social link label
  ///
  /// In ar, this message translates to:
  /// **'فيسبوك'**
  String get facebookLabel;

  /// Instagram social link label
  ///
  /// In ar, this message translates to:
  /// **'إنستجرام'**
  String get instagramLabel;

  /// No description provided for @chooseExportScope.
  ///
  /// In ar, this message translates to:
  /// **'اختر نطاق التصدير'**
  String get chooseExportScope;

  /// No description provided for @exportScopeTopTen.
  ///
  /// In ar, this message translates to:
  /// **'أفضل 10 فقط'**
  String get exportScopeTopTen;

  /// No description provided for @exportScopeCurrentTable.
  ///
  /// In ar, this message translates to:
  /// **'الجدول الحالي'**
  String get exportScopeCurrentTable;

  /// Market category: pigeon supplies
  ///
  /// In ar, this message translates to:
  /// **'مستلزمات الحمام'**
  String get marketCategorySupplies;

  /// Market category: accessories
  ///
  /// In ar, this message translates to:
  /// **'إكسسوارات'**
  String get marketCategoryAccessories;

  /// Market category: nutritional supplements
  ///
  /// In ar, this message translates to:
  /// **'المكملات الغذائية'**
  String get marketCategorySupplements;

  /// Market category: feed and grains
  ///
  /// In ar, this message translates to:
  /// **'الأعلاف والحبوب'**
  String get marketCategoryFeeds;

  /// Market category: pigeons for sale
  ///
  /// In ar, this message translates to:
  /// **'حمام للبيع'**
  String get marketCategoryBirdsForSale;

  /// Seller product category badge: birds
  ///
  /// In ar, this message translates to:
  /// **'طيور'**
  String get sellerCategoryBirds;

  /// Seller product category badge: supplies
  ///
  /// In ar, this message translates to:
  /// **'مستلزمات'**
  String get sellerCategorySupplies;

  /// Seller product status badge: sold
  ///
  /// In ar, this message translates to:
  /// **'مباع'**
  String get sellerStatusSold;

  /// Display name shown as the seller for products sold directly by the platform rather than an individual seller
  ///
  /// In ar, this message translates to:
  /// **'متجر بيجن بلانيت'**
  String get pigeonPlanetStoreLabel;

  /// Section label in the seller product form for configuring accepted payment methods
  ///
  /// In ar, this message translates to:
  /// **'طرق الدفع المتاحة للشراء'**
  String get paymentMethodsForBuyersLabel;

  /// Seller package points balance shown on the add/edit product form
  ///
  /// In ar, this message translates to:
  /// **'{remaining} نقطة متبقية · تكلفة المنتج: {cost} نقطة'**
  String packageRemainingPointsInfo(int remaining, int cost);

  /// Home seller-products section: how many products are shown out of the total
  ///
  /// In ar, this message translates to:
  /// **'عرض {shown} من {total} منتج'**
  String showingProductsCount(int shown, int total);

  /// Home seller-products section: button to view all products with total count
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع المنتجات ({count})'**
  String showAllProductsCount(int count);

  /// Confirmation dialog body when a seller deletes one of their products
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف \"{title}\"؟'**
  String deleteProductConfirm(String title);

  /// Tab label on a breeder/seller profile page listing their other rooms
  ///
  /// In ar, this message translates to:
  /// **'الغرف الأخرى'**
  String get otherRoomsTab;

  /// Profile page stat column label: count of active products
  ///
  /// In ar, this message translates to:
  /// **'منتجات نشطة'**
  String get activeProductsStatLabel;

  /// Profile page stat column label: count of active birds
  ///
  /// In ar, this message translates to:
  /// **'حمام نشط'**
  String get activeBirdsStatLabel;

  /// Profile page section title above the active-birds breakdown card
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحمام النشط'**
  String get activeBirdsBreakdownTitle;

  /// Profile page stat column label: total bird count
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحمام'**
  String get totalBirdsStatLabel;

  /// Profile page stat column label: birds listed on the market
  ///
  /// In ar, this message translates to:
  /// **'حمام السوق'**
  String get marketBirdsStatLabel;

  /// Profile page stat column label: birds listed in auctions
  ///
  /// In ar, this message translates to:
  /// **'حمام المزادات'**
  String get auctionBirdsStatLabel;

  /// Button on the Electronic Clocks Agents tab that opens the current user's own agent-request status page
  ///
  /// In ar, this message translates to:
  /// **'حالة طلب التوكيل'**
  String get myAgencyStatusEntryButton;

  /// App bar title for the page showing the user's own agent request(s) status
  ///
  /// In ar, this message translates to:
  /// **'حالة طلب التوكيل'**
  String get myAgencyStatusTitle;

  /// Agent request status badge: pending review
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get agentRequestStatusPending;

  /// Agent request status badge: approved, user is now an official agent
  ///
  /// In ar, this message translates to:
  /// **'مقبول — أنت وكيل معتمد'**
  String get agentRequestStatusApproved;

  /// Agent request status badge: rejected
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get agentRequestStatusRejected;

  /// Agent request status badge: agency ended/revoked
  ///
  /// In ar, this message translates to:
  /// **'تم إنهاء التوكيل'**
  String get agentRequestStatusRevoked;

  /// Label above the admin's note/reason on a reviewed agent request
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الإدارة'**
  String get agentRequestAdminNoteLabel;

  /// Button to withdraw a still-pending agent request
  ///
  /// In ar, this message translates to:
  /// **'سحب الطلب'**
  String get withdrawAgentRequestButton;

  /// Button to end an already-approved agency
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التوكيل'**
  String get endAgencyButton;

  /// Confirmation dialog message before withdrawing a pending agent request
  ///
  /// In ar, this message translates to:
  /// **'هل تريد سحب طلب التوكيل؟'**
  String get withdrawAgentRequestConfirm;

  /// Confirmation dialog message before ending an approved agency
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد أنك تريد إنهاء هذا التوكيل؟ يمكنك التقدم بطلب جديد لاحقاً.'**
  String get endAgencyConfirm;

  /// Snackbar shown after successfully withdrawing/ending an agent request
  ///
  /// In ar, this message translates to:
  /// **'تم إنهاء الطلب بنجاح'**
  String get agentRequestRevokedSuccess;

  /// Empty state on the my-agent-requests page when the user never applied
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلب توكيل حالياً'**
  String get noAgentRequestsYet;

  /// Title shown instead of the agent-request form when the user's request is already approved
  ///
  /// In ar, this message translates to:
  /// **'أنت وكيل بالفعل'**
  String get alreadyAgentTitle;

  /// Message shown instead of the agent-request form when the user is already an approved agent
  ///
  /// In ar, this message translates to:
  /// **'تم قبول طلب توكيلك لمحافظة {governorate}. لا يمكنك إرسال طلب توكيل آخر.'**
  String alreadyAgentMessage(String governorate);

  /// Title shown instead of the agent-request form when the user already has a pending request
  ///
  /// In ar, this message translates to:
  /// **'طلبك مُرسل بالفعل'**
  String get agentRequestAlreadySentTitle;

  /// Message shown instead of the agent-request form when the user already has a pending request
  ///
  /// In ar, this message translates to:
  /// **'طلب توكيلك لمحافظة {governorate} قيد المراجعة. سيتم إشعارك فور الرد عليه.'**
  String agentRequestAlreadySentMessage(String governorate);

  /// Entry button and title for the my-clock-orders status page
  ///
  /// In ar, this message translates to:
  /// **'طلباتي من الساعات'**
  String get myClockOrdersEntryButton;

  /// Empty state on the my-clock-orders page when the user never ordered a clock
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات ساعات حتى الآن'**
  String get noClockOrdersYet;

  /// Clock order status badge: waiting for buyer to submit/admin to review payment
  ///
  /// In ar, this message translates to:
  /// **'في انتظار الدفع'**
  String get clockOrderStatusAwaitingPayment;

  /// Clock payment request status badge: approved by admin
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get clockPaymentStatusApproved;

  /// Clock payment request status badge: rejected by admin
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get clockPaymentStatusRejected;

  /// Clock payment request status badge: pending admin review
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get clockPaymentStatusPending;

  /// Label above a clock order's payment request status on the my-clock-orders page
  ///
  /// In ar, this message translates to:
  /// **'طلب الدفع'**
  String get clockOrderPaymentRequestLabel;

  /// Confirmation dialog title before a user deletes their own comment
  ///
  /// In ar, this message translates to:
  /// **'حذف التعليق'**
  String get deleteCommentConfirmTitle;

  /// Confirmation dialog body before a user deletes their own comment
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف هذا التعليق؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteCommentConfirmBody;

  /// No description provided for @clockOrderCompletePaymentButton.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الدفع وأرسل الإثبات'**
  String get clockOrderCompletePaymentButton;

  /// No description provided for @clockOrderResubmitPaymentButton.
  ///
  /// In ar, this message translates to:
  /// **'أعد إرسال إثبات الدفع'**
  String get clockOrderResubmitPaymentButton;

  /// No description provided for @sendForReview.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمراجعة'**
  String get sendForReview;

  /// No description provided for @birdEditRequiresApprovalNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطائر معروض في السوق. ستُرسل تعديلاتك إلى الإدارة للمراجعة، وتبقى البيانات الحالية ظاهرة للمشترين حتى تتم الموافقة.'**
  String get birdEditRequiresApprovalNote;

  /// No description provided for @birdEditRequestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال التعديلات للمراجعة. سنُعلمك عند موافقة الإدارة.'**
  String get birdEditRequestSent;

  /// No description provided for @birdEditRequestPendingNote.
  ///
  /// In ar, this message translates to:
  /// **'تعديلاتك على هذا الطائر قيد مراجعة الإدارة. البيانات الحالية تبقى ظاهرة حتى تتم الموافقة.'**
  String get birdEditRequestPendingNote;

  /// No description provided for @birdEditRequestRejectedNote.
  ///
  /// In ar, this message translates to:
  /// **'رفضت الإدارة آخر تعديل طلبته على هذا الطائر.'**
  String get birdEditRequestRejectedNote;

  /// No description provided for @birdEditRequestRejectedWithReason.
  ///
  /// In ar, this message translates to:
  /// **'رفضت الإدارة آخر تعديل طلبته على هذا الطائر.\nالسبب: {reason}'**
  String birdEditRequestRejectedWithReason(String reason);

  /// No description provided for @birdEditRequestCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get birdEditRequestCancel;

  /// No description provided for @auctionTermsTitle.
  ///
  /// In ar, this message translates to:
  /// **'شروط المزاد'**
  String get auctionTermsTitle;

  /// No description provided for @auctionTermsHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب شروط المزاد التي تريدها...'**
  String get auctionTermsHint;

  /// No description provided for @editBirdPhotos.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصور'**
  String get editBirdPhotos;

  /// No description provided for @birdPhotosDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get birdPhotosDone;

  /// No description provided for @birdDeleteLockedNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف هذا الطائر لأنه معروض في السوق أو تم بيعه أو عليه طلب شراء. تواصل مع فريق الدعم.'**
  String get birdDeleteLockedNote;

  /// No description provided for @priceWithCurrency.
  ///
  /// In ar, this message translates to:
  /// **'السعر ({currency})'**
  String priceWithCurrency(String currency);

  /// No description provided for @noEarnRulesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طرق لكسب النقاط متاحة حالياً.'**
  String get noEarnRulesYet;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيتم فتح صفحة طلب حذف الحساب. ستحتاج إلى رقم هاتفك وكلمة المرور لتأكيد الطلب، ويتم حذف الحساب وبياناتك الشخصية نهائيًا خلال 30 يومًا.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get deleteAccountContinue;

  /// No description provided for @browseAsGuest.
  ///
  /// In ar, this message translates to:
  /// **'تصفح كضيف'**
  String get browseAsGuest;

  /// No description provided for @guestRestrictedTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل حساب للمتابعة'**
  String get guestRestrictedTitle;

  /// No description provided for @guestRestrictedBody.
  ///
  /// In ar, this message translates to:
  /// **'أنت تتصفح كضيف. لإتمام هذا الإجراء (المزايدة، الشراء، المحادثة أو إضافة طيور) يجب إنشاء حساب أو تسجيل الدخول.'**
  String get guestRestrictedBody;

  /// No description provided for @guestSignUpOrLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول / إنشاء حساب'**
  String get guestSignUpOrLogin;

  /// No description provided for @guestNotNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get guestNotNow;

  /// No description provided for @guestName.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get guestName;

  /// No description provided for @forgotPasswordSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPasswordSheetTitle;

  /// No description provided for @forgotPasswordSheetBody.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع فريق العمل عبر واتساب لاسترداد كلمة المرور، وسيساعدك الفريق خطوة بخطوة.'**
  String get forgotPasswordSheetBody;

  /// No description provided for @forgotPasswordWhatsappButton.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا على واتساب'**
  String get forgotPasswordWhatsappButton;

  /// No description provided for @forgotPasswordWhatsappMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا، نسيت كلمة المرور الخاصة بحسابي في تطبيق بيجن بلانيت وأحتاج المساعدة في استردادها.'**
  String get forgotPasswordWhatsappMessage;

  /// No description provided for @forgotPasswordContactUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'رقم الدعم غير متاح حاليًا. حاول مرة أخرى لاحقًا.'**
  String get forgotPasswordContactUnavailable;

  /// No description provided for @paymentMethodPaypal.
  ///
  /// In ar, this message translates to:
  /// **'باي بال'**
  String get paymentMethodPaypal;

  /// No description provided for @paymentMethodWesternUnion.
  ///
  /// In ar, this message translates to:
  /// **'ويسترن يونيون'**
  String get paymentMethodWesternUnion;

  /// No description provided for @paymentMethodUsdt.
  ///
  /// In ar, this message translates to:
  /// **'عملة رقمية (USDT)'**
  String get paymentMethodUsdt;

  /// No description provided for @paymentMethodAccountDetails.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الحساب (البريد أو الرقم أو العنوان)'**
  String get paymentMethodAccountDetails;

  /// No description provided for @searchAllBreeders.
  ///
  /// In ar, this message translates to:
  /// **'البحث في كل المربّين'**
  String get searchAllBreeders;

  /// No description provided for @pointsEarnedOnCompletionNote.
  ///
  /// In ar, this message translates to:
  /// **'تُكسب النقاط عند إتمام مزاد أو شراء منتج، وتبقى مسجّلة في رصيد نقاطك.'**
  String get pointsEarnedOnCompletionNote;

  /// No description provided for @noSellerPackageGateTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنت غير مشترك في باقة البائع'**
  String get noSellerPackageGateTitle;

  /// No description provided for @noSellerPackageGateMessage.
  ///
  /// In ar, this message translates to:
  /// **'اشترك في إحدى باقات البائع أولًا لتتمكن من إضافة مزاد أو منتج، ثم ارجع وأكمل.'**
  String get noSellerPackageGateMessage;

  /// No description provided for @buyerRedeemPackageTitle.
  ///
  /// In ar, this message translates to:
  /// **'استبدال النقاط بباقة بائع'**
  String get buyerRedeemPackageTitle;

  /// No description provided for @buyerRedeemPackageMessage.
  ///
  /// In ar, this message translates to:
  /// **'باقات البائع تُفعَّل على حساب البائع، ونقاط كل حساب منفصلة عن الآخر. لاستبدال نقاطك بباقة: انتقل إلى حساب البائع، ثم افتح شاشة النقاط واختر «استبدال النقاط بباقة».'**
  String get buyerRedeemPackageMessage;

  /// No description provided for @autoExtendOnMultiHint.
  ///
  /// In ar, this message translates to:
  /// **'في حالة المزايدة آخر 10 دقائق يتم تمديد المزاد 5 دقائق في كل مرة. المزاد المتعدد له مؤقت واحد، فيشمل التمديد كل الطيور فيه.'**
  String get autoExtendOnMultiHint;

  /// No description provided for @unpaidWinTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفائز لم يدفع — اختر ما تريد'**
  String get unpaidWinTitle;

  /// No description provided for @unpaidWinMessage.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الدفع وأُلغي فوز المشتري. حدّد ما تريد فعله بهذا الطير.'**
  String get unpaidWinMessage;

  /// No description provided for @unpaidWinSecondBidder.
  ///
  /// In ar, this message translates to:
  /// **'عرضه على المزايد التالي'**
  String get unpaidWinSecondBidder;

  /// No description provided for @unpaidWinSecondBidderHint.
  ///
  /// In ar, this message translates to:
  /// **'يُرسى على صاحب أعلى عرض متبقٍّ بنفس سعره، وتُعطى له مهلة دفع جديدة.'**
  String get unpaidWinSecondBidderHint;

  /// No description provided for @unpaidWinRelist.
  ///
  /// In ar, this message translates to:
  /// **'إعادة النشر'**
  String get unpaidWinRelist;

  /// No description provided for @unpaidWinRelistHint.
  ///
  /// In ar, this message translates to:
  /// **'الطير متاح الآن، وستنتقل لإنشاء مزاد جديد له.'**
  String get unpaidWinRelistHint;

  /// No description provided for @unpaidWinArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get unpaidWinArchive;

  /// No description provided for @unpaidWinArchiveHint.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الموضوع وإخفاء المزاد من القوائم عند انتهاء كل عناصره.'**
  String get unpaidWinArchiveHint;

  /// No description provided for @unpaidWinDone.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ قرارك'**
  String get unpaidWinDone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
