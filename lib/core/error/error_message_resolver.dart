import 'package:dio/dio.dart';

import '../locale/localized_text.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Single source of truth for turning any caught error into a message the
/// user should see — always prefers the real backend-derived text (already
/// localized per the current app language by [ApiException]/[Failure]) over
/// a generic fallback, so no call site needs to hand-roll its own generic
/// string or dump a raw `e.toString()`.
String resolveErrorMessage(Object error) {
  if (error is ApiException) return error.message;
  if (error is Failure) return error.message;
  if (error is DioException) {
    final inner = error.error;
    if (inner is ApiException) return inner.message;
    return localizedText(
      ar: 'تعذر الاتصال بالخادم، تحقق من اتصالك وحاول مرة أخرى',
      en: 'Could not reach the server, check your connection and try again',
    );
  }
  return localizedText(
    ar: 'حدث خطأ غير متوقع، حاول مرة أخرى',
    en: 'An unexpected error occurred, please try again',
  );
}
