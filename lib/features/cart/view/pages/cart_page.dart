import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/currency_amount.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/cart_item_model.dart';
import '../../viewmodel/cart_bloc.dart';
import 'order_confirmation_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

/// Groups cart items by seller, preserving the order each seller first
/// appears in — so items from the same seller render together and can be
/// paid off with one payment proof instead of being mixed across sellers.
List<List<CartItemModel>> _groupBySeller(List<CartItemModel> items) {
  final grouped = <int, List<CartItemModel>>{};
  for (final item in items) {
    grouped.putIfAbsent(item.sellerId, () => []).add(item);
  }
  return grouped.values.toList();
}

class _CartPageState extends State<CartPage> {
  // Seller whose group is being checked out, for that group's spinner.
  int? _checkingOutSellerId;

  void _checkoutGroup(List<CartItemModel> group) {
    setState(() => _checkingOutSellerId = group.first.sellerId);
    // Per-seller checkout: only this group's items become an order; the
    // other sellers' items stay in the cart until the buyer pays for them.
    context.read<CartBloc>().add(
          CartCheckoutRequested(itemIds: group.map((i) => i.id).toList()),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<CartBloc, CartState>(
      listenWhen: (prev, curr) =>
          (curr.status == CartStatus.checkedOut &&
              prev.status != CartStatus.checkedOut) ||
          (curr.status == CartStatus.error &&
              prev.status == CartStatus.checkingOut),
      listener: (context, state) {
        if (state.status == CartStatus.checkedOut) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderConfirmationPage(order: state.lastOrder!),
            ),
          );
        } else if (state.status == CartStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.checkoutError),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isBusy =
            state.status == CartStatus.loading ||
            state.status == CartStatus.mutating ||
            state.status == CartStatus.checkingOut;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            showCartAction: false,
            titleWidget: Row(
              children: [
                Text(
                  l.cartTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
                if (state.itemsCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${state.itemsCount}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (!state.isEmpty)
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () => context.read<CartBloc>().add(const CartCleared()),
                  child: Text(
                    l.clearCartBtn,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
            ],
          ),
          body: state.status == CartStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : state.isEmpty
              ? _EmptyCart(
                  onBrowse: () {
                    // Cart is pushed on top of whichever tab opened it, so a
                    // plain pop returns there. Unwind the stack, then switch
                    // to the Market tab.
                    final router = GoRouter.of(context);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    router.go(AppRoutes.market);
                  },
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final group
                              in _groupBySeller(state.cart!.items))
                            _SellerCartGroup(
                              sellerNickname: group.first.sellerNickname,
                              items: group,
                              isBusy: isBusy,
                              isCheckingOut:
                                  state.status == CartStatus.checkingOut &&
                                  _checkingOutSellerId ==
                                      group.first.sellerId,
                              onCheckout: () => _checkoutGroup(group),
                              onRemove: (itemId) => context
                                  .read<CartBloc>()
                                  .add(CartItemRemoved(itemId)),
                              onQuantityChanged: (itemId, qty) => context
                                  .read<CartBloc>()
                                  .add(CartItemQuantityChanged(itemId, qty)),
                            ),
                        ],
                      ),
                    ),
                    _CartFooter(
                      subtotalByCurrency: state.cart!.subtotalByCurrency,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────────────────

class _EmptyCart extends StatelessWidget {
  final VoidCallback onBrowse;
  const _EmptyCart({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              l.emptyCartTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.emptyCartSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onBrowse,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(l.browseMarket),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Seller group ─────────────────────────────────────────────────────────────

List<CurrencyAmount> _groupByCurrency(List<CartItemModel> items) {
  final totals = <String, double>{};
  for (final item in items) {
    totals[item.currency] = (totals[item.currency] ?? 0) + item.total;
  }
  return totals.entries
      .map((e) => CurrencyAmount(currency: e.key, amount: e.value))
      .toList();
}

class _SellerCartGroup extends StatelessWidget {
  final String sellerNickname;
  final List<CartItemModel> items;
  final bool isBusy;
  final bool isCheckingOut;
  final VoidCallback onCheckout;
  final void Function(int itemId) onRemove;
  final void Function(int itemId, int qty) onQuantityChanged;

  const _SellerCartGroup({
    required this.sellerNickname,
    required this.items,
    required this.isBusy,
    required this.isCheckingOut,
    required this.onCheckout,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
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
              CurrencyGroupedTotal(
                _groupByCurrency(items),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items) ...[
            _CartItemCard(
              item: item,
              isBusy: isBusy,
              onRemove: () => onRemove(item.id),
              onQuantityChanged: (qty) => onQuantityChanged(item.id, qty),
            ),
            const SizedBox(height: 12),
          ],
          _CheckoutButton(
            enabled: !isBusy,
            isCheckingOut: isCheckingOut,
            onPressed: onCheckout,
          ),
        ],
      ),
    );
  }
}

class _CheckoutButton extends StatelessWidget {
  final bool enabled;
  final bool isCheckingOut;
  final VoidCallback onPressed;

  const _CheckoutButton({
    required this.enabled,
    required this.isCheckingOut,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isCheckingOut
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                l.placeOrderBtn,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

// ── Cart item card ───────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final bool isBusy;
  final VoidCallback onRemove;
  final void Function(int qty) onQuantityChanged;

  const _CartItemCard({
    required this.item,
    required this.isBusy,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Title — rightmost in RTL
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // Remove button — leftmost in RTL
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                onPressed: isBusy ? null : onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Quantity stepper — rightmost in RTL
              _QuantityStepper(
                quantity: item.quantity,
                maxQuantity: item.availableCount,
                isBusy: isBusy,
                onChanged: onQuantityChanged,
              ),
              const Spacer(),
              // Total price — leftmost in RTL
              DualPriceText(
                item.total,
                item.currency,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${context.dualPriceString(item.unitPrice, item.currency)} × ${item.quantity}',
            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final bool isBusy;
  final void Function(int) onChanged;

  const _QuantityStepper({
    required this.quantity,
    required this.maxQuantity,
    required this.isBusy,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final atMax = maxQuantity > 0 && quantity >= maxQuantity;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease — rightmost in RTL
          _StepButton(
            icon: Icons.remove,
            onTap: isBusy || quantity <= 1
                ? null
                : () => onChanged(quantity - 1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$quantity',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          // Increase — leftmost in RTL
          _StepButton(
            icon: Icons.add,
            onTap: isBusy || atMax ? null : () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? AppColors.textHint : AppColors.primary,
        ),
      ),
    );
  }
}

// ── Footer ───────────────────────────────────────────────────────────────────

class _CartFooter extends StatelessWidget {
  final List<CurrencyAmount> subtotalByCurrency;

  const _CartFooter({required this.subtotalByCurrency});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.uploadProofPerSellerHint,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textHint),
          ),
          const SizedBox(height: 12),
          // ── Total row ─────────────────────────────────────────────
          Row(
            children: [
              // Label — rightmost in RTL
              Text(
                l.total,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              // Amount — leftmost in RTL
              CurrencyGroupedTotal(
                subtotalByCurrency,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
