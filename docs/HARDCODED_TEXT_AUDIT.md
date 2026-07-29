# Hardcoded / Non-Localized Text Audit

Full-app scan of `lib/**` against the `flutter gen-l10n` setup (`lib/l10n/app_en.arb` / `app_ar.arb`, consumed via `AppLocalizations.of(context)`). Everything below is a string that bypasses that system — either a literal embedded directly in a widget, or a shared helper/model that returns a hardcoded language instead of a translation key. Excludes asset paths, route names, API field/enum keys, debug logs, and decorative glyphs.

## Severity overview

| Area | Status | Notes |
|---|---|---|
| `core/services/permission_service.dart` | 🔴 Critical | Shared permission dialog/snackbar used app-wide; no `AppLocalizations` import at all |
| `core/constants/app_strings.dart` + `core/utils/validators.dart` | 🔴 Critical | A second, parallel hardcoded-Arabic string catalog, wired into every form validator and most of `auth` |
| `core/error/exceptions.dart`, `core/error/failures.dart`, `core/network/dio_client.dart` | 🔴 Critical | Default fallback error messages shown via SnackBar across the whole app whenever the backend omits a message |
| Model `statusLabel`/`typeLabel` getters (`OrderModel`, `OrderItemModel`, `ComplaintModel`, `insights` package labels, etc.) | 🔴 Critical | Rendered directly in nearly every list/detail chip; bypass `AppLocalizations` entirely |
| `features/auctions` — entire "create auction" flow (single/pair/multi/racing pages + shared widgets) | 🔴 Critical | ~500+ hardcoded strings; the seller-facing auction creation flow is effectively 100% unlocalized |
| `features/pedigrees` | 🔴 Critical | ~19 files, 100+ strings; several files don't import `AppLocalizations` at all |
| `features/electronic_clocks`, `home`, `feed` | 🟠 High | Large secondary flows (agent request, clock detail/checkout, home sections, sellers list) mostly hardcoded |
| `features/point_purchases`, `subscription`, `transfers`, `seller_products` | 🟠 High | Every file in scope has gaps — titles, banners, CTA buttons |
| `features/profile`, `referrals`, `races`, `notifications` | 🟡 Medium | Scattered gaps, mostly dialogs/snackbars/labels |
| `core/constants/app_countries.dart` | 🟡 Medium | Country/city picker data is Arabic-only, no English variant |
| `home/view/pages/points_history_page.dart` | 🟡 Medium (pattern issue) | Uses manual `isAr ? 'x' : 'y'` ternaries instead of `AppLocalizations` — bilingual but outside the translation system/`.arb` catalog |
| `features/market`, `activity`, `splash`, `sponsors`, `support`, `insights` (widgets), `rooms` | 🟢 Clean | Fully localized, no findings |
| Demo/mock data (`auctions_demo_data.dart`, `auctions_mock_data.dart`, `home_mock_data.dart`) | ⚪ Lower priority | Arabic sample content (bird names, seller names, descriptions) — flag but verify these are still referenced before spending effort |

---

## lib/core

### core/services/permission_service.dart — no `AppLocalizations` import
- L83 `'الإذن مطلوب'` — dialog title
- L84 rationale text rendered as dialog content
- L88 `'إلغاء'` — dialog button
- L92 `'فتح الإعدادات'` — dialog button
- L104 rationale text rendered as SnackBar content
- L113 `'يحتاج التطبيق إذن الوصول إلى الصور لاختيار صورة من المعرض.'`
- L119 `'يحتاج التطبيق إذن الوصول إلى الكاميرا لالتقاط صورة.'`
- L126 `'يحتاج التطبيق إذن الوصول إلى الميكروفون لتسجيل الفيديو.'`

### core/constants/app_strings.dart — entire file, no `AppLocalizations`
- L69–78 validator errors consumed by `AppValidators`: `'هذا الحقل مطلوب'`, `'البريد الإلكتروني غير صحيح'`, `'كلمة المرور يجب أن تكون 8 أحرف على الأقل'`, `'كلمة المرور لا يمكن أن تكون أرقاماً فقط'`, `'كلمتا المرور غير متطابقتين'`, `'رقم الهاتف غير صحيح'`, `'اسم المستخدم يجب أن يكون 3 أحرف على الأقل'`, `'اسم المستخدم لا يتجاوز 150 حرفاً'`, `'يُسمح فقط بالحروف والأرقام والرموز: . @ + - _'`
- L5–65 remaining constants (`welcome`, `chooseAccountType`, `login`, `password`, hints, button labels, `appName`, `appTagline`, `trustedPlatform`, `termsLink`, `privacyLink`, etc.) — hardcoded Arabic, consumed throughout `auth` (see below)

