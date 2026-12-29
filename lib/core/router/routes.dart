abstract final class AppRoutes {
  static const loading = '/loading';
  static const auth = '/auth';
  static const home = '/home';
  static const auctions = '/auctions';
  static const market = '/market';
  static const rooms = '/rooms';
  static const races = '/races';
  static const clocks = '/clocks';
  static const pedigrees = '/pedigrees';

  /// Invite link opened from outside the app: `/referrals/<code>`.
  static const referralLink = '/referrals/:code';
}
