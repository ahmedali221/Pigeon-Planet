import '../datasources/app_ads_remote_datasource.dart';
import '../popup_ad_model.dart';

abstract class AppAdsRepository {
  Future<List<String>> tickerMessages();
  Future<List<PopupAdModel>> popupAds(String screen);
}

/// Ads are decoration: any failure degrades to "nothing to show" so the
/// screens behind them never break.
class AppAdsRepositoryImpl implements AppAdsRepository {
  final AppAdsRemoteDataSource _remote;

  const AppAdsRepositoryImpl(this._remote);

  @override
  Future<List<String>> tickerMessages() async {
    try {
      return await _remote.fetchTickerMessages();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<PopupAdModel>> popupAds(String screen) async {
    try {
      return await _remote.fetchPopupAds(screen);
    } catch (_) {
      return const [];
    }
  }
}