### core/utils/validators.dart
- L7,12,19,26,32,40 `AppStrings.fieldRequired`
- L14 `AppStrings.invalidEmail`; L20 `passwordTooShort`; L21 `passwordAllNumeric`; L27 `passwordsDoNotMatch`; L35 `invalidPhone`; L42 `usernameTooShort`; L43 `usernameTooLong`; L44 `usernameInvalidChars`
- Every `TextFormField` using `AppValidators` shows hardcoded Arabic errors regardless of app locale.

### core/utils/auction_labels.dart
- L21 `'تحويل بنكي'`, L22 `'إنستاباي'`, L23 `'محفظة إلكترونية'` — payment-method display labels
- L28 `'إعادة فتح المزاد لمدة 6 ساعات'`, L29 `'ترسية الطير على المزايد السابق'` — auction failure-policy labels
  (inconsistent: `localizedAuctionType`/`localizedAuctionStatus` in the same file correctly use `AppLocalizations`)

### core/error/exceptions.dart — default `ApiException` messages
- L12 `'غير مصرح لك بهذا الإجراء'`, L17 `'لا تملك صلاحية الوصول'`, L22 `'المورد غير موجود'`, L34 `'حدث خطأ في الخادم'`, L39 `'تحقق من اتصالك بالإنترنت'`

### core/error/failures.dart — default `Failure` messages
- L12 `'حدث خطأ في الخادم'`, L16 `'تحقق من اتصالك بالإنترنت'`, L24 `'رقم الهاتف أو كلمة المرور غير صحيحة'`, L28 `'المورد غير موجود'`, L32 `'لا تملك صلاحية الوصول'`

### core/network/dio_client.dart
- L178 `String message = 'حدث خطأ غير متوقع';` — fallback when backend response has no `detail`/`message`/`error`, surfaces via SnackBar app-wide

### core/services/local_notification_service.dart
- L22 `channelName: 'إشعارات بيجن بلانت'`, L23 `channelDescription: 'إشعارات المزادات والرسائل والتحديثات'` — visible in Android system notification settings; no `BuildContext` available here so the fix needs a locale-read mechanism, not the usual context pattern

### core/constants/app_countries.dart
- L17–35 `AppCountry.name` — Arabic-only country names (`'مصر'`, `'السعودية'`, `'الإمارات'`, …)
- L38–96 `citiesByCountry` — Arabic-only city names (`'القاهرة'`, `'الجيزة'`, …)

Everything else in `core/` (widgets, theme, router, di, currency, most services) is clean.

---

## lib/features/auth

Heaviest use of the parallel `AppStrings` catalog instead of `AppLocalizations`.

### account_type_page.dart
`AppStrings.welcome/chooseAccountType/personalAccount/personalAccountSub/serviceProvider/serviceProviderSub/orText/alreadyHaveAccount/login/appName/appTagline/trustedPlatform/termsLink/privacyLink` — L29,38,49,50,66,67,88,102,120,165,174,279,295,303

### login_page.dart
- L28–33 six `_DemoAccount(label: 'عميل 1 — EG Pigeons', ...)` entries — demo-account chip labels
- L77 `AppStrings.loginSuccess` (SnackBar); L102 `login`; L111 `welcomeBack`; L121 `phoneNumber`; L122 `phoneHint`; L131 `password`; L132 `passwordHint`; L149 `forgotPassword`; L163 `login`
- L175 `'حسابات تجريبية'` — section header
- L206 `noAccount`; L216 `createNewAccount`

### widgets/country_city_picker.dart
`AppStrings.country/countryHint/city/cityHint/cityHintActive` — L46,52,78,87,94,112 (L152 `' *'` required-marker glyph, minor)

### widgets/register_header.dart
`AppStrings.agreeToTerms` (L76), `AppStrings.privacyPolicy` (L83)

### model/datasources/real_auth_remote_datasource.dart
- L39 `ForbiddenException('هذا التطبيق مخصص للمشترين والبائعين فقط')` — surfaced via SnackBar in `login_page.dart`

### model/datasources/auth_remote_datasource.dart (demo datasource)
- L61 `DemoException('رقم الهاتف أو كلمة المرور غير صحيحة')`

Clean: `app_text_field.dart`, `avatar_picker_widget.dart`, `upload_box_widget.dart`, `register_personal_page.dart`, `register_provider_page.dart`, bloc/state/repository files.

---

## lib/features/cart

UI pages are fully localized; gaps are entirely in models/bloc:

### model/order_model.dart — `statusLabel` getter
- L61 `'قيد الانتظار'`, L63 `'جارٍ التنفيذ'`, L65 `'مكتمل'`, L67 `'ملغى'`, L69 `'مقبول جزئياً'`

### model/order_item_model.dart — `statusLabel` getter
- L112 `'تمت الموافقة'`, L114 `'مرفوض'`, L116 `'في انتظار البائع'`, L118 `'بانتظار مراجعة الدفع'`, L120 `'جاهز للتسليم'`, L122 `'مكتمل'`, L124 `'ملغى'`

