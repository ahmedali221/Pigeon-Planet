import '../sponsor_model.dart';

abstract class SponsorsRemoteDataSource {
  Future<List<SponsorModel>> getSponsors({int? sellerId});
}
