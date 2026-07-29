import '../locale/locale_service.dart';

class ApiException implements Exception {
  final String _arMessage;
  final String? _enMessage;
  final int? statusCode;

  const ApiException(this._arMessage, {String? messageEn, this.statusCode})
      : _enMessage = messageEn;

  String get message {
    final en = _enMessage;
    return (!LocaleService.isArabic && en != null) ? en : _arMessage;
  }

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([String message = 'غير مصرح لك بهذا الإجراء'])
      : super(
          message,
          messageEn: 'You are not authorized to perform this action',
          statusCode: 401,
        );
}

class ForbiddenException extends ApiException {
  const ForbiddenException([
    String message = 'لا تملك صلاحية الوصول',
    String? messageEn,
  ]) : super(
          message,
          messageEn: messageEn ?? 'You do not have permission to do this',
          statusCode: 403,
        );
}

class NotFoundException extends ApiException {
  const NotFoundException([String message = 'المورد غير موجود'])
      : super(message, messageEn: 'Resource not found', statusCode: 404);
}

class ValidationException extends ApiException {
  final Map<String, dynamic> errors;

  const ValidationException(String message, {required this.errors, String? messageEn})
      : super(message, messageEn: messageEn, statusCode: 400);
}

class ServerException extends ApiException {
  const ServerException([
    String message = 'حدث خطأ في الخادم',
    String? messageEn,
  ]) : super(
          message,
          messageEn: messageEn ?? 'A server error occurred',
          statusCode: 500,
        );
}

class NetworkException extends ApiException {
  const NetworkException([String message = 'تحقق من اتصالك بالإنترنت'])
      : super(
          message,
          messageEn: 'Check your internet connection',
          statusCode: null,
        );
}
