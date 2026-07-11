import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'seller_sponsor_model.dart';

abstract class SellerSponsorsRepository {
  Future<Either<Failure, List<SellerSponsorModel>>> getMySponsors();
  Future<Either<Failure, SellerSponsorModel>> showSponsor(int id);
  Future<Either<Failure, SellerSponsorModel>> hideSponsor(int id);
}
