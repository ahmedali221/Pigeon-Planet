import '../popup_ad_model.dart';

abstract class AppAdsRemoteDataSource {
  /// Ticker messages (already in the caller's language), in display order.
  Future<List<String>> fetchTickerMessages();

  /// Active popup ads for one app screen (`home`, `auctions`, ...).
  Future<List<PopupAdModel>> fetchPopupAds(String screen);
}
