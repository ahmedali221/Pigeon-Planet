import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../chat/view/pages/chat_room_page.dart';
import '../../../chat/viewmodel/chat_bloc.dart';
import '../../../payments/view/pages/payment_proof_page.dart';
import '../../../ratings/view/widgets/ratings_section.dart';
import '../../model/order_item_model.dart';
import '../../model/order_model.dart';
import '../../viewmodel/cart_bloc.dart';

class OrderDetailPage extends StatefulWidget {
  final int orderId;
  /// True when opened from the seller's own orders list (items they sold) —
  /// prices then show in the seller's own currency only, no conversion.
  /// False (default) is the buyer's own order history.
  final bool isOwner;

  const OrderDetailPage({super.key, required this.orderId, this.isOwner = false});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(OrderDetailRequested(widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<CartBloc, CartState>(
      listenWhen: (p, c) =>
          p.itemActionError != c.itemActionError && c.itemActionError != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.itemActionError!),
            backgroundColor: AppColors.error,
          ),
        );
      },
      buildWhen: (p, c) =>
          p.selectedOrder != c.selectedOrder ||
          p.ordersLoading != c.ordersLoading ||
          p.orderError != c.orderError ||
          p.itemActioning != c.itemActioning,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: state.selectedOrder != null
                ? l.orderNumber(state.selectedOrder!.id)
                : l.orderDetails,
          ),
          body: _buildBody(context, state, widget.isOwner),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, CartState state, bool isOwner) {
    final l = AppLocalizations.of(context);
    if (state.ordersLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.orderError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 8),
            Text(state.orderError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context
                  .read<CartBloc>()
                  .add(OrderDetailRequested(widget.orderId)),
              child: Text(l.retry),
            ),
          ],
        ),
      );
    }
    final order = state.selectedOrder;
    if (order == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _OrderSummaryCard(order: order),
        const SizedBox(height: 12),
        _ContactCounterpartButton(order: order, isOwner: isOwner),
        const SizedBox(height: 16),
        Text(
          l.products,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        ...order.items.map((item) => _OrderItemTile(
              item: item,
              isOwner: isOwner,
              actioning: state.itemActioning,
              customerId: order.customerId,
            )),
      ],
    );
  }
}

