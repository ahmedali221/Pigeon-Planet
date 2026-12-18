import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection.dart';
import '../../auctions/model/auctions_repository.dart';
import '../../auctions/view/pages/auction_detail_page.dart';
import '../../auctions/view/pages/auction_item_detail_page.dart';
import '../../auctions/view/pages/auction_won_page.dart';
import '../../auctions/viewmodel/auctions_bloc.dart';
import '../../auth/viewmodel/auth_bloc.dart';
import '../../cart/view/pages/order_detail_page.dart';
import '../../cart/viewmodel/cart_bloc.dart';
import '../../chat/view/pages/chat_room_page.dart';
import '../../chat/viewmodel/chat_bloc.dart';
import '../../advertise/view/pages/ad_request_detail_page.dart';
import '../../complaints/view/pages/complaint_detail_page.dart';
import '../../complaints/viewmodel/complaints_bloc.dart';
import '../../complaints/viewmodel/complaints_event.dart';
import '../../complaints/viewmodel/complaints_state.dart';
import '../../feed/viewmodel/feed_bloc.dart';
import '../../loyalty/view/widgets/welcome_prize_sheet.dart';
import '../../payments/view/pages/payments_page.dart';
import '../../home/view/pages/seller_my_birds_page.dart';
import '../../pedigrees/view/pages/my_birds_page.dart';
import '../../ratings/view/pages/rate_party_page.dart';
import '../../ratings/view/pages/rate_product_page.dart';
import '../../ratings/view/pages/received_rating_page.dart';
import '../../ratings/view/widgets/ratings_section.dart';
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
  static Future<bool> open(
    BuildContext context,
    NotificationModel notification,
  ) async {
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

      case NotificationType.auctionBidPlaced:
      case NotificationType.auctionRivalBid:
      case NotificationType.auctionBidderChallenge:
      case NotificationType.auctionSilentBidUpdate:
      case NotificationType.auctionSilentLost:
      case NotificationType.auctionSilentReserveNotMet:
      case NotificationType.auctionSilentReserveNotMetSeller:
        final itemId = (notification.metadata['auction_item_id'] as num?)
            ?.toInt();
        if (itemId == null) return false;
        _openItemDetail(context, itemId);
        return true;

      // ── السحب الإلكتروني بعد المزاد: تفاصيل المزاد يعرض بطاقة النتيجة ────
      case NotificationType.auctionRaffleWon:
      case NotificationType.auctionRaffleDrawn:
      case NotificationType.auctionRaffleLost:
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

      // ── طلب دفع مُعتمد لكن بانتظار تأكيد الاستلام: المشتري لسه عنده إجراء
      //    مطلوب داخل التطبيق (تأكيد الاستلام) فيفتح صفحة الطلب/الفوز نفسها
      //    مباشرة، مش الدردشة (بخلاف paymentRequestApproved تحت) ─────────
      case NotificationType.paymentAwaitingHandoff:
        final requestType = notification.metadata['request_type'] as String?;
        if (requestType == 'auction') {
          final itemId =
              (notification.metadata['auction_item_id'] as num?)?.toInt();
          if (itemId == null) return false;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AuctionWonPage(itemId: itemId)),
          );
          return true;
        }
        final orderId = (notification.metadata['order_id'] as num?)?.toInt();
        if (orderId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: sl<CartBloc>(),
              child: OrderDetailPage(orderId: orderId),
            ),
          ),
        );
        return true;

      // ── الصفقة اكتملت فعلياً (بعد تأكيد الاستلام): فتح شاشة تقييم الطرف
      //    الآخر في هذه الصفقة تحديداً ────────────────────────────────────
      //    للمشتري في صفقة سوق: يفتح تقييم المنتج نفسه مباشرة بدل تقييم
      //    البائع (بخلاف المزادات التي لا يوجد بها "أصل" مستقل لتقييمه).
      case NotificationType.dealCompletedRatingAvailable:
        final actor = notification.actorProfile;
        if (actor == null) return false;
        final requestType = notification.metadata['request_type'] as String?;
        // Backend sends ProfileType values ("Seller"/"Customer") — compare
        // case-insensitively, otherwise every tap looked seller-side and
        // force-switched a buyer into their seller account.
        final isBuyerSide = actor.type.toLowerCase() == 'seller';
        // The rating/create endpoints are gated by the currently active
        // profile, not by who the notification was addressed to. A dual-role
        // account open on the wrong tab (e.g. Seller tab while a buyer-side
        // rating notification arrives) gets a 403 on submit even though the
        // deal is real — switch to the matching profile first.
        if (!await _ensureActiveProfile(context, needsCustomer: isBuyerSide)) {
          return false;
        }
        if (!context.mounted) return false;
        if (requestType == 'market' && isBuyerSide) {
          final assetId = (notification.metadata['asset_id'] as num?)?.toInt();
          if (assetId != null) {
            final productName =
                notification.metadata['asset_title'] as String? ?? '';
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RateProductPage(
                  assetId: assetId,
                  productName: productName,
                ),
              ),
            );
            return true;
          }
        }
        final targetType = isBuyerSide
            ? RatingTargetType.seller
            : RatingTargetType.customer;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RatePartyPage(
              targetType: targetType,
              targetId: actor.id,
              partnerName: actor.nickname ?? '',
            ),
          ),
        );
        return true;

      // ── وصل تقييم جديد (على منتجي / عليّ كبائع / عليّ كمشتري): عرض التقييم
      //    وتعليقه مع باقي تقييمات نفس الهدف — قراءة فقط ─────────────────
      case NotificationType.ratingReceived:
        final meta = notification.metadata;
        final target = switch (meta['rating_target'] as String?) {
          'asset' => RatingTargetType.asset,
          'seller' => RatingTargetType.seller,
          'customer' => RatingTargetType.customer,
          _ => null,
        };
        final targetId = (meta['target_id'] as num?)?.toInt();
        if (target == null || targetId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReceivedRatingPage(
              targetType: target,
              targetId: targetId,
              reviewerName: notification.actorProfile?.nickname ?? '',
              stars: (meta['stars'] as num?)?.toInt() ?? 0,
              comment: meta['comment'] as String? ?? '',
              assetTitle: meta['asset_title'] as String?,
            ),
          ),
        );
        return true;

      // ── طلب دفع مُعتمد / رسالة جديدة: فتح الدردشة مع الطرف الآخر مباشرة ──
      //    (في الحالتين الـ actor هو الطرف الآخر في المحادثة)
      case NotificationType.paymentRequestApproved:
      case NotificationType.chatMessageReceived:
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

      // ── طلبات الدفع (منشأ/مُرسل/مرفوض) ───────────────────────────────────
      case NotificationType.paymentRequestCreated:
      case NotificationType.paymentRequestSubmitted:
      case NotificationType.paymentRequestRejected:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentsPage()),
        );
        return true;

      // ── نتيجة طلب اشتراك النسب (تفعيل/إلغاء/اقتراب الانتهاء) ──────────────
      case NotificationType.subscriptionRequestApproved:
      case NotificationType.subscriptionRequestRejected:
      case NotificationType.subscriptionExpiringSoon:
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

      // ── جائزة ترحيبية: عرض تفاصيلها في نافذة سفلية ───────────────────────
      case NotificationType.welcomePrizeGranted:
        WelcomePrizeSheet.show(context, notification);
        return true;

      // ── تعديل مشرف على طائر بيدجري: فتح صفحة اللوفت الرئيسية ─────────────
      // (الحذف يمنع فتح تفاصيل طائر لم يعد موجودًا، فتفتح كل الحالات الثلاث
      // نفس الصفحة لتظل بسيطة ومضمونة النجاح).
      case NotificationType.pedigreeBirdAddedByManager:
      case NotificationType.pedigreeBirdUpdatedByManager:
      case NotificationType.pedigreeBirdDeletedByManager:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyBirdsPage()),
        );
        return true;

      // ── مراجعة الإدارة لطلب تعديل طائر معروض بسعر ثابت: فتح «طيوري» ──────
      case NotificationType.birdEditRequestApproved:
      case NotificationType.birdEditRequestRejected:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SellerMyBirdsPage()),
        );
        return true;

      // ── تحديث حالة الشكوى (قيد المراجعة/حل/رفض/إعادة فتح): فتح الشكوى نفسها
      //    لعرض تعليق الإدارة مباشرة ─────────────────────────────────────
      case NotificationType.complaintStatusUpdated:
      case NotificationType.complaintCreated:
        final complaintId = objectId;
        if (complaintId == null) return false;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _ComplaintLoaderPage(complaintId: complaintId),
          ),
        );
        return true;

      // ── طلب إعلان: حالة "قيد الانتظار/قيد المراجعة" إشعار ثابت بدون فتح شيء،
      //    لا يوجد رد بعد ليُعرض. فتح التفاصيل فقط عند وجود رد فعلي (تم الرد/
      //    مرفوض) أو رسالة جديدة من الإدارة ─────────────────────────────────
      case NotificationType.adRequestCreated:
      case NotificationType.adRequestStatusUpdated:
      case NotificationType.adRequestMessageReceived:
        final adRequestId = objectId;
        if (adRequestId == null) return false;
        if (type == NotificationType.adRequestStatusUpdated) {
          final status = notification.metadata['status'] as String?;
          if (status == 'pending' || status == 'in_review') return false;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdRequestDetailPage(adRequestId: adRequestId),
          ),
        );
        return true;

      // ── تغيّر صلاحية الوصول لقالب شهادة أو قوالب الاشتراك ─────────────────
      case NotificationType.pedigreeTemplateAccessGranted:
      case NotificationType.pedigreeTemplateAccessRevoked:
      case NotificationType.subscriptionTemplatesUpdated:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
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

  /// Makes sure the active profile matches the side the backend will check
  /// (customer when [needsCustomer], seller otherwise), switching it first
  /// when it doesn't. Returns false if the switch fails or the widget was
  /// unmounted while waiting.
  static Future<bool> _ensureActiveProfile(
    BuildContext context, {
    required bool needsCustomer,
  }) async {
    final authBloc = context.read<AuthBloc>();
    final currentUser = authStateUser(authBloc.state);
    if (currentUser == null) return false;
    if (needsCustomer ? currentUser.isCustomer : currentUser.isSeller) {
      return true;
    }

    final nextState = authBloc.stream.firstWhere(
      (s) => s is AuthSuccess || s is AuthProfileSwitchFailure,
    );
    authBloc.add(
      needsCustomer
          ? const AuthSwitchProfileRequested(newProfile: 'Customer')
          : const AuthBecomeSellerRequested(),
    );
    final result = await nextState;
    if (!context.mounted) return false;
    return result is AuthSuccess &&
        (needsCustomer ? result.user.isCustomer : result.user.isSeller);
  }

  static void _openItemDetail(BuildContext context, int itemId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _AuctionItemLoaderPage(itemId: itemId)),
    );
  }
}

