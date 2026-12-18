import '../../l10n/app_localizations.dart';
import '../locale/localized_text.dart';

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
  'paypal' => l.paymentMethodPaypal,
  'western_union' => l.paymentMethodWesternUnion,
  'usdt' => l.paymentMethodUsdt,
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

const _auctionEventLabels = <String, ({String ar, String en})>{
  'created': (ar: 'تم إنشاء المزاد', en: 'Auction created'),
  'published': (ar: 'تم نشر المزاد', en: 'Auction published'),
  'started': (ar: 'بدأ المزاد', en: 'Auction started'),
  'bid_placed': (ar: 'تمت مزايدة', en: 'Bid placed'),
  'auto_extended': (ar: 'تم تمديد المزاد تلقائيًا', en: 'Auto-extended'),
  'item_sold': (ar: 'تم بيع الطائر', en: 'Item sold'),
  'item_withdrawn': (ar: 'تم سحب الطائر', en: 'Item withdrawn'),
  'item_cancelled': (ar: 'تم إلغاء الطائر', en: 'Item cancelled'),
  'auction_ended': (ar: 'انتهى المزاد', en: 'Auction ended'),
  'cancelled': (ar: 'تم إلغاء المزاد', en: 'Auction cancelled'),
  'deposit_proof_submitted': (
    ar: 'تم رفع إثبات العربون',
    en: 'Deposit proof submitted',
  ),
  'deposit_proof_approved': (
    ar: 'تم قبول إثبات العربون',
    en: 'Deposit proof approved',
  ),
  'deposit_proof_rejected': (
    ar: 'تم رفض إثبات العربون',
    en: 'Deposit proof rejected',
  ),
  'deposit_window_started': (
    ar: 'بدأت مهلة دفع العربون',
    en: 'Deposit window started',
  ),
  'item_reserved': (ar: 'تم حجز الطائر (دُفع العربون)', en: 'Item reserved'),
  'win_cancelled_nonpayment': (
    ar: 'أُلغي الفوز لعدم الدفع',
    en: 'Win cancelled — non-payment',
  ),
  'awarded_second_bidder': (
    ar: 'تم المنح للمزايد الثاني',
    en: 'Awarded to second bidder',
  ),
  'auction_reopened': (ar: 'أُعيد فتح المزاد', en: 'Auction reopened'),
  'auction_reactivated': (ar: 'أُعيد تفعيل المزاد', en: 'Auction reactivated'),
  'deposit_forfeited': (ar: 'صودر العربون', en: 'Deposit forfeited'),
  'bidder_banned': (ar: 'تم حظر مزايد', en: 'Bidder banned'),
  'target_reached': (ar: 'تم بلوغ مستهدف الإدارة', en: 'Admin target reached'),
  'raffle_drawn': (ar: 'تم السحب الإلكتروني', en: 'Raffle drawn'),
  'raffle_skipped_no_bidders': (
    ar: 'لم يُجرَ السحب (لا يوجد مزايدون)',
    en: 'Raffle skipped (no bidders)',
  ),
  'silent_reserve_not_met': (
    ar: 'لم يبلغ السعر الاحتياطي',
    en: 'Reserve price not met',
  ),
};

/// Auction event title in the app language. The server sends English-only
/// display text, so the title is resolved from the event type; unknown types
/// fall back to whatever the server sent.
String localizedAuctionEventType(String eventType, String serverDisplay) {
  final label = _auctionEventLabels[eventType];
  if (label != null) return localizedText(ar: label.ar, en: label.en);
  return serverDisplay.isNotEmpty ? serverDisplay : eventType;
}
