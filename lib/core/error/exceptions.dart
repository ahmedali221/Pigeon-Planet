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
  const UnauthorizedException(String message, [String? messageEn])
      : super(message, messageEn: messageEn, statusCode: 401);
}

class ForbiddenException extends ApiException {
  const ForbiddenException(String message, [String? messageEn])
      : super(message, messageEn: messageEn, statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException(String message, [String? messageEn])
      : super(message, messageEn: messageEn, statusCode: 404);
}

class ValidationException extends ApiException {
  final Map<String, dynamic> errors;

  const ValidationException(super.message, {required this.errors, super.messageEn})
      : super(statusCode: 400);
}

class ServerException extends ApiException {
  const ServerException(String message, [String? messageEn])
      : super(message, messageEn: messageEn, statusCode: 500);
}

class NetworkException extends ApiException {
  const NetworkException([
    String message = 'تحقق من اتصالك بالإنترنت',
    String messageEn = 'Check your internet connection',
  ]) : super(message, messageEn: messageEn, statusCode: null);
}