### viewmodel/cart_bloc.dart
- L306, L343 `'لم يتم العثور على طلب دفع معلق لهذا المنتج'` — bloc error, shown via SnackBar in `seller_orders_page.dart`

---

## lib/features/chat

### view/pages/chat_room_page.dart
- L130 `'جارٍ التحميل...'` (AppBar subtitle); L168/176 `'يجب متابعة البائع أولاً'` / `'تابع هذا البائع لتتمكن من التواصل معه'` (empty state); L185 `'العودة'` (button); L210 `'ابدأ المحادثة بإرسال رسالة'` (empty state)

### view/pages/conversations_page.dart
- L99 `'لا توجد محادثات بعد'`; L108 `'تواصل مع البائعين من صفحة ملفاتهم الشخصية'`

### model/datasources/real_chat_remote_datasource.dart
- L28,45,64,87,103 — `ApiException` messages: `'فشل تحميل المحادثات'`, `'فشل في بدء المحادثة'`, `'فشل تحميل الرسائل'`, `'فشل تحديث الرسائل'`, `'فشل في إرسال الرسالة'`

---

## lib/features/complaints

### view/pages/complaints_page.dart
- L163 `'طلب دفع #...'` embedded prefix; L220 `'لا توجد شكاوى حتى الآن'`

### view/pages/complaint_create_page.dart
- L261 `'طلب دفع #${request.id}'`

### view/pages/complaint_detail_page.dart
- L352 `'ملاحظة الإدارة'`

### model/complaint_model.dart
- L46 fallback title `'شكوى #${json['id']}'`
- `statusLabel` (L79–83): `'مفتوحة'`, `'قيد المراجعة'`, `'محلولة'`, `'مرفوضة'`, `'ملغاة'`
- `typeLabel` (L88–90): `'ما بعد البيع'`, `'دفع مرفوض'`, `'أخرى'`

### model/datasources/real_complaints_remote_datasource.dart
- L26,51,65,76,88 — `ApiException` messages for load/submit/cancel/reopen failures

---

## lib/features/activity
Clean — fully localized.

---

## lib/features/auctions

By far the largest gap in the app. The **entire "create auction" flow** — single, pair, multi, racing — is hardcoded Arabic with no localization, across both the pages and the shared `auction_create_widgets.dart`. Demo/mock data files add further volume but are sample content, not chrome.

### view/widgets/auction_create_widgets.dart (shared across all create-flow pages)
- L346 `'اختر صورة الغلاف'`; L400 `'تغيير'`; L474–477 gender ternary `'ذكر'/'أنثى'/'غير محدد'`
- L624–678 payment method labels/hints: `'تحويل بنكي'`, `'رقم الآيبان أو الحساب'`, `'إنستا باي'`, `'رقم الهاتف'`, `'محفظة نقدية'`, `'رقم المحفظة'`
- L695,700,732,734,769 deposit deadline/tier fields: `'موعد سداد الوديعة'`, `'اختر موعد الاستحقاق'`, `'مدة سداد العربون'`, helper text, `'عربون ${entry.value}%'`
- L805–814 failure-policy labels: `'في حال عدم دفع الفائز للعربون خلال 60 دقيقة'`, `'إعادة فتح المزاد لمدة قصيرة (6 ساعات)'`, `'ترسية الطير على المزايد السابق (بنفس سعره)'`
- L952–954 wallet provider names: `'فودافون'`, `'اتصالات'`, `'أورنج'`
- L1232 `isLastStep ? 'إنشاء المزاد' : 'التالي  ←'`; L1303/1313 success dialog text; L1338 `'الذهاب للرئيسية'`

