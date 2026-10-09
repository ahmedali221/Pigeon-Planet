import '../locale/locale_service.dart';

class ApiException implements Exception {
  final String? _arMessage;
  final String? _enMessage;
  final int? statusCode;

  const ApiException(String? message, {String? messageEn, this.statusCode})
      : _arMessage = message,
        _enMessage = messageEn;

  /// Resolves to whichever slot matches the current locale, falling back to
  /// the other slot (never both null in practice, but defensive) so a
  /// single already-localized message — e.g. one produced upstream by
  /// DioClient's backend-message mapping — always surfaces, in either
  /// language, instead of being silently replaced by a generic default.
  String get message {
    if (LocaleService.isArabic) {
      return _arMessage ?? _enMessage ?? 'حدث خطأ غير متوقع';
    }
    return _enMessage ?? _arMessage ?? 'An unexpected error occurred';
  }

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(String super.message, [String? messageEn])
      : super(messageEn: messageEn, statusCode: 401);
}

class ForbiddenException extends ApiException {
  const ForbiddenException(String super.message, [String? messageEn])
      : super(messageEn: messageEn, statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException(String super.message, [String? messageEn])
      : super(messageEn: messageEn, statusCode: 404);
}

class ValidationException extends ApiException {
  final Map<String, dynamic> errors;

  const ValidationException(super.message, {required this.errors, super.messageEn})
      : super(statusCode: 400);
}

class ServerException extends ApiException {
  const ServerException(String super.message, [String? messageEn])
      : super(messageEn: messageEn, statusCode: 500);
}

/// Thrown only by the register→auto-login flow: the registration POST
/// already committed the account server-side, and just the follow-up
/// login call failed (after a retry). Carries its own message so the UI
/// never shows a plain "error" for an account that actually exists.
class RegisteredButAutoLoginFailedException extends ApiException {
  const RegisteredButAutoLoginFailedException()
      : super(
          'تم إنشاء حسابك بنجاح، برجاء تسجيل الدخول يدوياً',
          messageEn:
              'Your account was created successfully. Please log in manually.',
        );
}

class NetworkException extends ApiException {
  const NetworkException([
    String super.message = 'تحقق من اتصالك بالإنترنت',
    String messageEn = 'Check your internet connection',
  ]) : super(messageEn: messageEn, statusCode: null);
}
