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

String paymentMethodLabel(String method, AppLocalizations l) => switch (method) {
  'bank_transfer' => l.paymentMethodBankTransfer,
  'instapay' => l.paymentMethodInstapay,
  'cash_wallet' => l.paymentMethodCashWallet,
  _ => method,
};

String failurePolicyLabel(String policy, AppLocalizations l) => switch (policy) {
  'reopen' => l.failurePolicyReopen,
  'second_bidder' => l.failurePolicySecondBidder,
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
