import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection.dart';
import '../../auctions/model/auctions_repository.dart';
import '../../auctions/view/pages/auction_detail_page.dart';
import '../../auctions/view/pages/auction_item_detail_page.dart';
import '../../auctions/view/pages/auction_won_page.dart';
import '../../auctions/view/pages/entry_deposit_requests_page.dart';
import '../../auctions/viewmodel/auctions_bloc.dart';
import '../../auth/viewmodel/auth_bloc.dart';
import '../../chat/view/pages/chat_room_page.dart';
import '../../chat/viewmodel/chat_bloc.dart';
import '../../feed/viewmodel/feed_bloc.dart';
import '../../payments/view/pages/payments_page.dart';
import '../../subscriptions/view/pages/my_subscription_page.dart';
import '../../transfers/view/pages/loft_addition_requests_page.dart';
import '../model/notification_model.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// يوجّه الضغط على الإشعار إلى الشاشة الصحيحة حسب نوعه.
///
/// - إشعارات الفوز/العربون للعميل → صفحة «نتيجة المزاد»
/// - إشعارات البائع (عربون مستلم، انتهاء المزاد…) → تفاصيل المزاد/العنصر
/// - إشعار اعتماد طلب الدفع → دردشة مباشرة مع الطرف الآخر (بائع/مشترٍ)
/// - باقي إشعارات طلبات الدفع → قائمة طلبات الدفع
class NotificationRouter {
  const NotificationRouter._();

  /// Returns true when the notification opened a screen.
  static bool open(BuildContext context, NotificationModel notification) {
    final type = notification.type;
    final objectId = notification.objectId;
    final isSeller = _isSeller(context);

    switch (type) {
      // ── الفائز: صفحة الفوز ─────────────────────────────────────────────
      case NotificationType.auctionWon:
      case NotificationType.depositProofApproved:
      case NotificationType.depositProofRejected:
      case NotificationType.auctionAwardedSecondBidder:
      case NotificationType.auctionWinCancelled:
      case NotificationType.depositForfeited:
        final itemId = _itemIdOf(notification);
        if (itemId == null) return false;
        if (isSeller &&
            type != NotificationType.auctionWon &&
            type != NotificationType.depositProofApproved &&
            type != NotificationType.depositProofRejected) {
          _openItemDetail(context, itemId);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AuctionWonPage(itemId: itemId)),
          );
        }
        return true;

      // ── البائع: مراجعة العربون على صفحة العنصر ─────────────────────────
      case NotificationType.depositProofSubmitted:
        final itemId = _itemIdOf(notification);
        if (itemId == null) return false;
        _openItemDetail(context, itemId);
        return true;