/// يحمّل الشكوى بمعرفها ثم يفتح صفحة تفاصيلها — يُستخدم للوصول العميق من
/// إشعار "تحديث حالة الشكوى" حيث لا يتوفر سوى معرّف الشكوى.
class _ComplaintLoaderPage extends StatelessWidget {
  final int complaintId;
  const _ComplaintLoaderPage({required this.complaintId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<ComplaintsBloc>()..add(ComplaintDetailRequested(complaintId)),
      child: BlocConsumer<ComplaintsBloc, ComplaintsState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: (context, state) {},
        builder: (context, state) {
          if (state.status == ComplaintsStatus.error) {
            final l = AppLocalizations.of(context);
            return Scaffold(
              backgroundColor: AppColors.pageBackground,
              appBar: AppBar(
                backgroundColor: AppColors.primary,
                iconTheme: const IconThemeData(color: Colors.white),
              ),
              body: Center(
                child: Padding(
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
                        state.errorMessage ?? l.errorOccurred,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context
                            .read<ComplaintsBloc>()
                            .add(ComplaintDetailRequested(complaintId)),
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

          final complaint = state.selectedComplaint;
          if (complaint == null || complaint.id != complaintId) {
            return Scaffold(
              backgroundColor: AppColors.pageBackground,
              body: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          return ComplaintDetailPage(initialComplaint: complaint);
        },
      ),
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