class _StatusHint extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _StatusHint({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final OrderModel order;

  const _OrderSummaryCard({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'processing':
        return AppColors.blue;
      case 'partial_rejected':
        return AppColors.orange;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = _statusColor(order.status);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.orderNumber(order.id),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.statusLabel,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.productCount,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              Text('${order.items.length}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          if (order.customerName != null &&
              order.customerName!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_outline,
                        size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                        localizedText(ar: 'اسم العميل', en: 'Customer Name'),
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
                Flexible(
                  child: Text(order.customerName!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          if (order.customerPhone != null &&
              order.customerPhone!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(l.customerPhone,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
                Text(order.customerPhone!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.total,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              CurrencyGroupedTotal(
                order.totalByCurrency,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lets either side reach the other in the app's own chat at any point in
/// the order lifecycle — not just from the confirm-receipt step — since the
/// awaiting-handoff notification now deep-links straight to this page
/// instead of chat (it has its own required action), so the chat entry
/// point needs to live here too.
class _ContactCounterpartButton extends StatelessWidget {
  final OrderModel order;
  final bool isOwner;

  const _ContactCounterpartButton({required this.order, required this.isOwner});

  @override
  Widget build(BuildContext context) {
    final int? receiverId;
    final String partnerNickname;
    if (isOwner) {
      receiverId = order.customerId;
      partnerNickname = order.customerName?.isNotEmpty == true
          ? order.customerName!
          : (order.customerUsername ?? '');
    } else {
      final firstItem = order.items.isNotEmpty ? order.items.first : null;
      receiverId = firstItem?.sellerId;
      partnerNickname = firstItem?.sellerNickname ?? '';
    }
    if (receiverId == null || receiverId == 0) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => sl<ChatBloc>()
                ..add(
                  ChatStarted(profileType: isOwner ? 'Seller' : 'Customer'),
                ),
              child: ChatRoomPage(
                receiverProfileId: receiverId!,
                partnerNickname: partnerNickname,
              ),
            ),
          ),
        ),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
        label: Text(
          localizedText(ar: 'تواصل عبر الدردشة', en: 'Contact via chat'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrderItemModel item;
  final bool isOwner;
  final bool actioning;
  final int? customerId;

  const _OrderItemTile({
    required this.item,
    this.isOwner = false,
    this.actioning = false,
    this.customerId,
  });

  Color _itemStatusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'awaiting_payment_review':
        return AppColors.blue;
      case 'ready_handoff':
        return AppColors.primary;
      case 'completed':
        return AppColors.blue;
      case 'cancelled':
        return AppColors.textSecondary;
      default:
        return AppColors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = _itemStatusColor(item.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.statusLabelFor(isSeller: isOwner),
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l.sellerName(item.sellerNickname),
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.quantityLabel(item.quantity),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.hasDiscount) ...[
                    DualPriceText(
                      item.grossTotal,
                      item.currency,
                      isOwner: isOwner,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                          decoration: TextDecoration.lineThrough),
                    ),
                    DualPriceText(
                      item.discountAmount,
                      item.currency,
                      isOwner: isOwner,
                      prefix: '-',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                  DualPriceText(
                    item.total,
                    item.currency,
                    isOwner: isOwner,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                ],
              ),
            ],
          ),
          if (item.hasCashbackEarned) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    color: AppColors.success, size: 13),
                const SizedBox(width: 4),
                Text(
                  l.cashbackEarned(
                    context.dualPriceString(
                      item.cashbackEarnedAmount,
                      item.currency,
                      isOwner: isOwner,
                    ),
                  ),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.success),
                ),
              ],
            ),
          ],
          if (item.hasCashbackRedeemed) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    color: AppColors.blue, size: 13),
                const SizedBox(width: 4),
                Text(
                  l.cashbackRedeemed(
                    context.dualPriceString(
                      item.cashbackRedeemedAmount,
                      item.currency,
                      isOwner: isOwner,
                    ),
                  ),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.blue),
                ),
              ],
            ),
          ],
          // ── Status-driven CTAs ─────────────────────────────────────
          if (item.status == 'pending_seller') ...[
            const SizedBox(height: 10),
            _StatusHint(
              icon: Icons.hourglass_empty_rounded,
              color: AppColors.orange,
              text: l.awaitingSellerApproval,
            ),
            // Backend accepts payment proof for pending_seller items too
            // (it skips the separate seller-approval step once proof is
            // in) — so a buyer who skipped this seller's proof earlier
            // (e.g. at checkout, paying another seller first) can still
            // pay them later from here instead of being stuck waiting.
            if (!isOwner) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentProofPage(item: item),
                      ),
                    );
                  },
                  icon: const Icon(Icons.payment_rounded,
                      color: Colors.white, size: 16),
                  label: Text(l.sendPaymentRequestBtn,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ] else if (item.status == 'rejected') ...[
            const SizedBox(height: 10),
            _StatusHint(
              icon: Icons.cancel_outlined,
              color: AppColors.error,
              text: l.orderItemRejected,
            ),
          ] else if (item.status == 'awaiting_payment_review') ...[
            const SizedBox(height: 10),
            _StatusHint(
              icon: Icons.pending_outlined,
              color: AppColors.blue,
              text: l.paymentUnderReview,
            ),
          ] else if (item.isReadyForHandoff) ...[
            const SizedBox(height: 10),
            _StatusHint(
              icon: Icons.local_shipping_outlined,
              color: AppColors.primary,
              text: item.isBird
                  ? localizedText(
                      ar: 'الطائر مدفوع وبانتظار التسليم. تواصل مع البائع '
                          'عبر الدردشة لتنسيق الاستلام، ثم اضغط على "تأكيد '
                          'الاستلام" بعد استلامه فعلياً لنقل الملكية إليك.',
                      en: 'The bird is paid for and awaiting handoff. '
                          'Contact the seller in chat to arrange '
                          'collection, then tap "Confirm Receipt" once you '
                          'actually have it to transfer ownership to you.',
                    )
                  : localizedText(
                      ar: 'المنتج مدفوع وبانتظار التسليم. تواصل مع البائع '
                          'عبر الدردشة لتنسيق الاستلام، ثم اضغط على "تأكيد '
                          'الاستلام" بعد استلامه فعلياً.',
                      en: 'The product is paid for and awaiting handoff. '
                          'Contact the seller in chat to arrange '
                          'collection, then tap "Confirm Receipt" once you '
                          'actually have it.',
                    ),
            ),
            if (!isOwner && item.paymentRequestId != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: actioning
                      ? null
                      : () => context.read<CartBloc>().add(
                            OrderItemConfirmReceiptRequested(
                              item.paymentRequestId!,
                            ),
                          ),
                  icon: actioning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_outline_rounded,
                          color: Colors.white, size: 16),
                  label: Text(
                    localizedText(ar: 'تأكيد الاستلام', en: 'Confirm Receipt'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ] else if (item.status == 'completed') ...[
            const SizedBox(height: 10),
            _StatusHint(
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.success,
              text: l.statusCompleted,
            ),
            if (isOwner && customerId != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      showCustomerRatingSheet(context, customerId: customerId!),
                  icon: const Icon(Icons.star_outline_rounded, size: 16),
                  label: Text(
                    localizedText(ar: 'تقييم المشتري', en: 'Rate buyer'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ] else if (item.status == 'approved') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentProofPage(item: item),
                    ),
                  );
                },
                icon: const Icon(Icons.payment_rounded,
                    color: Colors.white, size: 16),
                label: Text(l.sendPaymentRequestBtn,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
