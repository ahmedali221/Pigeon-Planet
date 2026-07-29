import 'package:equatable/equatable.dart';

import '../locale/locale_service.dart';

abstract class Failure extends Equatable {
  final String _arMessage;
  final String? _enMessage;

  const Failure(this._arMessage, {String? messageEn}) : _enMessage = messageEn;

  String get message {
    final en = _enMessage;
    return (!LocaleService.isArabic && en != null) ? en : _arMessage;
  }

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'حدث خطأ في الخادم'])
      : super(message, messageEn: 'A server error occurred');
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'تحقق من اتصالك بالإنترنت'])
      : super(message, messageEn: 'Check your internet connection');
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message, {String? messageEn})
      : super(message, messageEn: messageEn);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String message = 'رقم الهاتف أو كلمة المرور غير صحيحة'])
      : super(message, messageEn: 'Incorrect phone number or password');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'المورد غير موجود'])
      : super(message, messageEn: 'Resource not found');
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([String message = 'لا تملك صلاحية الوصول'])
      : super(message, messageEn: 'You do not have permission to do this');
}
