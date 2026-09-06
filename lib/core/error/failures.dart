import 'package:equatable/equatable.dart';

import '../locale/locale_service.dart';

abstract class Failure extends Equatable {
  final String? _arMessage;
  final String? _enMessage;

  const Failure([String? message, String? messageEn])
      : _arMessage = message,
        _enMessage = messageEn;

  /// Resolves to whichever slot matches the current locale, falling back to
  /// the other slot, then to a generic message — never a hardcoded default
  /// that could override an already-localized backend message passed in by
  /// a repository's `_map(ApiException)` (see e.g. auctions_repository_impl).
  String get message {
    if (LocaleService.isArabic) {
      return _arMessage ?? _enMessage ?? 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }
    return _enMessage ?? _arMessage ?? 'An unexpected error occurred, please try again';
  }

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message, super.messageEn]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message, super.messageEn]);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message, super.messageEn]);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message, super.messageEn]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message, super.messageEn]);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message, super.messageEn]);
}