### view/pages/auction_create_single_page.dart / _pair_page.dart / _multi_page.dart / _racing_page.dart
Same structural pattern repeated near-identically across all four pages (~45–70 hardcoded strings each, ~230 total):
- Validation error strings via `_showError(...)`/`SnackBar`: `'يرجى إدخال عنوان المزاد'`, `'يرجى إدخال الوصف'`, `'يرجى رفع صورة الغلاف'`, `'يرجى تحديد وقتي البدء والانتهاء'`, `'يجب أن يكون وقت الانتهاء بعد وقت البدء'`, `'يرجى إدخال الحد الأدنى للزيادة'`, `'يجب إضافة طائرين على الأقل'` (multi/racing), `'لا يمكن إضافة نفس رقم الحلقة أكثر من مرة'`, `'يرجى إدخال سعر صحيح'`, `'المهلة يجب أن تكون بين 3 و 5 دقائق'`, `'يرجى اختيار مدة سداد العربون'`, `'يرجى تحديد الإجراء عند عدم دفع العربون'`, `'يرجى إضافة طريقة دفع واحدة على الأقل'` (×2, main + entry deposit), `'يرجى إدخال مبلغ عربون دخول صحيح'`, `'فشل رفع صور طائر ...'`
- Section titles: `'معلومات المزاد'`, `'عنوان المزاد'`, `'الوصف'`, `'صورة الغلاف'`, `'التوقيت'`, `'وقت البدء'/'وقت الانتهاء'`, `'إعدادات المزايدة'`, `'الحد الأدنى للزيادة'`, `'الوسوم (اختياري)'`, `'الباقة'`, `'التمديد التلقائي'`, `'تمديد تلقائي'` + subtitle, `'شروط الدفع'`, `'مزاد مشروط'` + subtitle, `'عربون الدخول (شرط للمزايدة)'`, `'مبلغ عربون الدخول'`
- Page-specific: `auction_create_single_page.dart` L292 `'مزاد فردي'`; `_pair_page.dart` L745 `'مزاد زوجي'` + first/second-bird flow (L345–434: `'أضف الطائر الأول/الثاني'`, `'الطائر الأول/الثاني'`, `'تغيير'`); `_multi_page.dart` L358 `'مزاد متعدد'` + per-bird cards (L527–614); `_racing_page.dart` L394 `'مزاد سباق (One Loft Race)'` + race-record display (L804–831: `'أفضل ترتيب رسمي...'`, `'لا يوجد سجل سباقات رسمي...'`, `'التصنيف: ...'`)
- Full field-level detail available via `grep -n "'[؀-ۿ][^']*'" lib/features/auctions/view/pages/auction_create_*.dart` — ~230 lines total across the four files.

### view/pages/auction_bird_form_page.dart (add-bird sub-flow, used by create pages)
- L142,148 SnackBars: `'يجب إضافة $_minImages صور على الأقل'`, `'يجب تصوير فيديو الزاجل'`
- L182–410 all field labels/hints: `'المعلومات الأساسية'`, `'اسم الطائر'` (hint `'مثال: سبيد'`), `'رقم الحلقة'` (hint `'مثال: EG-2024-123456'`), `'الجنس'`, `'اللون'` (hint `'مثال: أبيض'`), `'السلالة'` (hint `'مثال: هومر'`), `'ملاحظات'`, `'بيانات السباق'`, `'التصنيف (اختياري)'` + `'اختر التصنيف'`, `'سجل السباقات السابقة (اختياري)'` + `'إضافة سجل سباق سابق'`, `'صور الطائر (مطلوب ... صور على الأقل)'`, `'إضافة صور'`, `'فيديو الزاجل (مطلوب)'`, `'إعادة تصوير الفيديو'/'تصوير فيديو الزاجل'`, `'حفظ الطائر'`
- L336,547 permission messages: `'لم يتم منح إذن الوصول إلى الصور'`, `'يرجى تفعيل الإذن من إعدادات التطبيق للمتابعة'` + `'فتح الإعدادات'`
- L683–695 gender labels `'ذكر'/'أنثى'/'غير محدد'`

### view/widgets/race_record_widgets.dart
- L116 SnackBar `'يرجى اختيار تاريخ السباق'`; L131 dialog title `'سجل سباق سابق'`; L141–186 field labels/validators (`'اسم السباق/المحطة'`, `'تاريخ السباق'` + `'اختر التاريخ'`, `'المسافة (كم) - اختياري'`, `'الترتيب/المركز'` + `'أدخل رقمًا صحيحًا أكبر من صفر'`, `'إلغاء'`, `'إضافة'`)

### view/pages/auction_type_select_page.dart
- L18–80 all card titles/descriptions: `'نوع المزاد'`, `'اختر نوع المزاد'`, `'حدد نوع المزاد الذي تريد إنشاءه'`, `'مزاد فردي'/'مزاد متعدد'/'مزاد زوجي'/'مزاد سباق (One Loft Race)'` + their descriptions

### view/pages/auction_won_page.dart (~48 occurrences)
- L48 AppBar `'نتيجة المزاد'`; L63 SnackBar `'تم إرسال إثبات العربون — بانتظار مراجعة البائع'`
- L121–232 status banners: `'لم يعد هذا الفوز نشطاً'`, `'العربون قيد المراجعة'`, `'تم رفض إثبات العربون'`, `'الطير محجوز باسمك 🎉'`, `'تم إتمام الشراء 🎉'`, `'حالة غير متاحة'` + all body text
- L318 `'مزايدتك الفائزة: '`; L381 `'انتهت المهلة'`; L418–437 deposit countdown labels; L580–618 tier/percent copy; L684–715 proof upload (`'اضغط لاختيار صورة أو ملف الإثبات'`, `'إرسال إثبات العربون'`); L863,947 `'تم نسخ رقم الحساب'`; L896 `'طرق الدفع المتاحة'`; L984–1029 payment summary labels; L1094 `'مزاد فوري — المطلوب دفع المبلغ كاملاً'`; L1146–1198 payment-proof dialog (`'إرسال إثبات الدفع'`, `'إلغاء'`, `'إرسال'`); L1277 `'عرض تفاصيل الدفع'`; L1385 `'إعادة المحاولة'`