      // ── البائع: نتائج/إعادة فتح المزاد ─────────────────────────────────
      case NotificationType.auctionEnded:
      case NotificationType.auctionReopened:
        final auctionId =
            (notification.metadata['auction_id'] as num?)?.toInt() ?? objectId;
        if (auctionId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AuctionDetailPage(auctionId: auctionId),
          ),
        );
        return true;

      // ── البائع: مراجعة طلبات عربون الدخول ──────────────────────────────
      case NotificationType.entryDepositSubmitted:
        final auctionId =
            (notification.metadata['auction_id'] as num?)?.toInt() ?? objectId;
        if (auctionId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _EntryDepositAuctionLoaderPage(auctionId: auctionId),
          ),
        );
        return true;

      // ── العميل: نتيجة طلب عربون الدخول — يفتح تفاصيل المزاد ─────────────
      case NotificationType.entryDepositApproved:
      case NotificationType.entryDepositRejected:
        final auctionId =
            (notification.metadata['auction_id'] as num?)?.toInt() ?? objectId;
        if (auctionId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AuctionDetailPage(auctionId: auctionId),
          ),
        );
        return true;

      case NotificationType.auctionBidPlaced:
        final itemId = (notification.metadata['auction_item_id'] as num?)
            ?.toInt();
        if (itemId == null) return false;
        _openItemDetail(context, itemId);
        return true;

      // ── طلب دفع مُعتمد: فتح الدردشة مع الطرف الآخر مباشرة للتنسيق ───────
      case NotificationType.paymentRequestApproved:
        final actor = notification.actorProfile;
        if (actor == null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PaymentsPage()),
          );
          return true;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => sl<ChatBloc>()
                ..add(
                  ChatStarted(profileType: isSeller ? 'Seller' : 'Customer'),
                ),
              child: ChatRoomPage(
                receiverProfileId: actor.id,
                partnerNickname: actor.nickname ?? '',
              ),
            ),
          ),
        );
        return true;

      // ── طلبات الدفع (منشأ/مرفوض) ─────────────────────────────────────────
      case NotificationType.paymentRequestCreated:
      case NotificationType.paymentRequestRejected:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentsPage()),
        );
        return true;

      // ── نتيجة طلب اشتراك النسب (تفعيل/إلغاء) ─────────────────────────────
      case NotificationType.subscriptionRequestApproved:
      case NotificationType.subscriptionRequestRejected:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
        );
        return true;

      // ── طلبات إضافة طائر إلى اللوفت عبر مسح QR ───────────────────────────
      // الطلب الوارد يفتح تبويب "واردة" للمالك؛ نتيجة الموافقة/الرفض تفتح
      // تبويب "مرسلة" لصاحب الطلب نفسه.
      case NotificationType.loftAdditionRequested:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoftAdditionRequestsPage()),
        );
        return true;
      case NotificationType.loftAdditionApproved:
      case NotificationType.loftAdditionRejected:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const LoftAdditionRequestsPage(initialTabIsSent: true),
          ),
        );
        return true;

      default:
        return false;
    }
  }

  static int? _itemIdOf(NotificationModel notification) {
    if (notification.objectType == 'auction_item') return notification.objectId;
    return (notification.metadata['auction_item_id'] as num?)?.toInt();
  }

  static bool _isSeller(BuildContext context) {
    final state = context.read<AuthBloc>().state;
    if (state is AuthSuccess) return state.user.isSeller;
    if (state is AuthSwitchingProfile) return state.user.isSeller;
    if (state is AuthProfileSwitchFailure) return state.user.isSeller;
    return false;
  }

  static void _openItemDetail(BuildContext context, int itemId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _AuctionItemLoaderPage(itemId: itemId)),
    );
  }
}

/// يحمّل العنصر ومزاده ثم يفتح صفحة تفاصيل العنصر — يُستخدم للوصول العميق
/// من الإشعارات حيث لا تتوفر النماذج جاهزة.
class _AuctionItemLoaderPage extends StatefulWidget {
  final int itemId;
  const _AuctionItemLoaderPage({required this.itemId});

  @override
  State<_AuctionItemLoaderPage> createState() => _AuctionItemLoaderPageState();
}

class _AuctionItemLoaderPageState extends State<_AuctionItemLoaderPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final repository = sl<AuctionsRepository>();
    final itemResult = await repository.getAuctionItemDetail(widget.itemId);
    await itemResult.fold((f) async => setState(() => _error = f.message), (
      item,
    ) async {
      final auctionResult = await repository.getAuctionDetail(item.auctionId);
      if (!mounted) return;
      auctionResult.fold((f) => setState(() => _error = f.message), (auction) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => sl<AuctionsBloc>()),
                BlocProvider(
                  create: (_) => sl<FeedBloc>()..add(const FeedStarted()),
                ),
              ],
              child: AuctionItemDetailPage(
                auction: auction,
                item: item,
                showAuctionDetails: true,
              ),
            ),
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          l.migratedText118,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator(color: AppColors.primary)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _load,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(l.retry),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// يحمّل المزاد ثم يفتح صفحة طلبات عربون الدخول — يُستخدم للوصول العميق
/// من إشعار "طلب عربون دخول جديد" حيث لا يتوفر النموذج جاهزاً.
class _EntryDepositAuctionLoaderPage extends StatefulWidget {
  final int auctionId;
  const _EntryDepositAuctionLoaderPage({required this.auctionId});

  @override
  State<_EntryDepositAuctionLoaderPage> createState() =>
      _EntryDepositAuctionLoaderPageState();
}

class _EntryDepositAuctionLoaderPageState
    extends State<_EntryDepositAuctionLoaderPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final repository = sl<AuctionsRepository>();
    final result = await repository.getAuctionDetail(widget.auctionId);
    if (!mounted) return;
    result.fold((f) => setState(() => _error = f.message), (auction) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => EntryDepositRequestsPage(auction: auction),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          l.migratedText118,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator(color: AppColors.primary)
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _load,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(l.retry),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
