import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/router/routes.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../shared/widgets/payment_method_selector.dart';
import '../../model/order_item_model.dart';
import '../../model/order_model.dart';
import '../../viewmodel/cart_bloc.dart';

/// Groups order items by seller, preserving first-appearance order — each
/// seller gets its own payment-proof upload instead of one proof covering
/// every seller in a multi-seller order.
List<List<OrderItemModel>> _groupBySeller(List<OrderItemModel> items) {
  final grouped = <int, List<OrderItemModel>>{};
  for (final item in items) {
    grouped.putIfAbsent(item.sellerId, () => []).add(item);
  }
  return grouped.values.toList();
}

class OrderConfirmationPage extends StatefulWidget {
  final OrderModel order;
  const OrderConfirmationPage({super.key, required this.order});

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  // Per-seller draft state, keyed by sellerId, held until that seller's
  // proof is submitted.
  final Map<int, PlatformFile?> _proofFiles = {};
  final Map<int, String?> _paymentMethods = {};
  final Map<int, TextEditingController> _noteControllers = {};

  TextEditingController _noteControllerFor(int sellerId) =>
      _noteControllers.putIfAbsent(sellerId, () => TextEditingController());

  @override
  void dispose() {
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickProof(int sellerId) async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (file != null) setState(() => _proofFiles[sellerId] = file);
  }

  void _submitProof(int sellerId, List<OrderItemModel> items) {
    final proofFile = _proofFiles[sellerId];
    if (proofFile == null) return;
    context.read<CartBloc>().add(SellerPaymentProofSubmitted(
          sellerId: sellerId,
          orderItemIds: items.map((i) => i.id).toList(),
          proofFile: proofFile,
          buyerNote: _noteControllerFor(sellerId).text.trim().isEmpty
              ? null
              : _noteControllerFor(sellerId).text.trim(),
          paymentMethod: _paymentMethods[sellerId],
        ));
  }

  void _goHome(BuildContext context) {
    // This page is pushed imperatively on top of the shell's nested branch
    // navigator, so changing the GoRouter location alone (context.go) does
    // not pop it — pop the imperative stack back to the branch root first,
    // then route to the home branch.
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sellerGroups = _groupBySeller(widget.order.items);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: l.orderConfirmationTitle,
          showBackButton: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Success banner ──────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 56,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.orderSentSuccess,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.awaitingSellerApproval,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Order summary ───────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.orderNumber(widget.order.id),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '#${widget.order.id}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          l.statusLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.orangeLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.order.statusLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Text(
                          l.total,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        CurrencyGroupedTotal(
                          widget.order.totalByCurrency,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Per-seller items + payment proof ─────────────────────
              for (final group in sellerGroups)
                _SellerPaymentSection(
                  sellerId: group.first.sellerId,
                  items: group,
                  proofFile: _proofFiles[group.first.sellerId],
                  selectedPaymentMethod: _paymentMethods[group.first.sellerId],
                  noteController: _noteControllerFor(group.first.sellerId),
                  onPickProof: () => _pickProof(group.first.sellerId),
                  onPaymentMethodSelected: (v) => setState(
                      () => _paymentMethods[group.first.sellerId] = v),
                  onSubmit: () => _submitProof(group.first.sellerId, group),
                ),

              const SizedBox(height: 16),

              // ── Back to home ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _goHome(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l.backToHome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Per-seller section: items + payment proof upload ──────────────────────

class _SellerPaymentSection extends StatelessWidget {
  final int sellerId;
  final List<OrderItemModel> items;
  final PlatformFile? proofFile;
  final String? selectedPaymentMethod;
  final TextEditingController noteController;
  final VoidCallback onPickProof;
  final ValueChanged<String> onPaymentMethodSelected;
  final VoidCallback onSubmit;

  const _SellerPaymentSection({
    required this.sellerId,
    required this.items,
    required this.proofFile,
    required this.selectedPaymentMethod,
    required this.noteController,
    required this.onPickProof,
    required this.onPaymentMethodSelected,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sellerNickname = items.first.sellerNickname;
    final methods = items.first.assetPaymentMethods;
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (prev, curr) =>
          prev.sellerProofSubmitting[sellerId] !=
              curr.sellerProofSubmitting[sellerId] ||
          prev.sellerProofSubmitted[sellerId] !=
              curr.sellerProofSubmitted[sellerId] ||
          prev.sellerProofError[sellerId] != curr.sellerProofError[sellerId],
      builder: (context, state) {
        final isSubmitting = state.sellerProofSubmitting[sellerId] ?? false;
        final isSubmitted = state.sellerProofSubmitted[sellerId] ?? false;
        final error = state.sellerProofError[sellerId];
        final canSubmit = proofFile != null &&
            !isSubmitting &&
            !isSubmitted &&
            (methods.isEmpty || selectedPaymentMethod != null);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront_rounded,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.sellerName(sellerNickname),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (isSubmitted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 13, color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(
                            l.proofSubmittedForSeller,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              ...items.map((item) => _OrderItemRow(item: item)),
              if (!isSubmitted) ...[
                const SizedBox(height: 4),
                if (methods.isNotEmpty) ...[
                  Text(
                    l.paymentProofSheetTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PaymentMethodSelector(
                    methods: methods,
                    selected: selectedPaymentMethod,
                    onSelected: onPaymentMethodSelected,
                  ),
                  const SizedBox(height: 8),
                ],
                GestureDetector(
                  onTap: isSubmitting ? null : onPickProof,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: proofFile != null
                          ? AppColors.primaryLight
                          : AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: proofFile != null
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          proofFile != null
                              ? Icons.check_circle_rounded
                              : Icons.attach_file_rounded,
                          size: 18,
                          color: proofFile != null
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            proofFile != null
                                ? proofFile!.name
                                : l.proofRequiredHint,
                            style: TextStyle(
                              fontSize: 13,
                              color: proofFile != null
                                  ? AppColors.primary
                                  : AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (proofFile?.path != null) ...[
                          const SizedBox(width: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.file(
                              File(proofFile!.path!),
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  textAlign: TextAlign.start,
                  decoration: InputDecoration(
                    hintText: l.noteForBuyerHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.all(10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: canSubmit ? onSubmit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: 0.4),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l.submitProofBtn,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  const _OrderItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item info — rightmost in RTL
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _StatusChip(status: item.status, label: item.statusLabel),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Price — leftmost in RTL
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.hasDiscount)
                DualPriceText(
                  item.grossTotal,
                  item.currency,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              DualPriceText(
                item.total,
                item.currency,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              Text(
                l.quantityLabel(item.quantity),
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final String label;
  const _StatusChip({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (status) {
      case 'approved':
        bg = AppColors.primaryLight;
        fg = AppColors.success;
        break;
      case 'rejected':
        bg = AppColors.redLight;
        fg = AppColors.red;
        break;
      default:
        bg = AppColors.orangeLight;
        fg = AppColors.orange;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