### view/pages/entry_deposit_requests_page.dart (~18 occurrences)
- L37 AppBar `'طلبات عربون الدخول'`; L83 `'إعادة المحاولة'`; L99 `'لا توجد طلبات عربون دخول حتى الآن'`
- L147–171 reject dialog: `'رفض طلب عربون الدخول'`, `'سبب الرفض (اختياري)'`, `'إلغاء'`, `'رفض'`
- L181–183 status labels: `'بانتظار المراجعة'`, `'معتمد'`, `'مرفوض'`
- L205,235,241,248,266,290,312,344 row/action text: `'عميل'`, amount/method line, rejection reason, refund note, `'تعذر عرض صورة الإثبات'`, `'قبول'`, `'رفض'`, `'تحديد كمسترد'`

### view/pages/my_wins_page.dart
- L32 AppBar `'مزاداتي الفائزة'`; L65 `'إعادة المحاولة'`; L81 `'لم تفز بأي مزاد بعد'`; L112–119 status-chip switch: `'بانتظار العربون — 60 دقيقة'`, `'محجوز — بانتظار سداد المتبقي'`, `'مكتمل — تم نقل الملكية'`, `'بانتظار مراجعة الدفع'`, `'بانتظار الدفع الكامل'`, `'منتهي'`

### view/pages/seller_terms_page.dart
- L35 `'شروط البائع'`; L103,112 empty state; L124 `'أضف شرطاً'`; L184,190 tooltips `'تعديل'/'حذف'`; L291 `isEdit ? 'تعديل الشرط' : 'إضافة شرط جديد'`; L299–314 form labels/hints; L330 save button

### view/widgets/deposit_review_card.dart
- L60–97 reject dialog + status labels (`'رفض إثبات العربون'`, `'سبب الرفض (اختياري)'`, `'إلغاء'`, `'رفض'`, `'بانتظار مراجعتك'`, `'معتمد — الطير محجوز للفائز'`, `'مرفوض'`)
- L120–227 deposit summary/actions (`'العربون (عربون المزاد المشروط)'`, winner/tier/amount line, `'تعذر عرض صورة الإثبات'`, `'قبول وحجز الطير'`, `'رفض'`)

### view/widgets/entry_deposit_card.dart
- L82–202 status + CTA text (`'بانتظار موافقة البائع'`, `'تم القبول — يمكنك المزايدة الآن'`, `'مرفوض'`, `'عربون الدخول مطلوب للمزايدة'`, deadline/rejection lines, `'تقديم طلب عربون الدخول'/'إعادة تقديم الطلب'`)
- L285–330 payment sheet (`'تقديم طلب عربون الدخول'`, amount line, `'اختر طريقة الدفع'`, `'إرفاق إثبات الدفع'`, `'إرسال الطلب'`)

### view/pages/auction_item_detail_page.dart
- L218 `'تم إنهاء المزاد وترسية النتائج'`; L396 `'يجب الحصول على موافقة البائع على عربون الدخول قبل المزايدة'`; L439–442 CTA states (`'فزت بالمزاد — ادفع العربون الآن'`, `'الطير محجوز لك — أكمل السداد'`, `'فزت بالمزاد — أكمل الشراء'`); L757–760 end-auction confirm dialog

### view/pages/auction_detail_page.dart
- L570 `'شروط البائع'`

### view/widgets/auction_reviews_section.dart
- L127 `review.ownerType == 'Customer' ? 'م' : 'م'` — dead ternary (both branches identical), avatar-initial glyph

### model/datasources/real_auctions_remote_datasource.dart
- L343,385 `ServerException('تعذر رفع إثبات الدفع. حاول مرة أخرى.')`

### Demo/mock data (lower priority — verify still referenced before investing effort)
- `view/data/auctions_demo_data.dart` — 119 occurrences: bird names/colours, auction titles/descriptions, seller nicknames, bidder names
- `view/data/auctions_mock_data.dart` — 27 occurrences: sponsor names, bird name/breed/location, review text/roles/badges

---

## lib/features/pedigrees

Second-largest gap. Many files **don't import `AppLocalizations` at all**.

