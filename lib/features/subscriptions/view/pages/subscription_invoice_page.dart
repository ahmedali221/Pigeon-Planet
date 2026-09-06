import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/currency_amount.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../viewmodel/subscription_builder_bloc.dart';
import '../../viewmodel/subscription_builder_event.dart';
import '../../viewmodel/subscription_builder_state.dart';
import 'my_subscription_page.dart';
import 'subscription_payment_page.dart';

/// Itemized duration/tier/add-on lines plus total, sourced from the
/// authoritative `POST /quote/` call fired on entry — shares the
/// [SubscriptionBuilderBloc] instance the builder page created.
class SubscriptionInvoicePage extends StatefulWidget {
  const SubscriptionInvoicePage({super.key});

  @override
  State<SubscriptionInvoicePage> createState() =>
      _SubscriptionInvoicePageState();
}

class _SubscriptionInvoicePageState extends State<SubscriptionInvoicePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SubscriptionBuilderBloc>().add(BuilderQuoteRequested());
    });
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _goToMySubscription(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
      (route) => route.isFirst,
    );
  }

  void _onCta(BuildContext context, SubscriptionBuilderState state) {
    final isTrial = state.selectedDurationPlan?.isTrial ?? false;
    if (isTrial) {
      context.read<SubscriptionBuilderBloc>().add(BuilderSubmitRequested());
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<SubscriptionBuilderBloc>(),
          child: const SubscriptionPaymentPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        showCartAction: false,
        titleWidget: Text(
          localizedText(ar: 'الفاتورة', en: 'Invoice'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocConsumer<SubscriptionBuilderBloc, SubscriptionBuilderState>(
        listenWhen: (prev, curr) =>
            (curr.createdSubscription != null &&
                prev.createdSubscription == null) ||
            (curr.submitError != null && curr.submitError != prev.submitError),
        listener: (context, state) {
          if (state.createdSubscription != null) {
            _showSnackBar(
              context,
              localizedText(
                ar: 'تم تفعيل تجربتك المجانية بنجاح',
                en: 'Your free trial has been activated',
              ),
              AppColors.success,
            );
            _goToMySubscription(context);
          } else if (state.submitError != null) {
            _showSnackBar(context, state.submitError!, AppColors.error);
          }
        },
        builder: (context, state) {
          final duration = state.selectedDurationPlan;
          final tier = state.selectedPedigreeTier;
          if (duration == null || tier == null) {
            return Center(
              child: Text(
                localizedText(
                  ar: 'الرجاء اختيار مدة وباقة القوالب أولاً',
                  en: 'Please choose a duration and a template tier first',
                ),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final quote = state.quote;
          final isTrial = duration.isTrial;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedText(ar: 'تفاصيل الفاتورة', en: 'Invoice details'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _InvoiceLine(
                            label: duration.name,
                            price: quote?.durationPriceValue ?? duration.priceValue,
                            currency: quote?.currency ?? duration.currency,
                          ),
                          _InvoiceLine(
                            label: tier.name,
                            price: quote?.tierPriceValue ?? tier.priceValue,
                            currency: quote?.currency ?? tier.currency,
                          ),
                          if (quote != null)
                            for (final line in quote.addonLines)
                              _InvoiceLine(
                                label: line.name,
                                price: line.priceValue,
                                currency: quote.currency,
                              )
                          else
                            for (final addon in state.selectedAddons)
                              _InvoiceLine(
                                label: addon.name,
                                price: addon.priceValue,
                                currency: addon.currency,
                              ),
                          const Divider(height: 24, color: AppColors.border),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                localizedText(ar: 'الإجمالي', en: 'Total'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (state.quoteLoading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                CurrencyGroupedTotal(
                                  quote != null
                                      ? [
                                          CurrencyAmount(
                                            currency: quote.currency,
                                            amount: quote.totalPriceValue,
                                          ),
                                        ]
                                      : state.runningTotalAmounts,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (state.quoteError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        state.quoteError!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: state.submitting
                        ? null
                        : () => _onCta(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: state.submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isTrial
                                ? localizedText(
                                    ar: 'ابدأ التجربة المجانية',
                                    en: 'Start free trial',
                                  )
                                : localizedText(
                                    ar: 'المتابعة للدفع',
                                    en: 'Proceed to payment',
                                  ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InvoiceLine extends StatelessWidget {
  final String label;
  final double price;
  final String currency;

  const _InvoiceLine({
    required this.label,
    required this.price,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
          Text(
            context.dualPriceString(price, currency),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
