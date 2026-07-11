import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../support_contact_model.dart';

abstract class SupportRepository {
  Future<Either<Failure, SupportContactModel>> fetchContact();
  Future<Either<Failure, void>> sendMessage(String body);
}
