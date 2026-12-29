/// The Django backend raises validation errors via `gettext_lazy` but the
/// API is never sent an `Accept-Language` header, so it always answers in
/// English regardless of the app's active locale. This is a client-side
/// translation table for the backend error strings users actually hit, so
/// Arabic-locale users see them in Arabic instead of raw English.
///
/// Extend this map as new backend validation strings are hit in Arabic mode.
const Map<String, String> _enToAr = {
  // apps/pedigrees/serializers.py — PedigreeBirdSerializer
  'Sale price is required when status is Sold.':
      'سعر البيع مطلوب عندما تكون الحالة "مباع".',
  'Buyer name is required when status is Sold.':
      'اسم المشتري مطلوب عندما تكون الحالة "مباع".',
  'Buyer phone is required when status is Sold.':
      'رقم هاتف المشتري مطلوب عندما تكون الحالة "مباع".',
  'Point name is required when status is Active OLR or Lost OLR.':
      'اسم النقطة مطلوب عندما تكون الحالة "نشط في OLR" أو "مفقود في OLR".',

  // apps/pedigrees/services.py — PedigreeBirdValidator
  'Only active customer or seller profiles can create birds.':
      'فقط حسابات العميل أو البائع النشطة يمكنها إضافة الطيور.',
  'Birthday cannot be in the future.':
      'لا يمكن أن يكون تاريخ الميلاد في المستقبل.',
  'Record date cannot be in the future.':
      'لا يمكن أن يكون تاريخ التسجيل في المستقبل.',
  'A live pedigree bird with this ring number exists.':
      'يوجد طائر مسجّل بهذا الرقم الحلقي بالفعل.',
  'A bird cannot be its own father.': 'لا يمكن أن يكون الطائر أباً لنفسه.',
  'A bird cannot be its own mother.': 'لا يمكن أن يكون الطائر أماً لنفسها.',
  'Father and mother cannot be the same bird.':
      'لا يمكن أن يكون الأب والأم نفس الطائر.',
  'Parent bird was not found.': 'لم يتم العثور على طائر الأب أو الأم المحدد.',
  'Deleted parent birds cannot be used.':
      'لا يمكن استخدام طائر محذوف كأب أو أم.',
  'Father must be male when sex is known.':
      'يجب أن يكون الأب ذكراً، لكن الطائر المحدد كأب مسجّل أنثى. صحّح جنس ذلك الطائر الأب (وليس الطائر الحالي) أو اختر أباً آخر.',
  'Mother must be female when sex is known.':
      'يجب أن تكون الأم أنثى، لكن الطائر المحدد كأم مسجّل ذكراً. صحّح جنس ذلك الطائر الأم (وليس الطائر الحالي) أو اختر أماً أخرى.',
  'Parent birthday must be before child birthday.':
      'يجب أن يكون تاريخ ميلاد الأب أو الأم قبل تاريخ ميلاد الطائر.',
  'Parent relationship would create a cycle.':
      'هذا الاختيار يُنشئ حلقة نسب غير صالحة (الطائر يظهر كأحد أجداد نفسه).',

  // Generic DRF field-validation messages (any endpoint).
  'This field is required.': 'هذا الحقل مطلوب.',
  'This field may not be blank.': 'هذا الحقل لا يمكن أن يكون فارغاً.',
  'This field may not be null.': 'هذا الحقل لا يمكن أن يكون فارغاً.',
  'This field is not supported.': 'هذا الحقل غير مدعوم.',
  'Enter a valid URL.': 'أدخل رابطاً صحيحاً.',
  'Not found.': 'غير موجود.',
};

const Map<String, String> _arToEn = {
  // Loyalty and badge purchases.
  'الملف الشخصي غير موجود.': 'Profile not found.',
  'يجب أن ينتمي الملف الشخصي إلى المستخدم.':
      'The profile must belong to the user.',
  'يجب أن تكون النقاط أكبر من 0.': 'Points must be greater than zero.',
  'السبب مطلوب.': 'A reason is required.',
  'نوع الشارة غير موجود.': 'Badge type not found.',
  'هذه الشارة غير متاحة لنوع الملف الشخصي هذا.':
      'This badge is not available for this profile type.',
  'رصيد النقاط غير كافٍ لإتمام هذا الإجراء.':
      'Your points balance is not sufficient for this action.',
  'نوع غير مدعوم.': 'Unsupported type.',
  'تم استخدام مفتاح العملية هذا مسبقًا في عملية مختلفة.':
      'This operation key was already used for a different transaction.',
  'الشارة غير موجودة.': 'Badge not found.',
  'لا يمكن شراء هذه الشارة.': 'This badge cannot be purchased.',
  'أنت تمتلك هذه الشارة بالفعل.': 'You already own this badge.',
  'يوجد بالفعل طلب شراء معلق لهذه الشارة.':
      'A pending purchase request already exists for this badge.',
  'باقة النقاط غير موجودة.': 'Points package not found.',
  'إثبات الدفع مطلوب.': 'Payment proof is required.',
  'لا يمكن اعتماد إلا الطلبات المعلقة.':
      'Only pending requests can be approved.',
  'لا يمكن رفض إلا الطلبات المعلقة.': 'Only pending requests can be rejected.',
  'لا يمكن لملفات المدير شراء النقاط.':
      'Manager profiles cannot purchase points.',
  'يمكن لملفات المشتري فقط شراء النقاط باستخدام الكاشباك.':
      'Only customer profiles can buy points with cashback.',

  // Lucky Wheel.
  'عدد المحاولات يجب أن يكون أكبر من صفر.':
      'The number of attempts must be greater than zero.',
  'هذا الحقل مطلوب.': 'This field is required.',
  'لا توجد محاولات متاحة لعجلة الحظ.': 'No Lucky Wheel attempts are available.',
  'لا توجد جوائز مضبوطة لعجلة الحظ.':
      'No Lucky Wheel prizes have been configured.',
  'الجائزة المختارة لم تعد متاحة.':
      'The selected prize is no longer available.',
  'نوع الجائزة غير مدعوم.': 'This prize type is not supported.',

  // apps/subscriptions/services.py — PedigreeEntitlementService
  'يجب الاشتراك لتوليد شهادات النسب.':
      'You need an active subscription to generate pedigree certificates.',
  'هذا القالب غير متاح في اشتراكك الحالي.':
      'This template is not available on your current subscription.',
};

/// Translates a (possibly multi-line — `dio_client.dart` joins DRF
/// field-errors with `\n`) backend error message to Arabic where a known
/// translation exists; unrecognized lines pass through unchanged.
String translateBackendMessage(String message) {
  return message
      .split('\n')
      .map((line) => _enToAr[line.trim()] ?? line)
      .join('\n');
}

/// Translates known Arabic API errors for English-locale users. Dynamic or
/// user-authored content intentionally passes through unchanged.
String translateBackendMessageToEnglish(String message) {
  return message
      .split('\n')
      .map((line) => _arToEn[line.trim()] ?? line)
      .join('\n');
}