- **my_birds_page.dart**: AppBar `'طيوري'`, FAB `'إضافة طائر'`, `'مسح الفلاتر'`, count text, filter hints (`'الاسم'`, `'رقم الحلقة'`), dropdown items (`'كل الوظائف'`, `'كل الألوان'`), empty state, error fallback, retry button
- **pedigree_add_page.dart** (no import): validation snackbar, error fallback, AppBar `'إضافة شهادة نسب'`, info banner, section header, field labels/hints, save button (both states)
- **pedigree_bird_detail_page.dart** (no import): delete dialog title/content/buttons, 13 `_InfoRow` field labels (`'الاسم'`, `'رقم الحلقة'`, `'لون الحلقة'`, `'الأصل'`, `'الوظيفة'`, `'الحالة'`, `'الجنس'`, `'المالك'`, `'تاريخ الميلاد'`, `'تاريخ التحليق'`, `'الأب'`, `'الأم'`, `'ملاحظات'`), `'شجرة النسب'` button
- **pedigree_bird_form_page.dart** (no import): validation/error snackbars, AppBar title (add/edit), 12 `_Label` field labels, hints, parent-field labels (`'الأب'`, `'الأم'`), helper text, save button, `'اختر التاريخ'`
- **pedigree_detail_page.dart**: `'مراجعة الشجرة الكاملة'` button, OCR section headers/empty states, `'المراجعة اليدوية'`
- **pedigree_tree_add_page.dart**: validation snackbar, error fallback, AppBar title, step banner text, `'إضافة ${generation}'`, `'اختياري — اضغط للإضافة'`, `'السابق'/'التالي'/'حفظ الشجرة'`, bottom-sheet title, `'حفظ'`
- **pedigree_tree_page.dart**: export success/failure SnackBars, AppBar `'شجرة النسب'`, tooltip `'حفظ كصورة'`, FAB `'تعديل الشجرة'`, empty state, `'حفظ'`
- **pedigree_tree_review_page.dart**: 4 validation errors, AppBar `'مراجعة الشجرة الكاملة'`, info banner, `'حفظ الشجرة الكاملة'`, box card labels, dropdown label/item, field labels
- **pedigrees_page.dart**: empty state title/subtitle, document tile title
- **loft_bird_detail_page.dart**: FAB `'تعديل النسب'`, empty state, stat chip labels (`'الأجيال'`, `'الأسلاف'`, `'المربّي'`, `'السلالة'`), banner title/subtitle, generation chip text
- **widgets/customer_pedigrees_tab.dart**: AppBar `'شهادات النسب'`, button/chip `'عرض النسب'`, empty state, "how to access" cards (3× title+description)
- **widgets/seller_pedigrees_tab.dart**: AppBar `'PPS'`, FAB `'إضافة طائر'`, empty state title/subtitle
- **widgets/pedigree_node_card.dart**: 4 `_FieldRow` labels, `'إضافة سلف'` caption
- **widgets/pedigree_node_detail_sheet.dart**: tooltip `'تعديل'`, 6 `_InfoRow` labels, gender value text, `'نتائج السباق'`, sheet title, `'حفظ'`
- **widgets/pedigree_node_form.dart**: all field labels/hints (ring number, name, owner, breed, gender, race results), gender button labels (`'ذكر'/'أنثى'/'غير محدد'`)
- **widgets/pedigree_parent_field.dart**: placeholder text, search hint, empty search state
- **widgets/ring_number_field.dart**: segment hints (`'الاتحاد'`, `'السنة'`, `'الرقم'`), country search hint

Clean: `pigeon_colour_picker.dart`, `pedigree_status_badge.dart`.

---

## lib/features/pigeon_id

Core form/preview flow (`pigeon_id_form_page.dart`, `pigeon_id_preview_page.dart`) is fully localized; secondary screens are not:

- **bird_qr_scanner_page.dart**: L174 permission-denied message; L188 `'فتح الإعدادات'`
- **pigeon_id_card_page.dart**: L269 `'امسح للتحقق'`; L343 `'هوية رقمية موثّقة — كوكب الحمام'`; L433 `'العودة لطيوري'`; L550 `'وثائق النسب'`; L568 empty state
- **pigeon_id_photos_page.dart**: L137 info banner; L154 photo counter; L164 remaining-count text; L175 `'اكتمل الحد الأدنى'`
- **public_bird_page.dart**: L376 `'رمز التحقق الرقمي'`; L413 footer text (duplicate of card page)
- **zajel_scanner_page.dart**: L369–370 retry/settings button; L576,910,916,962,992,1000,1014 capture/processing/success flow text
- **widgets/pigeon_id_shared_widgets.dart**: L28 `'خطوة $current من $total'` — shared step-header, affects the whole flow

---

## lib/features/point_purchases

Every file in scope has gaps:
- **point_packages_page.dart**: purchase-request SnackBar, AppBar title/subtitle, error fallback, empty state, pending-request banner (title + interpolated body), retry button
- **widgets/point_package_card.dart**: `'اشترِ الآن'` button
- **widgets/point_purchase_proof_sheet.dart**: sheet title/subtitle, file-picker placeholder, `'تأكيد الطلب'` button

---

## lib/features/notifications
- **notification_router.dart**: L202,288 `'جارٍ التحميل…'`; L236,322 `'إعادة المحاولة'`
- **notifications_page.dart**: L185 `'قراءة الكل'`; L210 unread-count banner

## lib/features/payments
- **payment_request_detail_page.dart**: L326,402,416,424,425,431,437 — deposit-breakdown card labels (`'رقم المشتري'`, `'تفاصيل العربون'`, `'قيمة الفوز الكاملة'`, `'العربون المدفوع...'`, `'تاريخ دفع العربون'`, `'المتبقي (هذا الطلب)'`)

