import '../seller_sponsor_model.dart';

abstract class SellerSponsorsRemoteDataSource {
  Future<List<SellerSponsorModel>> getMySponsors();
  Future<SellerSponsorModel> showSponsor(int id);
  Future<SellerSponsorModel> hideSponsor(int id);
}
