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
  const ServerFailure([super.message = 'حدث خطأ في الخادم'])
      : super(messageEn: 'A server error occurred');
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تحقق من اتصالك بالإنترنت'])
      : super(messageEn: 'Check your internet connection');
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.messageEn});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'رقم الهاتف أو كلمة المرور غير صحيحة'])
      : super(messageEn: 'Incorrect phone number or password');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'المورد غير موجود'])
      : super(messageEn: 'Resource not found');
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'لا تملك صلاحية الوصول'])
      : super(messageEn: 'You do not have permission to do this');
}