(`payment_proof_page.dart`, `payments_page.dart`, `payment_proof_sheet.dart` clean.)

## lib/features/market
Clean — fully localized.

---

## lib/features/profile
- **profile_page.dart**: SnackBar (photo update), `'تعديل الصورة'` link, rating-count suffix, stat labels (`'متوسط التقييم'`, `'عدد التقييمات'`), nav tile labels (`'الشكاوى'`, `'شهادات النسب'`, `'من أتابع'`, `'العروض والتخفيضات'`, `'سجل الكاش باك'`)
- **edit_profile_page.dart**: delete-profile dialog title/content, success SnackBar, `'حفظ التغييرات'`, danger-zone tile title/subtitle
- **create_room_page.dart**: success SnackBar, `'اسم الغرفة'` label, `'إرسال الطلب'` button
- **edit_room_page.dart**: success SnackBar, `'حفظ التعديلات'`
- **profile_switcher_page.dart**: load-error SnackBar, avatar-fallback `'؟'`, status chips (`'الحالية'`, `'قيد المراجعة'`), delete-room dialog (title/content/buttons), popup menu items (`'تعديل'`, `'حذف'`), `'إضافة غرفة جديدة'`

## lib/features/promotions
- **promotions_offers_page.dart**: expiry-text prefix, `'حد أدنى ...'`, empty state title/subtitle

(`cashback_history_page.dart`, `redeemable_offers_section.dart` clean.)

## lib/features/races
- **race_detail_page.dart**: export success/failure SnackBars, FAB label (both states), `'نتائج السباق'` header, hardcoded `'كم'` unit suffix, empty state
- **widgets/race_results_table.dart**: table headers (`'المركز'`, `'المتسابق / الحلقة'`, `'السرعة / المسافة'`), hardcoded unit suffixes `'م/ث'` and `'كم'`

(`races_page.dart`, `race_rank_badge.dart` clean.)

## lib/features/ratings
- **widgets/ratings_section.dart**: L164 empty state; **L199 mojibake bug** — `Text('Ø¹Ø±Ø¶ Ø§Ù„Ù…Ø²ÙŠØ¯')`, mangled encoding of "عرض المزيد" ("Show more") — hardcoded **and** broken, needs a real fix not just localization; L446,555 bottom-sheet titles

## lib/features/referrals
- **referrals_page.dart**: redeem-success SnackBar, card headings/subtitles (referral code, use-a-code), copy-link/copy-code SnackBars and buttons, expiry text, `'استخدام الكود'` button

## lib/features/rooms
Clean — thin wrapper, no text of its own.

---

## lib/features/electronic_clocks
- **agent_request_bloc.dart**: `'تعذّر تحميل البيانات'` error
- **clock_card.dart**: `'نفذ'` (out of stock)
- **agent_request_page.dart** (~41 occurrences): success/error SnackBars, step titles, full terms/acknowledgement paragraph, all field labels/hints (personal photo, full name, phone, WhatsApp, email, club name, bio), country/governorate dropdowns + validators, upload-state text (`'جاري الرفع...'`, `'تم الرفع بنجاح'`, `'اضغط لاختيار صورة'`), submit button
- **clock_detail_page.dart** (~36 occurrences): payment-method labels map, success/error SnackBars, `'رجوع'`, stock status, description/features headers, video CTA, price/quantity labels, order confirm button, image-upload dialog + errors, payment-proof sheet (title, subtitle, empty-methods message, method picker, upload state, note hint, validation errors, submit button), copy-data SnackBar
- **electronic_clocks_page.dart** (~14 occurrences): tabs (`'الساعات'`, `'الوكلاء'`), `'كل الماركات'` filter, AppBar title, search hint, count text, error fallback, empty states, `'اطلب أن تصبح وكيلاً'`, `'المتاح فقط'` toggle, no-agents empty state, retry button

## lib/features/feed
- **sellers_list_page.dart**: `'كل الدول'` filter, count text, header (`'الغرف'`, `'اكتشف الحسابات النشطة والمميزة'`), error state + retry
- **people_you_may_know_page.dart**: empty state title/subtitle, avatar-fallback `'؟'`
- **following_page.dart**: empty state title/subtitle, avatar-fallback `'؟'`
- **model/datasources/real_feed_remote_datasource.dart**: 11 `ApiException` messages (follow/unfollow seller & package, load followed packages/followers/suggestions/blocked/breeders/followed auctions, block/unblock)

