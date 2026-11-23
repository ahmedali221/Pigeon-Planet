import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/electronic_clock_model.dart';
import '../../viewmodel/clocks_bloc.dart';
import '../widgets/clock_payment_proof_sheet.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class MyClockOrdersPage extends StatelessWidget {
  const MyClockOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClocksBloc>()..add(ClockMyOrdersLoaded()),
      child: const _MyClockOrdersView(),
    );
  }
}

class _MyClockOrdersView extends StatelessWidget {
  const _MyClockOrdersView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l.myClockOrdersEntryButton,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: BlocBuilder<ClocksBloc, ClocksState>(
        buildWhen: (p, c) =>
            p.myOrdersLoading != c.myOrdersLoading || p.myOrders != c.myOrders,
        builder: (context, state) {
          if (state.myOrdersLoading && state.myOrders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.myOrders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l.noClockOrdersYet,
                  style: const TextStyle(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: state.myOrders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _ClockOrderCard(order: state.myOrders[i]),
          );
        },
      ),
    );
  }
}

class _ClockOrderCard extends StatelessWidget {
  final ClockOrderModel order;

  const _ClockOrderCard({required this.order});

  (Color, String) _orderStatusStyle(AppLocalizations l) {
    if (order.isCompleted) return (AppColors.success, l.statusCompleted);
    if (order.isCancelled) return (AppColors.error, l.statusCancelled);
    if (order.isAwaitingPayment) {
      return (AppColors.blue, l.clockOrderStatusAwaitingPayment);
    }
    return (AppColors.orange, l.statusPending);
  }

  (Color, String) _paymentStatusStyle(AppLocalizations l, String status) {
    switch (status) {
      case 'approved':
        return (AppColors.success, l.clockPaymentStatusApproved);
      case 'rejected':
        return (AppColors.error, l.clockPaymentStatusRejected);
      default:
        return (AppColors.orange, l.clockPaymentStatusPending);
    }
  }

  // An order with no proof yet (e.g. the payment sheet was closed, or the
  // app was killed while the camera was open) or whose proof was rejected
  // stays `pending` — the buyer must be able to (re)submit proof from here,
  // otherwise the order is stuck and the admin has nothing to approve.
  bool get _canSubmitPayment =>
      order.isPending &&
      (order.paymentRequest == null ||
          order.paymentRequest!.status == 'rejected');

  void _openPaymentSheet(BuildContext context) {
    final bloc = context.read<ClocksBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final successText = AppLocalizations.of(context).migratedText090;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ClockPaymentProofSheet(
          orderId: order.id,
          paymentMethods: order.clockPaymentMethods,
          onDone: () {
            bloc
              ..add(ClocksOrderReset())
              ..add(ClockMyOrdersLoaded());
            messenger.showSnackBar(
              SnackBar(
                content: Text(successText),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (orderColor, orderLabel) = _orderStatusStyle(l);
    final pr = order.paymentRequest;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: order.clockFirstImageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          order.clockFirstImageUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.timer_rounded,
                        color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.clockName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.orderNumber(order.id),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: orderColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  orderLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: orderColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                DateFormat.yMd(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(order.createdAt),
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
              const Spacer(),
              PriceText(
                order.totalPrice,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (pr != null) ...[
            const Divider(height: 20),
            Builder(builder: (context) {
              final (prColor, prLabel) = _paymentStatusStyle(l, pr.status);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        l.clockOrderPaymentRequestLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: prColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          prLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: prColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (pr.status == 'rejected' && pr.adminNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l.agentRequestAdminNoteLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pr.adminNote,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              );
            }),
          ],
          if (_canSubmitPayment) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openPaymentSheet(context),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: Text(
                pr == null
                    ? l.clockOrderCompletePaymentButton
                    : l.clockOrderResubmitPaymentButton,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
