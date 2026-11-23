import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../complaints/view/pages/complaint_create_page.dart';
import '../../../support/view/pages/support_page.dart';
import '../../model/payment_request_model.dart';
import '../../viewmodel/payments_bloc.dart';

import '../../../../l10n/app_localizations.dart';

class PaymentRequestDetailPage extends StatelessWidget {
  final PaymentRequestModel initialRequest;

  const PaymentRequestDetailPage({super.key, required this.initialRequest});

  @override
  Widget build(BuildContext context) {
    final isSeller = context.select<AuthBloc, bool>((b) {
      final s = b.state;
      if (s is AuthSuccess) return s.user.isSeller;
      if (s is AuthSwitchingProfile) return s.user.isSeller;
      return false;
    });

    return BlocConsumer<PaymentsBloc, PaymentsState>(
      listenWhen: (p, c) => p.isActing && !c.isActing,
      listener: (context, state) {
        if (state.actionError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).operationSuccessful),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final request =
            state.requests
                .where((r) => r.id == initialRequest.id)
                .firstOrNull ??
            initialRequest;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: AppLocalizations.of(context).tlbDfa(request.id),
          ),
          body: ListView(
            padding: EdgeInsets.all(16),
            children: [
              _StatusCard(request: request, isOwner: isSeller),
              if (request.isRejected && request.isAuction) ...[
                SizedBox(height: 14),
                _AuctionRejectionBanner(),
              ],
              SizedBox(height: 14),
              _DetailsCard(request: request),
              if (request.hasDepositContext) ...[
                SizedBox(height: 14),
                _DepositBreakdownCard(request: request, isOwner: isSeller),
              ],
              if (request.orderItemBreakdown?.hasAnyContext ?? false) ...[
                SizedBox(height: 14),
                _MarketBreakdownCard(
                  breakdown: request.orderItemBreakdown!,
                  currency: request.currency,
                  isOwner: isSeller,
                ),
              ],
              if (request.buyerNote != null || request.sellerNote != null) ...[
                SizedBox(height: 14),
                _NotesCard(request: request),
              ],
              if (request.paymentProofUrl != null) ...[
                SizedBox(height: 14),
                _ProofCard(url: request.paymentProofUrl!),
              ],
              if (request.isPending) ...[
                SizedBox(height: 14),
                _PaymentSupportCard(request: request),
              ],
              if (request.isApproved || request.isRejected) ...[
                SizedBox(height: 14),
                _ComplaintActionCard(request: request),
              ],
              SizedBox(height: 14),
              if (isSeller && request.isPending) ...[
                _SellerActions(request: request, isActing: state.isActing),
              ] else if (!isSeller && request.canUpdate) ...[
                _BuyerResubmitPanel(request: request, isActing: state.isActing),
              ],
              SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentSupportCard extends StatelessWidget {
  final PaymentRequestModel request;

  const _PaymentSupportCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.support_agent_rounded,
                color: AppColors.blue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.paymentSupportTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l.paymentSupportDescription,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SupportPage(
                    // Carry the real order number too, so support can find
                    // the order by the same "#<id>" the dashboard searches.
                    initialMessage: request.orderId == null
                        ? l.paymentSupportPrefill(request.id)
                        : '${l.paymentSupportPrefill(request.id)} '
                            '${l.orderNumber(request.orderId!)}',
                  ),
                ),
              ),
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: Text(l.contactSupportAboutPayment),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.blue,
                padding: const EdgeInsets.symmetric(vertical: 13),
                side: const BorderSide(color: AppColors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplaintActionCard extends StatelessWidget {
  final PaymentRequestModel request;

  const _ComplaintActionCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).complaints,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ComplaintCreatePage(paymentRequest: request),
                ),
              ),
              icon: Icon(
                Icons.report_problem_outlined,
                color: AppColors.orange,
              ),
              label: Text(
                AppLocalizations.of(context).submitComplaint,
                style: TextStyle(color: AppColors.orange),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: AppColors.orange),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Auction rejection notice ───────────────────────────────────────────────────

class _AuctionRejectionBanner extends StatelessWidget {
  const _AuctionRejectionBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).auctionPaymentRejectedNotice,
              style: TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status + amount header ─────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final PaymentRequestModel request;
  final bool isOwner;
  const _StatusCard({required this.request, this.isOwner = false});

  Color get _color => switch (request.status) {
    'pending' => AppColors.orange,
    'approved' => AppColors.success,
    'rejected' => AppColors.error,
    _ => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              request.isAuction
                  ? Icons.gavel_rounded
                  : Icons.shopping_bag_outlined,
              color: color,
              size: 30,
            ),
          ),
          SizedBox(height: 12),
          DualPriceText(
            request.amount,
            request.currency,
            isOwner: isOwner,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              request.statusLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Request details ────────────────────────────────────────────────────────────

class _DetailsCard extends StatelessWidget {
  final PaymentRequestModel request;
  const _DetailsCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy/MM/dd HH:mm');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _Row(
            icon: Icons.tag_rounded,
            // This is the PaymentRequest id, not the order number — label it
            // as such so it isn't quoted to support as an order number.
            label: localizedText(
              ar: 'رقم طلب الدفع',
              en: 'Payment request number',
            ),
            value: '#${request.id}',
          ),
          if (request.orderId != null) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.receipt_long_outlined,
              label: AppLocalizations.of(context).rqmAltlb,
              value: '#${request.orderId}',
            ),
          ],
          Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: request.isAuction
                ? Icons.gavel_rounded
                : Icons.shopping_bag_outlined,
            label: AppLocalizations.of(context).type2,
            value: request.typeLabel,
          ),
          if (request.assetTitle.isNotEmpty) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.pets_rounded,
              label: AppLocalizations.of(context).almntj,
              value: request.assetTitle,
            ),
          ],
          if (request.assetCategory.isNotEmpty) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.category_outlined,
              label: AppLocalizations.of(context).alfya,
              value: request.categoryLabel,
            ),
          ],
          if (request.buyerName != null && request.buyerName!.isNotEmpty) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.person_outline_rounded,
              label: AppLocalizations.of(context).buyer2,
              value: request.buyerName!,
            ),
          ],
          if (request.buyerPhone != null && request.buyerPhone!.isNotEmpty) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.phone_outlined,
              label: localizedText(ar: 'رقم الهاتف', en: 'Phone'),
              value: request.buyerPhone!,
            ),
          ],
          Divider(height: 1, indent: 16, endIndent: 16),
          if (request.auctionItemId != null) ...[
            _Row(
              icon: Icons.inventory_2_outlined,
              label: AppLocalizations.of(context).auction10,
              value: '#${request.auctionItemId}',
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if (request.orderItemId != null) ...[
            _Row(
              icon: Icons.receipt_outlined,
              label: AppLocalizations.of(context).item2,
              value: '#${request.orderItemId}',
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if (request.orderItemBreakdown != null) ...[
            _Row(
              icon: Icons.format_list_numbered_rounded,
              label: localizedText(ar: 'الكمية', en: 'Quantity'),
              value: '${request.orderItemBreakdown!.quantity}',
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if (request.paymentMethod != null &&
              request.paymentMethod!.isNotEmpty) ...[
            _Row(
              icon: Icons.account_balance_wallet_outlined,
              label: localizedText(ar: 'طريقة الدفع', en: 'Payment method'),
              value: paymentMethodLabel(
                request.paymentMethod!,
                AppLocalizations.of(context),
              ),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
          ],
          _Row(
            icon: Icons.calendar_today_outlined,
            label: AppLocalizations.of(context).creationDate2,
            value: fmt.format(request.created),
          ),
          if (request.approvedAt != null) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.check_circle_outline_rounded,
              label: AppLocalizations.of(context).tarykhAlqbwl,
              value: fmt.format(request.approvedAt!),
            ),
          ],
          if (request.rejectedAt != null) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.cancel_outlined,
              label: AppLocalizations.of(context).tarykhAlrfd,
              value: fmt.format(request.rejectedAt!),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Deposit breakdown (conditional-auction balance payments) ───────────────────

class _DepositBreakdownCard extends StatelessWidget {
  final PaymentRequestModel request;
  final bool isOwner;
  const _DepositBreakdownCard({required this.request, this.isOwner = false});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy/MM/dd HH:mm');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.purple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.purple,
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).migratedText120,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.purple,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          if (request.winningBid != null)
            _Row(
              icon: Icons.gavel_rounded,
              label: AppLocalizations.of(context).qymaAlfwzAlkamla,
              value: context.dualPriceString(
                request.winningBid!,
                request.currency,
                isOwner: isOwner,
              ),
            ),
          if (request.winningBid != null)
            Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.savings_outlined,
            label: request.depositTierDays != null
                ? AppLocalizations.of(
                    context,
                  ).alarbwnAlmdfwaYwm(request.depositTierDays!)
                : AppLocalizations.of(context).alarbwnAlmdfwa2,
            value: context.dualPriceString(
              request.depositAmount!,
              request.currency,
              isOwner: isOwner,
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.event_available_outlined,
            label: AppLocalizations.of(context).tarykhDfaAlarbwn,
            value: fmt.format(request.depositPaidAt!),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.pending_actions_rounded,
            label: AppLocalizations.of(context).almtbqyHthaAltlb,
            value: context.dualPriceString(
              request.amount,
              request.currency,
              isOwner: isOwner,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Market breakdown (discount/cashback context behind `amount`) ───────────────

class _MarketBreakdownCard extends StatelessWidget {
  final OrderItemBreakdownModel breakdown;
  final String currency;
  final bool isOwner;
  const _MarketBreakdownCard({
    required this.breakdown,
    required this.currency,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.blue,
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(
                  l.orderItemBreakdownTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.blue,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.sell_outlined,
            label: l.grossTotalLabel,
            value: context.dualPriceString(
              breakdown.grossTotal,
              currency,
              isOwner: isOwner,
            ),
          ),
          if (breakdown.hasDiscount) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.local_offer_outlined,
              label: l.discountAppliedLabel,
              value:
                  '-${context.dualPriceString(breakdown.discountAmount, currency, isOwner: isOwner)}',
            ),
          ],
          if (breakdown.hasCashbackRedeemed) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.remove_circle_outline,
                    color: AppColors.blue,
                    size: 18,
                  ),
                  SizedBox(width: 10),
                  Text(
                    l.cashbackRedeemed(
                      context.dualPriceString(
                        breakdown.cashbackRedeemedAmount,
                        currency,
                        isOwner: isOwner,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (breakdown.hasCashbackEarned) ...[
            Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: AppColors.success,
                    size: 18,
                  ),
                  SizedBox(width: 10),
                  Text(
                    l.cashbackEarned(
                      context.dualPriceString(
                        breakdown.cashbackEarnedAmount,
                        currency,
                        isOwner: isOwner,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Notes display ──────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  final PaymentRequestModel request;
  const _NotesCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).notesTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          if (request.buyerNote != null) ...[
            SizedBox(height: 10),
            _NoteChip(
              label: AppLocalizations.of(context).no8,
              text: request.buyerNote!,
            ),
          ],
          if (request.sellerNote != null) ...[
            SizedBox(height: 10),
            _NoteChip(
              label: AppLocalizations.of(context).no9,
              text: request.sellerNote!,
              isRed: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteChip extends StatelessWidget {
  final String label;
  final String text;
  final bool isRed;

  const _NoteChip({
    required this.label,
    required this.text,
    this.isRed = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isRed ? AppColors.error : AppColors.primary;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

// ── Payment proof ─────────────────────────────────────────────────────────────

class _ProofCard extends StatelessWidget {
  final String url;
  const _ProofCard({required this.url});

  bool get _isImage =>
      url.toLowerCase().endsWith('.jpg') ||
      url.toLowerCase().endsWith('.jpeg') ||
      url.toLowerCase().endsWith('.png');

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).paymentProofTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12),
          if (_isImage)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _ProofFallbackLink(
                  label: AppLocalizations.of(context).fthAlswra,
                ),
              ),
            )
          else
            _ProofFallbackLink(label: url.split('/').last),
        ],
      ),
    );
  }
}

class _ProofFallbackLink extends StatelessWidget {
  final String label;
  const _ProofFallbackLink({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.insert_drive_file_rounded,
          color: AppColors.primary,
          size: 20,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              decoration: TextDecoration.underline,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Seller: approve / reject ───────────────────────────────────────────────────

class _SellerActions extends StatefulWidget {
  final PaymentRequestModel request;
  final bool isActing;

  const _SellerActions({required this.request, required this.isActing});

  @override
  State<_SellerActions> createState() => _SellerActionsState();
}

class _SellerActionsState extends State<_SellerActions> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _reject(BuildContext context) {
    context.read<PaymentsBloc>().add(
      PaymentRejectRequested(
        widget.request.id,
        sellerNote: _noteCtrl.text.trim().isEmpty
            ? null
            : _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).sellerActionTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).rejectionNoteLabel,
              hintText: AppLocalizations.of(context).rejectionNoteHint,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.pageBackground,
            ),
            maxLines: 2,
            textInputAction: TextInputAction.done,
          ),
          SizedBox(height: 12),
          if (widget.isActing)
            Center(child: CircularProgressIndicator(color: AppColors.primary))
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reject(context),
                    icon: Icon(Icons.close_rounded, color: AppColors.error),
                    label: Text(
                      AppLocalizations.of(context).reject,
                      style: TextStyle(color: AppColors.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.read<PaymentsBloc>().add(
                      PaymentApproveRequested(widget.request.id),
                    ),
                    icon: Icon(Icons.check_rounded, color: Colors.white),
                    label: Text(
                      AppLocalizations.of(context).accept,
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ── Buyer: resubmit with proof ─────────────────────────────────────────────────

class _BuyerResubmitPanel extends StatefulWidget {
  final PaymentRequestModel request;
  final bool isActing;

  const _BuyerResubmitPanel({required this.request, required this.isActing});

  @override
  State<_BuyerResubmitPanel> createState() => _BuyerResubmitPanelState();
}

class _BuyerResubmitPanelState extends State<_BuyerResubmitPanel> {
  late final TextEditingController _ctrl;
  PlatformFile? _proofFile;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.request.buyerNote ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _proofFile = result.files.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasProof = _proofFile != null;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.resubmitPaymentTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            l.resubmitPaymentSubtitle,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            decoration: InputDecoration(
              labelText: l.noteForBuyerLabel,
              hintText: l.noteForBuyerHint,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.pageBackground,
            ),
            maxLines: 3,
            textInputAction: TextInputAction.done,
          ),
          SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: Icon(Icons.attach_file_rounded, size: 18),
            label: Text(
              hasProof ? _proofFile!.name : l.irfaqIthbatAldfa,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: hasProof ? AppColors.primary : AppColors.error,
              side: BorderSide(
                color: hasProof ? AppColors.primary : AppColors.error,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            ),
          ),
          if (!hasProof) ...[
            SizedBox(height: 4),
            Text(
              l.proofRequiredHint,
              style: TextStyle(fontSize: 11, color: AppColors.error),
            ),
          ] else ...[
            SizedBox(height: 6),
            Text(
              l.fileSizeKilobytes(
                _proofFile!.name,
                (_proofFile!.size / 1024).toStringAsFixed(1),
              ),
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
          SizedBox(height: 12),
          if (widget.isActing)
            Center(child: CircularProgressIndicator(color: AppColors.primary))
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: hasProof
                    ? () => context.read<PaymentsBloc>().add(
                        PaymentBuyerNoteUpdateRequested(
                          widget.request.id,
                          _ctrl.text.trim(),
                          proofFile: _proofFile,
                        ),
                      )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(l.resubmit),
              ),
            ),
        ],
      ),
    );
  }
}