## lib/features/home
- **model/seller_home_summary.dart**: L219 `'بدون باقة'` fallback
- **home_auctions_section.dart** / **home_active_auctions_section.dart**: search hint, count text, empty state, `'عرض جميع المزادات (...)'`
- **home_breeders_section.dart**: `'كل الدول'` filter, search hint, count text, empty state, avatar-fallback `'م'`
- **home_coming_soon_section.dart**: search hint, count text, empty state, `'عرض جميع المزادات (...)'`
- **home_seller_dashboard_section.dart**: `'اعرض جميع الاحصائيات'`
- **home_seller_market_auctions_section.dart** / **_products_section.dart**: search hints, count text, empty states, `'عرض جميع ...'`
- **home_store_birds_section.dart**: search hint, count text, empty states, `'عرض جميع الطيور (...)'`
- **home_drawer.dart**: nav item titles (`'نقل الملكية'`, `'تحكم الغرف'`, `'شروط البائع'`, `'سجل الملكية'`), language-toggle glyph (`isAr ? 'EN' : 'ع'`)
- **breeder_profile_page.dart**: avatar-fallback `'م'`
- **points_history_page.dart** — **pattern issue, not just missing keys**: implements its own bilingual switch via `isAr ? 'x' : 'y'` throughout (transaction type labels, ~13 source labels, ~11 explanation sentences, detail-row labels, empty state) instead of routing through `AppLocalizations`/the `.arb` files. Functionally bilingual today, but every one of these strings lives outside the translation catalog — untranslatable by a translator, inconsistent with the rest of the app, and doubles maintenance if new locales are ever added.
- **view/data/home_mock_data.dart** (43 occurrences, demo/sample content — verify still referenced): promo banners, breeder names/notes, bird names/origins, auction type/breed/description text

## lib/features/insights
- **model/seller_insights_model.dart**: package-tier labels `'بدون باقة'`, `'برونزي'`, `'فضي'`, `'ذهبي'`, `'بلاتيني'`

## lib/features/loyalty
- **seller_badges_page.dart**: L393 `'ينتهي ${date}'` prefix

## lib/features/lucky_wheel
- **lucky_wheel_spin_history_model.dart**: `'بدون جائزة'` fallback
- **lucky_wheel_history_page.dart**: empty state title/subtitle
- **real_lucky_wheel_datasource.dart**: 3 `ApiException` messages (load data, spin, load history)

---

## lib/features/seller_products
- **seller_product_card.dart**: tooltip `'نقل الملكية'`, duplicate delete-confirm dialogs (list + grid card), `'معروض'` badge
- **seller_product_form_page.dart**: upload-status text, `'عرض في المتجر'` toggle + description, no-active-package warning, `'اشترك'` button, points-remaining text (repeated for multi-package list)
- **seller_products_page.dart**: FAB `'إضافة منتج'`, header `'منتجاتي'`, count badge, `'عرض الكل'`, empty-state secondary text

## lib/features/subscription
- **packages_page.dart**: AppBar title/subtitle, empty state, section header, pending-request banner, current-package text, remaining-points label, expiry text, low-points warning, payment-proof sheet (title/description), `'تأكيد الطلب'` button

## lib/features/transfers
- **transfer_history_page.dart**: AppBar title (both branches), fallback item title, fallback profile name, empty state, default error text, retry button
- **transfer_detail_page.dart**: AppBar title, fallback title/name, 7 detail-row labels, `'ملاحظة'` section title
- **create_transfer_page.dart**: success SnackBar, AppBar title, subtitle, badge text, field labels/hints (recipient search, note), confirm button

## lib/features/splash, sponsors, support
Clean — fully localized (or no text at all, for `splash_page.dart`).

---

## Recurring anti-patterns worth fixing systemically (not just per-string)

1. **`AppStrings` (core/constants/app_strings.dart)** duplicates what `AppLocalizations` should own. Everything reading from it (mostly `auth`) needs to be re-pointed at `.arb` keys and the class retired.
2. **Model `statusLabel`/`typeLabel` getters** (`OrderModel`, `OrderItemModel`, `ComplaintModel`, `SellerInsightsModel` package tier, deposit/entry status switches scattered across `auctions`) hardcode Arabic in the data layer. These need either a `BuildContext`-aware mapping function in the view layer, or an enum + a widget-side lookup through `AppLocalizations`.
3. **Default fallback messages** in `exceptions.dart`, `failures.dart`, `dio_client.dart`, and most `ApiException(...)` throws across datasources are Arabic-only and surface directly via SnackBar/dialog. These are high-traffic (every network error path) and centralizing the fix (a localized default message resolved at the presentation layer, not the data layer) would fix dozens of scattered call sites at once.
4. **`points_history_page.dart`'s manual `isAr ? … : …` pattern** — works today but should be migrated to `AppLocalizations` so it's translator-editable and consistent with the rest of the app.
5. **Duplicated literals across near-identical pages** — the four `auction_create_*_page.dart` files repeat ~15 identical validation strings each; fixing via shared `.arb` keys (already partially done via `AcFieldLabel`/`AcTextInput` widgets) would collapse ~230 auctions findings into a much smaller set of shared keys.
