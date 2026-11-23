import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../model/order_model.dart';
import '../../viewmodel/cart_bloc.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String? _selectedStatus;
  bool _onlyNeedsAction = false;

  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(const OrdersLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final statusOptions = [
      (label: l.all, value: null),
      (label: l.statusPending, value: 'pending'),
      (label: l.statusProcessing, value: 'processing'),
      (label: l.statusCompleted, value: 'completed'),
      (label: l.statusCancelled, value: 'cancelled'),
      (label: l.statusPartialRejected, value: 'partial_rejected'),
    ];

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.myOrders,
      ),
      body: Column(
        children: [
          _StatusFilter(
            selected: _selectedStatus,
            options: statusOptions,
            onSelected: (v) {
              setState(() => _selectedStatus = v);
              context.read<CartBloc>().add(OrdersLoadRequested(status: v));
            },
          ),
          Expanded(
            child: BlocBuilder<CartBloc, CartState>(
              buildWhen: (p, c) =>
                  p.orders != c.orders ||
                  p.ordersLoading != c.ordersLoading ||
                  p.ordersLoadingMore != c.ordersLoadingMore ||
                  p.ordersHasMore != c.ordersHasMore ||
                  p.orderError != c.orderError,
              builder: (context, state) {
                if (state.ordersLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.orderError != null) {
                  return _ErrorView(
                    message: state.orderError!,
                    onRetry: () => context.read<CartBloc>().add(
                          OrdersLoadRequested(status: _selectedStatus),
                        ),
                  );
                }
                if (state.orders.isEmpty) {
                  return const _EmptyView();
                }
                final needsActionCount =
                    state.orders.where((o) => o.needsCustomerAction).length;
                final visibleOrders = _onlyNeedsAction
                    ? state.orders.where((o) => o.needsCustomerAction).toList()
                    : state.orders;
                return Column(
                  children: [
                    if (needsActionCount > 0)
                      _NeedsActionToggle(
                        count: needsActionCount,
                        active: _onlyNeedsAction,
                        onTap: () => setState(
                          () => _onlyNeedsAction = !_onlyNeedsAction,
                        ),
                      ),
                    Expanded(
                      child: visibleOrders.isEmpty
                          ? const _EmptyView()
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: visibleOrders.length +
                                  (!_onlyNeedsAction && state.ordersHasMore
                                      ? 1
                                      : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                if (i == visibleOrders.length) {
                                  return _LoadMoreButton(
                                    loading: state.ordersLoadingMore,
                                    onPressed: () =>
                                        context.read<CartBloc>().add(
                                              OrdersLoadMoreRequested(
                                                status: _selectedStatus,
                                              ),
                                            ),
                                  );
                                }
                                return _OrderCard(order: visibleOrders[i]);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;

  const _LoadMoreButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(l.loadMore),
      ),
    );
  }
}

class _NeedsActionToggle extends StatelessWidget {
  final int count;
  final bool active;
  final VoidCallback onTap;

  const _NeedsActionToggle({
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: 18,
              color: active ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                localizedText(
                  ar: 'بانتظار إجرائك ($count)',
                  en: 'Needs your action ($count)',
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : AppColors.primary,
                ),
              ),
            ),
            Icon(
              active ? Icons.close_rounded : Icons.filter_alt_outlined,
              size: 16,
              color: active ? Colors.white : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  final String? selected;
  final List<({String label, String? value})> options;
  final void Function(String?) onSelected;

  const _StatusFilter({
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final opt = options[i];
          final active = opt.value == selected;
          return Center(
            child: ChoiceChip(
              label: Text(opt.label),
              selected: active,
              onSelected: (_) => onSelected(opt.value),
              selectedColor: AppColors.primaryLight,
              labelStyle: TextStyle(
                color: active ? AppColors.primary : AppColors.textSecondary,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              side: BorderSide(
                color: active ? AppColors.primary : AppColors.border,
              ),
              backgroundColor: Colors.white,
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;

  const _OrderCard({required this.order});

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
    return GestureDetector(
      onTap: () {
        // Read the bloc now, not inside the route builder: the builder re-runs
        // on every route rebuild (e.g. keyboard/MediaQuery change after the
        // payment-proof page pops), by which time this tile may be gone.
        final cartBloc = context.read<CartBloc>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: cartBloc,
              child: OrderDetailPage(orderId: order.id),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.receipt_long_outlined,
                      color: AppColors.primary, size: 20),
                ),
                if (order.needsCustomerAction)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.orderNumber(order.id),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.orderSummary(
                      order.displayItemCount,
                      context.groupedTotalString(order.totalByCurrency),
                    ),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  if (order.created != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.yMd(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(order.created!),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(order.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                order.statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _statusColor(order.status),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_outlined, size: 64, color: AppColors.textHint),
          const SizedBox(height: 12),
          Text(l.noOrdersYet,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 15)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
