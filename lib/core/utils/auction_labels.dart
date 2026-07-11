import '../../l10n/app_localizations.dart';

String localizedAuctionType(String type, AppLocalizations l) {
  switch (type) {
    case 'single':
      return l.auctionTypeSingle;
    case 'multi':
      return l.auctionTypeMulti;
    case 'pair':
      return l.auctionTypePair;
    case 'breeding':
      return l.auctionTypeBreeding;
    case 'racing':
      return l.auctionTypeRacing;
    default:
      return type.isNotEmpty ? type : l.auctionTypeDefault;
  }
}

String paymentMethodLabel(String method) => switch (method) {
  'bank_transfer' => 'تحويل بنكي',
  'instapay' => 'إنستاباي',
  'cash_wallet' => 'محفظة إلكترونية',
  _ => method,
};

String failurePolicyLabel(String policy) => switch (policy) {
  'reopen' => 'إعادة فتح المزاد لمدة 6 ساعات',
  'second_bidder' => 'ترسية الطير على المزايد السابق',
  _ => policy,
};

String localizedAuctionStatus(String status, AppLocalizations l) {
  switch (status) {
    case 'active':
      return l.statusActive;
    case 'ended':
      return l.statusEnded;
    case 'cancelled':
      return l.statusCancelled;
    case 'closed':
      return l.statusClosed;
    default:
      return status;
  }
}
